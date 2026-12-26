using System.Text.Json.Nodes;
using Microsoft.OpenApi;
using Swashbuckle.AspNetCore.SwaggerGen;

namespace Bilet15.Api;

public sealed class InputExample : ISchemaFilter
{
    public void Apply(IOpenApiSchema schema, SchemaFilterContext context)
    {
        if (context.Type == typeof(SubscriberInput) && schema is OpenApiSchema target)
            target.Example = JsonNode.Parse("""{"full_name":"Примерова Инна Петровна","phone":"+1 202 555 0198","inn":"0000000198","address":"Учебный город, ул. Сценарная, д. 17","bank_account":""}""");
    }
}
