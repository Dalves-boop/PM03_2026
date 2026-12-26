-- Билет 10: информационная проверка (только SELECT).
USE [PM03_Bilet_10];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'PM03_Bilet_10' OR NOT EXISTS (SELECT 1 FROM sys.extended_properties
    WHERE class=0 AND name=N'PM03_Ticket' AND CONVERT(nvarchar(40),value)=N'PM03_CSharp_2026_10_RU')
    THROW 50001,N'Операция остановлена: база не принадлежит этому билету.',1;
IF OBJECT_ID(N'[dbo].[Маршруты]',N'U') IS NULL THROW 50002,N'Не все таблицы созданы.',1;
IF NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=1 AND major_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND minor_id=0
    AND name=N'PM03_Schema' AND CONVERT(nvarchar(64),value)=N'186d58f5dc552925a3eb5f350d459d7b99a27003954ec5046c61d92d7f725bf9')
    THROW 50002,N'Таблица Маршруты: неизвестная схема. Используйте отдельную учебную базу.',1;
IF EXISTS (SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') EXCEPT SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'country',N'nvarchar',200,0,0,0,0),
        (N'climate',N'nvarchar',200,0,0,0,0),
        (N'duration',N'int',4,10,0,0,0),
        (N'hotel',N'nvarchar',400,0,0,0,0),
        (N'cost',N'decimal',9,12,2,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity)) OR EXISTS (SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'country',N'nvarchar',200,0,0,0,0),
        (N'climate',N'nvarchar',200,0,0,0,0),
        (N'duration',N'int',4,10,0,0,0),
        (N'hotel',N'nvarchar',400,0,0,0,0),
        (N'cost',N'decimal',9,12,2,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity) EXCEPT SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U'))
    THROW 50003,N'Таблица Маршруты: отличающиеся типы или набор столбцов.',1;
IF (SELECT COUNT(*) FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND type IN ('PK','UQ','F','C')) <> 6
    THROW 50004,N'Таблица Маршруты: отличающееся число ключей и проверок.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND type='PK' AND name=N'PK_routes')
    THROW 50004,N'Отсутствует ограничение PK_routes.',1;
IF NOT EXISTS (SELECT 1 FROM sys.key_constraints kc JOIN sys.index_columns ic ON ic.object_id=kc.parent_object_id AND ic.index_id=kc.unique_index_id
    WHERE kc.parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND kc.name=N'PK_routes' AND COL_NAME(ic.object_id,ic.column_id)=N'id' AND ic.key_ordinal=1
      AND (SELECT COUNT(*) FROM sys.index_columns i2 WHERE i2.object_id=ic.object_id AND i2.index_id=ic.index_id AND i2.key_ordinal>0)=1)
    THROW 50004,N'Неверно задан ключ PK_routes.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND type='C' AND name=N'CK_routes_country')
    THROW 50004,N'Отсутствует ограничение CK_routes_country.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND name=N'CK_routes_country' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_routes_country.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND type='C' AND name=N'CK_routes_climate')
    THROW 50004,N'Отсутствует ограничение CK_routes_climate.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND name=N'CK_routes_climate' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_routes_climate.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND type='C' AND name=N'CK_routes_duration')
    THROW 50004,N'Отсутствует ограничение CK_routes_duration.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND name=N'CK_routes_duration' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_routes_duration.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND type='C' AND name=N'CK_routes_hotel')
    THROW 50004,N'Отсутствует ограничение CK_routes_hotel.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND name=N'CK_routes_hotel' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_routes_hotel.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND type='C' AND name=N'CK_routes_cost')
    THROW 50004,N'Отсутствует ограничение CK_routes_cost.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U') AND name=N'CK_routes_cost' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_routes_cost.',1;
IF OBJECT_ID(N'[dbo].[Клиенты]',N'U') IS NULL THROW 50002,N'Не все таблицы созданы.',1;
IF NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=1 AND major_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U') AND minor_id=0
    AND name=N'PM03_Schema' AND CONVERT(nvarchar(64),value)=N'99f9e3370d95eb306677afc516718bcdbb86d0a8a5c029f9ce7ff5483ee287ef')
    THROW 50002,N'Таблица Клиенты: неизвестная схема. Используйте отдельную учебную базу.',1;
IF EXISTS (SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U') EXCEPT SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'surname',N'nvarchar',200,0,0,0,0),
        (N'first_name',N'nvarchar',200,0,0,0,0),
        (N'patronymic',N'nvarchar',200,0,0,0,0),
        (N'address',N'nvarchar',480,0,0,0,0),
        (N'phone',N'nvarchar',64,0,0,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity)) OR EXISTS (SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'surname',N'nvarchar',200,0,0,0,0),
        (N'first_name',N'nvarchar',200,0,0,0,0),
        (N'patronymic',N'nvarchar',200,0,0,0,0),
        (N'address',N'nvarchar',480,0,0,0,0),
        (N'phone',N'nvarchar',64,0,0,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity) EXCEPT SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U'))
    THROW 50003,N'Таблица Клиенты: отличающиеся типы или набор столбцов.',1;
IF (SELECT COUNT(*) FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U') AND type IN ('PK','UQ','F','C')) <> 5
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
IF OBJECT_ID(N'[dbo].[Путёвки]',N'U') IS NULL THROW 50002,N'Не все таблицы созданы.',1;
IF NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=1 AND major_id=OBJECT_ID(N'[dbo].[Путёвки]',N'U') AND minor_id=0
    AND name=N'PM03_Schema' AND CONVERT(nvarchar(64),value)=N'0a47f6ec7cfeb92448065c5c489e7a03b9f4e0f00e1bdc048d6d46b671c7f830')
    THROW 50002,N'Таблица Путёвки: неизвестная схема. Используйте отдельную учебную базу.',1;
IF EXISTS (SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Путёвки]',N'U') EXCEPT SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'route_id',N'int',4,10,0,0,0),
        (N'client_id',N'int',4,10,0,0,0),
        (N'departure_date',N'date',3,10,0,0,0),
        (N'quantity',N'int',4,10,0,0,0),
        (N'discount',N'decimal',5,5,2,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity)) OR EXISTS (SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'route_id',N'int',4,10,0,0,0),
        (N'client_id',N'int',4,10,0,0,0),
        (N'departure_date',N'date',3,10,0,0,0),
        (N'quantity',N'int',4,10,0,0,0),
        (N'discount',N'decimal',5,5,2,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity) EXCEPT SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Путёвки]',N'U'))
    THROW 50003,N'Таблица Путёвки: отличающиеся типы или набор столбцов.',1;
IF (SELECT COUNT(*) FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Путёвки]',N'U') AND type IN ('PK','UQ','F','C')) <> 7
    THROW 50004,N'Таблица Путёвки: отличающееся число ключей и проверок.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Путёвки]',N'U') AND type='PK' AND name=N'PK_tours')
    THROW 50004,N'Отсутствует ограничение PK_tours.',1;
IF NOT EXISTS (SELECT 1 FROM sys.key_constraints kc JOIN sys.index_columns ic ON ic.object_id=kc.parent_object_id AND ic.index_id=kc.unique_index_id
    WHERE kc.parent_object_id=OBJECT_ID(N'[dbo].[Путёвки]',N'U') AND kc.name=N'PK_tours' AND COL_NAME(ic.object_id,ic.column_id)=N'id' AND ic.key_ordinal=1
      AND (SELECT COUNT(*) FROM sys.index_columns i2 WHERE i2.object_id=ic.object_id AND i2.index_id=ic.index_id AND i2.key_ordinal>0)=1)
    THROW 50004,N'Неверно задан ключ PK_tours.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Путёвки]',N'U') AND type='C' AND name=N'CK_tours_route_id')
    THROW 50004,N'Отсутствует ограничение CK_tours_route_id.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Путёвки]',N'U') AND name=N'CK_tours_route_id' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_tours_route_id.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Путёвки]',N'U') AND type='F' AND name=N'FK_tours_route_id')
    THROW 50004,N'Отсутствует ограничение FK_tours_route_id.',1;
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fc ON fc.constraint_object_id=fk.object_id
    WHERE fk.parent_object_id=OBJECT_ID(N'[dbo].[Путёвки]',N'U') AND fk.name=N'FK_tours_route_id' AND fk.referenced_object_id=OBJECT_ID(N'[dbo].[Маршруты]',N'U')
      AND fk.is_disabled=0 AND fk.is_not_trusted=0 AND fk.delete_referential_action=0 AND fk.update_referential_action=0
      AND COL_NAME(fc.parent_object_id,fc.parent_column_id)=N'route_id' AND COL_NAME(fc.referenced_object_id,fc.referenced_column_id)=N'id'
      AND (SELECT COUNT(*) FROM sys.foreign_key_columns f2 WHERE f2.constraint_object_id=fk.object_id)=1)
    THROW 50004,N'Неверно задана связь FK_tours_route_id.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Путёвки]',N'U') AND type='C' AND name=N'CK_tours_client_id')
    THROW 50004,N'Отсутствует ограничение CK_tours_client_id.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Путёвки]',N'U') AND name=N'CK_tours_client_id' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_tours_client_id.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Путёвки]',N'U') AND type='F' AND name=N'FK_tours_client_id')
    THROW 50004,N'Отсутствует ограничение FK_tours_client_id.',1;
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fc ON fc.constraint_object_id=fk.object_id
    WHERE fk.parent_object_id=OBJECT_ID(N'[dbo].[Путёвки]',N'U') AND fk.name=N'FK_tours_client_id' AND fk.referenced_object_id=OBJECT_ID(N'[dbo].[Клиенты]',N'U')
      AND fk.is_disabled=0 AND fk.is_not_trusted=0 AND fk.delete_referential_action=0 AND fk.update_referential_action=0
      AND COL_NAME(fc.parent_object_id,fc.parent_column_id)=N'client_id' AND COL_NAME(fc.referenced_object_id,fc.referenced_column_id)=N'id'
      AND (SELECT COUNT(*) FROM sys.foreign_key_columns f2 WHERE f2.constraint_object_id=fk.object_id)=1)
    THROW 50004,N'Неверно задана связь FK_tours_client_id.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Путёвки]',N'U') AND type='C' AND name=N'CK_tours_quantity')
    THROW 50004,N'Отсутствует ограничение CK_tours_quantity.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Путёвки]',N'U') AND name=N'CK_tours_quantity' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_tours_quantity.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Путёвки]',N'U') AND type='C' AND name=N'CK_tours_discount')
    THROW 50004,N'Отсутствует ограничение CK_tours_discount.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Путёвки]',N'U') AND name=N'CK_tours_discount' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_tours_discount.',1;

-- Количество строк на таблицу (у исходного примера по 5).
SELECT N'Маршруты' AS [Таблица], COUNT(*) AS [Строк] FROM [dbo].[Маршруты]
UNION ALL
SELECT N'Клиенты' AS [Таблица], COUNT(*) AS [Строк] FROM [dbo].[Клиенты]
UNION ALL
SELECT N'Путёвки' AS [Таблица], COUNT(*) AS [Строк] FROM [dbo].[Путёвки];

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
    CONCAT_WS(N' ',NULLIF(r1.[country],N''),NULLIF(r1.[hotel],N'')) AS [Маршрут],
    CONCAT_WS(N' ',NULLIF(r2.[surname],N''),NULLIF(r2.[first_name],N''),NULLIF(r2.[patronymic],N'')) AS [Клиент],
    a.[departure_date] AS [Дата отправления],
    a.[quantity] AS [Количество путёвок],
    a.[discount] AS [Скидка, %],
    CAST(a.[quantity]*r1.[cost]*(1-a.[discount]/100.0) AS DECIMAL(30,2)) AS [Со скидкой, руб.]
FROM [dbo].[Путёвки] AS a
INNER JOIN [dbo].[Маршруты] AS r1 ON r1.[id]=a.[route_id]
INNER JOIN [dbo].[Клиенты] AS r2 ON r2.[id]=a.[client_id]
ORDER BY a.[id];

-- Первые пять записей каждой таблицы; фото представлены длиной BLOB.
SELECT TOP (5) [id] AS [Код],[country] AS [Страна],[climate] AS [Климат],[duration] AS [Длительность, дней],[hotel] AS [Отель],[cost] AS [Стоимость, руб.] FROM [dbo].[Маршруты] ORDER BY [id];
SELECT TOP (5) [id] AS [Код],[surname] AS [Фамилия],[first_name] AS [Имя],[patronymic] AS [Отчество],[address] AS [Адрес],[phone] AS [Номер телефона] FROM [dbo].[Клиенты] ORDER BY [id];
SELECT TOP (5) [id] AS [Код],[route_id] AS [Маршрут],[client_id] AS [Клиент],[departure_date] AS [Дата отправления],[quantity] AS [Количество путёвок],[discount] AS [Скидка, %] FROM [dbo].[Путёвки] ORDER BY [id];
GO
