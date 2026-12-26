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
    private TextBox input_title = null!;
    private Label label_title = null!;
    private TextBox input_author = null!;
    private Label label_author = null!;
    private TextBox input_deposit = null!;
    private Label label_deposit = null!;
    private TextBox input_rental_cost = null!;
    private Label label_rental_cost = null!;
    private TextBox input_genre = null!;
    private Label label_genre = null!;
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
        input_title = new TextBox();
        label_title = new Label();
        input_author = new TextBox();
        label_author = new Label();
        input_deposit = new TextBox();
        label_deposit = new Label();
        input_rental_cost = new TextBox();
        label_rental_cost = new Label();
        input_genre = new TextBox();
        label_genre = new Label();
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
        // Название
        label_title.Name = "label_title";
        label_title.Text = "Название";
        label_title.Location = new Point(15, 67);
        label_title.Size = new Size(215, 30);
        card.Controls.Add(label_title);
        input_title.Name = "input_title";
        input_title.Location = new Point(231, 63);
        input_title.Size = new Size(264, 28);
        input_title.Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right;
        input_title.MaxLength = 200;
        card.Controls.Add(input_title);
        // Автор
        label_author.Name = "label_author";
        label_author.Text = "Автор";
        label_author.Location = new Point(15, 107);
        label_author.Size = new Size(215, 30);
        card.Controls.Add(label_author);
        input_author.Name = "input_author";
        input_author.Location = new Point(231, 103);
        input_author.Size = new Size(264, 28);
        input_author.Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right;
        input_author.MaxLength = 200;
        card.Controls.Add(input_author);
        // Залог, руб.
        label_deposit.Name = "label_deposit";
        label_deposit.Text = "Залог, руб.";
        label_deposit.Location = new Point(15, 147);
        label_deposit.Size = new Size(215, 30);
        card.Controls.Add(label_deposit);
        input_deposit.Name = "input_deposit";
        input_deposit.Location = new Point(231, 143);
        input_deposit.Size = new Size(264, 28);
        input_deposit.Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right;
        input_deposit.MaxLength = 32;
        card.Controls.Add(input_deposit);
        // Стоимость проката, руб.
        label_rental_cost.Name = "label_rental_cost";
        label_rental_cost.Text = "Стоимость проката, руб.";
        label_rental_cost.Location = new Point(15, 187);
        label_rental_cost.Size = new Size(215, 30);
        card.Controls.Add(label_rental_cost);
        input_rental_cost.Name = "input_rental_cost";
        input_rental_cost.Location = new Point(231, 183);
        input_rental_cost.Size = new Size(264, 28);
        input_rental_cost.Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right;
        input_rental_cost.MaxLength = 32;
        card.Controls.Add(input_rental_cost);
        // Жанр
        label_genre.Name = "label_genre";
        label_genre.Text = "Жанр";
        label_genre.Location = new Point(15, 227);
        label_genre.Size = new Size(215, 30);
        card.Controls.Add(label_genre);
        input_genre.Name = "input_genre";
        input_genre.Location = new Point(231, 223);
        input_genre.Size = new Size(264, 28);
        input_genre.Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right;
        input_genre.MaxLength = 100;
        card.Controls.Add(input_genre);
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
        Text = "Билет 23 / Библиотека / Книги";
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
