using System.Buffers.Binary;
using System.Globalization;
using System.Text.Json.Nodes;
using System.Text.RegularExpressions;

namespace PM03.Client;

public partial class MainForm : Form
{
    private readonly ApiClient api;
    private readonly CancellationTokenSource lifetime = new();
    private readonly FieldBinding[] fields;
    private int currentId;
    private bool ready;
    private bool closing;
    private bool busy;
    private bool suppressSelection;
    private string photo = "";

    public MainForm() : this(ApiClient.DefaultPort) { }

    internal MainForm(int port)
    {
        InitializeComponent();
        api = new ApiClient(port);
        fields = TicketFields();
    }

    private void buttonClose_Click(object? sender, EventArgs e) => Close();

    private CancellationToken Token => lifetime.Token;

    private void SetButtons()
    {
        if (closing || IsDisposed || Disposing) return;
        listRecords.Enabled = ready && !busy;
        buttonAdd.Enabled = ready && !busy;
        buttonSave.Enabled = ready && !busy;
        buttonDelete.Enabled = ready && !busy && currentId != 0;
        buttonRefresh.Enabled = !busy;
        menuAdd.Enabled = buttonAdd.Enabled;
        menuSave.Enabled = buttonSave.Enabled;
        menuDelete.Enabled = buttonDelete.Enabled;
        menuRefresh.Enabled = buttonRefresh.Enabled;
        foreach (var binding in fields)
            if (binding.Control is not PictureBox) binding.Control.Enabled = ready && !busy;
        buttonPhoto.Enabled = buttonClearPhoto.Enabled = ready && !busy;
    }

    private async Task RunAsync(Func<Task> action)
    {
        if (busy || closing) return;
        busy = true;
        SetButtons();
        Control? errorControl = null;
        try { await action(); }
        catch (OperationCanceledException) when (lifetime.IsCancellationRequested) { }
        catch (ApiResponseException ex)
        {
            var field = fields.FirstOrDefault(item => item.Key == ex.Field);
            errorControl = field?.Control;
            if (!closing && !IsDisposed)
                status.Text = field == null ? ex.Message : $"{field.Label}: {ex.Message}";
        }
        catch (HttpRequestException)
        {
            ready = false;
            if (!closing && !IsDisposed)
                status.Text = "Нет связи с API. Проверьте профиль «API и клиент» и нажмите «Обновить» перед повтором.";
        }
        catch (OperationCanceledException)
        {
            ready = false;
            if (!closing && !IsDisposed)
                status.Text = "API не ответил вовремя. Нажмите «Обновить» и проверьте запись перед повтором.";
        }
        catch (Exception ex)
        {
            if (!closing && !IsDisposed) status.Text = ex.Message;
        }
        finally
        {
            busy = false;
            if (!closing && !IsDisposed)
            {
                SetButtons();
                if (errorControl?.CanFocus == true) errorControl.Focus();
            }
        }
    }

    private async void MainForm_Shown(object? sender, EventArgs e)
        => await RunAsync(() => LoadAsync(0));

    private void MainForm_FormClosing(object? sender, FormClosingEventArgs e)
    {
        closing = true;
        lifetime.Cancel();
    }

    private void MainForm_FormClosed(object? sender, FormClosedEventArgs e)
    {
        api.Dispose();
        ReplacePicture(null);
    }

    private async void buttonRefresh_Click(object? sender, EventArgs e)
        => await RunAsync(() => LoadAsync(currentId));

    private void buttonAdd_Click(object? sender, EventArgs e)
    {
        if (!ready || busy) return;
        suppressSelection = true;
        listRecords.ClearSelected();
        suppressSelection = false;
        ShowRecord(null);
        fields[0].Control.Focus();
        status.Text = "Заполните новую карточку и нажмите «Сохранить».";
        SetButtons();
    }

    private async void buttonSave_Click(object? sender, EventArgs e)
    {
        if (!ready || busy || closing) return;
        // Валидация до отключения полей и запроса к API: введённое сохраняется,
        // а курсор остаётся в поле, которое нужно поправить.
        JsonObject data;
        try { data = CollectRecord(); }
        catch (InvalidOperationException ex) { status.Text = ex.Message; return; }

        await RunAsync(async () =>
        {
            int id = await api.SaveAsync(currentId, data, Token);
            status.Text = $"Сохранено, запись № {id}. Обновление списка...";
            await LoadAsync(id);
            status.Text = $"Сохранено. Запись № {id} повторно получена из API.";
        });
    }

    private async void buttonDelete_Click(object? sender, EventArgs e)
    {
        if (!ready || currentId == 0 || busy) return;
        int id = currentId;
        if (MessageBox.Show(this, $"Удалить запись № {id}?", "Удаление записи",
            MessageBoxButtons.YesNo, MessageBoxIcon.Question, MessageBoxDefaultButton.Button2)
            != DialogResult.Yes) return;
        await RunAsync(async () =>
        {
            await api.DeleteAsync(id, Token);
            currentId = 0;
            await LoadAsync(0);
            status.Text = $"Удалена запись № {id}.";
        });
    }

    private async void listRecords_SelectedIndexChanged(object? sender, EventArgs e)
    {
        if (suppressSelection || !ready || listRecords.SelectedItem is not ListItem item)
            return;
        await RunAsync(async () =>
        {
            // Если запись уже удалена через другой клиент, старая карточка не должна
            // оставаться доступной для изменений под выделенной новой строкой.
            ready = false;
            currentId = 0;
            mode.Text = "Загрузка записи...";
            try
            {
                var record = await api.GetAsync(item.Id, Token);
                if (closing) return;
                ShowRecord(record);
                ready = true;
            }
            catch
            {
                mode.Text = "Не удалось загрузить запись. Нажмите «Обновить».";
                throw;
            }
            status.Text = "Запись получена из API.";
        });
    }

    private async Task LoadAsync(int prefer)
    {
        ready = false;
        status.Text = "Ожидаем API и проверяем доступность SQL Server...";
        await api.WaitUntilReadyAsync(Token);

        foreach (var f in fields)
        {
            if (f.Control is not ComboBox combo) continue;
            combo.Items.Clear();
            if (f.Kind == FieldKind.Period)
            {
                combo.Items.Add(new ListItem(1, "День"));
                combo.Items.Add(new ListItem(2, "Ночь"));
            }
            else
            {
                var values = await api.LookupAsync(f.Lookup!, Token);
                foreach (var node in values)
                    combo.Items.Add(new ListItem(node!["id"]!.GetValue<int>(),
                        node["name"]!.GetValue<string>()));
            }
        }

        var rows = await api.ListAsync(Token);
        suppressSelection = true;
        try
        {
            listRecords.Items.Clear();
            foreach (var row in rows)
            {
                int id = row!["id"]!.GetValue<int>();
                var names = fields.Take(Ticket.ListFields)
                    .Select(f => f.Kind == FieldKind.Foreign
                        ? LookupText((ComboBox)f.Control, row[f.Key]!.GetValue<int>())
                        : row[f.Key]?.ToString() ?? "");
                listRecords.Items.Add(new ListItem(id, "#" + id + "  " + string.Join(" · ", names)));
            }
            int position = -1;
            for (int i = 0; i < listRecords.Items.Count; i++)
                if (((ListItem)listRecords.Items[i]).Id == prefer) { position = i; break; }
            if (position == -1 && listRecords.Items.Count > 0) position = 0;
            listRecords.SelectedIndex = position;
            if (listRecords.SelectedItem is ListItem selected)
                ShowRecord(await api.GetAsync(selected.Id, Token));
            else ShowRecord(null);
            ready = true;
            status.Text = $"Записей: {rows.Count}. Выберите запись слева или нажмите «Добавить».";
        }
        finally { suppressSelection = false; }
    }

    private static string LookupText(ComboBox combo, int id)
        => combo.Items.OfType<ListItem>().FirstOrDefault(item => item.Id == id)?.Name
            ?? $"№ {id}";

    private void ShowRecord(JsonObject? row)
    {
        currentId = row?["id"]?.GetValue<int>() ?? 0;
        mode.Text = currentId == 0 ? "Новая запись" : $"Редактирование записи № {currentId}";
        foreach (var f in fields)
        {
            var node = row?[f.Key];
            var value = node?.ToString() ?? "";
            switch (f.Control)
            {
                case TextBox edit:
                    edit.Text = row == null && (f.Key == "bonus" || f.Key == "discount")
                        ? "0" : value;
                    break;
                case ComboBox combo:
                    combo.SelectedItem = null;
                    if (node != null)
                    {
                        int id = f.Kind == FieldKind.Period
                            ? (value == "day" ? 1 : 2) : node.GetValue<int>();
                        foreach (ListItem item in combo.Items)
                            if (item.Id == id) { combo.SelectedItem = item; break; }
                    }
                    break;
                case DateTimePicker date:
                    date.Value = DateTime.Today;
                    date.Checked = false;
                    if (DateTime.TryParseExact(value, "yyyy-MM-dd", CultureInfo.InvariantCulture,
                        DateTimeStyles.None, out DateTime parsed) && parsed >= date.MinDate && parsed <= date.MaxDate)
                    {
                        date.Value = parsed;
                        date.Checked = true;
                    }
                    break;
                case PictureBox:
                    photo = value;
                    UpdatePhoto();
                    break;
            }
        }
        SetButtons();
    }

    private JsonObject CollectRecord()
    {
        var data = new JsonObject();
        foreach (var f in fields)
        {
            try
            {
                if (f.Kind == FieldKind.Photo)
                {
                    data[f.Key] = photo;
                    continue;
                }
                if (f.Control is ComboBox combo)
                {
                    if (combo.SelectedItem is not ListItem item)
                        throw new ArgumentException("выберите значение.");
                    if (f.Kind == FieldKind.Foreign) data[f.Key] = item.Id;
                    else data[f.Key] = item.Id == 1 ? "day" : "night";
                    continue;
                }
                if (f.Control is DateTimePicker date)
                {
                    if (!date.Checked) throw new ArgumentException("выберите дату.");
                    if (f.Kind == FieldKind.Birth && date.Value.Date > DateTime.Today)
                        throw new ArgumentException("дата рождения не может быть в будущем.");
                    data[f.Key] = date.Value.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);
                    continue;
                }
                string text = f.Control.Text.Trim();
                if (text.Length == 0 && !f.Optional)
                    throw new ArgumentException("заполните поле.");
                if (text.Any(char.IsControl))
                    throw new ArgumentException("не используйте управляющие символы.");
                if (f.MaxLength > 0 && text.Length > f.MaxLength)
                    throw new ArgumentException($"длина не больше {f.MaxLength} символов.");
                if (f.Kind == FieldKind.Integer)
                {
                    if (!int.TryParse(text, NumberStyles.None, CultureInfo.InvariantCulture, out int number) || number <= 0)
                        throw new ArgumentException("нужно положительное целое число.");
                    data[f.Key] = number;
                }
                else if (f.Kind == FieldKind.Amount || f.Kind == FieldKind.Percent)
                {
                    text = text.Replace(',', '.');
                    string[] parts = text.Split('.');
                    if (parts.Length > 2 || parts.Any(part => part.Length == 0 || !part.All(IsDigit)) ||
                        (parts.Length == 2 && parts[1].Length > 2) ||
                        !decimal.TryParse(text, NumberStyles.AllowDecimalPoint, CultureInfo.InvariantCulture, out decimal amount) ||
                        amount < f.Minimum || amount > (f.Kind == FieldKind.Percent ? 100m : 1000000000m))
                        throw new ArgumentException(f.Kind == FieldKind.Percent ? "нужно число от 0 до 100 (до двух десятичных знаков)."
                            : $"нужно число от {f.Minimum} до 1 000 000 000 (до двух десятичных знаков).");
                    data[f.Key] = amount;
                }
                else
                {
                    if (f.Kind == FieldKind.Phone)
                    {
                        string number = text.Replace(" ", "").Replace("-", "").Replace("(", "").Replace(")", "");
                        if (text.IndexOf('+') > 0 || !Regex.IsMatch(number, @"\A\+?[0-9]{10,12}\z"))
                            throw new ArgumentException("укажите 10–12 цифр. Допустимы + в начале, пробелы, скобки и дефисы.");
                    }
                    if (f.Kind == FieldKind.Inn && (!text.All(IsDigit) || (text.Length != 10 && text.Length != 12)))
                        throw new ArgumentException("ИНН должен состоять из 10 или 12 цифр.");
                    if (f.Kind == FieldKind.Bank && text.Length != 0 && (text.Length != 20 || !text.All(IsDigit)))
                        throw new ArgumentException("оставьте пустым или укажите 20 цифр.");
                    data[f.Key] = text;
                }
            }
            catch (ArgumentException ex)
            {
                f.Control.Focus();
                throw new InvalidOperationException($"{f.Label}: {ex.Message}");
            }
        }
        if (data.ContainsKey("departure_date") && data.ContainsKey("return_date") &&
            string.CompareOrdinal(data["return_date"]!.ToString(), data["departure_date"]!.ToString()) < 0)
        {
            fields.First(f => f.Key == "return_date").Control.Focus();
            throw new InvalidOperationException("Дата возвращения не может быть раньше даты отправки.");
        }
        return data;
    }

    private static bool IsDigit(char value) => value is >= '0' and <= '9';

    private void buttonPhoto_Click(object? sender, EventArgs e)
    {
        using var picker = new OpenFileDialog
        {
            Title = "Выбрать учебное фото",
            Filter = "Несжатые BMP (*.bmp)|*.bmp",
            CheckFileExists = true
        };
        if (picker.ShowDialog(this) != DialogResult.OK) return;
        try
        {
            if (new FileInfo(picker.FileName).Length is < 54 or > 1048576)
                throw new InvalidDataException("Выберите BMP размером до 1 МиБ.");
            byte[] data = File.ReadAllBytes(picker.FileName);
            CheckBmp(data);
            string next = Convert.ToBase64String(data);
            using var stream = new MemoryStream(data);
            using var loaded = Image.FromStream(stream);
            photo = next;
            ReplacePicture(new Bitmap(loaded));
            status.Text = "Фото выбрано. Для записи нажмите «Сохранить».";
        }
        catch (Exception ex) { status.Text = ex.Message; }
    }

    private void buttonClearPhoto_Click(object? sender, EventArgs e)
    {
        photo = "";
        ReplacePicture(null);
        status.Text = "Фото снято. Для записи нажмите «Сохранить».";
    }

    private static void CheckBmp(byte[] bytes)
    {
        if (bytes.Length is < 54 or > 1048576 || bytes[0] != 'B' || bytes[1] != 'M')
            throw new InvalidDataException("Нужен несжатый BMP 24/32 бита размером до 1 МиБ.");
        uint fileSize = BinaryPrimitives.ReadUInt32LittleEndian(bytes.AsSpan(2));
        uint offset = BinaryPrimitives.ReadUInt32LittleEndian(bytes.AsSpan(10));
        uint header = BinaryPrimitives.ReadUInt32LittleEndian(bytes.AsSpan(14));
        int width = BinaryPrimitives.ReadInt32LittleEndian(bytes.AsSpan(18));
        int height = BinaryPrimitives.ReadInt32LittleEndian(bytes.AsSpan(22));
        ushort planes = BinaryPrimitives.ReadUInt16LittleEndian(bytes.AsSpan(26));
        ushort depth = BinaryPrimitives.ReadUInt16LittleEndian(bytes.AsSpan(28));
        uint compression = BinaryPrimitives.ReadUInt32LittleEndian(bytes.AsSpan(30));
        if (fileSize != bytes.Length || header is not (40 or 52 or 56 or 108 or 124) ||
            offset < 14L + header || offset >= bytes.Length ||
            planes != 1 || width is < 1 or > 8192 || height == 0 || Math.Abs((long)height) > 8192 ||
            (depth != 24 && depth != 32) || compression != 0 ||
            (((long)width * depth + 31) / 32 * 4) > (bytes.Length - offset) / Math.Abs((long)height))
            throw new InvalidDataException("Нужен несжатый BMP 24/32 бита.");
    }

    private void UpdatePhoto()
    {
        if (photo.Length == 0) { ReplacePicture(null); return; }
        try
        {
            byte[] data = Convert.FromBase64String(photo);
            CheckBmp(data);
            using var stream = new MemoryStream(data);
            using var image = Image.FromStream(stream);
            ReplacePicture(new Bitmap(image));
        }
        catch { ReplacePicture(null); }
    }

    private void ReplacePicture(Image? image)
    {
        var previous = picturePhoto.Image;
        picturePhoto.Image = image;
        previous?.Dispose();
    }
}
