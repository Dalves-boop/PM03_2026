using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Bilet13.Api;

[ApiController]
[Route("api/books")]
[Produces("application/json")]
[ProducesResponseType<ErrorDto>(400)]
[ProducesResponseType<ErrorDto>(404)]
[ProducesResponseType<ErrorDto>(409)]
[ProducesResponseType<ErrorDto>(503)]
public sealed class BookController(TicketDatabase ticketDb) : ControllerBase
{
    [HttpGet]
    [ProducesResponseType<List<BookView>>(200)]
    public async Task<ActionResult<List<BookView>>> List(CancellationToken ct)
    {
        var db = await ticketDb.OpenAsync(ct);
        var rows = await db.Set<Book>().AsNoTracking().OrderBy(x => x.Id).ToListAsync(ct);
        return rows.Select(BookView.From).ToList();
    }

    [HttpGet("{id:int}")]
    [ProducesResponseType<BookView>(200)]
    public async Task<ActionResult<BookView>> One(int id, CancellationToken ct)
    {
        CheckId(id);
        var db = await ticketDb.OpenAsync(ct);
        var row = await db.Set<Book>().AsNoTracking().SingleOrDefaultAsync(x => x.Id == id, ct);
        if (row is null) throw NotFoundRow();
        return Ok(BookView.From(row));
    }

    [HttpPost]
    [ProducesResponseType<BookView>(201)]
    public async Task<ActionResult<BookView>> Create([FromBody] BookInput input, CancellationToken ct)
    {
        if (input.Id is not null) throw new ApiFault(400, "При создании id назначает сервер.", "id");
        var row = new Book();
        input.Apply(row);
        var db = await ticketDb.OpenAsync(ct);
        await input.CheckReferences(db, row, ct);
        db.Set<Book>().Add(row);
        await db.SaveChangesAsync(ct);
        return Created($"/api/books/{row.Id}", BookView.From(row));
    }

    [HttpPut("{id:int}")]
    [ProducesResponseType<BookView>(200)]
    public async Task<ActionResult<BookView>> Update(int id, [FromBody] BookInput input, CancellationToken ct)
    {
        CheckId(id);
        if (input.Id.HasValue && input.Id != id) throw new ApiFault(400, "id в запросе должен совпадать с адресом.", "id");
        var values = new Book { Id = id };
        input.Apply(values);
        var db = await ticketDb.OpenAsync(ct);
        var found = await db.Set<Book>().SingleOrDefaultAsync(x => x.Id == id, ct);
        if (found is null) throw NotFoundRow();
        await input.CheckReferences(db, values, ct);
        db.Entry(found).CurrentValues.SetValues(values);
        await db.SaveChangesAsync(ct);
        return Ok(BookView.From(found));
    }

    [HttpDelete("{id:int}")]
    [ProducesResponseType<DeletedDto>(200)]
    public async Task<ActionResult<DeletedDto>> Remove(int id, CancellationToken ct)
    {
        CheckId(id);
        var db = await ticketDb.OpenAsync(ct);
        var row = await db.Set<Book>().SingleOrDefaultAsync(x => x.Id == id, ct);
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
