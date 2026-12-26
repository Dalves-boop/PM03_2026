-- Билет 04: Библиотека. Создание трёх связанных таблиц SQL Server 2022.
USE [PM03_Bilet_04];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'PM03_Bilet_04' OR NOT EXISTS (SELECT 1 FROM sys.extended_properties
    WHERE class=0 AND name=N'PM03_Ticket' AND CONVERT(nvarchar(40),value)=N'PM03_CSharp_2026_04_RU')
    THROW 50001,N'Операция остановлена: база не принадлежит этому билету.',1;
BEGIN TRY
    BEGIN TRANSACTION;
    IF EXISTS (SELECT 1 FROM sys.tables t WHERE t.is_ms_shipped=0 AND (SCHEMA_NAME(t.schema_id)<>N'dbo' OR t.name NOT IN (N'Книги',N'Читатели',N'Выданные книги')))
        THROW 50002,N'В базе обнаружены посторонние таблицы. Используйте собственную учебную базу.',1;

    -- Книги
    IF OBJECT_ID(N'[dbo].[Книги]') IS NULL
    BEGIN
        CREATE TABLE [dbo].[Книги] (
            [id] INT IDENTITY(1,1) NOT NULL,
            [title] NVARCHAR(200) NOT NULL,
            [author] NVARCHAR(200) NOT NULL,
            [deposit] DECIMAL(12,2) NOT NULL,
            [rental_cost] DECIMAL(12,2) NOT NULL,
            [genre] NVARCHAR(100) NOT NULL,
            CONSTRAINT [PK_books] PRIMARY KEY ([id]),
            CONSTRAINT [CK_books_title] CHECK (LEN(LTRIM(RTRIM([title]))) > 0),
            CONSTRAINT [CK_books_author] CHECK (LEN(LTRIM(RTRIM([author]))) > 0),
            CONSTRAINT [CK_books_deposit] CHECK ([deposit] BETWEEN 0 AND 1000000000),
            CONSTRAINT [CK_books_rental_cost] CHECK ([rental_cost] BETWEEN 0.01 AND 1000000000),
            CONSTRAINT [CK_books_genre] CHECK (LEN(LTRIM(RTRIM([genre]))) > 0)
        );
        EXEC sys.sp_addextendedproperty @name=N'PM03_Schema', @value=N'f344cbcccaf33c82543c697621bd59a79a73c5333723ec532a7ad5eeb4e12d7a', @level0type=N'SCHEMA', @level0name=N'dbo', @level1type=N'TABLE', @level1name=N'Книги';
    END
    ELSE
    BEGIN
        IF OBJECT_ID(N'[dbo].[Книги]',N'U') IS NULL THROW 50002,N'Книги: это не таблица.',1;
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
    END;

    -- Читатели
    IF OBJECT_ID(N'[dbo].[Читатели]') IS NULL
    BEGIN
        CREATE TABLE [dbo].[Читатели] (
            [id] INT IDENTITY(1,1) NOT NULL,
            [surname] NVARCHAR(100) NOT NULL,
            [first_name] NVARCHAR(100) NOT NULL,
            [patronymic] NVARCHAR(100) NOT NULL DEFAULT N'',
            [date_birth] DATE NOT NULL,
            [address] NVARCHAR(240) NOT NULL,
            [phone] NVARCHAR(32) NOT NULL,
            CONSTRAINT [PK_readers] PRIMARY KEY ([id]),
            CONSTRAINT [CK_readers_surname] CHECK (LEN(LTRIM(RTRIM([surname]))) > 0),
            CONSTRAINT [CK_readers_first_name] CHECK (LEN(LTRIM(RTRIM([first_name]))) > 0),
            CONSTRAINT [CK_readers_date_birth] CHECK ([date_birth] <= CONVERT(date,GETDATE())),
            CONSTRAINT [CK_readers_address] CHECK (LEN(LTRIM(RTRIM([address]))) > 0),
            CONSTRAINT [CK_readers_phone] CHECK ((LEN(LTRIM(RTRIM([phone]))) > 0) AND (LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE([phone],N'+',N''),N'(',N''),N')',N''),N' ',N''),N'-',N'')) BETWEEN 7 AND 15 AND REPLACE(REPLACE(REPLACE(REPLACE(REPLACE([phone],N'+',N''),N'(',N''),N')',N''),N' ',N''),N'-',N'') COLLATE Latin1_General_100_BIN2 NOT LIKE N'%[^0-9]%' AND CHARINDEX(N'+',SUBSTRING([phone],2,32))=0))
        );
        EXEC sys.sp_addextendedproperty @name=N'PM03_Schema', @value=N'7ce8069edd9652dc03375aaac191921663cf13d45e2938d30783967de2cea1b9', @level0type=N'SCHEMA', @level0name=N'dbo', @level1type=N'TABLE', @level1name=N'Читатели';
    END
    ELSE
    BEGIN
        IF OBJECT_ID(N'[dbo].[Читатели]',N'U') IS NULL THROW 50002,N'Читатели: это не таблица.',1;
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
    END;

    -- Выданные книги
    IF OBJECT_ID(N'[dbo].[Выданные книги]') IS NULL
    BEGIN
        CREATE TABLE [dbo].[Выданные книги] (
            [id] INT IDENTITY(1,1) NOT NULL,
            [book_id] INT NOT NULL,
            [reader_id] INT NOT NULL,
            [issue_date] DATE NOT NULL,
            [return_date] DATE NOT NULL,
            CONSTRAINT [PK_loans] PRIMARY KEY ([id]),
            CONSTRAINT [CK_loans_book_id] CHECK ([book_id] >= 1),
            CONSTRAINT [FK_loans_book_id] FOREIGN KEY ([book_id]) REFERENCES [dbo].[Книги] ([id]) ON DELETE NO ACTION ON UPDATE NO ACTION,
            CONSTRAINT [CK_loans_reader_id] CHECK ([reader_id] >= 1),
            CONSTRAINT [FK_loans_reader_id] FOREIGN KEY ([reader_id]) REFERENCES [dbo].[Читатели] ([id]) ON DELETE NO ACTION ON UPDATE NO ACTION,
            CONSTRAINT [CK_loans_return_order] CHECK ([return_date] >= [issue_date])
        );
        CREATE INDEX [IX_loans_book_id] ON [dbo].[Выданные книги] ([book_id]);
        CREATE INDEX [IX_loans_reader_id] ON [dbo].[Выданные книги] ([reader_id]);
        EXEC sys.sp_addextendedproperty @name=N'PM03_Schema', @value=N'1f185e00a201859a13061eddc4ab3176e7aeb823db43f940ab839ef524b057a4', @level0type=N'SCHEMA', @level0name=N'dbo', @level1type=N'TABLE', @level1name=N'Выданные книги';
    END
    ELSE
    BEGIN
        IF OBJECT_ID(N'[dbo].[Выданные книги]',N'U') IS NULL THROW 50002,N'Выданные книги: это не таблица.',1;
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
    END;
    COMMIT;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    THROW;
END CATCH;
PRINT N'Все три учебные таблицы готовы.';
GO
