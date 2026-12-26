using System.ComponentModel.DataAnnotations;
using Microsoft.EntityFrameworkCore;

namespace Bilet05.Api;

public sealed class SubscriberInput : RecordInput<Subscriber>
{
    // ФИО абонента
    [Required(ErrorMessage = "Поле ФИО абонента: обязательно.")]
    [StringLength(200, ErrorMessage = "Поле ФИО абонента: превышена допустимая длина.")]
    public string? FullName { get; set; }

    // Номер телефона
    [Required(ErrorMessage = "Поле Номер телефона: обязательно.")]
    [StringLength(32, ErrorMessage = "Поле Номер телефона: превышена допустимая длина.")]
    public string? Phone { get; set; }

    // ИНН
    [Required(ErrorMessage = "Поле ИНН: обязательно.")]
    [StringLength(12, ErrorMessage = "Поле ИНН: превышена допустимая длина.")]
    public string? Inn { get; set; }

    // Адрес
    [Required(ErrorMessage = "Поле Адрес: обязательно.")]
    [StringLength(240, ErrorMessage = "Поле Адрес: превышена допустимая длина.")]
    public string? Address { get; set; }

    // Расчётный счёт (если применимо)
    [StringLength(20, ErrorMessage = "Поле Расчётный счёт (если применимо): превышена допустимая длина.")]
    public string? BankAccount { get; set; }

    public override void Apply(Subscriber row)
    {
        row.FullName = Rules.Text(FullName, "full_name", 200);
        row.Phone = Rules.Phone(Phone);
        row.Inn = Rules.Inn(Inn);
        row.Address = Rules.Text(Address, "address", 240);
        row.BankAccount = Rules.Bank(BankAccount);
    }
}

public sealed record SubscriberView(
    int Id, string FullName, string Phone, string Inn, string Address, string BankAccount)
{
    public static SubscriberView From(Subscriber row) => new(
        row.Id, row.FullName, row.Phone, row.Inn, row.Address, row.BankAccount);
}
