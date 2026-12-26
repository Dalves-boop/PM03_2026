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
    public const int Number = 19;
    public const string Resource = "tours";
    public const int ListFields = 2;
}

public partial class MainForm
{
    private FieldBinding[] TicketFields() => new FieldBinding[]
    {
        new("route_id", "Маршрут", FieldKind.Foreign, input_route_id, 0, 0m, false, "routes"),
        new("client_id", "Клиент", FieldKind.Foreign, input_client_id, 0, 0m, false, "clients"),
        new("departure_date", "Дата отправления", FieldKind.Date, input_departure_date, 10, 0m, false, null),
        new("quantity", "Количество путёвок", FieldKind.Integer, input_quantity, 0, 0m, false, null),
        new("discount", "Скидка, %", FieldKind.Percent, input_discount, 0, 0m, false, null),
    };
}
