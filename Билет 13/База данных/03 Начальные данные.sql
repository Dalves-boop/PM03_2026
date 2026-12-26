-- Билет 13: по пять вымышленных записей в каждой таблице.
-- Исходные учебные строки перенесены в SQL Server без изменения смысловых значений.
-- Существующие ID не перезаписываются. Ссылочные таблицы заполняются первыми.
USE [PM03_Bilet_13];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'PM03_Bilet_13' OR NOT EXISTS (SELECT 1 FROM sys.extended_properties
    WHERE class=0 AND name=N'PM03_Ticket' AND CONVERT(nvarchar(40),value)=N'PM03_CSharp_2026_13_RU')
    THROW 50001,N'Операция остановлена: база не принадлежит этому билету.',1;
IF OBJECT_ID(N'[dbo].[Книги]',N'U') IS NULL THROW 50002,N'Сначала выполните 02 Таблицы.sql.',1;
IF NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=1 AND major_id=OBJECT_ID(N'[dbo].[Книги]',N'U') AND minor_id=0
    AND name=N'PM03_Schema' AND CONVERT(nvarchar(64),value)=N'f344cbcccaf33c82543c697621bd59a79a73c5333723ec532a7ad5eeb4e12d7a')
    THROW 50002,N'Таблица Книги: неизвестная схема. Используйте отдельную учебную базу.',1;
IF EXISTS (SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Книги]',N'U') EXCEPT SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'title',N'nvarchar',400,0,0,0,0),
        (N'author',N'nvarchar',400,0,0,0,0),
        (N'deposit',N'decimal',9,12,2,0,0),
        (N'rental_cost',N'decimal',9,12,2,0,0),
        (N'genre',N'nvarchar',200,0,0,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity)) OR EXISTS (SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'title',N'nvarchar',400,0,0,0,0),
        (N'author',N'nvarchar',400,0,0,0,0),
        (N'deposit',N'decimal',9,12,2,0,0),
        (N'rental_cost',N'decimal',9,12,2,0,0),
        (N'genre',N'nvarchar',200,0,0,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity) EXCEPT SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Книги]',N'U'))
    THROW 50003,N'Таблица Книги: отличающиеся типы или набор столбцов.',1;
IF (SELECT COUNT(*) FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Книги]',N'U') AND type IN ('PK','UQ','F','C')) <> 6
    THROW 50004,N'Таблица Книги: отличающееся число ключей и проверок.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Книги]',N'U') AND type='PK' AND name=N'PK_books')
    THROW 50004,N'Отсутствует ограничение PK_books.',1;
IF NOT EXISTS (SELECT 1 FROM sys.key_constraints kc JOIN sys.index_columns ic ON ic.object_id=kc.parent_object_id AND ic.index_id=kc.unique_index_id
    WHERE kc.parent_object_id=OBJECT_ID(N'[dbo].[Книги]',N'U') AND kc.name=N'PK_books' AND COL_NAME(ic.object_id,ic.column_id)=N'id' AND ic.key_ordinal=1
      AND (SELECT COUNT(*) FROM sys.index_columns i2 WHERE i2.object_id=ic.object_id AND i2.index_id=ic.index_id AND i2.key_ordinal>0)=1)
    THROW 50004,N'Неверно задан ключ PK_books.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Книги]',N'U') AND type='C' AND name=N'CK_books_title')
    THROW 50004,N'Отсутствует ограничение CK_books_title.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Книги]',N'U') AND name=N'CK_books_title' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_books_title.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Книги]',N'U') AND type='C' AND name=N'CK_books_author')
    THROW 50004,N'Отсутствует ограничение CK_books_author.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Книги]',N'U') AND name=N'CK_books_author' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_books_author.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Книги]',N'U') AND type='C' AND name=N'CK_books_deposit')
    THROW 50004,N'Отсутствует ограничение CK_books_deposit.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Книги]',N'U') AND name=N'CK_books_deposit' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_books_deposit.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Книги]',N'U') AND type='C' AND name=N'CK_books_rental_cost')
    THROW 50004,N'Отсутствует ограничение CK_books_rental_cost.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Книги]',N'U') AND name=N'CK_books_rental_cost' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_books_rental_cost.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Книги]',N'U') AND type='C' AND name=N'CK_books_genre')
    THROW 50004,N'Отсутствует ограничение CK_books_genre.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Книги]',N'U') AND name=N'CK_books_genre' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_books_genre.',1;
IF OBJECT_ID(N'[dbo].[Читатели]',N'U') IS NULL THROW 50002,N'Сначала выполните 02 Таблицы.sql.',1;
IF NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=1 AND major_id=OBJECT_ID(N'[dbo].[Читатели]',N'U') AND minor_id=0
    AND name=N'PM03_Schema' AND CONVERT(nvarchar(64),value)=N'7ce8069edd9652dc03375aaac191921663cf13d45e2938d30783967de2cea1b9')
    THROW 50002,N'Таблица Читатели: неизвестная схема. Используйте отдельную учебную базу.',1;
IF EXISTS (SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Читатели]',N'U') EXCEPT SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'surname',N'nvarchar',200,0,0,0,0),
        (N'first_name',N'nvarchar',200,0,0,0,0),
        (N'patronymic',N'nvarchar',200,0,0,0,0),
        (N'date_birth',N'date',3,10,0,0,0),
        (N'address',N'nvarchar',480,0,0,0,0),
        (N'phone',N'nvarchar',64,0,0,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity)) OR EXISTS (SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'surname',N'nvarchar',200,0,0,0,0),
        (N'first_name',N'nvarchar',200,0,0,0,0),
        (N'patronymic',N'nvarchar',200,0,0,0,0),
        (N'date_birth',N'date',3,10,0,0,0),
        (N'address',N'nvarchar',480,0,0,0,0),
        (N'phone',N'nvarchar',64,0,0,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity) EXCEPT SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Читатели]',N'U'))
    THROW 50003,N'Таблица Читатели: отличающиеся типы или набор столбцов.',1;
IF (SELECT COUNT(*) FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Читатели]',N'U') AND type IN ('PK','UQ','F','C')) <> 6
    THROW 50004,N'Таблица Читатели: отличающееся число ключей и проверок.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Читатели]',N'U') AND type='PK' AND name=N'PK_readers')
    THROW 50004,N'Отсутствует ограничение PK_readers.',1;
IF NOT EXISTS (SELECT 1 FROM sys.key_constraints kc JOIN sys.index_columns ic ON ic.object_id=kc.parent_object_id AND ic.index_id=kc.unique_index_id
    WHERE kc.parent_object_id=OBJECT_ID(N'[dbo].[Читатели]',N'U') AND kc.name=N'PK_readers' AND COL_NAME(ic.object_id,ic.column_id)=N'id' AND ic.key_ordinal=1
      AND (SELECT COUNT(*) FROM sys.index_columns i2 WHERE i2.object_id=ic.object_id AND i2.index_id=ic.index_id AND i2.key_ordinal>0)=1)
    THROW 50004,N'Неверно задан ключ PK_readers.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Читатели]',N'U') AND type='C' AND name=N'CK_readers_surname')
    THROW 50004,N'Отсутствует ограничение CK_readers_surname.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Читатели]',N'U') AND name=N'CK_readers_surname' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_readers_surname.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Читатели]',N'U') AND type='C' AND name=N'CK_readers_first_name')
    THROW 50004,N'Отсутствует ограничение CK_readers_first_name.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Читатели]',N'U') AND name=N'CK_readers_first_name' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_readers_first_name.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Читатели]',N'U') AND type='C' AND name=N'CK_readers_date_birth')
    THROW 50004,N'Отсутствует ограничение CK_readers_date_birth.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Читатели]',N'U') AND name=N'CK_readers_date_birth' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_readers_date_birth.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Читатели]',N'U') AND type='C' AND name=N'CK_readers_address')
    THROW 50004,N'Отсутствует ограничение CK_readers_address.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Читатели]',N'U') AND name=N'CK_readers_address' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_readers_address.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Читатели]',N'U') AND type='C' AND name=N'CK_readers_phone')
    THROW 50004,N'Отсутствует ограничение CK_readers_phone.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Читатели]',N'U') AND name=N'CK_readers_phone' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_readers_phone.',1;
IF OBJECT_ID(N'[dbo].[Выданные книги]',N'U') IS NULL THROW 50002,N'Сначала выполните 02 Таблицы.sql.',1;
IF NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=1 AND major_id=OBJECT_ID(N'[dbo].[Выданные книги]',N'U') AND minor_id=0
    AND name=N'PM03_Schema' AND CONVERT(nvarchar(64),value)=N'1f185e00a201859a13061eddc4ab3176e7aeb823db43f940ab839ef524b057a4')
    THROW 50002,N'Таблица Выданные книги: неизвестная схема. Используйте отдельную учебную базу.',1;
IF EXISTS (SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Выданные книги]',N'U') EXCEPT SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'book_id',N'int',4,10,0,0,0),
        (N'reader_id',N'int',4,10,0,0,0),
        (N'issue_date',N'date',3,10,0,0,0),
        (N'return_date',N'date',3,10,0,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity)) OR EXISTS (SELECT x.c_name,x.t_name,x.c_len,x.c_precision,x.c_scale,x.c_nullable,x.c_identity FROM (VALUES
        (N'id',N'int',4,10,0,0,1),
        (N'book_id',N'int',4,10,0,0,0),
        (N'reader_id',N'int',4,10,0,0,0),
        (N'issue_date',N'date',3,10,0,0,0),
        (N'return_date',N'date',3,10,0,0,0)
    ) x(c_name,t_name,c_len,c_precision,c_scale,c_nullable,c_identity) EXCEPT SELECT c.name, TYPE_NAME(c.user_type_id), CONVERT(int,c.max_length), CONVERT(int,c.precision), CONVERT(int,c.scale), CONVERT(int,c.is_nullable), CONVERT(int,c.is_identity) FROM sys.columns c WHERE c.object_id=OBJECT_ID(N'[dbo].[Выданные книги]',N'U'))
    THROW 50003,N'Таблица Выданные книги: отличающиеся типы или набор столбцов.',1;
IF (SELECT COUNT(*) FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Выданные книги]',N'U') AND type IN ('PK','UQ','F','C')) <> 6
    THROW 50004,N'Таблица Выданные книги: отличающееся число ключей и проверок.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Выданные книги]',N'U') AND type='PK' AND name=N'PK_loans')
    THROW 50004,N'Отсутствует ограничение PK_loans.',1;
IF NOT EXISTS (SELECT 1 FROM sys.key_constraints kc JOIN sys.index_columns ic ON ic.object_id=kc.parent_object_id AND ic.index_id=kc.unique_index_id
    WHERE kc.parent_object_id=OBJECT_ID(N'[dbo].[Выданные книги]',N'U') AND kc.name=N'PK_loans' AND COL_NAME(ic.object_id,ic.column_id)=N'id' AND ic.key_ordinal=1
      AND (SELECT COUNT(*) FROM sys.index_columns i2 WHERE i2.object_id=ic.object_id AND i2.index_id=ic.index_id AND i2.key_ordinal>0)=1)
    THROW 50004,N'Неверно задан ключ PK_loans.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Выданные книги]',N'U') AND type='C' AND name=N'CK_loans_book_id')
    THROW 50004,N'Отсутствует ограничение CK_loans_book_id.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Выданные книги]',N'U') AND name=N'CK_loans_book_id' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_loans_book_id.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Выданные книги]',N'U') AND type='F' AND name=N'FK_loans_book_id')
    THROW 50004,N'Отсутствует ограничение FK_loans_book_id.',1;
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fc ON fc.constraint_object_id=fk.object_id
    WHERE fk.parent_object_id=OBJECT_ID(N'[dbo].[Выданные книги]',N'U') AND fk.name=N'FK_loans_book_id' AND fk.referenced_object_id=OBJECT_ID(N'[dbo].[Книги]',N'U')
      AND fk.is_disabled=0 AND fk.is_not_trusted=0 AND fk.delete_referential_action=0 AND fk.update_referential_action=0
      AND COL_NAME(fc.parent_object_id,fc.parent_column_id)=N'book_id' AND COL_NAME(fc.referenced_object_id,fc.referenced_column_id)=N'id'
      AND (SELECT COUNT(*) FROM sys.foreign_key_columns f2 WHERE f2.constraint_object_id=fk.object_id)=1)
    THROW 50004,N'Неверно задана связь FK_loans_book_id.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Выданные книги]',N'U') AND type='C' AND name=N'CK_loans_reader_id')
    THROW 50004,N'Отсутствует ограничение CK_loans_reader_id.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Выданные книги]',N'U') AND name=N'CK_loans_reader_id' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_loans_reader_id.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Выданные книги]',N'U') AND type='F' AND name=N'FK_loans_reader_id')
    THROW 50004,N'Отсутствует ограничение FK_loans_reader_id.',1;
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fc ON fc.constraint_object_id=fk.object_id
    WHERE fk.parent_object_id=OBJECT_ID(N'[dbo].[Выданные книги]',N'U') AND fk.name=N'FK_loans_reader_id' AND fk.referenced_object_id=OBJECT_ID(N'[dbo].[Читатели]',N'U')
      AND fk.is_disabled=0 AND fk.is_not_trusted=0 AND fk.delete_referential_action=0 AND fk.update_referential_action=0
      AND COL_NAME(fc.parent_object_id,fc.parent_column_id)=N'reader_id' AND COL_NAME(fc.referenced_object_id,fc.referenced_column_id)=N'id'
      AND (SELECT COUNT(*) FROM sys.foreign_key_columns f2 WHERE f2.constraint_object_id=fk.object_id)=1)
    THROW 50004,N'Неверно задана связь FK_loans_reader_id.',1;
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE parent_object_id=OBJECT_ID(N'[dbo].[Выданные книги]',N'U') AND type='C' AND name=N'CK_loans_return_order')
    THROW 50004,N'Отсутствует ограничение CK_loans_return_order.',1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'[dbo].[Выданные книги]',N'U') AND name=N'CK_loans_return_order' AND (is_disabled=1 OR is_not_trusted=1))
    THROW 50004,N'Отключено ограничение CK_loans_return_order.',1;
BEGIN TRY
    BEGIN TRANSACTION;

    -- Книги
    SET IDENTITY_INSERT [dbo].[Книги] ON;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Книги] WHERE [id]=1)
        INSERT INTO [dbo].[Книги] ([id],[title],[author],[deposit],[rental_cost],[genre])
        VALUES (1,N'Сад на острове',N'А. Северова',850.00,45.60,N'Проза');
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Книги] WHERE [id]=2)
        INSERT INTO [dbo].[Книги] ([id],[title],[author],[deposit],[rental_cost],[genre])
        VALUES (2,N'Путешествие геометра',N'О. Луговой',1245.50,70.75,N'Научно-популярная');
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Книги] WHERE [id]=3)
        INSERT INTO [dbo].[Книги] ([id],[title],[author],[deposit],[rental_cost],[genre])
        VALUES (3,N'Окно маяка',N'Я. Клёнова',670.00,40.00,N'Детектив');
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Книги] WHERE [id]=4)
        INSERT INTO [dbo].[Книги] ([id],[title],[author],[deposit],[rental_cost],[genre])
        VALUES (4,N'Голоса долины',N'Е. Мостовой',1111.99,55.25,N'Фантастика');
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Книги] WHERE [id]=5)
        INSERT INTO [dbo].[Книги] ([id],[title],[author],[deposit],[rental_cost],[genre])
        VALUES (5,N'Рисуем облака',N'Л. Яровая',525.30,28.70,N'Искусство');
    SET IDENTITY_INSERT [dbo].[Книги] OFF;

    -- Читатели
    SET IDENTITY_INSERT [dbo].[Читатели] ON;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Читатели] WHERE [id]=1)
        INSERT INTO [dbo].[Читатели] ([id],[surname],[first_name],[patronymic],[date_birth],[address],[phone])
        VALUES (1,N'Северова',N'Алла',N'Михайловна',N'1988-03-12',N'Учебный город, ул. Макетная, д. 1',N'+1 (202) 555-0110');
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Читатели] WHERE [id]=2)
        INSERT INTO [dbo].[Читатели] ([id],[surname],[first_name],[patronymic],[date_birth],[address],[phone])
        VALUES (2,N'Луговой',N'Олег',N'Павлович',N'1996-07-26',N'Учебный город, ул. Условная, д. 2',N'+1 (202) 555-0111');
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Читатели] WHERE [id]=3)
        INSERT INTO [dbo].[Читатели] ([id],[surname],[first_name],[patronymic],[date_birth],[address],[phone])
        VALUES (3,N'Клёнова',N'Яна',N'Львовна',N'2002-02-07',N'Учебный город, ул. Учебная, д. 3',N'+1 (202) 555-0112');
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Читатели] WHERE [id]=4)
        INSERT INTO [dbo].[Читатели] ([id],[surname],[first_name],[patronymic],[date_birth],[address],[phone])
        VALUES (4,N'Мостовой',N'Егор',N'Ильич',N'1979-11-18',N'Учебный город, ул. Примерная, д. 4',N'+1 (202) 555-0113');
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Читатели] WHERE [id]=5)
        INSERT INTO [dbo].[Читатели] ([id],[surname],[first_name],[patronymic],[date_birth],[address],[phone])
        VALUES (5,N'Яровая',N'Лада',N'Денисовна',N'2005-09-01',N'Учебный город, ул. Бумажная, д. 5',N'+1 (202) 555-0114');
    SET IDENTITY_INSERT [dbo].[Читатели] OFF;

    -- Выданные книги
    SET IDENTITY_INSERT [dbo].[Выданные книги] ON;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Выданные книги] WHERE [id]=1)
        INSERT INTO [dbo].[Выданные книги] ([id],[book_id],[reader_id],[issue_date],[return_date])
        VALUES (1,1,2,N'2026-03-01',N'2026-03-05');
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Выданные книги] WHERE [id]=2)
        INSERT INTO [dbo].[Выданные книги] ([id],[book_id],[reader_id],[issue_date],[return_date])
        VALUES (2,2,3,N'2026-03-03',N'2026-03-11');
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Выданные книги] WHERE [id]=3)
        INSERT INTO [dbo].[Выданные книги] ([id],[book_id],[reader_id],[issue_date],[return_date])
        VALUES (3,3,4,N'2026-03-06',N'2026-03-08');
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Выданные книги] WHERE [id]=4)
        INSERT INTO [dbo].[Выданные книги] ([id],[book_id],[reader_id],[issue_date],[return_date])
        VALUES (4,4,5,N'2026-03-10',N'2026-03-19');
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Выданные книги] WHERE [id]=5)
        INSERT INTO [dbo].[Выданные книги] ([id],[book_id],[reader_id],[issue_date],[return_date])
        VALUES (5,5,1,N'2026-03-15',N'2026-03-23');
    SET IDENTITY_INSERT [dbo].[Выданные книги] OFF;
    COMMIT;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    BEGIN TRY
        SET IDENTITY_INSERT [dbo].[Книги] OFF;
    END TRY
    BEGIN CATCH
        PRINT N'IDENTITY_INSERT: не требовалось отключение.';
    END CATCH;
    BEGIN TRY
        SET IDENTITY_INSERT [dbo].[Читатели] OFF;
    END TRY
    BEGIN CATCH
        PRINT N'IDENTITY_INSERT: не требовалось отключение.';
    END CATCH;
    BEGIN TRY
        SET IDENTITY_INSERT [dbo].[Выданные книги] OFF;
    END TRY
    BEGIN CATCH
        PRINT N'IDENTITY_INSERT: не требовалось отключение.';
    END CATCH;
    THROW;
END CATCH;
PRINT N'Начальные записи готовы. Повторный запуск не создаёт дубликаты.';
GO
