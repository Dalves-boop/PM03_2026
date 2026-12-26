-- Билет 23. Создание только собственной учебной базы PM03_Bilet_23.
-- В SSMS подключитесь к своей локальной учебной инстанции. Не выбирайте рабочую базу организации.
USE [master];
GO
SET NOCOUNT ON;
IF DB_ID(N'PM03_Bilet_23') IS NULL
BEGIN
    BEGIN TRY
        EXEC(N'CREATE DATABASE [PM03_Bilet_23];');
        EXEC(N'USE [PM03_Bilet_23]; EXEC sys.sp_addextendedproperty @name=N''PM03_Ticket'', @value=N''PM03_CSharp_2026_23_RU'';');
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;
EXEC(N'USE [PM03_Bilet_23]; IF NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N''PM03_Ticket'' AND CONVERT(nvarchar(40),value)=N''PM03_CSharp_2026_23_RU'') THROW 50001,N''База с таким именем уже существует, но не относится к этому билету.'',1;');
PRINT N'Готова учебная база PM03_Bilet_23.';
GO
