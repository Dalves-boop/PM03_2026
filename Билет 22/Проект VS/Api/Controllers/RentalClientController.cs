using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Bilet22.Api;

[ApiController]
[Route("api/rental-clients")]
[Produces("application/json")]
[ProducesResponseType<ErrorDto>(400)]
[ProducesResponseType<ErrorDto>(404)]
[ProducesResponseType<ErrorDto>(409)]
[ProducesResponseType<ErrorDto>(503)]
public sealed class RentalClientController(TicketDatabase ticketDb) : ControllerBase
{
    [HttpGet]
    [ProducesResponseType<List<RentalClientView>>(200)]
    public async Task<ActionResult<List<RentalClientView>>> List(CancellationToken ct)
    {
        var db = await ticketDb.OpenAsync(ct);
        var rows = await db.Set<RentalClient>().AsNoTracking().OrderBy(x => x.Id).ToListAsync(ct);
        return rows.Select(RentalClientView.From).ToList();
    }

    [HttpGet("{id:int}")]
    [ProducesResponseType<RentalClientView>(200)]
    public async Task<ActionResult<RentalClientView>> One(int id, CancellationToken ct)
    {
        CheckId(id);
        var db = await ticketDb.OpenAsync(ct);
        var row = await db.Set<RentalClient>().AsNoTracking().SingleOrDefaultAsync(x => x.Id == id, ct);
        if (row is null) throw NotFoundRow();
        return Ok(RentalClientView.From(row));
    }

    [HttpPost]
    [ProducesResponseType<RentalClientView>(201)]
    public async Task<ActionResult<RentalClientView>> Create([FromBody] RentalClientInput input, CancellationToken ct)
    {
        if (input.Id is not null) throw new ApiFault(400, "При создании id назначает сервер.", "id");
        var row = new RentalClient();
        input.Apply(row);
        var db = await ticketDb.OpenAsync(ct);
        await input.CheckReferences(db, row, ct);
        db.Set<RentalClient>().Add(row);
        await db.SaveChangesAsync(ct);
        return Created($"/api/rental-clients/{row.Id}", RentalClientView.From(row));
    }

    [HttpPut("{id:int}")]
    [ProducesResponseType<RentalClientView>(200)]
    public async Task<ActionResult<RentalClientView>> Update(int id, [FromBody] RentalClientInput input, CancellationToken ct)
    {
        CheckId(id);
        if (input.Id.HasValue && input.Id != id) throw new ApiFault(400, "id в запросе должен совпадать с адресом.", "id");
        var values = new RentalClient { Id = id };
        input.Apply(values);
        var db = await ticketDb.OpenAsync(ct);
        var found = await db.Set<RentalClient>().SingleOrDefaultAsync(x => x.Id == id, ct);
        if (found is null) throw NotFoundRow();
        await input.CheckReferences(db, values, ct);
        db.Entry(found).CurrentValues.SetValues(values);
        await db.SaveChangesAsync(ct);
        return Ok(RentalClientView.From(found));
    }

    [HttpDelete("{id:int}")]
    [ProducesResponseType<DeletedDto>(200)]
    public async Task<ActionResult<DeletedDto>> Remove(int id, CancellationToken ct)
    {
        CheckId(id);
        var db = await ticketDb.OpenAsync(ct);
        var row = await db.Set<RentalClient>().SingleOrDefaultAsync(x => x.Id == id, ct);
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
