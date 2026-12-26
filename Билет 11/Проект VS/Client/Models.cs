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
    public const int Number = 11;
    public const string Resource = "cars";
    public const int ListFields = 2;
}

public partial class MainForm
{
    private FieldBinding[] TicketFields() => new FieldBinding[]
    {
        new("brand", "Марка", FieldKind.Text, input_brand, 100, 0m, false, null),
        new("cost", "Полная стоимость, руб.", FieldKind.Amount, input_cost, 0, 0.01m, false, null),
        new("rental_cost", "Стоимость проката, руб.", FieldKind.Amount, input_rental_cost, 0, 0.01m, false, null),
        new("type", "Тип автомобиля", FieldKind.Text, input_type, 80, 0m, false, null),
        new("photo", "Фотография", FieldKind.Photo, picturePhoto, 0, 0m, true, null),
    };
}
