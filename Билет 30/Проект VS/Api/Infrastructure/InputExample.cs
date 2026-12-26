using System.Text.Json.Nodes;
using Microsoft.OpenApi;
using Swashbuckle.AspNetCore.SwaggerGen;

namespace Bilet30.Api;

public sealed class InputExample : ISchemaFilter
{
    public void Apply(IOpenApiSchema schema, SchemaFilterContext context)
    {
        if (context.Type == typeof(TourInput) && schema is OpenApiSchema target)
            target.Example = JsonNode.Parse("""{"route_id":2,"client_id":1,"departure_date":"2026-06-18","quantity":2,"discount":12.5}""");
    }
}
