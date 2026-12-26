using System.ComponentModel.DataAnnotations;
using Microsoft.EntityFrameworkCore;

namespace Bilet22.Api;

public sealed class RentalClientInput : RecordInput<RentalClient>
{
    // Фамилия
    [Required(ErrorMessage = "Поле Фамилия: обязательно.")]
    [StringLength(100, ErrorMessage = "Поле Фамилия: превышена допустимая длина.")]
    public string? Surname { get; set; }

    // Имя
    [Required(ErrorMessage = "Поле Имя: обязательно.")]
    [StringLength(100, ErrorMessage = "Поле Имя: превышена допустимая длина.")]
    public string? FirstName { get; set; }

    // Отчество
    [StringLength(100, ErrorMessage = "Поле Отчество: превышена допустимая длина.")]
    public string? Patronymic { get; set; }

    // Адрес
    [Required(ErrorMessage = "Поле Адрес: обязательно.")]
    [StringLength(240, ErrorMessage = "Поле Адрес: превышена допустимая длина.")]
    public string? Address { get; set; }

    // Номер телефона
    [Required(ErrorMessage = "Поле Номер телефона: обязательно.")]
    [StringLength(32, ErrorMessage = "Поле Номер телефона: превышена допустимая длина.")]
    public string? Phone { get; set; }

    // Фото (учебный рисунок BMP)
    public string? Photo { get; set; }

    public override void Apply(RentalClient row)
    {
        row.Surname = Rules.Text(Surname, "surname", 100);
        row.FirstName = Rules.Text(FirstName, "first_name", 100);
        row.Patronymic = Rules.Text(Patronymic, "patronymic", 100, optional: true);
        row.Address = Rules.Text(Address, "address", 240);
        row.Phone = Rules.Phone(Phone);
        row.Photo = Rules.Photo(Photo);
    }
}

public sealed record RentalClientView(
    int Id, string Surname, string FirstName, string Patronymic, string Address, string Phone, byte[] Photo)
{
    public static RentalClientView From(RentalClient row) => new(
        row.Id, row.Surname, row.FirstName, row.Patronymic, row.Address, row.Phone, row.Photo);
}
