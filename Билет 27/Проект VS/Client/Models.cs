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
    public const int Number = 27;
    public const string Resource = "calls";
    public const int ListFields = 2;
}

public partial class MainForm
{
    private FieldBinding[] TicketFields() => new FieldBinding[]
    {
        new("subscriber_id", "Абонент", FieldKind.Foreign, input_subscriber_id, 0, 0m, false, "subscribers"),
        new("city_id", "Город", FieldKind.Foreign, input_city_id, 0, 0m, false, "cities"),
        new("date", "Дата разговора", FieldKind.Date, input_date, 10, 0m, false, null),
        new("minutes", "Количество минут", FieldKind.Integer, input_minutes, 0, 0m, false, null),
        new("time_of_day", "Время суток", FieldKind.Period, input_time_of_day, 5, 0m, false, null),
    };
}
