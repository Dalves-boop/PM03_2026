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
    public const int Number = 15;
    public const string Resource = "subscribers";
    public const int ListFields = 1;
}

public partial class MainForm
{
    private FieldBinding[] TicketFields() => new FieldBinding[]
    {
        new("full_name", "ФИО", FieldKind.Text, input_full_name, 200, 0m, false, null),
        new("phone", "Телефон", FieldKind.Phone, input_phone, 32, 0m, false, null),
        new("inn", "ИНН", FieldKind.Inn, input_inn, 12, 0m, false, null),
        new("address", "Адрес", FieldKind.Text, input_address, 240, 0m, false, null),
        new("bank_account", "Расчётный счёт (если есть)", FieldKind.Bank, input_bank_account, 20, 0m, true, null),
    };
}
