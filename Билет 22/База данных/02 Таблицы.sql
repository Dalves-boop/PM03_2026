-- Билет 22: Прокат автомобилей. Создание трёх связанных таблиц SQL Server 2022.
USE [PM03_Bilet_22];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'PM03_Bilet_22' OR NOT EXISTS (SELECT 1 FROM sys.extended_properties
    WHERE class=0 AND name=N'PM03_Ticket' AND CONVERT(nvarchar(40),value)=N'PM03_CSharp_2026_22_RU')
    THROW 50001,N'Операция остановлена: база не принадлежит этому билету.',1;
BEGIN TRY
    BEGIN TRANSACTION;
    IF EXISTS (SELECT 1 FROM sys.tables t WHERE t.is_ms_shipped=0 AND (SCHEMA_NAME(t.schema_id)<>N'dbo' OR t.name NOT IN (N'Автомобили',N'Клиенты',N'Выданные автомобили')))
        THROW 50002,N'В базе обнаружены посторонние таблицы. Используйте собственную учебную базу.',1;

    -- Автомобили
    IF OBJECT_ID(N'[dbo].[Автомобили]') IS NULL
    BEGIN
        CREATE TABLE [dbo].[Автомобили] (
            [id] INT IDENTITY(1,1) NOT NULL,
            [brand] NVARCHAR(100) NOT NULL,
            [cost] DECIMAL(12,2) NOT NULL,
            [rental_cost] DECIMAL(12,2) NOT NULL,
            [type] NVARCHAR(80) NOT NULL,
            [photo] VARBINARY(MAX) NOT NULL DEFAULT 0x,
            CONSTRAINT [PK_cars] PRIMARY KEY ([id]),
            CONSTRAINT [CK_cars_brand] CHECK (LEN(LTRIM(RTRIM([brand]))) > 0),
            CONSTRAINT [CK_cars_cost] CHECK ([cost] BETWEEN 0.01 AND 1000000000),
            CONSTRAINT [CK_cars_rental_cost] CHECK ([rental_cost] BETWEEN 0.01 AND 1000000000),
            CONSTRAINT [CK_cars_type] CHECK (LEN(LTRIM(RTRIM([type]))) > 0),
            CONSTRAINT [CK_cars_photo] CHECK (DATALENGTH([photo]) <= 1048576 AND (DATALENGTH([photo]) = 0 OR SUBSTRING([photo],1,2)=0x424D))
        );
        EXEC sys.sp_addextendedproperty @name=N'PM03_Schema', @value=N'5a926af2a8630dccc9732bc27adf2401708cb6311bb2a7c1468a124bfd10575b', @level0type=N'SCHEMA', @level0name=N'dbo', @level1type=N'TABLE', @level1name=N'Автомобили';
    END
    ELSE
    BEGIN
        IF OBJECT_ID(N'[dbo].[Автомобили]',N'U') IS NULL THROW 50002,N'Автомобили: это не таблица.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=1 AND major_id=OBJECT_ID(N'[dbo].[Автомобили]',N'U') AND minor_id=0
            AND name=N'PM03_Schema' AND CONVERT(nvarchar(64),value)=N'5a926af2a8630dccc9732bc27adf2401708cb6311bb2a7c1468a124bfd10575b')
            THROW 50002,N'Таблица Автомобили: неизвестная схема. Используйте отдельную учебную базу.',1;
        IF EXISTS (SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Автомобили]',N'U') EXCEPT SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'brand',N'nvarchar',200,0,0,0,0),
        (N'cost',N'decimal',9,12,2,0,0),
        (N'rental_cost',N'decimal',9,12,2,0,0),
        (N'type',N'nvarchar',160,0,0,0,0),
        (N'photo',N'varbinary',-1,0,0,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity)) OR EXISTS (SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'brand',N'nvarchar',200,0,0,0,0),
        (N'cost',N'decimal',9,12,2,0,0),
        (N'rental_cost',N'decimal',9,12,2,0,0),
        (N'type',N'nvarchar',160,0,0,0,0),
        (N'photo',N'varbinary',-1,0,0,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity) EXCEPT SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Автомобили]',N'U'))
            THROW 50003,N'Таблица Автомобили: отличающиеся типы или набор столбцов.',1;
        IF (SELECT COUNT(*) FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Автомобили]',N'U') AND type IN ('PK','UQ','F','C')) <> 6
            THROW 50004,N'Таблица Автомобили: отличающееся число ключей и проверок.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Автомобили]',N'U') AND type='PK' AND name=N'PK_cars')
            THROW 50004,N'Отсутствует ограничение PK_cars.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.key_constraints kc JOIN sys.index_columns ic ON ic.object_id=kc.parent_object_id AND ic.index_id=kc.unique_index_id
            WHERE kc.parent_object_id=OBJECT_ID(N'[dbo].[Автомобили]',N'U') AND kc.name=N'PK_cars' AND COL_NAME(ic.object_id,ic.column_id)=N'id' AND ic.key_ordinal=1
              AND (SELECT COUNT(*) FROM sys.index_columns i2 WHERE i2.object_id=ic.object_id AND i2.index_id=ic.index_id AND i2.key_ordinal>0)=1)
            THROW 50004,N'Неверно задан ключ PK_cars.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Автомобили]',N'U') AND type='C' AND name=N'CK_cars_brand')
            THROW 50004,N'Отсутствует ограничение CK_cars_brand.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Автомобили]',N'U') AND name=N'CK_cars_brand' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_cars_brand.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Автомобили]',N'U') AND type='C' AND name=N'CK_cars_cost')
            THROW 50004,N'Отсутствует ограничение CK_cars_cost.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Автомобили]',N'U') AND name=N'CK_cars_cost' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_cars_cost.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Автомобили]',N'U') AND type='C' AND name=N'CK_cars_rental_cost')
            THROW 50004,N'Отсутствует ограничение CK_cars_rental_cost.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Автомобили]',N'U') AND name=N'CK_cars_rental_cost' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_cars_rental_cost.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Автомобили]',N'U') AND type='C' AND name=N'CK_cars_type')
            THROW 50004,N'Отсутствует ограничение CK_cars_type.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Автомобили]',N'U') AND name=N'CK_cars_type' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_cars_type.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Автомобили]',N'U') AND type='C' AND name=N'CK_cars_photo')
            THROW 50004,N'Отсутствует ограничение CK_cars_photo.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Автомобили]',N'U') AND name=N'CK_cars_photo' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_cars_photo.',1;
    END;

    -- Клиенты
    IF OBJECT_ID(N'[dbo].[Клиенты]') IS NULL
    BEGIN
        CREATE TABLE [dbo].[Клиенты] (
            [id] INT IDENTITY(1,1) NOT NULL,
            [surname] NVARCHAR(100) NOT NULL,
            [first_name] NVARCHAR(100) NOT NULL,
            [patronymic] NVARCHAR(100) NOT NULL DEFAULT N'',
            [address] NVARCHAR(240) NOT NULL,
            [phone] NVARCHAR(32) NOT NULL,
            [photo] VARBINARY(MAX) NOT NULL DEFAULT 0x,
            CONSTRAINT [PK_clients] PRIMARY KEY ([id]),
            CONSTRAINT [CK_clients_surname] CHECK (LEN(LTRIM(RTRIM([surname]))) > 0),
            CONSTRAINT [CK_clients_first_name] CHECK (LEN(LTRIM(RTRIM([first_name]))) > 0),
            CONSTRAINT [CK_clients_address] CHECK (LEN(LTRIM(RTRIM([address]))) > 0),
            CONSTRAINT [CK_clients_phone] CHECK ((LEN(LTRIM(RTRIM([phone]))) > 0) AND (LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE([phone],N'+',N''),N'(',N''),N')',N''),N' ',N''),N'-',N'')) BETWEEN 7 AND 15 AND REPLACE(REPLACE(REPLACE(REPLACE(REPLACE([phone],N'+',N''),N'(',N''),N')',N''),N' ',N''),N'-',N'') COLLATE Latin1_General_100_BIN2 NOT LIKE N'%[^0-9]%' AND CHARINDEX(N'+',SUBSTRING([phone],2,32))=0)),
            CONSTRAINT [CK_clients_photo] CHECK (DATALENGTH([photo]) <= 1048576 AND (DATALENGTH([photo]) = 0 OR SUBSTRING([photo],1,2)=0x424D))
        );
        EXEC sys.sp_addextendedproperty @name=N'PM03_Schema', @value=N'58370ff958e5e3aaf98c4803c81c909edfddcc0a2f37a8980c411137024b70a8', @level0type=N'SCHEMA', @level0name=N'dbo', @level1type=N'TABLE', @level1name=N'Клиенты';
    END
    ELSE
    BEGIN
        IF OBJECT_ID(N'[dbo].[Клиенты]',N'U') IS NULL THROW 50002,N'Клиенты: это не таблица.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=1 AND major_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U') AND minor_id=0
            AND name=N'PM03_Schema' AND CONVERT(nvarchar(64),value)=N'58370ff958e5e3aaf98c4803c81c909edfddcc0a2f37a8980c411137024b70a8')
            THROW 50002,N'Таблица Клиенты: неизвестная схема. Используйте отдельную учебную базу.',1;
        IF EXISTS (SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U') EXCEPT SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'surname',N'nvarchar',200,0,0,0,0),
        (N'first_name',N'nvarchar',200,0,0,0,0),
        (N'patronymic',N'nvarchar',200,0,0,0,0),
        (N'address',N'nvarchar',480,0,0,0,0),
        (N'phone',N'nvarchar',64,0,0,0,0),
        (N'photo',N'varbinary',-1,0,0,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity)) OR EXISTS (SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'surname',N'nvarchar',200,0,0,0,0),
        (N'first_name',N'nvarchar',200,0,0,0,0),
        (N'patronymic',N'nvarchar',200,0,0,0,0),
        (N'address',N'nvarchar',480,0,0,0,0),
        (N'phone',N'nvarchar',64,0,0,0,0),
        (N'photo',N'varbinary',-1,0,0,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity) EXCEPT SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U'))
            THROW 50003,N'Таблица Клиенты: отличающиеся типы или набор столбцов.',1;
        IF (SELECT COUNT(*) FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U') AND type IN ('PK','UQ','F','C')) <> 6
            THROW 50004,N'Таблица Клиенты: отличающееся число ключей и проверок.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U') AND type='PK' AND name=N'PK_clients')
            THROW 50004,N'Отсутствует ограничение PK_clients.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.key_constraints kc JOIN sys.index_columns ic ON ic.object_id=kc.parent_object_id AND ic.index_id=kc.unique_index_id
            WHERE kc.parent_object_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U') AND kc.name=N'PK_clients' AND COL_NAME(ic.object_id,ic.column_id)=N'id' AND ic.key_ordinal=1
              AND (SELECT COUNT(*) FROM sys.index_columns i2 WHERE i2.object_id=ic.object_id AND i2.index_id=ic.index_id AND i2.key_ordinal>0)=1)
            THROW 50004,N'Неверно задан ключ PK_clients.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U') AND type='C' AND name=N'CK_clients_surname')
            THROW 50004,N'Отсутствует ограничение CK_clients_surname.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U') AND name=N'CK_clients_surname' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_clients_surname.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U') AND type='C' AND name=N'CK_clients_first_name')
            THROW 50004,N'Отсутствует ограничение CK_clients_first_name.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U') AND name=N'CK_clients_first_name' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_clients_first_name.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U') AND type='C' AND name=N'CK_clients_address')
            THROW 50004,N'Отсутствует ограничение CK_clients_address.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U') AND name=N'CK_clients_address' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_clients_address.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U') AND type='C' AND name=N'CK_clients_phone')
            THROW 50004,N'Отсутствует ограничение CK_clients_phone.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U') AND name=N'CK_clients_phone' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_clients_phone.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U') AND type='C' AND name=N'CK_clients_photo')
            THROW 50004,N'Отсутствует ограничение CK_clients_photo.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U') AND name=N'CK_clients_photo' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_clients_photo.',1;
    END;

    -- Выданные автомобили
    IF OBJECT_ID(N'[dbo].[Выданные автомобили]') IS NULL
    BEGIN
        CREATE TABLE [dbo].[Выданные автомобили] (
            [id] INT IDENTITY(1,1) NOT NULL,
            [car_id] INT NOT NULL,
            [client_id] INT NOT NULL,
            [issue_date] DATE NOT NULL,
            [return_date] DATE NOT NULL,
            CONSTRAINT [PK_rentals] PRIMARY KEY ([id]),
            CONSTRAINT [CK_rentals_car_id] CHECK ([car_id] >= 1),
            CONSTRAINT [FK_rentals_car_id] FOREIGN KEY ([car_id]) REFERENCES [dbo].[Автомобили] ([id]) ON DELETE NO ACTION ON UPDATE NO ACTION,
            CONSTRAINT [CK_rentals_client_id] CHECK ([client_id] >= 1),
            CONSTRAINT [FK_rentals_client_id] FOREIGN KEY ([client_id]) REFERENCES [dbo].[Клиенты] ([id]) ON DELETE NO ACTION ON UPDATE NO ACTION,
            CONSTRAINT [CK_rentals_return_order] CHECK ([return_date] >= [issue_date])
        );
        CREATE INDEX [IX_rentals_car_id] ON [dbo].[Выданные автомобили] ([car_id]);
        CREATE INDEX [IX_rentals_client_id] ON [dbo].[Выданные автомобили] ([client_id]);
        EXEC sys.sp_addextendedproperty @name=N'PM03_Schema', @value=N'7938900cb2b2388a268670ed0f71ad9b12f74f48e4ba6102181215cd86ef26a9', @level0type=N'SCHEMA', @level0name=N'dbo', @level1type=N'TABLE', @level1name=N'Выданные автомобили';
    END
    ELSE
    BEGIN
        IF OBJECT_ID(N'[dbo].[Выданные автомобили]',N'U') IS NULL THROW 50002,N'Выданные автомобили: это не таблица.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=1 AND major_id=OBJECT_ID(N'[dbo].[Выданные автомобили]',N'U') AND minor_id=0
            AND name=N'PM03_Schema' AND CONVERT(nvarchar(64),value)=N'7938900cb2b2388a268670ed0f71ad9b12f74f48e4ba6102181215cd86ef26a9')
            THROW 50002,N'Таблица Выданные автомобили: неизвестная схема. Используйте отдельную учебную базу.',1;
        IF EXISTS (SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Выданные автомобили]',N'U') EXCEPT SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'car_id',N'int',4,10,0,0,0),
        (N'client_id',N'int',4,10,0,0,0),
        (N'issue_date',N'date',3,10,0,0,0),
        (N'return_date',N'date',3,10,0,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity)) OR EXISTS (SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'car_id',N'int',4,10,0,0,0),
        (N'client_id',N'int',4,10,0,0,0),
        (N'issue_date',N'date',3,10,0,0,0),
        (N'return_date',N'date',3,10,0,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity) EXCEPT SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Выданные автомобили]',N'U'))
            THROW 50003,N'Таблица Выданные автомобили: отличающиеся типы или набор столбцов.',1;
        IF (SELECT COUNT(*) FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Выданные автомобили]',N'U') AND type IN ('PK','UQ','F','C')) <> 6
            THROW 50004,N'Таблица Выданные автомобили: отличающееся число ключей и проверок.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Выданные автомобили]',N'U') AND type='PK' AND name=N'PK_rentals')
            THROW 50004,N'Отсутствует ограничение PK_rentals.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.key_constraints kc JOIN sys.index_columns ic ON ic.object_id=kc.parent_object_id AND ic.index_id=kc.unique_index_id
            WHERE kc.parent_object_id=OBJECT_ID(N'[dbo].[Выданные автомобили]',N'U') AND kc.name=N'PK_rentals' AND COL_NAME(ic.object_id,ic.column_id)=N'id' AND ic.key_ordinal=1
              AND (SELECT COUNT(*) FROM sys.index_columns i2 WHERE i2.object_id=ic.object_id AND i2.index_id=ic.index_id AND i2.key_ordinal>0)=1)
            THROW 50004,N'Неверно задан ключ PK_rentals.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Выданные автомобили]',N'U') AND type='C' AND name=N'CK_rentals_car_id')
            THROW 50004,N'Отсутствует ограничение CK_rentals_car_id.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Выданные автомобили]',N'U') AND name=N'CK_rentals_car_id' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_rentals_car_id.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Выданные автомобили]',N'U') AND type='F' AND name=N'FK_rentals_car_id')
            THROW 50004,N'Отсутствует ограничение FK_rentals_car_id.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fc ON fc.constraint_object_id=fk.object_id
            WHERE fk.parent_object_id=OBJECT_ID(N'[dbo].[Выданные автомобили]',N'U') AND fk.name=N'FK_rentals_car_id' AND fk.referenced_object_id=OBJECT_ID(N'[dbo].[Автомобили]',N'U')
              AND fk.is_disabled=0 AND fk.is_not_trusted=0 AND fk.delete_referential_action=0 AND fk.update_referential_action=0
              AND COL_NAME(fc.parent_object_id,fc.parent_column_id)=N'car_id' AND COL_NAME(fc.referenced_object_id,fc.referenced_column_id)=N'id'
              AND (SELECT COUNT(*) FROM sys.foreign_key_columns f2 WHERE f2.constraint_object_id=fk.object_id)=1)
            THROW 50004,N'Неверно задана связь FK_rentals_car_id.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Выданные автомобили]',N'U') AND type='C' AND name=N'CK_rentals_client_id')
            THROW 50004,N'Отсутствует ограничение CK_rentals_client_id.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Выданные автомобили]',N'U') AND name=N'CK_rentals_client_id' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_rentals_client_id.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Выданные автомобили]',N'U') AND type='F' AND name=N'FK_rentals_client_id')
            THROW 50004,N'Отсутствует ограничение FK_rentals_client_id.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fc ON fc.constraint_object_id=fk.object_id
            WHERE fk.parent_object_id=OBJECT_ID(N'[dbo].[Выданные автомобили]',N'U') AND fk.name=N'FK_rentals_client_id' AND fk.referenced_object_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U')
              AND fk.is_disabled=0 AND fk.is_not_trusted=0 AND fk.delete_referential_action=0 AND fk.update_referential_action=0
              AND COL_NAME(fc.parent_object_id,fc.parent_column_id)=N'client_id' AND COL_NAME(fc.referenced_object_id,fc.referenced_column_id)=N'id'
              AND (SELECT COUNT(*) FROM sys.foreign_key_columns f2 WHERE f2.constraint_object_id=fk.object_id)=1)
            THROW 50004,N'Неверно задана связь FK_rentals_client_id.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Выданные автомобили]',N'U') AND type='C' AND name=N'CK_rentals_return_order')
            THROW 50004,N'Отсутствует ограничение CK_rentals_return_order.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Выданные автомобили]',N'U') AND name=N'CK_rentals_return_order' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_rentals_return_order.',1;
    END;
    COMMIT;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    THROW;
END CATCH;
PRINT N'Все три учебные таблицы готовы.';
GO
