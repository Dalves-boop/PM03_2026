-- Билет 15: Телефония. Создание трёх связанных таблиц SQL Server 2022.
USE [PM03_Bilet_15];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'PM03_Bilet_15' OR NOT EXISTS (SELECT 1 FROM sys.extended_properties
    WHERE class=0 AND name=N'PM03_Ticket' AND CONVERT(nvarchar(40),value)=N'PM03_CSharp_2026_15_RU')
    THROW 50001,N'Операция остановлена: база не принадлежит этому билету.',1;
BEGIN TRY
    BEGIN TRANSACTION;
    IF EXISTS (SELECT 1 FROM sys.tables t WHERE t.is_ms_shipped=0 AND (SCHEMA_NAME(t.schema_id)<>N'dbo' OR t.name NOT IN (N'Абоненты',N'Города',N'Переговоры')))
        THROW 50002,N'В базе обнаружены посторонние таблицы. Используйте собственную учебную базу.',1;

    -- Абоненты
    IF OBJECT_ID(N'[dbo].[Абоненты]') IS NULL
    BEGIN
        CREATE TABLE [dbo].[Абоненты] (
            [id] INT IDENTITY(1,1) NOT NULL,
            [full_name] NVARCHAR(200) NOT NULL,
            [phone] NVARCHAR(32) NOT NULL,
            [inn] NVARCHAR(12) NOT NULL,
            [address] NVARCHAR(240) NOT NULL,
            [bank_account] NVARCHAR(20) NOT NULL DEFAULT N'',
            CONSTRAINT [PK_subscribers] PRIMARY KEY ([id]),
            CONSTRAINT [CK_subscribers_full_name] CHECK (LEN(LTRIM(RTRIM([full_name]))) > 0),
            CONSTRAINT [CK_subscribers_phone] CHECK ((LEN(LTRIM(RTRIM([phone]))) > 0) AND (LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE([phone],N'+',N''),N'(',N''),N')',N''),N' ',N''),N'-',N'')) BETWEEN 7 AND 15 AND REPLACE(REPLACE(REPLACE(REPLACE(REPLACE([phone],N'+',N''),N'(',N''),N')',N''),N' ',N''),N'-',N'') COLLATE Latin1_General_100_BIN2 NOT LIKE N'%[^0-9]%' AND CHARINDEX(N'+',SUBSTRING([phone],2,32))=0)),
            CONSTRAINT [UQ_subscribers_phone] UNIQUE ([phone]),
            CONSTRAINT [CK_subscribers_inn] CHECK ((LEN(LTRIM(RTRIM([inn]))) > 0) AND (LEN([inn]) IN (10,12) AND [inn] COLLATE Latin1_General_100_BIN2 NOT LIKE N'%[^0-9]%')),
            CONSTRAINT [UQ_subscribers_inn] UNIQUE ([inn]),
            CONSTRAINT [CK_subscribers_address] CHECK (LEN(LTRIM(RTRIM([address]))) > 0),
            CONSTRAINT [CK_subscribers_bank_account] CHECK ((DATALENGTH([bank_account])=0 OR (LEN([bank_account])=20 AND [bank_account] COLLATE Latin1_General_100_BIN2 NOT LIKE N'%[^0-9]%')))
        );
        EXEC sys.sp_addextendedproperty @name=N'PM03_Schema', @value=N'728cd4e17f6ceb8038c4ba02436c308403f695b24bca396685c23ec8721b0053', @level0type=N'SCHEMA', @level0name=N'dbo', @level1type=N'TABLE', @level1name=N'Абоненты';
    END
    ELSE
    BEGIN
        IF OBJECT_ID(N'[dbo].[Абоненты]',N'U') IS NULL THROW 50002,N'Абоненты: это не таблица.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=1 AND major_id=OBJECT_ID(N'[dbo].[Абоненты]',N'U') AND minor_id=0
            AND name=N'PM03_Schema' AND CONVERT(nvarchar(64),value)=N'728cd4e17f6ceb8038c4ba02436c308403f695b24bca396685c23ec8721b0053')
            THROW 50002,N'Таблица Абоненты: неизвестная схема. Используйте отдельную учебную базу.',1;
        IF EXISTS (SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Абоненты]',N'U') EXCEPT SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'full_name',N'nvarchar',400,0,0,0,0),
        (N'phone',N'nvarchar',64,0,0,0,0),
        (N'inn',N'nvarchar',24,0,0,0,0),
        (N'address',N'nvarchar',480,0,0,0,0),
        (N'bank_account',N'nvarchar',40,0,0,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity)) OR EXISTS (SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'full_name',N'nvarchar',400,0,0,0,0),
        (N'phone',N'nvarchar',64,0,0,0,0),
        (N'inn',N'nvarchar',24,0,0,0,0),
        (N'address',N'nvarchar',480,0,0,0,0),
        (N'bank_account',N'nvarchar',40,0,0,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity) EXCEPT SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Абоненты]',N'U'))
            THROW 50003,N'Таблица Абоненты: отличающиеся типы или набор столбцов.',1;
        IF (SELECT COUNT(*) FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Абоненты]',N'U') AND type IN ('PK','UQ','F','C')) <> 8
            THROW 50004,N'Таблица Абоненты: отличающееся число ключей и проверок.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Абоненты]',N'U') AND type='PK' AND name=N'PK_subscribers')
            THROW 50004,N'Отсутствует ограничение PK_subscribers.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.key_constraints kc JOIN sys.index_columns ic ON ic.object_id=kc.parent_object_id AND ic.index_id=kc.unique_index_id
            WHERE kc.parent_object_id=OBJECT_ID(N'[dbo].[Абоненты]',N'U') AND kc.name=N'PK_subscribers' AND COL_NAME(ic.object_id,ic.column_id)=N'id' AND ic.key_ordinal=1
              AND (SELECT COUNT(*) FROM sys.index_columns i2 WHERE i2.object_id=ic.object_id AND i2.index_id=ic.index_id AND i2.key_ordinal>0)=1)
            THROW 50004,N'Неверно задан ключ PK_subscribers.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Абоненты]',N'U') AND type='C' AND name=N'CK_subscribers_full_name')
            THROW 50004,N'Отсутствует ограничение CK_subscribers_full_name.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Абоненты]',N'U') AND name=N'CK_subscribers_full_name' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_subscribers_full_name.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Абоненты]',N'U') AND type='C' AND name=N'CK_subscribers_phone')
            THROW 50004,N'Отсутствует ограничение CK_subscribers_phone.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Абоненты]',N'U') AND name=N'CK_subscribers_phone' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_subscribers_phone.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Абоненты]',N'U') AND type='UQ' AND name=N'UQ_subscribers_phone')
            THROW 50004,N'Отсутствует ограничение UQ_subscribers_phone.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.key_constraints kc JOIN sys.index_columns ic ON ic.object_id=kc.parent_object_id AND ic.index_id=kc.unique_index_id
            WHERE kc.parent_object_id=OBJECT_ID(N'[dbo].[Абоненты]',N'U') AND kc.name=N'UQ_subscribers_phone' AND COL_NAME(ic.object_id,ic.column_id)=N'phone' AND ic.key_ordinal=1
              AND (SELECT COUNT(*) FROM sys.index_columns i2 WHERE i2.object_id=ic.object_id AND i2.index_id=ic.index_id AND i2.key_ordinal>0)=1)
            THROW 50004,N'Неверно задан ключ UQ_subscribers_phone.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Абоненты]',N'U') AND type='C' AND name=N'CK_subscribers_inn')
            THROW 50004,N'Отсутствует ограничение CK_subscribers_inn.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Абоненты]',N'U') AND name=N'CK_subscribers_inn' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_subscribers_inn.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Абоненты]',N'U') AND type='UQ' AND name=N'UQ_subscribers_inn')
            THROW 50004,N'Отсутствует ограничение UQ_subscribers_inn.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.key_constraints kc JOIN sys.index_columns ic ON ic.object_id=kc.parent_object_id AND ic.index_id=kc.unique_index_id
            WHERE kc.parent_object_id=OBJECT_ID(N'[dbo].[Абоненты]',N'U') AND kc.name=N'UQ_subscribers_inn' AND COL_NAME(ic.object_id,ic.column_id)=N'inn' AND ic.key_ordinal=1
              AND (SELECT COUNT(*) FROM sys.index_columns i2 WHERE i2.object_id=ic.object_id AND i2.index_id=ic.index_id AND i2.key_ordinal>0)=1)
            THROW 50004,N'Неверно задан ключ UQ_subscribers_inn.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Абоненты]',N'U') AND type='C' AND name=N'CK_subscribers_address')
            THROW 50004,N'Отсутствует ограничение CK_subscribers_address.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Абоненты]',N'U') AND name=N'CK_subscribers_address' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_subscribers_address.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Абоненты]',N'U') AND type='C' AND name=N'CK_subscribers_bank_account')
            THROW 50004,N'Отсутствует ограничение CK_subscribers_bank_account.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Абоненты]',N'U') AND name=N'CK_subscribers_bank_account' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_subscribers_bank_account.',1;
    END;

    -- Города
    IF OBJECT_ID(N'[dbo].[Города]') IS NULL
    BEGIN
        CREATE TABLE [dbo].[Города] (
            [id] INT IDENTITY(1,1) NOT NULL,
            [name] NVARCHAR(120) NOT NULL,
            [day_rate] DECIMAL(12,2) NOT NULL,
            [night_rate] DECIMAL(12,2) NOT NULL,
            CONSTRAINT [PK_cities] PRIMARY KEY ([id]),
            CONSTRAINT [CK_cities_name] CHECK (LEN(LTRIM(RTRIM([name]))) > 0),
            CONSTRAINT [UQ_cities_name] UNIQUE ([name]),
            CONSTRAINT [CK_cities_day_rate] CHECK ([day_rate] BETWEEN 0.01 AND 1000000000),
            CONSTRAINT [CK_cities_night_rate] CHECK ([night_rate] BETWEEN 0.01 AND 1000000000)
        );
        EXEC sys.sp_addextendedproperty @name=N'PM03_Schema', @value=N'e79e6c94e491daab2bd2e88100b31af93386fe3de2c74779141e976ff6f16c9d', @level0type=N'SCHEMA', @level0name=N'dbo', @level1type=N'TABLE', @level1name=N'Города';
    END
    ELSE
    BEGIN
        IF OBJECT_ID(N'[dbo].[Города]',N'U') IS NULL THROW 50002,N'Города: это не таблица.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=1 AND major_id=OBJECT_ID(N'[dbo].[Города]',N'U') AND minor_id=0
            AND name=N'PM03_Schema' AND CONVERT(nvarchar(64),value)=N'e79e6c94e491daab2bd2e88100b31af93386fe3de2c74779141e976ff6f16c9d')
            THROW 50002,N'Таблица Города: неизвестная схема. Используйте отдельную учебную базу.',1;
        IF EXISTS (SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Города]',N'U') EXCEPT SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'name',N'nvarchar',240,0,0,0,0),
        (N'day_rate',N'decimal',9,12,2,0,0),
        (N'night_rate',N'decimal',9,12,2,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity)) OR EXISTS (SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'name',N'nvarchar',240,0,0,0,0),
        (N'day_rate',N'decimal',9,12,2,0,0),
        (N'night_rate',N'decimal',9,12,2,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity) EXCEPT SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Города]',N'U'))
            THROW 50003,N'Таблица Города: отличающиеся типы или набор столбцов.',1;
        IF (SELECT COUNT(*) FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Города]',N'U') AND type IN ('PK','UQ','F','C')) <> 5
            THROW 50004,N'Таблица Города: отличающееся число ключей и проверок.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Города]',N'U') AND type='PK' AND name=N'PK_cities')
            THROW 50004,N'Отсутствует ограничение PK_cities.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.key_constraints kc JOIN sys.index_columns ic ON ic.object_id=kc.parent_object_id AND ic.index_id=kc.unique_index_id
            WHERE kc.parent_object_id=OBJECT_ID(N'[dbo].[Города]',N'U') AND kc.name=N'PK_cities' AND COL_NAME(ic.object_id,ic.column_id)=N'id' AND ic.key_ordinal=1
              AND (SELECT COUNT(*) FROM sys.index_columns i2 WHERE i2.object_id=ic.object_id AND i2.index_id=ic.index_id AND i2.key_ordinal>0)=1)
            THROW 50004,N'Неверно задан ключ PK_cities.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Города]',N'U') AND type='C' AND name=N'CK_cities_name')
            THROW 50004,N'Отсутствует ограничение CK_cities_name.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Города]',N'U') AND name=N'CK_cities_name' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_cities_name.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Города]',N'U') AND type='UQ' AND name=N'UQ_cities_name')
            THROW 50004,N'Отсутствует ограничение UQ_cities_name.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.key_constraints kc JOIN sys.index_columns ic ON ic.object_id=kc.parent_object_id AND ic.index_id=kc.unique_index_id
            WHERE kc.parent_object_id=OBJECT_ID(N'[dbo].[Города]',N'U') AND kc.name=N'UQ_cities_name' AND COL_NAME(ic.object_id,ic.column_id)=N'name' AND ic.key_ordinal=1
              AND (SELECT COUNT(*) FROM sys.index_columns i2 WHERE i2.object_id=ic.object_id AND i2.index_id=ic.index_id AND i2.key_ordinal>0)=1)
            THROW 50004,N'Неверно задан ключ UQ_cities_name.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Города]',N'U') AND type='C' AND name=N'CK_cities_day_rate')
            THROW 50004,N'Отсутствует ограничение CK_cities_day_rate.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Города]',N'U') AND name=N'CK_cities_day_rate' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_cities_day_rate.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Города]',N'U') AND type='C' AND name=N'CK_cities_night_rate')
            THROW 50004,N'Отсутствует ограничение CK_cities_night_rate.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Города]',N'U') AND name=N'CK_cities_night_rate' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_cities_night_rate.',1;
    END;

    -- Переговоры
    IF OBJECT_ID(N'[dbo].[Переговоры]') IS NULL
    BEGIN
        CREATE TABLE [dbo].[Переговоры] (
            [id] INT IDENTITY(1,1) NOT NULL,
            [subscriber_id] INT NOT NULL,
            [city_id] INT NOT NULL,
            [date] DATE NOT NULL,
            [minutes] INT NOT NULL,
            [time_of_day] NVARCHAR(5) NOT NULL,
            CONSTRAINT [PK_calls] PRIMARY KEY ([id]),
            CONSTRAINT [CK_calls_subscriber_id] CHECK ([subscriber_id] >= 1),
            CONSTRAINT [FK_calls_subscriber_id] FOREIGN KEY ([subscriber_id]) REFERENCES [dbo].[Абоненты] ([id]) ON DELETE NO ACTION ON UPDATE NO ACTION,
            CONSTRAINT [CK_calls_city_id] CHECK ([city_id] >= 1),
            CONSTRAINT [FK_calls_city_id] FOREIGN KEY ([city_id]) REFERENCES [dbo].[Города] ([id]) ON DELETE NO ACTION ON UPDATE NO ACTION,
            CONSTRAINT [CK_calls_minutes] CHECK ([minutes] >= 1),
            CONSTRAINT [CK_calls_time_of_day] CHECK ((LEN(LTRIM(RTRIM([time_of_day]))) > 0) AND ([time_of_day] COLLATE Latin1_General_100_BIN2 IN (N'day', N'night')))
        );
        CREATE INDEX [IX_calls_subscriber_id] ON [dbo].[Переговоры] ([subscriber_id]);
        CREATE INDEX [IX_calls_city_id] ON [dbo].[Переговоры] ([city_id]);
        EXEC sys.sp_addextendedproperty @name=N'PM03_Schema', @value=N'3f6e731bd3b6888f309b2e7fd1b1ee88772a825e83cfc90fccc55b1db009c56c', @level0type=N'SCHEMA', @level0name=N'dbo', @level1type=N'TABLE', @level1name=N'Переговоры';
    END
    ELSE
    BEGIN
        IF OBJECT_ID(N'[dbo].[Переговоры]',N'U') IS NULL THROW 50002,N'Переговоры: это не таблица.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=1 AND major_id=OBJECT_ID(N'[dbo].[Переговоры]',N'U') AND minor_id=0
            AND name=N'PM03_Schema' AND CONVERT(nvarchar(64),value)=N'3f6e731bd3b6888f309b2e7fd1b1ee88772a825e83cfc90fccc55b1db009c56c')
            THROW 50002,N'Таблица Переговоры: неизвестная схема. Используйте отдельную учебную базу.',1;
        IF EXISTS (SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Переговоры]',N'U') EXCEPT SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'subscriber_id',N'int',4,10,0,0,0),
        (N'city_id',N'int',4,10,0,0,0),
        (N'date',N'date',3,10,0,0,0),
        (N'minutes',N'int',4,10,0,0,0),
        (N'time_of_day',N'nvarchar',10,0,0,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity)) OR EXISTS (SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'subscriber_id',N'int',4,10,0,0,0),
        (N'city_id',N'int',4,10,0,0,0),
        (N'date',N'date',3,10,0,0,0),
        (N'minutes',N'int',4,10,0,0,0),
        (N'time_of_day',N'nvarchar',10,0,0,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity) EXCEPT SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Переговоры]',N'U'))
            THROW 50003,N'Таблица Переговоры: отличающиеся типы или набор столбцов.',1;
        IF (SELECT COUNT(*) FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Переговоры]',N'U') AND type IN ('PK','UQ','F','C')) <> 7
            THROW 50004,N'Таблица Переговоры: отличающееся число ключей и проверок.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Переговоры]',N'U') AND type='PK' AND name=N'PK_calls')
            THROW 50004,N'Отсутствует ограничение PK_calls.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.key_constraints kc JOIN sys.index_columns ic ON ic.object_id=kc.parent_object_id AND ic.index_id=kc.unique_index_id
            WHERE kc.parent_object_id=OBJECT_ID(N'[dbo].[Переговоры]',N'U') AND kc.name=N'PK_calls' AND COL_NAME(ic.object_id,ic.column_id)=N'id' AND ic.key_ordinal=1
              AND (SELECT COUNT(*) FROM sys.index_columns i2 WHERE i2.object_id=ic.object_id AND i2.index_id=ic.index_id AND i2.key_ordinal>0)=1)
            THROW 50004,N'Неверно задан ключ PK_calls.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Переговоры]',N'U') AND type='C' AND name=N'CK_calls_subscriber_id')
            THROW 50004,N'Отсутствует ограничение CK_calls_subscriber_id.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Переговоры]',N'U') AND name=N'CK_calls_subscriber_id' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_calls_subscriber_id.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Переговоры]',N'U') AND type='F' AND name=N'FK_calls_subscriber_id')
            THROW 50004,N'Отсутствует ограничение FK_calls_subscriber_id.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fc ON fc.constraint_object_id=fk.object_id
            WHERE fk.parent_object_id=OBJECT_ID(N'[dbo].[Переговоры]',N'U') AND fk.name=N'FK_calls_subscriber_id' AND fk.referenced_object_id=OBJECT_ID(N'[dbo].[Абоненты]',N'U')
              AND fk.is_disabled=0 AND fk.is_not_trusted=0 AND fk.delete_referential_action=0 AND fk.update_referential_action=0
              AND COL_NAME(fc.parent_object_id,fc.parent_column_id)=N'subscriber_id' AND COL_NAME(fc.referenced_object_id,fc.referenced_column_id)=N'id'
              AND (SELECT COUNT(*) FROM sys.foreign_key_columns f2 WHERE f2.constraint_object_id=fk.object_id)=1)
            THROW 50004,N'Неверно задана связь FK_calls_subscriber_id.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Переговоры]',N'U') AND type='C' AND name=N'CK_calls_city_id')
            THROW 50004,N'Отсутствует ограничение CK_calls_city_id.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Переговоры]',N'U') AND name=N'CK_calls_city_id' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_calls_city_id.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Переговоры]',N'U') AND type='F' AND name=N'FK_calls_city_id')
            THROW 50004,N'Отсутствует ограничение FK_calls_city_id.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fc ON fc.constraint_object_id=fk.object_id
            WHERE fk.parent_object_id=OBJECT_ID(N'[dbo].[Переговоры]',N'U') AND fk.name=N'FK_calls_city_id' AND fk.referenced_object_id=OBJECT_ID(N'[dbo].[Города]',N'U')
              AND fk.is_disabled=0 AND fk.is_not_trusted=0 AND fk.delete_referential_action=0 AND fk.update_referential_action=0
              AND COL_NAME(fc.parent_object_id,fc.parent_column_id)=N'city_id' AND COL_NAME(fc.referenced_object_id,fc.referenced_column_id)=N'id'
              AND (SELECT COUNT(*) FROM sys.foreign_key_columns f2 WHERE f2.constraint_object_id=fk.object_id)=1)
            THROW 50004,N'Неверно задана связь FK_calls_city_id.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Переговоры]',N'U') AND type='C' AND name=N'CK_calls_minutes')
            THROW 50004,N'Отсутствует ограничение CK_calls_minutes.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Переговоры]',N'U') AND name=N'CK_calls_minutes' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_calls_minutes.',1;
        IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Переговоры]',N'U') AND type='C' AND name=N'CK_calls_time_of_day')
            THROW 50004,N'Отсутствует ограничение CK_calls_time_of_day.',1;
        IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Переговоры]',N'U') AND name=N'CK_calls_time_of_day' AND (is_disabled=1 OR is_not_trusted=1))
            THROW 50004,N'Отключено ограничение CK_calls_time_of_day.',1;
    END;
    COMMIT;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    THROW;
END CATCH;
PRINT N'Все три учебные таблицы готовы.';
GO
