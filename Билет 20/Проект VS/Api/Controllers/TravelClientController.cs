using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Bilet20.Api;

[ApiController]
[Route("api/travel-clients")]
[Produces("application/json")]
[ProducesResponseType<ErrorDto>(400)]
[ProducesResponseType<ErrorDto>(404)]
[ProducesResponseType<ErrorDto>(409)]
[ProducesResponseType<ErrorDto>(503)]
public sealed class TravelClientController(TicketDatabase ticketDb) : ControllerBase
{
    [HttpGet]
    [ProducesResponseType<List<TravelClientView>>(200)]
    public async Task<ActionResult<List<TravelClientView>>> List(CancellationToken ct)
    {
        var db = await ticketDb.OpenAsync(ct);
        var rows = await db.Set<TravelClient>().AsNoTracking().OrderBy(x => x.Id).ToListAsync(ct);
        return rows.Select(TravelClientView.From).ToList();
    }

    [HttpGet("{id:int}")]
    [ProducesResponseType<TravelClientView>(200)]
    public async Task<ActionResult<TravelClientView>> One(int id, CancellationToken ct)
    {
        CheckId(id);
        var db = await ticketDb.OpenAsync(ct);
        var row = await db.Set<TravelClient>().AsNoTracking().SingleOrDefaultAsync(x => x.Id == id, ct);
        if (row is null) throw NotFoundRow();
        return Ok(TravelClientView.From(row));
    }

    [HttpPost]
    [ProducesResponseType<TravelClientView>(201)]
    public async Task<ActionResult<TravelClientView>> Create([FromBody] TravelClientInput input, CancellationToken ct)
    {
        if (input.Id is not null) throw new ApiFault(400, "При создании id назначает сервер.", "id");
        var row = new TravelClient();
        input.Apply(row);
        var db = await ticketDb.OpenAsync(ct);
        await input.CheckReferences(db, row, ct);
        db.Set<TravelClient>().Add(row);
        await db.SaveChangesAsync(ct);
        return Created($"/api/travel-clients/{row.Id}", TravelClientView.From(row));
    }

    [HttpPut("{id:int}")]
    [ProducesResponseType<TravelClientView>(200)]
    public async Task<ActionResult<TravelClientView>> Update(int id, [FromBody] TravelClientInput input, CancellationToken ct)
    {
        CheckId(id);
        if (input.Id.HasValue && input.Id != id) throw new ApiFault(400, "id в запросе должен совпадать с адресом.", "id");
        var values = new TravelClient { Id = id };
        input.Apply(values);
        var db = await ticketDb.OpenAsync(ct);
        var found = await db.Set<TravelClient>().SingleOrDefaultAsync(x => x.Id == id, ct);
        if (found is null) throw NotFoundRow();
        await input.CheckReferences(db, values, ct);
        db.Entry(found).CurrentValues.SetValues(values);
        await db.SaveChangesAsync(ct);
        return Ok(TravelClientView.From(found));
    }

    [HttpDelete("{id:int}")]
    [ProducesResponseType<DeletedDto>(200)]
    public async Task<ActionResult<DeletedDto>> Remove(int id, CancellationToken ct)
    {
        CheckId(id);
        var db = await ticketDb.OpenAsync(ct);
        var row = await db.Set<TravelClient>().SingleOrDefaultAsync(x => x.Id == id, ct);
        if (row is null) throw NotFoundRow();
        db.Remove(row);
        await db.SaveChangesAsync(ct);
        return new DeletedDto(id, true);
    }

    private static void CheckId(int id)
    {
        if (id < 1) throw new ApiFault(400, "id должен быть положительным числом.", "id");
    }
    private static ApiFault NotFoundRow() => new(404, "Запись не найдена.");
}
