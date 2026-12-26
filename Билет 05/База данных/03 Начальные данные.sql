-- Билет 05: по пять вымышленных записей в каждой таблице.
-- Исходные учебные строки перенесены в SQL Server без изменения смысловых значений.
-- Существующие ID не перезаписываются. Ссылочные таблицы заполняются первыми.
USE [PM03_Bilet_05];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'PM03_Bilet_05' OR NOT EXISTS (SELECT 1 FROM sys.extended_properties
    WHERE class=0 AND name=N'PM03_Ticket' AND CONVERT(nvarchar(40),value)=N'PM03_CSharp_2026_05_RU')
    THROW 50001,N'Операция остановлена: база не принадлежит этому билету.',1;
IF OBJECT_ID(N'[dbo].[Абоненты]',N'U') IS NULL THROW 50002,N'Сначала выполните 02 Таблицы.sql.',1;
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
IF OBJECT_ID(N'[dbo].[Города]',N'U') IS NULL THROW 50002,N'Сначала выполните 02 Таблицы.sql.',1;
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
IF OBJECT_ID(N'[dbo].[Переговоры]',N'U') IS NULL THROW 50002,N'Сначала выполните 02 Таблицы.sql.',1;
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
BEGIN TRY
    BEGIN TRANSACTION;

    -- Абоненты
    SET IDENTITY_INSERT [dbo].[Абоненты] ON;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Абоненты] WHERE [id]=1)
        INSERT INTO [dbo].[Абоненты] ([id],[full_name],[phone],[inn],[address],[bank_account])
        VALUES (1,N'Северова Алла Михайловна',N'+1 (202) 555-0110',N'0000000001',N'Учебный город, ул. Макетная, д. 1',N'');
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Абоненты] WHERE [id]=2)
        INSERT INTO [dbo].[Абоненты] ([id],[full_name],[phone],[inn],[address],[bank_account])
        VALUES (2,N'Луговой Олег Павлович',N'+1 (202) 555-0111',N'0000000002',N'Учебный город, ул. Условная, д. 2',N'');
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Абоненты] WHERE [id]=3)
        INSERT INTO [dbo].[Абоненты] ([id],[full_name],[phone],[inn],[address],[bank_account])
        VALUES (3,N'Клёнова Яна Львовна',N'+1 (202) 555-0112',N'0000000003',N'Учебный город, ул. Учебная, д. 3',N'');
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Абоненты] WHERE [id]=4)
        INSERT INTO [dbo].[Абоненты] ([id],[full_name],[phone],[inn],[address],[bank_account])
        VALUES (4,N'Мостовой Егор Ильич',N'+1 (202) 555-0113',N'0000000004',N'Учебный город, ул. Примерная, д. 4',N'');
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Абоненты] WHERE [id]=5)
        INSERT INTO [dbo].[Абоненты] ([id],[full_name],[phone],[inn],[address],[bank_account])
        VALUES (5,N'Яровая Лада Денисовна',N'+1 (202) 555-0114',N'0000000005',N'Учебный город, ул. Бумажная, д. 5',N'00000000000000000005');
    SET IDENTITY_INSERT [dbo].[Абоненты] OFF;

    -- Города
    SET IDENTITY_INSERT [dbo].[Города] ON;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Города] WHERE [id]=1)
        INSERT INTO [dbo].[Города] ([id],[name],[day_rate],[night_rate])
        VALUES (1,N'Северный',2.75,1.20);
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Города] WHERE [id]=2)
        INSERT INTO [dbo].[Города] ([id],[name],[day_rate],[night_rate])
        VALUES (2,N'Озерный',3.80,1.95);
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Города] WHERE [id]=3)
        INSERT INTO [dbo].[Города] ([id],[name],[day_rate],[night_rate])
        VALUES (3,N'Горный',4.10,2.40);
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Города] WHERE [id]=4)
        INSERT INTO [dbo].[Города] ([id],[name],[day_rate],[night_rate])
        VALUES (4,N'Долинный',2.95,1.55);
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Города] WHERE [id]=5)
        INSERT INTO [dbo].[Города] ([id],[name],[day_rate],[night_rate])
        VALUES (5,N'Речной',3.40,2.15);
    SET IDENTITY_INSERT [dbo].[Города] OFF;

    -- Переговоры
    SET IDENTITY_INSERT [dbo].[Переговоры] ON;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Переговоры] WHERE [id]=1)
        INSERT INTO [dbo].[Переговоры] ([id],[subscriber_id],[city_id],[date],[minutes],[time_of_day])
        VALUES (1,1,4,N'2026-03-01',4,N'day');
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Переговоры] WHERE [id]=2)
        INSERT INTO [dbo].[Переговоры] ([id],[subscriber_id],[city_id],[date],[minutes],[time_of_day])
        VALUES (2,2,5,N'2026-03-03',12,N'night');
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Переговоры] WHERE [id]=3)
        INSERT INTO [dbo].[Переговоры] ([id],[subscriber_id],[city_id],[date],[minutes],[time_of_day])
        VALUES (3,3,1,N'2026-03-06',7,N'day');
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Переговоры] WHERE [id]=4)
        INSERT INTO [dbo].[Переговоры] ([id],[subscriber_id],[city_id],[date],[minutes],[time_of_day])
        VALUES (4,4,2,N'2026-03-10',26,N'night');
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Переговоры] WHERE [id]=5)
        INSERT INTO [dbo].[Переговоры] ([id],[subscriber_id],[city_id],[date],[minutes],[time_of_day])
        VALUES (5,5,3,N'2026-03-15',9,N'day');
    SET IDENTITY_INSERT [dbo].[Переговоры] OFF;
    COMMIT;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    BEGIN TRY
        SET IDENTITY_INSERT [dbo].[Абоненты] OFF;
    END TRY
    BEGIN CATCH
        PRINT N'IDENTITY_INSERT: не требовалось отключение.';
    END CATCH;
    BEGIN TRY
        SET IDENTITY_INSERT [dbo].[Города] OFF;
    END TRY
    BEGIN CATCH
        PRINT N'IDENTITY_INSERT: не требовалось отключение.';
    END CATCH;
    BEGIN TRY
        SET IDENTITY_INSERT [dbo].[Переговоры] OFF;
    END TRY
    BEGIN CATCH
        PRINT N'IDENTITY_INSERT: не требовалось отключение.';
    END CATCH;
    THROW;
END CATCH;
PRINT N'Начальные записи готовы. Повторный запуск не создаёт дубликаты.';
GO
