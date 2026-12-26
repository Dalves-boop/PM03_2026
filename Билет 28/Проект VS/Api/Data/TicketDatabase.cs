using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;

namespace Bilet28.Api;

// Не позволяет перепутать базы даже у двух билетов с одинаковыми таблицами.
public sealed class TicketDatabase(FreightContext db)
{
    public const string Unavailable = "База билета 28 недоступна. Сверьте Server в Api/appsettings.json с рабочим подключением SSMS. Проверьте Database, доступ Windows и подготовку русской базы этого билета.";
    private static readonly Dictionary<string, string> Tables = new()
    {
        ["Маршруты"] = "2037176837293ebbf3f7db62c1b716b926fcc55409cdebc53740286f6a7c9bb6",
        ["Водители"] = "1c06095cc289f5fd0be215cf7f477b029fcf635b0e2f815434654f03dee00f98",
        ["Проделанная работа"] = "836b4065d1c9f733852da0c1b082250dece20c07b1d71128729b00b9a70f7cbc",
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
    public async Task<FreightContext> OpenAsync(CancellationToken ct)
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
            reader.GetString(1) != "PM03_CSharp_2026_28_RU")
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
