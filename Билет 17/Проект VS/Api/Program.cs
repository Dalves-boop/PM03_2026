using System.Net;
using System.Text.Json;
using System.Text.Json.Serialization;
using Bilet17.Api;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.OpenApi;

var builder = WebApplication.CreateBuilder(args);
builder.WebHost.ConfigureKestrel(server =>
{
    server.Listen(IPAddress.Loopback, 19017);
    server.Limits.MaxRequestBodySize = 2 * 1024 * 1024;
});
// Только один контекст и одно подключение для этого решения.
builder.Services.AddDbContext<FreightContext>(options =>
    options.UseSqlServer(TicketDatabase.Connection(builder.Configuration), sql => sql.CommandTimeout(8)));
builder.Services.AddScoped<TicketDatabase>();
builder.Services.AddControllers().AddJsonOptions(options =>
{
    var json = options.JsonSerializerOptions;
    json.PropertyNamingPolicy = JsonNamingPolicy.SnakeCaseLower;
    json.PropertyNameCaseInsensitive = false;
    json.NumberHandling = JsonNumberHandling.Strict;
    json.UnmappedMemberHandling = JsonUnmappedMemberHandling.Disallow;
    json.AllowDuplicateProperties = false;
    json.Converters.Add(new ExactDecimalConverter());
});
builder.Services.Configure<ApiBehaviorOptions>(options =>
    options.InvalidModelStateResponseFactory = ApiErrors.InvalidModel);
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(options =>
{
    options.SwaggerDoc("v1", new OpenApiInfo
    {
        Title = "Билет 17: Работа водителей",
        Version = "v1",
        Description = "Откройте метод и нажмите Try it out. Для полей со ссылками возьмите id в справочнике. POST, PUT и DELETE изменяют данные базы этого билета."
    });
    options.SchemaFilter<InputExample>();
});

var app = builder.Build();
app.UseMiddleware<ApiErrors>();
app.UseSwagger();
app.UseSwaggerUI(options =>
{
    options.SwaggerEndpoint("/swagger/v1/swagger.json", "Билет 17");
    options.DocumentTitle = "Билет 17 | Swagger";
});
app.MapGet("/", () => Results.Redirect("/swagger")).ExcludeFromDescription();
app.MapControllers();
app.MapFallback(() => Results.NotFound(new ErrorDto("Маршрут не найден."))).ExcludeFromDescription();
app.Run();
