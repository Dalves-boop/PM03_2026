using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;

namespace Bilet06.Api;

// Не позволяет перепутать базы даже у двух билетов с одинаковыми таблицами.
public sealed class TicketDatabase(PhoneContext db)
{
    public const string Unavailable = "База билета 06 недоступна. Сверьте Server в Api/appsettings.json с рабочим подключением SSMS. Проверьте Database, доступ Windows и подготовку русской базы этого билета.";
    private static readonly Dictionary<string, string> Tables = new()
    {
        ["Абоненты"] = "728cd4e17f6ceb8038c4ba02436c308403f695b24bca396685c23ec8721b0053",
        ["Города"] = "e79e6c94e491daab2bd2e88100b31af93386fe3de2c74779141e976ff6f16c9d",
        ["Переговоры"] = "3f6e731bd3b6888f309b2e7fd1b1ee88772a825e83cfc90fccc55b1db009c56c",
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
    public async Task<PhoneContext> OpenAsync(CancellationToken ct)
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
            reader.GetString(1) != "PM03_CSharp_2026_06_RU")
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
