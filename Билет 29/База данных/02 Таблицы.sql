-- Билет 29: Грузоперевозки. Создание трёх связанных таблиц SQL Server 2022.
USE [PM03_Bilet_29];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'PM03_Bilet_29' OR NOT EXISTS (SELECT 1 FROM sys.extended_properties
    WHERE class=0 AND name=N'PM03_Ticket' AND CONVERT(nvarchar(40),value)=N'PM03_CSharp_2026_29_RU')
    THROW 50001,N'Операция остановлена: база не принадлежит этому билету.',1;
BEGIN TRY
    BEGIN TRANSACTION;
    IF EXISTS (SELECT 1 FROM sys.tables t WHERE t.is_ms_shipped=0 AND (SCHEMA_NAME(t.schema_id)<>N'dbo' OR t.name NOT IN (N'Маршруты',N'Водители',N'Проделанная работа')))
        THROW 50002,N'В базе обнаружены посторонние таблицы. Используйте собственную учебную базу.',1;

    -- Маршруты
    IF OBJECT_ID(N'[dbo].[Маршруты]') IS NULL
    BEGIN
        CREATE TABLE [dbo].[Маршруты] (
            [id] INT IDENTITY(1,1) NOT NULL,
            [name] NVARCHAR(200) NOT NULL,
            [distance] INT NOT NULL,
            [days] INT NOT NULL,
            [payment] DECIMAL(12,2) NOT NULL,
            CONSTRAINT [PK_routes] PRIMARY KEY ([id]),
            CONSTRAINT [CK_routes_name] CHECK (LEN(LTRIM(RTRIM([name]))) > 0),
            CONSTRAINT [CK_routes_distance] CHECK ([distance] >= 1),
            CONSTRAINT [CK_routes_days] CHECK ([days] >= 1),
            CONSTRAINT [CK_routes_payment] CHECK ([payment] BETWEEN 0.01 AND 1000000000)
        );
        EXEC sys.sp_addextendedproperty @name=N'PM03_Schema', @value=N'2037176837293ebbf3f7db62c1b716b926fcc55409cdebc53740286f6a7c9bb6', @level0type=N'SCHEMA', @level0name=N'dbo', @level1type=N'TABLE', @level1name=N'Маршруты';
    END
    ELSE
    BEGIN
        IF OBJECT_ID(N'[dbo].[Маршруты]',N'U') IS NULL THROW 50002,N'Маршруты: это не таблица.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=1 AND major_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND minor_id=0
            AND name=N'PM03_Schema' AND CONVERT(nvarchar(64),value)=N'2037176837293ebbf3f7db62c1b716b926fcc55409cdebc53740286f6a7c9bb6')
            THROW 50002,N'Таблица Маршруты: неизвестная схема. Используйте отдельную учебную базу.',1;
        IF EXISTS (SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') EXCEPT SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'name',N'nvarchar',400,0,0,0,0),
        (N'distance',N'int',4,10,0,0,0),
        (N'days',N'int',4,10,0,0,0),
        (N'payment',N'decimal',9,12,2,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity)) OR EXISTS (SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'name',N'nvarchar',400,0,0,0,0),
        (N'distance',N'int',4,10,0,0,0),
        (N'days',N'int',4,10,0,0,0),
        (N'payment',N'decimal',9,12,2,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity) EXCEPT SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U'))
            THROW 50003,N'Таблица Маршруты: отличающиеся типы или набор столбцов.',1;
        IF (SELECT COUNT(*) FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND type IN ('PK','UQ','F','C')) <> 5
            THROW 50004,N'Таблица Маршруты: отличающееся число ключей и проверок.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND type='PK' AND name=N'PK_routes')
            THROW 50004,N'Отсутствует ограничение PK_routes.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.key_constraints kc JOIN sys.index_columns ic ON ic.object_id=kc.parent_object_id AND ic.index_id=kc.unique_index_id
            WHERE kc.parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND kc.name=N'PK_routes' AND COL_NAME(ic.object_id,ic.column_id)=N'id' AND ic.key_ordinal=1
              AND (SELECT COUNT(*) FROM sys.index_columns i2 WHERE i2.object_id=ic.object_id AND i2.index_id=ic.index_id AND i2.key_ordinal>0)=1)
            THROW 50004,N'Неверно задан ключ PK_routes.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND type='C' AND name=N'CK_routes_name')
            THROW 50004,N'Отсутствует ограничение CK_routes_name.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND name=N'CK_routes_name' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_routes_name.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND type='C' AND name=N'CK_routes_distance')
            THROW 50004,N'Отсутствует ограничение CK_routes_distance.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND name=N'CK_routes_distance' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_routes_distance.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND type='C' AND name=N'CK_routes_days')
            THROW 50004,N'Отсутствует ограничение CK_routes_days.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND name=N'CK_routes_days' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_routes_days.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND type='C' AND name=N'CK_routes_payment')
            THROW 50004,N'Отсутствует ограничение CK_routes_payment.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND name=N'CK_routes_payment' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_routes_payment.',1;
    END;

    -- Водители
    IF OBJECT_ID(N'[dbo].[Водители]') IS NULL
    BEGIN
        CREATE TABLE [dbo].[Водители] (
            [id] INT IDENTITY(1,1) NOT NULL,
            [surname] NVARCHAR(100) NOT NULL,
            [first_name] NVARCHAR(100) NOT NULL,
            [patronymic] NVARCHAR(100) NOT NULL DEFAULT N'',
            [experience] INT NOT NULL,
            CONSTRAINT [PK_drivers] PRIMARY KEY ([id]),
            CONSTRAINT [CK_drivers_surname] CHECK (LEN(LTRIM(RTRIM([surname]))) > 0),
            CONSTRAINT [CK_drivers_first_name] CHECK (LEN(LTRIM(RTRIM([first_name]))) > 0),
            CONSTRAINT [CK_drivers_experience] CHECK ([experience] >= 0)
        );
        EXEC sys.sp_addextendedproperty @name=N'PM03_Schema', @value=N'1c06095cc289f5fd0be215cf7f477b029fcf635b0e2f815434654f03dee00f98', @level0type=N'SCHEMA', @level0name=N'dbo', @level1type=N'TABLE', @level1name=N'Водители';
    END
    ELSE
    BEGIN
        IF OBJECT_ID(N'[dbo].[Водители]',N'U') IS NULL THROW 50002,N'Водители: это не таблица.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=1 AND major_id=OBJECT_ID(N'[dbo].[Водители]',N'U') AND minor_id=0
            AND name=N'PM03_Schema' AND CONVERT(nvarchar(64),value)=N'1c06095cc289f5fd0be215cf7f477b029fcf635b0e2f815434654f03dee00f98')
            THROW 50002,N'Таблица Водители: неизвестная схема. Используйте отдельную учебную базу.',1;
        IF EXISTS (SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Водители]',N'U') EXCEPT SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'surname',N'nvarchar',200,0,0,0,0),
        (N'first_name',N'nvarchar',200,0,0,0,0),
        (N'patronymic',N'nvarchar',200,0,0,0,0),
        (N'experience',N'int',4,10,0,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity)) OR EXISTS (SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'surname',N'nvarchar',200,0,0,0,0),
        (N'first_name',N'nvarchar',200,0,0,0,0),
        (N'patronymic',N'nvarchar',200,0,0,0,0),
        (N'experience',N'int',4,10,0,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity) EXCEPT SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Водители]',N'U'))
            THROW 50003,N'Таблица Водители: отличающиеся типы или набор столбцов.',1;
        IF (SELECT COUNT(*) FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Водители]',N'U') AND type IN ('PK','UQ','F','C')) <> 4
            THROW 50004,N'Таблица Водители: отличающееся число ключей и проверок.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Водители]',N'U') AND type='PK' AND name=N'PK_drivers')
            THROW 50004,N'Отсутствует ограничение PK_drivers.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.key_constraints kc JOIN sys.index_columns ic ON ic.object_id=kc.parent_object_id AND ic.index_id=kc.unique_index_id
            WHERE kc.parent_object_id=OBJECT_ID(N'[dbo].[Водители]',N'U') AND kc.name=N'PK_drivers' AND COL_NAME(ic.object_id,ic.column_id)=N'id' AND ic.key_ordinal=1
              AND (SELECT COUNT(*) FROM sys.index_columns i2 WHERE i2.object_id=ic.object_id AND i2.index_id=ic.index_id AND i2.key_ordinal>0)=1)
            THROW 50004,N'Неверно задан ключ PK_drivers.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Водители]',N'U') AND type='C' AND name=N'CK_drivers_surname')
            THROW 50004,N'Отсутствует ограничение CK_drivers_surname.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Водители]',N'U') AND name=N'CK_drivers_surname' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_drivers_surname.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Водители]',N'U') AND type='C' AND name=N'CK_drivers_first_name')
            THROW 50004,N'Отсутствует ограничение CK_drivers_first_name.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Водители]',N'U') AND name=N'CK_drivers_first_name' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_drivers_first_name.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Водители]',N'U') AND type='C' AND name=N'CK_drivers_experience')
            THROW 50004,N'Отсутствует ограничение CK_drivers_experience.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Водители]',N'U') AND name=N'CK_drivers_experience' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_drivers_experience.',1;
    END;

    -- Проделанная работа
    IF OBJECT_ID(N'[dbo].[Проделанная работа]') IS NULL
    BEGIN
        CREATE TABLE [dbo].[Проделанная работа] (
            [id] INT IDENTITY(1,1) NOT NULL,
            [route_id] INT NOT NULL,
            [driver_id] INT NOT NULL,
            [departure_date] DATE NOT NULL,
            [return_date] DATE NOT NULL,
            [bonus] DECIMAL(12,2) NOT NULL,
            CONSTRAINT [PK_jobs] PRIMARY KEY ([id]),
            CONSTRAINT [CK_jobs_route_id] CHECK ([route_id] >= 1),
            CONSTRAINT [FK_jobs_route_id] FOREIGN KEY ([route_id]) REFERENCES [dbo].[Маршруты] ([id]) ON DELETE NO ACTION ON UPDATE NO ACTION,
            CONSTRAINT [CK_jobs_driver_id] CHECK ([driver_id] >= 1),
            CONSTRAINT [FK_jobs_driver_id] FOREIGN KEY ([driver_id]) REFERENCES [dbo].[Водители] ([id]) ON DELETE NO ACTION ON UPDATE NO ACTION,
            CONSTRAINT [CK_jobs_bonus] CHECK ([bonus] BETWEEN 0 AND 1000000000),
            CONSTRAINT [CK_jobs_return_order] CHECK ([return_date] >= [departure_date])
        );
        CREATE INDEX [IX_jobs_route_id] ON [dbo].[Проделанная работа] ([route_id]);
        CREATE INDEX [IX_jobs_driver_id] ON [dbo].[Проделанная работа] ([driver_id]);
        EXEC sys.sp_addextendedproperty @name=N'PM03_Schema', @value=N'836b4065d1c9f733852da0c1b082250dece20c07b1d71128729b00b9a70f7cbc', @level0type=N'SCHEMA', @level0name=N'dbo', @level1type=N'TABLE', @level1name=N'Проделанная работа';
    END
    ELSE
    BEGIN
        IF OBJECT_ID(N'[dbo].[Проделанная работа]',N'U') IS NULL THROW 50002,N'Проделанная работа: это не таблица.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=1 AND major_id=OBJECT_ID(N'[dbo].[Проделанная работа]',N'U') AND minor_id=0
            AND name=N'PM03_Schema' AND CONVERT(nvarchar(64),value)=N'836b4065d1c9f733852da0c1b082250dece20c07b1d71128729b00b9a70f7cbc')
            THROW 50002,N'Таблица Проделанная работа: неизвестная схема. Используйте отдельную учебную базу.',1;
        IF EXISTS (SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Проделанная работа]',N'U') EXCEPT SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'route_id',N'int',4,10,0,0,0),
        (N'driver_id',N'int',4,10,0,0,0),
        (N'departure_date',N'date',3,10,0,0,0),
        (N'return_date',N'date',3,10,0,0,0),
        (N'bonus',N'decimal',9,12,2,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity)) OR EXISTS (SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'route_id',N'int',4,10,0,0,0),
        (N'driver_id',N'int',4,10,0,0,0),
        (N'departure_date',N'date',3,10,0,0,0),
        (N'return_date',N'date',3,10,0,0,0),
        (N'bonus',N'decimal',9,12,2,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity) EXCEPT SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Проделанная работа]',N'U'))
            THROW 50003,N'Таблица Проделанная работа: отличающиеся типы или набор столбцов.',1;
        IF (SELECT COUNT(*) FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Проделанная работа]',N'U') AND type IN ('PK','UQ','F','C')) <> 7
            THROW 50004,N'Таблица Проделанная работа: отличающееся число ключей и проверок.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Проделанная работа]',N'U') AND type='PK' AND name=N'PK_jobs')
            THROW 50004,N'Отсутствует ограничение PK_jobs.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.key_constraints kc JOIN sys.index_columns ic ON ic.object_id=kc.parent_object_id AND ic.index_id=kc.unique_index_id
            WHERE kc.parent_object_id=OBJECT_ID(N'[dbo].[Проделанная работа]',N'U') AND kc.name=N'PK_jobs' AND COL_NAME(ic.object_id,ic.column_id)=N'id' AND ic.key_ordinal=1
              AND (SELECT COUNT(*) FROM sys.index_columns i2 WHERE i2.object_id=ic.object_id AND i2.index_id=ic.index_id AND i2.key_ordinal>0)=1)
            THROW 50004,N'Неверно задан ключ PK_jobs.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Проделанная работа]',N'U') AND type='C' AND name=N'CK_jobs_route_id')
            THROW 50004,N'Отсутствует ограничение CK_jobs_route_id.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Проделанная работа]',N'U') AND name=N'CK_jobs_route_id' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_jobs_route_id.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Проделанная работа]',N'U') AND type='F' AND name=N'FK_jobs_route_id')
            THROW 50004,N'Отсутствует ограничение FK_jobs_route_id.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fc ON fc.constraint_object_id=fk.object_id
            WHERE fk.parent_object_id=OBJECT_ID(N'[dbo].[Проделанная работа]',N'U') AND fk.name=N'FK_jobs_route_id' AND fk.referenced_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U')
              AND fk.is_disabled=0 AND fk.is_not_trusted=0 AND fk.delete_referential_action=0 AND fk.update_referential_action=0
              AND COL_NAME(fc.parent_object_id,fc.parent_column_id)=N'route_id' AND COL_NAME(fc.referenced_object_id,fc.referenced_column_id)=N'id'
              AND (SELECT COUNT(*) FROM sys.foreign_key_columns f2 WHERE f2.constraint_object_id=fk.object_id)=1)
            THROW 50004,N'Неверно задана связь FK_jobs_route_id.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Проделанная работа]',N'U') AND type='C' AND name=N'CK_jobs_driver_id')
            THROW 50004,N'Отсутствует ограничение CK_jobs_driver_id.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Проделанная работа]',N'U') AND name=N'CK_jobs_driver_id' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_jobs_driver_id.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Проделанная работа]',N'U') AND type='F' AND name=N'FK_jobs_driver_id')
            THROW 50004,N'Отсутствует ограничение FK_jobs_driver_id.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fc ON fc.constraint_object_id=fk.object_id
            WHERE fk.parent_object_id=OBJECT_ID(N'[dbo].[Проделанная работа]',N'U') AND fk.name=N'FK_jobs_driver_id' AND fk.referenced_object_id=OBJECT_ID(N'[dbo].[Водители]',N'U')
              AND fk.is_disabled=0 AND fk.is_not_trusted=0 AND fk.delete_referential_action=0 AND fk.update_referential_action=0
              AND COL_NAME(fc.parent_object_id,fc.parent_column_id)=N'driver_id' AND COL_NAME(fc.referenced_object_id,fc.referenced_column_id)=N'id'
              AND (SELECT COUNT(*) FROM sys.foreign_key_columns f2 WHERE f2.constraint_object_id=fk.object_id)=1)
            THROW 50004,N'Неверно задана связь FK_jobs_driver_id.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Проделанная работа]',N'U') AND type='C' AND name=N'CK_jobs_bonus')
            THROW 50004,N'Отсутствует ограничение CK_jobs_bonus.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Проделанная работа]',N'U') AND name=N'CK_jobs_bonus' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_jobs_bonus.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Проделанная работа]',N'U') AND type='C' AND name=N'CK_jobs_return_order')
            THROW 50004,N'Отсутствует ограничение CK_jobs_return_order.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Проделанная работа]',N'U') AND name=N'CK_jobs_return_order' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_jobs_return_order.',1;
    END;
    COMMIT;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    THROW;
END CATCH;
PRINT N'Все три учебные таблицы готовы.';
GO
