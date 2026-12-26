namespace PM03.Client;

internal enum FieldKind { Text, Integer, Amount, Percent, Date, Birth, Phone, Inn, Bank, Foreign, Period, Photo }
internal sealed record FieldBinding(string Key, string Label, FieldKind Kind, Control Control,
    int MaxLength, decimal Minimum, bool Optional, string? Lookup);
internal sealed record ListItem(int Id, string Name)
{
    public override string ToString() => Name;
}
internal static class Ticket
{
    public const int Number = 14;
    public const string Resource = "readers";
    public const int ListFields = 2;
}

public partial class MainForm
{
    private FieldBinding[] TicketFields() => new FieldBinding[]
    {
        new("surname", "Фамилия", FieldKind.Text, input_surname, 100, 0m, false, null),
        new("first_name", "Имя", FieldKind.Text, input_first_name, 100, 0m, false, null),
        new("patronymic", "Отчество (если есть)", FieldKind.Text, input_patronymic, 100, 0m, true, null),
        new("date_birth", "Дата рождения", FieldKind.Birth, input_date_birth, 10, 0m, false, null),
        new("address", "Адрес", FieldKind.Text, input_address, 240, 0m, false, null),
        new("phone", "Телефон", FieldKind.Phone, input_phone, 32, 0m, false, null),
    };
}
