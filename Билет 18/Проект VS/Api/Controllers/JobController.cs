using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Bilet18.Api;

[ApiController]
[Route("api/jobs")]
[Produces("application/json")]
[ProducesResponseType<ErrorDto>(400)]
[ProducesResponseType<ErrorDto>(404)]
[ProducesResponseType<ErrorDto>(409)]
[ProducesResponseType<ErrorDto>(503)]
public sealed class JobController(TicketDatabase ticketDb) : ControllerBase
{
    [HttpGet]
    [ProducesResponseType<List<JobView>>(200)]
    public async Task<ActionResult<List<JobView>>> List(CancellationToken ct)
    {
        var db = await ticketDb.OpenAsync(ct);
        var rows = await db.Set<Job>().AsNoTracking().OrderBy(x => x.Id).ToListAsync(ct);
        return rows.Select(JobView.From).ToList();
    }

    [HttpGet("{id:int}")]
    [ProducesResponseType<JobView>(200)]
    public async Task<ActionResult<JobView>> One(int id, CancellationToken ct)
    {
        CheckId(id);
        var db = await ticketDb.OpenAsync(ct);
        var row = await db.Set<Job>().AsNoTracking().SingleOrDefaultAsync(x => x.Id == id, ct);
        if (row is null) throw NotFoundRow();
        return Ok(JobView.From(row));
    }

    [HttpPost]
    [ProducesResponseType<JobView>(201)]
    public async Task<ActionResult<JobView>> Create([FromBody] JobInput input, CancellationToken ct)
    {
        if (input.Id is not null) throw new ApiFault(400, "При создании id назначает сервер.", "id");
        var row = new Job();
        input.Apply(row);
        var db = await ticketDb.OpenAsync(ct);
        await input.CheckReferences(db, row, ct);
        db.Set<Job>().Add(row);
        await db.SaveChangesAsync(ct);
        return Created($"/api/jobs/{row.Id}", JobView.From(row));
    }

    [HttpPut("{id:int}")]
    [ProducesResponseType<JobView>(200)]
    public async Task<ActionResult<JobView>> Update(int id, [FromBody] JobInput input, CancellationToken ct)
    {
        CheckId(id);
        if (input.Id.HasValue && input.Id != id) throw new ApiFault(400, "id в запросе должен совпадать с адресом.", "id");
        var values = new Job { Id = id };
        input.Apply(values);
        var db = await ticketDb.OpenAsync(ct);
        var found = await db.Set<Job>().SingleOrDefaultAsync(x => x.Id == id, ct);
        if (found is null) throw NotFoundRow();
        await input.CheckReferences(db, values, ct);
        db.Entry(found).CurrentValues.SetValues(values);
        await db.SaveChangesAsync(ct);
        return Ok(JobView.From(found));
    }

    [HttpDelete("{id:int}")]
    [ProducesResponseType<DeletedDto>(200)]
    public async Task<ActionResult<DeletedDto>> Remove(int id, CancellationToken ct)
    {
        CheckId(id);
        var db = await ticketDb.OpenAsync(ct);
        var row = await db.Set<Job>().SingleOrDefaultAsync(x => x.Id == id, ct);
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
