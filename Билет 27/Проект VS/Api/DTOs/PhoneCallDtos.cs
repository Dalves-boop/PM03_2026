using System.ComponentModel.DataAnnotations;
using Microsoft.EntityFrameworkCore;

namespace Bilet27.Api;

public sealed class PhoneCallInput : RecordInput<PhoneCall>
{
    // Абонент
    [Required(ErrorMessage = "Поле Абонент: обязательно.")]
    [Range(1, int.MaxValue, ErrorMessage = "Поле Абонент: требуется положительное число.")]
    public int? SubscriberId { get; set; }

    // Город
    [Required(ErrorMessage = "Поле Город: обязательно.")]
    [Range(1, int.MaxValue, ErrorMessage = "Поле Город: требуется положительное число.")]
    public int? CityId { get; set; }

    // Дата переговоров
    [Required(ErrorMessage = "Поле Дата переговоров: обязательно.")]
    public DateOnly? Date { get; set; }

    // Количество минут
    [Required(ErrorMessage = "Поле Количество минут: обязательно.")]
    [Range(1, int.MaxValue, ErrorMessage = "Поле Количество минут: требуется положительное число.")]
    public int? Minutes { get; set; }

    // Время суток
    [Required(ErrorMessage = "Поле Время суток: обязательно.")]
    [StringLength(5, ErrorMessage = "Поле Время суток: превышена допустимая длина.")]
    public string? TimeOfDay { get; set; }

    public override void Apply(PhoneCall row)
    {
        row.SubscriberId = Rules.Positive(SubscriberId, "subscriber_id");
        row.CityId = Rules.Positive(CityId, "city_id");
        row.Date = Rules.Day(Date, "date");
        row.Minutes = Rules.Positive(Minutes, "minutes");
        row.TimeOfDay = Rules.Period(TimeOfDay);
    }

    public override async Task CheckReferences(DbContext db, PhoneCall row, CancellationToken ct)
    {
        await RequireRow<Subscriber>(db, row.SubscriberId, "subscriber_id", ct);
        await RequireRow<City>(db, row.CityId, "city_id", ct);
    }
}

public sealed record PhoneCallView(
    int Id, int SubscriberId, int CityId, DateOnly Date, int Minutes, string TimeOfDay)
{
    public static PhoneCallView From(PhoneCall row) => new(
        row.Id, row.SubscriberId, row.CityId, row.Date, row.Minutes, row.TimeOfDay);
}
