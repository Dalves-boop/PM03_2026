using System.Text.RegularExpressions;

namespace Bilet16.Api;

public static class Rules
{
    private static ApiFault Bad(string name, string message) => new(400, $"Поле {name}: {message}", name);

    public static string Period(string? value) => value?.Trim() switch
    {
        "day" => "day", "night" => "night",
        _ => throw Bad("time_of_day", "выберите day или night.")
    };

    public static int Positive(int? value, string field) => value is > 0 ? value.Value
        : throw Bad(field, "нужно положительное целое число.");

    public static DateOnly Day(DateOnly? value, string field)
    {
        if (value is not DateOnly d) throw Bad(field, "введите дату в формате ГГГГ-ММ-ДД.");
        if (field == "date_birth" && d > DateOnly.FromDateTime(DateTime.Today)) throw Bad(field, "дата рождения не может быть будущей.");
        return d;
    }
}
