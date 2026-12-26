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
    public const int Number = 29;
    public const string Resource = "jobs";
    public const int ListFields = 2;
}

public partial class MainForm
{
    private FieldBinding[] TicketFields() => new FieldBinding[]
    {
        new("route_id", "Маршрут", FieldKind.Foreign, input_route_id, 0, 0m, false, "routes"),
        new("driver_id", "Водитель", FieldKind.Foreign, input_driver_id, 0, 0m, false, "drivers"),
        new("departure_date", "Дата отправки", FieldKind.Date, input_departure_date, 10, 0m, false, null),
        new("return_date", "Дата возвращения", FieldKind.Date, input_return_date, 10, 0m, false, null),
        new("bonus", "Премия, руб.", FieldKind.Amount, input_bonus, 0, 0m, false, null),
    };
}
