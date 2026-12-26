using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;

namespace Bilet21.Api;

// Не позволяет перепутать базы даже у двух билетов с одинаковыми таблицами.
public sealed class TicketDatabase(RentalContext db)
{
    public const string Unavailable = "База билета 21 недоступна. Сверьте Server в Api/appsettings.json с рабочим подключением SSMS. Проверьте Database, доступ Windows и подготовку русской базы этого билета.";
    private static readonly Dictionary<string, string> Tables = new()
    {
        ["Автомобили"] = "5a926af2a8630dccc9732bc27adf2401708cb6311bb2a7c1468a124bfd10575b",
        ["Клиенты"] = "58370ff958e5e3aaf98c4803c81c909edfddcc0a2f37a8980c411137024b70a8",
        ["Выданные автомобили"] = "7938900cb2b2388a268670ed0f71ad9b12f74f48e4ba6102181215cd86ef26a9",
    };

    public static string Connection(IConfiguration config)
    {
        var text = config.GetConnectionString("DefaultConnection");
        try
        {
            var cs = new SqlConnectionStringBuilder(text ?? "");
            if (!cs.IntegratedSecurity || string.IsNullOrWhiteSpace(cs.DataSource) ||
                string.IsNullOrWhiteSpace(cs.InitialCatalog) || cs.UserID.Length != 0 ||
                cs.Password.Length != 0 || cs.AttachDBFilename.Length != 0)
                throw new ApiFault(503, Unavailable);
            return cs.ConnectionString;
        }
        catch (ArgumentException) { throw new ApiFault(503, Unavailable); }
    }

    // Проверка маркеров, затем операция EF на том же открытом соединении.
    public async Task<RentalContext> OpenAsync(CancellationToken ct)
    {
        await db.Database.OpenConnectionAsync(ct);
        using var cmd = db.Database.GetDbConnection().CreateCommand();
        cmd.CommandText = """
            SELECT DB_NAME(), CONVERT(nvarchar(100),value)
              FROM sys.extended_properties WHERE class=0 AND name=N'PM03_Ticket';
            SELECT t.name, CONVERT(nvarchar(100),ep.value)
              FROM sys.tables t JOIN sys.extended_properties ep
                ON ep.class=1 AND ep.major_id=t.object_id AND ep.minor_id=0
              WHERE SCHEMA_NAME(t.schema_id)=N'dbo' AND ep.name=N'PM03_Schema';
            """;
        cmd.CommandTimeout = 8;
        using var reader = await cmd.ExecuteReaderAsync(ct);
        var expectedCatalog = new SqlConnectionStringBuilder(db.Database.GetDbConnection().ConnectionString).InitialCatalog;
        if (!await reader.ReadAsync(ct) || reader.IsDBNull(0) || reader.IsDBNull(1) ||
            !string.Equals(reader.GetString(0), expectedCatalog, StringComparison.OrdinalIgnoreCase) ||
            reader.GetString(1) != "PM03_CSharp_2026_21_RU")
            throw new ApiFault(503, Unavailable);
        if (!await reader.NextResultAsync(ct)) throw new ApiFault(503, Unavailable);
        int matched = 0;
        while (await reader.ReadAsync(ct))
        {
            if (reader.IsDBNull(0) || reader.IsDBNull(1) || !Tables.TryGetValue(reader.GetString(0), out var value) ||
                value != reader.GetString(1)) throw new ApiFault(503, Unavailable);
            matched++;
        }
        if (matched != Tables.Count) throw new ApiFault(503, Unavailable);
        return db;
    }
}
