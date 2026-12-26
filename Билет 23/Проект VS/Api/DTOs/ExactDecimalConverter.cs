using System.Buffers;
using System.Globalization;
using System.Text;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace Bilet23.Api;

// Decimal.TryParse может округлить длинную дробь. Не превращаем ошибочный ввод в другую сумму.
public sealed class ExactDecimalConverter : JsonConverter<decimal>
{
    public override decimal Read(ref Utf8JsonReader r, Type type, JsonSerializerOptions options)
    {
        if (r.TokenType != JsonTokenType.Number || !r.TryGetDecimal(out var value)) throw new JsonException();
        var raw = r.HasValueSequence ? Encoding.UTF8.GetString(r.ValueSequence.ToArray()) : Encoding.UTF8.GetString(r.ValueSpan);
        int e = raw.IndexOfAny(['e', 'E']);
        var mantissa = e < 0 ? raw : raw[..e];
        int exponent = 0;
        if (e >= 0 && !int.TryParse(raw.AsSpan(e+1), NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture, out exponent))
            throw new JsonException();
        if (mantissa.Any(c => c is >= '1' and <= '9'))
        {
            int dot = mantissa.IndexOf('.');
            int places = dot < 0 ? 0 : mantissa.Length - dot - 1;
            int zeros = mantissa.Length - mantissa.TrimEnd('0').Length;
            if ((long)places - zeros - exponent > 2) throw new JsonException();
        }
        return value;
    }
    public override void Write(Utf8JsonWriter w, decimal value, JsonSerializerOptions options) => w.WriteNumberValue(value);
}
