using System.Text.Json.Nodes;
using Microsoft.OpenApi;
using Swashbuckle.AspNetCore.SwaggerGen;

namespace Bilet11.Api;

public sealed class InputExample : ISchemaFilter
{
    public void Apply(IOpenApiSchema schema, SchemaFilterContext context)
    {
        if (context.Type == typeof(CarInput) && schema is OpenApiSchema target)
            target.Example = JsonNode.Parse("""{"brand":"Маяк Тест","cost":945320.75,"rental_cost":3270.55,"type":"Седан","photo":""}""");
    }
}
