using Microsoft.EntityFrameworkCore;

namespace Bilet08.Api;

public abstract class RecordInput<TRow> where TRow : class, IRow, new()
{
    // Для PUT можно передать тот же id, что в пути. При POST id назначает SQL Server.
    public int? Id { get; set; }
    public abstract void Apply(TRow row);
    public virtual Task CheckReferences(DbContext db, TRow row, CancellationToken ct) => Task.CompletedTask;

    protected static async Task RequireRow<T>(DbContext db, int id, string field, CancellationToken ct)
        where T : class, IRow
    {
        if (!await db.Set<T>().AsNoTracking().AnyAsync(x => x.Id == id, ct))
            throw new ApiFault(400, $"Поле {field}: выберите существующую запись справочника.", field);
    }
}
