using System.Text.Json.Nodes;
using Microsoft.OpenApi;
using Swashbuckle.AspNetCore.SwaggerGen;

namespace Bilet13.Api;

public sealed class InputExample : ISchemaFilter
{
    public void Apply(IOpenApiSchema schema, SchemaFilterContext context)
    {
        if (context.Type == typeof(BookInput) && schema is OpenApiSchema target)
            target.Example = JsonNode.Parse("""{"title":"Тетрадь примеров","author":"И. Примерова","deposit":1020.55,"rental_cost":41.25,"genre":"Учебная литература"}""");
    }
}
