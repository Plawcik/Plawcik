// Prohlížeč 3D – spouštěč. Zkompiluje ho Instalovat_asociace.bat (csc.exe z .NET Frameworku).
// Přijme cestu k 3D souboru, bezpečně ji zakóduje do URL a otevře index.html v okně Edge (režim aplikace).
using System;
using System.Diagnostics;
using System.IO;
using System.Text;

[assembly: System.Reflection.AssemblyTitle("Prohlížeč 3D")]
[assembly: System.Reflection.AssemblyProduct("Prohlížeč 3D")]
[assembly: System.Reflection.AssemblyVersion("1.1.1.0")]

static class Program
{
    [STAThread]
    static int Main(string[] args)
    {
        string dir = AppDomain.CurrentDomain.BaseDirectory;
        string html = Path.Combine(dir, "index.html");
        if (!File.Exists(html)) return 1;

        string baseUrl = PathToFileUrl(html);
        string edge = FindEdge();
        string profile = Path.Combine(
            Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "Prohlizec3D\\EdgeProfil");

        if (args.Length == 0) { Launch(edge, html, baseUrl, profile); return 0; }
        foreach (string a in args)
        {
            if (string.IsNullOrEmpty(a)) continue;
            string full = a;
            try { full = Path.GetFullPath(a); } catch { }
            // celá cesta procentově zakódovaná -> žádné mezery, diakritika ani # v příkazové řádce
            Launch(edge, html, baseUrl + "#" + Uri.EscapeDataString(full), profile);
        }
        return 0;
    }

    static void Launch(string edge, string html, string url, string profile)
    {
        if (edge == null)
        {
            Process.Start(new ProcessStartInfo(html) { UseShellExecute = true });
            return;
        }
        string argsLine = "--app=\"" + url + "\" --user-data-dir=\"" + profile +
                          "\" --allow-file-access-from-files --window-size=1400,900 --no-first-run";
        Process.Start(new ProcessStartInfo(edge, argsLine) { UseShellExecute = false });
    }

    static string PathToFileUrl(string path)
    {
        string p = path.Replace('\\', '/');
        string prefix = "file:///";
        if (p.StartsWith("//")) { prefix = "file://"; p = p.Substring(2); }
        string[] seg = p.Split('/');
        StringBuilder sb = new StringBuilder(prefix);
        for (int i = 0; i < seg.Length; i++)
        {
            if (i > 0) sb.Append('/');
            bool drive = i == 0 && seg[i].Length == 2 && seg[i][1] == ':';
            sb.Append(drive ? seg[i] : Uri.EscapeDataString(seg[i]));
        }
        return sb.ToString();
    }

    static string FindEdge()
    {
        string[] cands = {
            Path.Combine(Environment.GetEnvironmentVariable("ProgramFiles(x86)") ?? "", "Microsoft\\Edge\\Application\\msedge.exe"),
            Path.Combine(Environment.GetEnvironmentVariable("ProgramFiles") ?? "", "Microsoft\\Edge\\Application\\msedge.exe"),
            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "Microsoft\\Edge\\Application\\msedge.exe")
        };
        foreach (string c in cands) if (File.Exists(c)) return c;
        try
        {
            using (var k = Microsoft.Win32.Registry.LocalMachine.OpenSubKey(
                "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\App Paths\\msedge.exe"))
            {
                string v = k == null ? null : k.GetValue("") as string;
                if (!string.IsNullOrEmpty(v) && File.Exists(v)) return v;
            }
        }
        catch { }
        return null;
    }
}
