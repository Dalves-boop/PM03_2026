using System.Text.RegularExpressions;

namespace Bilet02.Api;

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

    public static byte[] Photo(string? encoded)
    {
        const int limit = 1_048_576;
        if (string.IsNullOrEmpty(encoded)) return [];
        if (encoded.Length > 4 * ((limit + 2) / 3) || encoded.Any(char.IsWhiteSpace))
            throw Bad("photo", "нужен BMP до 1 МиБ, закодированный в base64.");
        byte[] bytes;
        try { bytes = Convert.FromBase64String(encoded); }
        catch (FormatException) { throw Bad("photo", "неверный формат base64."); }
        if (bytes.Length < 54 || bytes.Length > limit || bytes[0] != 'B' || bytes[1] != 'M')
            throw Bad("photo", "нужен несжатый Windows BMP до 1 МиБ.");
        uint fileSize = BitConverter.ToUInt32(bytes, 2), offset = BitConverter.ToUInt32(bytes, 10);
        uint header = BitConverter.ToUInt32(bytes, 14);
        int width = BitConverter.ToInt32(bytes, 18);
        long height = Math.Abs((long)BitConverter.ToInt32(bytes, 22));
        int planes = BitConverter.ToUInt16(bytes, 26), bits = BitConverter.ToUInt16(bytes, 28);
        if (fileSize != bytes.Length || header is not (40 or 52 or 56 or 108 or 124) ||
            offset < 14 + header || offset > bytes.Length || width is < 1 or > 8192 || height is < 1 or > 8192 ||
            planes != 1 || bits is not (24 or 32) || BitConverter.ToUInt32(bytes, 30) != 0 ||
            offset + (((long)width * bits + 31) / 32 * 4) * height > bytes.Length)
            throw Bad("photo", "нужен корректный 24- или 32-битный BMP без сжатия.");
        return bytes;
    }
}
