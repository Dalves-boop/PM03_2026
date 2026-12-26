#nullable enable
using System.ComponentModel;

namespace PM03.Client;

public partial class MainForm
{
    private IContainer? components;
    private ListBox listRecords = null!;
    private Button buttonAdd = null!, buttonSave = null!, buttonDelete = null!, buttonRefresh = null!, buttonClose = null!;
    private Button buttonPhoto = null!, buttonClearPhoto = null!;
    private MenuStrip menu = null!;
    private ToolStripMenuItem menuRecord = null!, menuAdd = null!, menuSave = null!, menuDelete = null!, menuRefresh = null!, menuClose = null!;
    private GroupBox card = null!, records = null!;
    private Label mode = null!, status = null!;
    private TextBox input_surname = null!;
    private Label label_surname = null!;
    private TextBox input_first_name = null!;
    private Label label_first_name = null!;
    private TextBox input_patronymic = null!;
    private Label label_patronymic = null!;
    private TextBox input_address = null!;
    private Label label_address = null!;
    private TextBox input_phone = null!;
    private Label label_phone = null!;
    private PictureBox picturePhoto = null!;
    protected override void Dispose(bool disposing)
    {
        if (disposing) components?.Dispose();
        base.Dispose(disposing);
    }

    private void InitializeComponent()
    {
        components = new Container();
        listRecords = new ListBox();
        buttonAdd = new Button();
        buttonSave = new Button();
        buttonDelete = new Button();
        buttonRefresh = new Button();
        buttonClose = new Button();
        buttonPhoto = new Button();
        buttonClearPhoto = new Button();
        menu = new MenuStrip();
        menuRecord = new ToolStripMenuItem();
        menuAdd = new ToolStripMenuItem();
        menuSave = new ToolStripMenuItem();
        menuDelete = new ToolStripMenuItem();
        menuRefresh = new ToolStripMenuItem();
        menuClose = new ToolStripMenuItem();
        card = new GroupBox();
        records = new GroupBox();
        mode = new Label();
        status = new Label();
        input_surname = new TextBox();
        label_surname = new Label();
        input_first_name = new TextBox();
        label_first_name = new Label();
        input_patronymic = new TextBox();
        label_patronymic = new Label();
        input_address = new TextBox();
        label_address = new Label();
        input_phone = new TextBox();
        label_phone = new Label();
        picturePhoto = new PictureBox();
        SuspendLayout();
        card.SuspendLayout();
        records.SuspendLayout();
        menu.SuspendLayout();
        ((ISupportInitialize)picturePhoto).BeginInit();

        menu.Name = "menu";
        menuRecord.Text = "Запись";
        menuAdd.Text = "Добавить";
        menuSave.Text = "Сохранить";
        menuDelete.Text = "Удалить";
        menuRefresh.Text = "Обновить список";
        menuClose.Text = "Закрыть";
        menuAdd.Click += buttonAdd_Click;
        menuSave.Click += buttonSave_Click;
        menuDelete.Click += buttonDelete_Click;
        menuRefresh.Click += buttonRefresh_Click;
        menuClose.Click += buttonClose_Click;
        menuRecord.DropDownItems.AddRange(new ToolStripItem[] { menuAdd, menuSave, menuDelete, menuRefresh, menuClose });
        menu.Items.Add(menuRecord);

        records.Name = "records";
        records.Text = "Записи";
        records.Location = new Point(12, 39);
        records.Size = new Size(306, 445);
        records.Anchor = AnchorStyles.Left | AnchorStyles.Top | AnchorStyles.Bottom;
        listRecords.Name = "listRecords";
        listRecords.Location = new Point(12, 25);
        listRecords.Size = new Size(280, 406);
        listRecords.HorizontalScrollbar = true;
        listRecords.IntegralHeight = false;
        listRecords.Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Bottom | AnchorStyles.Right;
        listRecords.SelectedIndexChanged += listRecords_SelectedIndexChanged;
        records.Controls.Add(listRecords);

        card.Name = "card";
        card.Text = "Карточка записи";
        card.Location = new Point(330, 39);
        card.Size = new Size(514, 445);
        card.Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right | AnchorStyles.Bottom;
        mode.Name = "mode";
        mode.Text = "Запись";
        mode.AutoSize = true;
        mode.Font = new Font("Segoe UI", 10F, FontStyle.Bold);
        mode.Location = new Point(15, 25);
        card.Controls.Add(mode);
        // Фамилия
        label_surname.Name = "label_surname";
        label_surname.Text = "Фамилия";
        label_surname.Location = new Point(15, 67);
        label_surname.Size = new Size(215, 30);
        card.Controls.Add(label_surname);
        input_surname.Name = "input_surname";
        input_surname.Location = new Point(231, 63);
        input_surname.Size = new Size(264, 28);
        input_surname.Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right;
        input_surname.MaxLength = 100;
        card.Controls.Add(input_surname);
        // Имя
        label_first_name.Name = "label_first_name";
        label_first_name.Text = "Имя";
        label_first_name.Location = new Point(15, 107);
        label_first_name.Size = new Size(215, 30);
        card.Controls.Add(label_first_name);
        input_first_name.Name = "input_first_name";
        input_first_name.Location = new Point(231, 103);
        input_first_name.Size = new Size(264, 28);
        input_first_name.Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right;
        input_first_name.MaxLength = 100;
        card.Controls.Add(input_first_name);
        // Отчество (если есть)
        label_patronymic.Name = "label_patronymic";
        label_patronymic.Text = "Отчество (если есть)";
        label_patronymic.Location = new Point(15, 147);
        label_patronymic.Size = new Size(215, 30);
        card.Controls.Add(label_patronymic);
        input_patronymic.Name = "input_patronymic";
        input_patronymic.Location = new Point(231, 143);
        input_patronymic.Size = new Size(264, 28);
        input_patronymic.Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right;
        input_patronymic.MaxLength = 100;
        card.Controls.Add(input_patronymic);
        // Адрес
        label_address.Name = "label_address";
        label_address.Text = "Адрес";
        label_address.Location = new Point(15, 187);
        label_address.Size = new Size(215, 30);
        card.Controls.Add(label_address);
        input_address.Name = "input_address";
        input_address.Location = new Point(231, 183);
        input_address.Size = new Size(264, 28);
        input_address.Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right;
        input_address.MaxLength = 240;
        card.Controls.Add(input_address);
        // Телефон
        label_phone.Name = "label_phone";
        label_phone.Text = "Телефон";
        label_phone.Location = new Point(15, 227);
        label_phone.Size = new Size(215, 30);
        card.Controls.Add(label_phone);
        input_phone.Name = "input_phone";
        input_phone.Location = new Point(231, 223);
        input_phone.Size = new Size(264, 28);
        input_phone.Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right;
        input_phone.MaxLength = 32;
        card.Controls.Add(input_phone);
        buttonPhoto.Name = "buttonPhoto";
        buttonPhoto.Text = "Выбрать BMP…";
        buttonPhoto.Click += buttonPhoto_Click;
        buttonClearPhoto.Name = "buttonClearPhoto";
        buttonClearPhoto.Text = "Убрать фото";
        buttonClearPhoto.Click += buttonClearPhoto_Click;

        buttonAdd.Name = "buttonAdd";
        buttonAdd.Text = "Добавить";
        buttonAdd.Location = new Point(12, 498);
        buttonAdd.Size = new Size(115, 36);
        buttonAdd.Anchor = AnchorStyles.Left | AnchorStyles.Bottom;
        buttonAdd.Click += buttonAdd_Click;
        buttonSave.Name = "buttonSave";
        buttonSave.Text = "Сохранить";
        buttonSave.Location = new Point(137, 498);
        buttonSave.Size = new Size(115, 36);
        buttonSave.Anchor = AnchorStyles.Left | AnchorStyles.Bottom;
        buttonSave.Click += buttonSave_Click;
        buttonDelete.Name = "buttonDelete";
        buttonDelete.Text = "Удалить";
        buttonDelete.Location = new Point(262, 498);
        buttonDelete.Size = new Size(115, 36);
        buttonDelete.Anchor = AnchorStyles.Left | AnchorStyles.Bottom;
        buttonDelete.Click += buttonDelete_Click;
        buttonRefresh.Name = "buttonRefresh";
        buttonRefresh.Text = "Обновить";
        buttonRefresh.Location = new Point(387, 498);
        buttonRefresh.Size = new Size(115, 36);
        buttonRefresh.Anchor = AnchorStyles.Left | AnchorStyles.Bottom;
        buttonRefresh.Click += buttonRefresh_Click;
        buttonClose.Name = "buttonClose";
        buttonClose.Text = "Закрыть";
        buttonClose.Location = new Point(728, 498);
        buttonClose.Size = new Size(116, 36);
        buttonClose.Anchor = AnchorStyles.Right | AnchorStyles.Bottom;
        buttonClose.Click += buttonClose_Click;

        status.Name = "status";
        status.Text = "Подключение к API...";
        status.Location = new Point(12, 551);
        status.Size = new Size(832, 54);
        status.Anchor = AnchorStyles.Left | AnchorStyles.Right | AnchorStyles.Bottom;

        AutoScaleDimensions = new SizeF(7F, 15F);
        AutoScaleMode = AutoScaleMode.Font;
        Font = new Font("Segoe UI", 9F);
        ClientSize = new Size(856, 617);
        MinimumSize = new Size(872, 656);
        StartPosition = FormStartPosition.CenterScreen;
        MainMenuStrip = menu;
        Name = "MainForm";
        Text = "Билет 10 / Туристическая фирма / Клиенты";
        Controls.Add(records);
        Controls.Add(card);
        Controls.Add(buttonAdd);
        Controls.Add(buttonSave);
        Controls.Add(buttonDelete);
        Controls.Add(buttonRefresh);
        Controls.Add(buttonClose);
        Controls.Add(status);
        Controls.Add(menu);
        AcceptButton = buttonSave;
        Shown += MainForm_Shown;
        FormClosing += MainForm_FormClosing;
        FormClosed += MainForm_FormClosed;
        ((ISupportInitialize)picturePhoto).EndInit();
        card.ResumeLayout(false);
        card.PerformLayout();
        records.ResumeLayout(false);
        menu.ResumeLayout(false);
        menu.PerformLayout();
        ResumeLayout(false);
        PerformLayout();
    }
}
