using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;

namespace Bilet19.Api;

// Не позволяет перепутать базы даже у двух билетов с одинаковыми таблицами.
public sealed class TicketDatabase(TravelContext db)
{
    public const string Unavailable = "База билета 19 недоступна. Сверьте Server в Api/appsettings.json с рабочим подключением SSMS. Проверьте Database, доступ Windows и подготовку русской базы этого билета.";
    private static readonly Dictionary<string, string> Tables = new()
    {
        ["Маршруты"] = "186d58f5dc552925a3eb5f350d459d7b99a27003954ec5046c61d92d7f725bf9",
        ["Клиенты"] = "99f9e3370d95eb306677afc516718bcdbb86d0a8a5c029f9ce7ff5483ee287ef",
        ["Путёвки"] = "0a47f6ec7cfeb92448065c5c489e7a03b9f4e0f00e1bdc048d6d46b671c7f830",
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
    public async Task<TravelContext> OpenAsync(CancellationToken ct)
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
            reader.GetString(1) != "PM03_CSharp_2026_19_RU")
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
