-- Билет 25: информационная проверка (только SELECT).
USE [PM03_Bilet_25];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'PM03_Bilet_25' OR NOT EXISTS (SELECT 1 FROM sys.extended_properties
    WHERE class=0 AND name=N'PM03_Ticket' AND CONVERT(nvarchar(40),value)=N'PM03_CSharp_2026_25_RU')
    THROW 50001,N'Операция остановлена: база не принадлежит этому билету.',1;
IF OBJECT_ID(N'[dbo].[Абоненты]',N'U') IS NULL THROW 50002,N'Не все таблицы созданы.',1;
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
IF OBJECT_ID(N'[dbo].[Города]',N'U') IS NULL THROW 50002,N'Не все таблицы созданы.',1;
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
IF OBJECT_ID(N'[dbo].[Переговоры]',N'U') IS NULL THROW 50002,N'Не все таблицы созданы.',1;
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

-- Количество строк на таблицу (у исходного примера по 5).
SELECT N'Абоненты' AS [Таблица], COUNT(*) AS [Строк] FROM [dbo].[Абоненты]
UNION ALL
SELECT N'Города' AS [Таблица], COUNT(*) AS [Строк] FROM [dbo].[Города]
UNION ALL
SELECT N'Переговоры' AS [Таблица], COUNT(*) AS [Строк] FROM [dbo].[Переговоры];

-- Первичные и уникальные ключи.
SELECT OBJECT_NAME(parent_object_id) AS [Таблица], name AS [Ключ], type_desc AS [Вид]
FROM sys.key_constraints ORDER BY [Таблица], name;

-- Две настоящие связи 1:N.
SELECT fk.name AS [Связь], OBJECT_NAME(fkc.parent_object_id) AS [Дочерняя таблица],
    COL_NAME(fkc.parent_object_id,fkc.parent_column_id) AS [Внешний ключ],
    OBJECT_NAME(fkc.referenced_object_id) AS [Родительская таблица],
    COL_NAME(fkc.referenced_object_id,fkc.referenced_column_id) AS [Первичный ключ],
    fk.delete_referential_action_desc AS [Удаление]
FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fkc ON fk.object_id=fkc.constraint_object_id
ORDER BY fk.name;

-- Пример запроса с JOIN по обеим связям.
SELECT
    a.[id] AS [Код],
    CONCAT_WS(N' ',NULLIF(r1.[full_name],N''),NULLIF(r1.[phone],N'')) AS [Абонент],
    r2.[name] AS [Город],
    a.[date] AS [Дата переговоров],
    a.[minutes] AS [Количество минут],
    a.[time_of_day] AS [Время суток],
    CAST(a.[minutes] * CASE a.[time_of_day] WHEN N'day' THEN r2.[day_rate] ELSE r2.[night_rate] END AS DECIMAL(22,2)) AS [Стоимость переговоров, руб.]
FROM [dbo].[Переговоры] AS a
INNER JOIN [dbo].[Абоненты] AS r1 ON r1.[id]=a.[subscriber_id]
INNER JOIN [dbo].[Города] AS r2 ON r2.[id]=a.[city_id]
ORDER BY a.[id];

-- Первые пять записей каждой таблицы; фото представлены длиной BLOB.
SELECT TOP (5) [id] AS [Код],[full_name] AS [ФИО абонента],[phone] AS [Номер телефона],[inn] AS [ИНН],[address] AS [Адрес],[bank_account] AS [Расчётный счёт (если применимо)] FROM [dbo].[Абоненты] ORDER BY [id];
SELECT TOP (5) [id] AS [Код],[name] AS [Название города],[day_rate] AS [Дневной тариф, руб./мин],[night_rate] AS [Ночной тариф, руб./мин] FROM [dbo].[Города] ORDER BY [id];
SELECT TOP (5) [id] AS [Код],[subscriber_id] AS [Абонент],[city_id] AS [Город],[date] AS [Дата переговоров],[minutes] AS [Количество минут],[time_of_day] AS [Время суток] FROM [dbo].[Переговоры] ORDER BY [id];
GO
