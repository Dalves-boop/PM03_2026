using System.Text.RegularExpressions;

namespace Bilet23.Api;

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

    public static decimal Amount(decimal? value, string field, decimal min, decimal max)
    {
        if (value is not decimal n || n < min || n > max || decimal.Round(n, 2) != n)
            throw Bad(field, $"допустимо от {min} до {max}, не более двух десятичных знаков.");
        return n;
    }
}
