using System.ComponentModel.DataAnnotations;
using Microsoft.EntityFrameworkCore;

namespace Bilet13.Api;

public sealed class BookInput : RecordInput<Book>
{
    // Название
    [Required(ErrorMessage = "Поле Название: обязательно.")]
    [StringLength(200, ErrorMessage = "Поле Название: превышена допустимая длина.")]
    public string? Title { get; set; }

    // Автор
    [Required(ErrorMessage = "Поле Автор: обязательно.")]
    [StringLength(200, ErrorMessage = "Поле Автор: превышена допустимая длина.")]
    public string? Author { get; set; }

    // Залоговая стоимость, руб.
    [Required(ErrorMessage = "Поле Залоговая стоимость, руб.: обязательно.")]
    [Range(typeof(decimal), "0", "1000000000", ParseLimitsInInvariantCulture = true, ErrorMessage = "Поле Залоговая стоимость, руб.: значение вне диапазона.")]
    public decimal? Deposit { get; set; }

    // Стоимость проката, руб.
    [Required(ErrorMessage = "Поле Стоимость проката, руб.: обязательно.")]
    [Range(typeof(decimal), "0.01", "1000000000", ParseLimitsInInvariantCulture = true, ErrorMessage = "Поле Стоимость проката, руб.: значение вне диапазона.")]
    public decimal? RentalCost { get; set; }

    // Жанр
    [Required(ErrorMessage = "Поле Жанр: обязательно.")]
    [StringLength(100, ErrorMessage = "Поле Жанр: превышена допустимая длина.")]
    public string? Genre { get; set; }

    public override void Apply(Book row)
    {
        row.Title = Rules.Text(Title, "title", 200);
        row.Author = Rules.Text(Author, "author", 200);
        row.Deposit = Rules.Amount(Deposit, "deposit", 0m, 1000000000m);
        row.RentalCost = Rules.Amount(RentalCost, "rental_cost", 0.01m, 1000000000m);
        row.Genre = Rules.Text(Genre, "genre", 100);
    }
}

public sealed record BookView(
    int Id, string Title, string Author, decimal Deposit, decimal RentalCost, string Genre)
{
    public static BookView From(Book row) => new(
        row.Id, row.Title, row.Author, row.Deposit, row.RentalCost, row.Genre);
}
