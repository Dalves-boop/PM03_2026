using System.ComponentModel.DataAnnotations;
using Microsoft.EntityFrameworkCore;

namespace Bilet01.Api;

public sealed class CarInput : RecordInput<Car>
{
    // Марка
    [Required(ErrorMessage = "Поле Марка: обязательно.")]
    [StringLength(100, ErrorMessage = "Поле Марка: превышена допустимая длина.")]
    public string? Brand { get; set; }

    // Полная стоимость, руб.
    [Required(ErrorMessage = "Поле Полная стоимость, руб.: обязательно.")]
    [Range(typeof(decimal), "0.01", "1000000000", ParseLimitsInInvariantCulture = true, ErrorMessage = "Поле Полная стоимость, руб.: значение вне диапазона.")]
    public decimal? Cost { get; set; }

    // Стоимость проката, руб.
    [Required(ErrorMessage = "Поле Стоимость проката, руб.: обязательно.")]
    [Range(typeof(decimal), "0.01", "1000000000", ParseLimitsInInvariantCulture = true, ErrorMessage = "Поле Стоимость проката, руб.: значение вне диапазона.")]
    public decimal? RentalCost { get; set; }

    // Тип
    [Required(ErrorMessage = "Поле Тип: обязательно.")]
    [StringLength(80, ErrorMessage = "Поле Тип: превышена допустимая длина.")]
    public string? Type { get; set; }

    // Фото (учебный рисунок BMP)
    public string? Photo { get; set; }

    public override void Apply(Car row)
    {
        row.Brand = Rules.Text(Brand, "brand", 100);
        row.Cost = Rules.Amount(Cost, "cost", 0.01m, 1000000000m);
        row.RentalCost = Rules.Amount(RentalCost, "rental_cost", 0.01m, 1000000000m);
        row.Type = Rules.Text(Type, "type", 80);
        row.Photo = Rules.Photo(Photo);
    }
}

public sealed record CarView(
    int Id, string Brand, decimal Cost, decimal RentalCost, string Type, byte[] Photo)
{
    public static CarView From(Car row) => new(
        row.Id, row.Brand, row.Cost, row.RentalCost, row.Type, row.Photo);
}
