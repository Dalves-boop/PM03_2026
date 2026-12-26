using System.ComponentModel.DataAnnotations;
using Microsoft.EntityFrameworkCore;

namespace Bilet29.Api;

public sealed class JobInput : RecordInput<Job>
{
    // Маршрут
    [Required(ErrorMessage = "Поле Маршрут: обязательно.")]
    [Range(1, int.MaxValue, ErrorMessage = "Поле Маршрут: требуется положительное число.")]
    public int? RouteId { get; set; }

    // Водитель
    [Required(ErrorMessage = "Поле Водитель: обязательно.")]
    [Range(1, int.MaxValue, ErrorMessage = "Поле Водитель: требуется положительное число.")]
    public int? DriverId { get; set; }

    // Дата отправки
    [Required(ErrorMessage = "Поле Дата отправки: обязательно.")]
    public DateOnly? DepartureDate { get; set; }

    // Дата возвращения
    [Required(ErrorMessage = "Поле Дата возвращения: обязательно.")]
    public DateOnly? ReturnDate { get; set; }

    // Премия, руб.
    [Required(ErrorMessage = "Поле Премия, руб.: обязательно.")]
    [Range(typeof(decimal), "0", "1000000000", ParseLimitsInInvariantCulture = true, ErrorMessage = "Поле Премия, руб.: значение вне диапазона.")]
    public decimal? Bonus { get; set; }

    public override void Apply(Job row)
    {
        row.RouteId = Rules.Positive(RouteId, "route_id");
        row.DriverId = Rules.Positive(DriverId, "driver_id");
        row.DepartureDate = Rules.Day(DepartureDate, "departure_date");
        row.ReturnDate = Rules.Day(ReturnDate, "return_date");
        row.Bonus = Rules.Amount(Bonus, "bonus", 0m, 1000000000m);
        Rules.CheckReturn(row.DepartureDate, row.ReturnDate);
    }

    public override async Task CheckReferences(DbContext db, Job row, CancellationToken ct)
    {
        await RequireRow<FreightRoute>(db, row.RouteId, "route_id", ct);
        await RequireRow<Driver>(db, row.DriverId, "driver_id", ct);
    }
}

public sealed record JobView(
    int Id, int RouteId, int DriverId, DateOnly DepartureDate, DateOnly ReturnDate, decimal Bonus)
{
    public static JobView From(Job row) => new(
        row.Id, row.RouteId, row.DriverId, row.DepartureDate, row.ReturnDate, row.Bonus);
}
