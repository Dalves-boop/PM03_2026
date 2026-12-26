using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Bilet28.Api;

[ApiController]
[Route("api")]
[Produces("application/json")]
public sealed class ReferenceController(TicketDatabase source) : ControllerBase
{
    [HttpGet("health")]
    [ProducesResponseType<ReadyDto>(200)]
    [ProducesResponseType<ErrorDto>(503)]
    public async Task<ActionResult<ReadyDto>> Health(CancellationToken ct)
    {
        await source.OpenAsync(ct);
        return new ReadyDto("ok", 28, "jobs");
    }

    // Справочники для этой предметной области: routes, drivers.
    [HttpGet("lookups/{name}")]
    [EndpointDescription("Доступные справочники: routes, drivers.")]
    [ProducesResponseType<List<LookupDto>>(200)]
    [ProducesResponseType<ErrorDto>(404)]
    [ProducesResponseType<ErrorDto>(503)]
    public async Task<ActionResult<List<LookupDto>>> Lookup(string name, CancellationToken ct)
    {
        if (name is not ("routes" or "drivers"))
            throw new ApiFault(404, "Справочник не найден.");
        var db = await source.OpenAsync(ct);
        IQueryable<LookupDto> query = name switch
        {
            "routes" => db.Set<FreightRoute>().AsNoTracking().OrderBy(x => x.Id)
                .Select(x => new LookupDto(x.Id, x.Name)),
            "drivers" => db.Set<Driver>().AsNoTracking().OrderBy(x => x.Id)
                .Select(x => new LookupDto(x.Id, (x.Surname + " " + x.FirstName + " " + x.Patronymic).Trim())),
            _ => throw new ApiFault(404, "Справочник не найден.")
        };
        return await query.ToListAsync(ct);
    }
}
