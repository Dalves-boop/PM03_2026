using System.Text.Json;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;

namespace Bilet29.Api;

public sealed record ErrorDto(string Error, string? Field = null);
public sealed record DeletedDto(int Id, bool Deleted);
public sealed record LookupDto(int Id, string Name);
public sealed record ReadyDto(string Status, int Ticket, string Table);
public sealed class ApiFault(int status, string message, string? field = null) : Exception(message)
{
    public int Status { get; } = status;
    public string? Field { get; } = field;
}

public sealed class ApiErrors(RequestDelegate next)
{
    public static IActionResult InvalidModel(ActionContext context)
    {
        // Собственный ответ не показывает клиенту текст исключения JSON или SQL.
        var failure = context.ModelState.Where(x => x.Value?.Errors.Count > 0)
            .OrderBy(x => x.Key == "input" || x.Key.Length == 0 ? 1 : 0).FirstOrDefault();
        var raw = (failure.Key ?? "").Split('.').Last().TrimStart('$');
        string? field = raw.Length > 0 && raw != "input" ? JsonNamingPolicy.SnakeCaseLower.ConvertName(raw) : null;
        var explicitMessage = failure.Value?.Errors.FirstOrDefault()?.ErrorMessage;
        var message = explicitMessage is not null && explicitMessage.StartsWith("Поле ", StringComparison.Ordinal)
            ? explicitMessage : field == null ? "Проверьте состав и типы полей JSON." : $"Поле {field}: неверное или отсутствующее значение.";
        return new BadRequestObjectResult(new ErrorDto(message, field));
    }

    public async Task InvokeAsync(HttpContext context)
    {
        try { await next(context); }
        catch (OperationCanceledException) when (context.RequestAborted.IsCancellationRequested) { }
        catch (Exception e) when (!context.Response.HasStarted)
        {
            (int code, string message, string? field) = e switch
            {
                ApiFault f => (f.Status, f.Message, f.Field),
                DbUpdateConcurrencyException => (404, "Запись больше не существует.", null),
                // EF может обернуть ошибку SQL (например, недоступный каталог).
                // Другие InvalidOperationException остаются внутренними ошибками.
                InvalidOperationException { InnerException: SqlException s } => FromSql(s),
                DbUpdateException { InnerException: SqlException s } => FromSql(s),
                DbUpdateException { InnerException: InvalidOperationException { InnerException: SqlException s } } => FromSql(s),
                SqlException s => FromSql(s),
                BadHttpRequestException h => (h.StatusCode, "Не удалось прочитать HTTP-запрос.", null),
                JsonException => (400, "Некорректный JSON.", null),
                _ => (500, "Не удалось выполнить запрос.", null)
            };
            context.Response.Clear();
            context.Response.StatusCode = code;
            await context.Response.WriteAsJsonAsync(new ErrorDto(message, field), context.RequestAborted);
        }
    }

    private static (int, string, string?) FromSql(SqlException error) => error.Number switch
    {
        2601 or 2627 => (409, "Запись с таким уникальным значением уже существует.", null),
        547 when error.Message.Contains("FK_", StringComparison.OrdinalIgnoreCase) =>
            (409, "Связанная запись не найдена или используется другой записью.", null),
        547 or 515 or 2628 or 8152 or 8115 => (400, "Значение нарушает ограничение поля.", null),
        _ => (503, TicketDatabase.Unavailable, null)
    };
}
