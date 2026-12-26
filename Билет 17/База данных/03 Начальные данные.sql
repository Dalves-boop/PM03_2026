-- Билет 17: по пять вымышленных записей в каждой таблице.
-- Исходные учебные строки перенесены в SQL Server без изменения смысловых значений.
-- Существующие ID не перезаписываются. Ссылочные таблицы заполняются первыми.
USE [PM03_Bilet_17];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'PM03_Bilet_17' OR NOT EXISTS (SELECT 1 FROM sys.extended_properties
    WHERE class=0 AND name=N'PM03_Ticket' AND CONVERT(nvarchar(40),value)=N'PM03_CSharp_2026_17_RU')
    THROW 50001,N'Операция остановлена: база не принадлежит этому билету.',1;
IF OBJECT_ID(N'[dbo].[Маршруты]',N'U') IS NULL THROW 50002,N'Сначала выполните 02 Таблицы.sql.',1;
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
IF OBJECT_ID(N'[dbo].[Водители]',N'U') IS NULL THROW 50002,N'Сначала выполните 02 Таблицы.sql.',1;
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
IF OBJECT_ID(N'[dbo].[Проделанная работа]',N'U') IS NULL THROW 50002,N'Сначала выполните 02 Таблицы.sql.',1;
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
BEGIN TRY
    BEGIN TRANSACTION;

    -- Маршруты
    SET IDENTITY_INSERT [dbo].[Маршруты] ON;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Маршруты] WHERE [id]=1)
        INSERT INTO [dbo].[Маршруты] ([id],[name],[distance],[days],[payment])
        VALUES (1,N'Склад — Порт',64,1,7800.00);
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Маршруты] WHERE [id]=2)
        INSERT INTO [dbo].[Маршруты] ([id],[name],[distance],[days],[payment])
        VALUES (2,N'База — Озеро',280,2,24500.00);
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Маршруты] WHERE [id]=3)
        INSERT INTO [dbo].[Маршруты] ([id],[name],[distance],[days],[payment])
        VALUES (3,N'Терминал — Рудник',452,3,37805.00);
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Маршруты] WHERE [id]=4)
        INSERT INTO [dbo].[Маршруты] ([id],[name],[distance],[days],[payment])
        VALUES (4,N'Южное кольцо',136,1,12450.00);
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Маршруты] WHERE [id]=5)
        INSERT INTO [dbo].[Маршруты] ([id],[name],[distance],[days],[payment])
        VALUES (5,N'Северная трасса',735,4,58150.75);
    SET IDENTITY_INSERT [dbo].[Маршруты] OFF;

    -- Водители
    SET IDENTITY_INSERT [dbo].[Водители] ON;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Водители] WHERE [id]=1)
        INSERT INTO [dbo].[Водители] ([id],[surname],[first_name],[patronymic],[experience])
        VALUES (1,N'Северова',N'Алла',N'Михайловна',6);
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Водители] WHERE [id]=2)
        INSERT INTO [dbo].[Водители] ([id],[surname],[first_name],[patronymic],[experience])
        VALUES (2,N'Луговой',N'Олег',N'Павлович',11);
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Водители] WHERE [id]=3)
        INSERT INTO [dbo].[Водители] ([id],[surname],[first_name],[patronymic],[experience])
        VALUES (3,N'Клёнова',N'Яна',N'Львовна',3);
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Водители] WHERE [id]=4)
        INSERT INTO [dbo].[Водители] ([id],[surname],[first_name],[patronymic],[experience])
        VALUES (4,N'Мостовой',N'Егор',N'Ильич',0);
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Водители] WHERE [id]=5)
        INSERT INTO [dbo].[Водители] ([id],[surname],[first_name],[patronymic],[experience])
        VALUES (5,N'Яровая',N'Лада',N'Денисовна',9);
    SET IDENTITY_INSERT [dbo].[Водители] OFF;

    -- Проделанная работа
    SET IDENTITY_INSERT [dbo].[Проделанная работа] ON;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Проделанная работа] WHERE [id]=1)
        INSERT INTO [dbo].[Проделанная работа] ([id],[route_id],[driver_id],[departure_date],[return_date],[bonus])
        VALUES (1,1,3,N'2026-03-01',N'2026-03-05',150.00);
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Проделанная работа] WHERE [id]=2)
        INSERT INTO [dbo].[Проделанная работа] ([id],[route_id],[driver_id],[departure_date],[return_date],[bonus])
        VALUES (2,2,4,N'2026-03-03',N'2026-03-11',0.00);
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Проделанная работа] WHERE [id]=3)
        INSERT INTO [dbo].[Проделанная работа] ([id],[route_id],[driver_id],[departure_date],[return_date],[bonus])
        VALUES (3,3,5,N'2026-03-06',N'2026-03-08',275.50);
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Проделанная работа] WHERE [id]=4)
        INSERT INTO [dbo].[Проделанная работа] ([id],[route_id],[driver_id],[departure_date],[return_date],[bonus])
        VALUES (4,4,1,N'2026-03-10',N'2026-03-19',510.00);
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Проделанная работа] WHERE [id]=5)
        INSERT INTO [dbo].[Проделанная работа] ([id],[route_id],[driver_id],[departure_date],[return_date],[bonus])
        VALUES (5,5,2,N'2026-03-15',N'2026-03-23',403.25);
    SET IDENTITY_INSERT [dbo].[Проделанная работа] OFF;
    COMMIT;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    BEGIN TRY
        SET IDENTITY_INSERT [dbo].[Маршруты] OFF;
    END TRY
    BEGIN CATCH
        PRINT N'IDENTITY_INSERT: не требовалось отключение.';
    END CATCH;
    BEGIN TRY
        SET IDENTITY_INSERT [dbo].[Водители] OFF;
    END TRY
    BEGIN CATCH
        PRINT N'IDENTITY_INSERT: не требовалось отключение.';
    END CATCH;
    BEGIN TRY
        SET IDENTITY_INSERT [dbo].[Проделанная работа] OFF;
    END TRY
    BEGIN CATCH
        PRINT N'IDENTITY_INSERT: не требовалось отключение.';
    END CATCH;
    THROW;
END CATCH;
PRINT N'Начальные записи готовы. Повторный запуск не создаёт дубликаты.';
GO
