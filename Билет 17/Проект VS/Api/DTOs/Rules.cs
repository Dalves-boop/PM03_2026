using System.Text.RegularExpressions;

namespace Bilet17.Api;

public static class Rules
{
    private static ApiFault Bad(string name, string message) => new(400, $"Поле {name}: {message}", name);

    public static int Positive(int? value, string field) => value is > 0 ? value.Value
        : throw Bad(field, "нужно положительное целое число.");

    public static decimal Amount(decimal? value, string field, decimal min, decimal max)
    {
        if (value is not decimal n || n < min || n > max || decimal.Round(n, 2) != n)
            throw Bad(field, $"допустимо от {min} до {max}, не более двух десятичных знаков.");
        return n;
    }

    public static DateOnly Day(DateOnly? value, string field)
    {
        if (value is not DateOnly d) throw Bad(field, "введите дату в формате ГГГГ-ММ-ДД.");
        if (field == "date_birth" && d > DateOnly.FromDateTime(DateTime.Today)) throw Bad(field, "дата рождения не может быть будущей.");
        return d;
    }

    public static void CheckReturn(DateOnly start, DateOnly finish)
    {
        if (finish < start) throw Bad("return_date", "возврат не может быть раньше отправки.");
    }
}
