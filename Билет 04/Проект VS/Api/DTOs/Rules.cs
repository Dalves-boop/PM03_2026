using System.Text.RegularExpressions;

namespace Bilet04.Api;

public static class Rules
{
    private static ApiFault Bad(string name, string message) => new(400, $"Поле {name}: {message}", name);

    public static string Text(string? raw, string field, int max, bool optional = false)
    {
        var value = (raw ?? "").Trim();
        if (!optional && value.Length == 0) throw Bad(field, "заполните обязательное поле.");
        if (value.Length > max || value.Any(char.IsControl)) throw Bad(field, $"до {max} символов, без управляющих знаков.");
        return value;
    }

    public static string Phone(string? raw)
    {
        var value = Text(raw, "phone", 32);
        // Из ЛР №7: необязательный + и 10–12 цифр. Сохраняем привычное форматирование.
        var digits = value.Count(c => c is >= '0' and <= '9');
        if (!Regex.IsMatch(value, @"^\+?[0-9 ()-]+$") || digits is < 10 or > 12)
            throw Bad("phone", "нужно 10–12 цифр; + допускается в начале, пробел, дефис и скобки — между цифрами.");
        return value;
    }

    public static DateOnly Day(DateOnly? value, string field)
    {
        if (value is not DateOnly d) throw Bad(field, "введите дату в формате ГГГГ-ММ-ДД.");
        if (field == "date_birth" && d > DateOnly.FromDateTime(DateTime.Today)) throw Bad(field, "дата рождения не может быть будущей.");
        return d;
    }
}
