using System.Text.Json.Nodes;
using Microsoft.OpenApi;
using Swashbuckle.AspNetCore.SwaggerGen;

namespace Bilet22.Api;

public sealed class InputExample : ISchemaFilter
{
    public void Apply(IOpenApiSchema schema, SchemaFilterContext context)
    {
        if (context.Type == typeof(RentalClientInput) && schema is OpenApiSchema target)
            target.Example = JsonNode.Parse("""{"surname":"Примерова","first_name":"Инна","patronymic":"Петровна","address":"Учебный город, ул. Сценарная, д. 17","phone":"+1 202 555 0198","photo":""}""");
    }
}
