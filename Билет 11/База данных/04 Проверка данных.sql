-- Билет 11: информационная проверка (только SELECT).
USE [PM03_Bilet_11];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'PM03_Bilet_11' OR NOT EXISTS (SELECT 1 FROM sys.extended_properties
    WHERE class=0 AND name=N'PM03_Ticket' AND CONVERT(nvarchar(40),value)=N'PM03_CSharp_2026_11_RU')
    THROW 50001,N'Операция остановлена: база не принадлежит этому билету.',1;
IF OBJECT_ID(N'[dbo].[Автомобили]',N'U') IS NULL THROW 50002,N'Не все таблицы созданы.',1;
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
IF OBJECT_ID(N'[dbo].[Клиенты]',N'U') IS NULL THROW 50002,N'Не все таблицы созданы.',1;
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
IF OBJECT_ID(N'[dbo].[Выданные автомобили]',N'U') IS NULL THROW 50002,N'Не все таблицы созданы.',1;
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

-- Количество строк на таблицу (у исходного примера по 5).
SELECT N'Автомобили' AS [Таблица], COUNT(*) AS [Строк] FROM [dbo].[Автомобили]
UNION ALL
SELECT N'Клиенты' AS [Таблица], COUNT(*) AS [Строк] FROM [dbo].[Клиенты]
UNION ALL
SELECT N'Выданные автомобили' AS [Таблица], COUNT(*) AS [Строк] FROM [dbo].[Выданные автомобили];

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
    CONCAT_WS(N' ',NULLIF(r1.[brand],N''),NULLIF(r1.[type],N'')) AS [Автомобиль],
    CONCAT_WS(N' ',NULLIF(r2.[surname],N''),NULLIF(r2.[first_name],N''),NULLIF(r2.[patronymic],N'')) AS [Клиент],
    a.[issue_date] AS [Дата выдачи],
    a.[return_date] AS [Ожидаемая дата возврата]
FROM [dbo].[Выданные автомобили] AS a
INNER JOIN [dbo].[Автомобили] AS r1 ON r1.[id]=a.[car_id]
INNER JOIN [dbo].[Клиенты] AS r2 ON r2.[id]=a.[client_id]
ORDER BY a.[id];

-- Первые пять записей каждой таблицы; фото представлены длиной BLOB.
SELECT TOP (5) [id] AS [Код],[brand] AS [Марка],[cost] AS [Полная стоимость, руб.],[rental_cost] AS [Стоимость проката, руб.],[type] AS [Тип],DATALENGTH([photo]) AS [Фото, байт] FROM [dbo].[Автомобили] ORDER BY [id];
SELECT TOP (5) [id] AS [Код],[surname] AS [Фамилия],[first_name] AS [Имя],[patronymic] AS [Отчество],[address] AS [Адрес],[phone] AS [Номер телефона],DATALENGTH([photo]) AS [Фото, байт] FROM [dbo].[Клиенты] ORDER BY [id];
SELECT TOP (5) [id] AS [Код],[car_id] AS [Автомобиль],[client_id] AS [Клиент],[issue_date] AS [Дата выдачи],[return_date] AS [Ожидаемая дата возврата] FROM [dbo].[Выданные автомобили] ORDER BY [id];
GO
