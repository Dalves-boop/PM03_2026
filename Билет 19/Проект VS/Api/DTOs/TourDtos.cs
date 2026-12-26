using System.ComponentModel.DataAnnotations;
using Microsoft.EntityFrameworkCore;

namespace Bilet19.Api;

public sealed class TourInput : RecordInput<Tour>
{
    // Маршрут
    [Required(ErrorMessage = "Поле Маршрут: обязательно.")]
    [Range(1, int.MaxValue, ErrorMessage = "Поле Маршрут: требуется положительное число.")]
    public int? RouteId { get; set; }

    // Клиент
    [Required(ErrorMessage = "Поле Клиент: обязательно.")]
    [Range(1, int.MaxValue, ErrorMessage = "Поле Клиент: требуется положительное число.")]
    public int? ClientId { get; set; }

    // Дата отправления
    [Required(ErrorMessage = "Поле Дата отправления: обязательно.")]
    public DateOnly? DepartureDate { get; set; }

    // Количество путёвок
    [Required(ErrorMessage = "Поле Количество путёвок: обязательно.")]
    [Range(1, int.MaxValue, ErrorMessage = "Поле Количество путёвок: требуется положительное число.")]
    public int? Quantity { get; set; }

    // Скидка, %
    [Required(ErrorMessage = "Поле Скидка, %: обязательно.")]
    [Range(typeof(decimal), "0", "100", ParseLimitsInInvariantCulture = true, ErrorMessage = "Поле Скидка, %: значение вне диапазона.")]
    public decimal? Discount { get; set; }

    public override void Apply(Tour row)
    {
        row.RouteId = Rules.Positive(RouteId, "route_id");
        row.ClientId = Rules.Positive(ClientId, "client_id");
        row.DepartureDate = Rules.Day(DepartureDate, "departure_date");
        row.Quantity = Rules.Positive(Quantity, "quantity");
        row.Discount = Rules.Amount(Discount, "discount", 0m, 100m);
    }

    public override async Task CheckReferences(DbContext db, Tour row, CancellationToken ct)
    {
        await RequireRow<TravelRoute>(db, row.RouteId, "route_id", ct);
        await RequireRow<TravelClient>(db, row.ClientId, "client_id", ct);
    }
}

public sealed record TourView(
    int Id, int RouteId, int ClientId, DateOnly DepartureDate, int Quantity, decimal Discount)
{
    public static TourView From(Tour row) => new(
        row.Id, row.RouteId, row.ClientId, row.DepartureDate, row.Quantity, row.Discount);
}
