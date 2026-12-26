using System.Net;
using System.Net.Http;
using System.Net.Sockets;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;

namespace PM03.Client;

// Клиент обращается только к HTTP API; никакой строки подключения к SQL здесь нет.
internal sealed class ApiClient : IDisposable
{
    public const int DefaultPort = 19002;
    private readonly HttpClient http;

    public ApiClient(int port)
    {
        http = new HttpClient(new HttpClientHandler
        {
            UseProxy = false,
            AllowAutoRedirect = false
        })
        {
            BaseAddress = new Uri($"http://127.0.0.1:{port}/api/"),
            Timeout = TimeSpan.FromSeconds(30)
        };
    }

    private async Task<JsonNode> SendAsync(HttpMethod method, string url,
        JsonObject? body, CancellationToken token)
    {
        using var request = new HttpRequestMessage(method, url);
        if (body != null)
            request.Content = new StringContent(body.ToJsonString(), Encoding.UTF8, "application/json");
        using var response = await http.SendAsync(request, token);
        if (response.StatusCode == HttpStatusCode.NoContent &&
            (method == HttpMethod.Put || method == HttpMethod.Delete))
            return new JsonObject();
        var text = await response.Content.ReadAsStringAsync(token);
        JsonNode? json = null;
        try { json = JsonNode.Parse(text); }
        catch (JsonException)
        {
            if (response.IsSuccessStatusCode)
                throw new InvalidDataException("Сервер вернул не JSON.");
        }
        if (!response.IsSuccessStatusCode)
        {
            string reason = json is JsonObject obj && obj["error"] is JsonValue error
                ? error.ToString() : response.StatusCode switch
                {
                    HttpStatusCode.Conflict => "Запись используется или конфликтует с существующей.",
                    HttpStatusCode.NotFound => "Запись не найдена.",
                    HttpStatusCode.ServiceUnavailable => "API не может подключиться к SQL Server.",
                    _ => "Проверьте введённые данные."
                };
            string? field = (json as JsonObject)?["field"]?.ToString();
            throw new ApiResponseException(reason, field);
        }
        return json ?? throw new InvalidDataException("Сервер вернул пустой JSON.");
    }

    public async Task WaitUntilReadyAsync(CancellationToken token)
    {
        // При F5 форма иногда запускается раньше Kestrel. Повторяем только GET
        // и только при ещё не открытом порте. Ответ об ошибке БД показываем сразу.
        var start = System.Diagnostics.Stopwatch.StartNew();
        while (true)
        {
            try
            {
                var health = (await SendAsync(HttpMethod.Get, "health", null, token)).AsObject();
                if (health["ticket"]?.GetValue<int>() != Ticket.Number ||
                    health["status"]?.GetValue<string>() != "ok")
                    throw new InvalidOperationException("На порту отвечает не тот API. Проверьте профиль запуска.");
                return;
            }
            catch (HttpRequestException ex) when (ex.InnerException is SocketException
                { SocketErrorCode: SocketError.ConnectionRefused } && !token.IsCancellationRequested)
            {
                if (start.Elapsed >= TimeSpan.FromSeconds(15))
                    throw new InvalidOperationException("API ещё не запущен. Выберите профиль «API и клиент», нажмите F5 и затем «Обновить».");
                await Task.Delay(350, token);
            }
        }
    }

    public async Task<JsonArray> ListAsync(CancellationToken token) =>
        (await SendAsync(HttpMethod.Get, Ticket.Resource, null, token)).AsArray();

    public async Task<JsonObject> GetAsync(int id, CancellationToken token) =>
        (await SendAsync(HttpMethod.Get, $"{Ticket.Resource}/{id}", null, token)).AsObject();

    public async Task<JsonArray> LookupAsync(string name, CancellationToken token) =>
        (await SendAsync(HttpMethod.Get, $"lookups/{Uri.EscapeDataString(name)}", null, token)).AsArray();

    public async Task<int> SaveAsync(int id, JsonObject body, CancellationToken token)
    {
        var json = (await SendAsync(id == 0 ? HttpMethod.Post : HttpMethod.Put,
            id == 0 ? Ticket.Resource : $"{Ticket.Resource}/{id}", body, token)).AsObject();
        int savedId = json["id"]?.GetValue<int>() ?? id;
        if (savedId <= 0 || (id > 0 && id != savedId))
            throw new InvalidDataException("API не подтвердил номер сохранённой записи. Обновите список.");
        return savedId;
    }

    public async Task DeleteAsync(int id, CancellationToken token)
    {
        await SendAsync(HttpMethod.Delete, $"{Ticket.Resource}/{id}", null, token);
    }

    public void Dispose() => http.Dispose();
}

internal sealed class ApiResponseException(string message, string? field)
    : Exception(message)
{
    public string? Field { get; } = field;
}
