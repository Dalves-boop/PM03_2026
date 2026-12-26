using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Bilet25.Api;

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
        return new ReadyDto("ok", 25, "subscribers");
    }

    // Справочники для этой предметной области: subscribers, cities.
    [HttpGet("lookups/{name}")]
    [EndpointDescription("Доступные справочники: subscribers, cities.")]
    [ProducesResponseType<List<LookupDto>>(200)]
    [ProducesResponseType<ErrorDto>(404)]
    [ProducesResponseType<ErrorDto>(503)]
    public async Task<ActionResult<List<LookupDto>>> Lookup(string name, CancellationToken ct)
    {
        if (name is not ("subscribers" or "cities"))
            throw new ApiFault(404, "Справочник не найден.");
        var db = await source.OpenAsync(ct);
        IQueryable<LookupDto> query = name switch
        {
            "subscribers" => db.Set<Subscriber>().AsNoTracking().OrderBy(x => x.Id)
                .Select(x => new LookupDto(x.Id, x.FullName + " " + x.Phone)),
            "cities" => db.Set<City>().AsNoTracking().OrderBy(x => x.Id)
                .Select(x => new LookupDto(x.Id, x.Name)),
            _ => throw new ApiFault(404, "Справочник не найден.")
        };
        return await query.ToListAsync(ct);
    }
}
