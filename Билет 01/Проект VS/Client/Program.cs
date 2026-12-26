namespace PM03.Client;

internal static class Program
{
    [STAThread]
    static void Main(string[] args)
    {
        ApplicationConfiguration.Initialize();
        int port = ApiClient.DefaultPort;
        if (args.Length != 0)
        {
            if (args.Length != 2 || args[0] != "--port" ||
                !int.TryParse(args[1], out port) || port is < 1 or > 65535)
            {
                MessageBox.Show("Допустимый аргумент: --port N", "ПМ.03");
                return;
            }
        }
        Application.Run(new MainForm(port));
    }
}
