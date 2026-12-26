using System.Text.Json.Nodes;
using Microsoft.OpenApi;
using Swashbuckle.AspNetCore.SwaggerGen;

namespace Bilet06.Api;

public sealed class InputExample : ISchemaFilter
{
    public void Apply(IOpenApiSchema schema, SchemaFilterContext context)
    {
        if (context.Type == typeof(PhoneCallInput) && schema is OpenApiSchema target)
            target.Example = JsonNode.Parse("""{"subscriber_id":1,"city_id":2,"date":"2026-03-19","minutes":12,"time_of_day":"night"}""");
    }
}
