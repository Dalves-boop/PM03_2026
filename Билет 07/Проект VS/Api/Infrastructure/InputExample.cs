using System.Text.Json.Nodes;
using Microsoft.OpenApi;
using Swashbuckle.AspNetCore.SwaggerGen;

namespace Bilet07.Api;

public sealed class InputExample : ISchemaFilter
{
    public void Apply(IOpenApiSchema schema, SchemaFilterContext context)
    {
        if (context.Type == typeof(JobInput) && schema is OpenApiSchema target)
            target.Example = JsonNode.Parse("""{"route_id":1,"driver_id":2,"departure_date":"2026-04-13","return_date":"2026-04-16","bonus":650.25}""");
    }
}
