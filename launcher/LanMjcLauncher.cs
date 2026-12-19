// Lanceur de LAN MJC : installe le jeu depuis la dernière version publiée sur GitHub, garde le jeu
// et le lanceur à jour, puis démarre le jeu. Les joueurs n'ont besoin ni de Git ni de Godot.
//
// Compilation : launcher/build.ps1, avec le compilateur C# fourni avec Windows (.NET Framework 4.8).

using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Text;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;
using System.Web.Script.Serialization;
using System.Windows.Forms;

[assembly: AssemblyTitle("Lanceur LAN MJC")]
[assembly: AssemblyProduct("LAN MJC")]
[assembly: AssemblyVersion(LanMjcLauncher.Program.Version)]
[assembly: AssemblyFileVersion(LanMjcLauncher.Program.Version)]

namespace LanMjcLauncher
{
    static class Program
    {
        // À augmenter à chaque modification du lanceur : un lanceur installé ne se remplace
        // que par un lanceur publié de version supérieure.
        public const string Version = "1.0.0.0";

        [DllImport("user32.dll")]
        static extern bool SetProcessDPIAware();

        [STAThread]
        static void Main()
        {
            try { SetProcessDPIAware(); } catch (Exception) { }
            ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            Application.Run(new LauncherForm());
        }
    }

    class Asset
    {
        public string Name, Url, Sha256;
        public long Size;
    }

    class Release
    {
        public string Tag, Notes, Date;
        public Asset Game, Launcher;
    }

    class LauncherForm : Form
    {
        const string Repo = "Thyestee/LAN-MJC";
        const string GameExe = "LAN-MJC.exe";
        const string GameProcess = "LAN-MJC";
        const string LauncherAsset = "LAN-MJC-Launcher.exe";

        public static readonly Color Bg = Color.FromArgb(9, 13, 26);
        public static readonly Color PanelColor = Color.FromArgb(17, 23, 42);
        public static readonly Color Gold = Color.FromArgb(252, 210, 13);
        public static readonly Color DarkGold = Color.FromArgb(150, 112, 30);
        public static readonly Color TextColor = Color.FromArgb(232, 224, 204);
        public static readonly Color Dim = Color.FromArgb(160, 150, 128);
        public static readonly Color Good = Color.FromArgb(130, 214, 110);
        public static readonly Color Warn = Color.FromArgb(240, 140, 100);

        readonly string root, gameDir, versionFile, settingsFile, notesFile;
        readonly HttpClient http;
        string latestTag;
        bool busy;

        Label versionLabel, statusLabel;
        TextBox news;
        ProgressStrip bar;
        Button checkButton, playButton;
        CheckBox closeBox;

        public LauncherForm()
        {
            // --dossier=CHEMIN : installe ailleurs (pour tester sans toucher au vrai dossier).
            string custom = Environment.GetCommandLineArgs().Skip(1).Where(a => a.StartsWith("--dossier=")).Select(a => a.Substring(10)).FirstOrDefault();
            root = custom ?? Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "LAN-MJC");
            gameDir = Path.Combine(root, "jeu");
            versionFile = Path.Combine(root, "version_installee.txt");
            settingsFile = Path.Combine(root, "reglages_lanceur.txt");
            notesFile = Path.Combine(root, "nouveautes.txt");

            http = new HttpClient();
            http.Timeout = TimeSpan.FromMinutes(30);
            http.DefaultRequestHeaders.UserAgent.ParseAdd("LanMjcLauncher/" + Program.Version);

            BuildUi();
        }

        public static string TitleFont()
        {
            var installed = new InstalledFontCollection().Families.Select(f => f.Name).ToList();
            foreach (string name in new[] { "Felix Titling", "Palatino Linotype", "Georgia" })
                if (installed.Contains(name)) return name;
            return "Times New Roman";
        }

        // --- Interface -----------------------------------------------------------------

        void BuildUi()
        {
            SuspendLayout();
            AutoScaleDimensions = new SizeF(96f, 96f);
            AutoScaleMode = AutoScaleMode.Dpi;
            Text = "Lanceur LAN MJC";
            ClientSize = new Size(640, 524);
            StartPosition = FormStartPosition.CenterScreen;
            FormBorderStyle = FormBorderStyle.FixedSingle;
            MaximizeBox = false;
            BackColor = Bg;
            ForeColor = TextColor;
            Font = new Font("Segoe UI", 10f);
            try { Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath); } catch (Exception) { }

            var header = new Header();
            header.SetBounds(0, 0, 640, 150);
            Controls.Add(header);

            versionLabel = AddLabel(24, 162, 592, 22, Dim, "");

            var newsTitle = AddLabel(24, 194, 592, 20, DarkGold, "NOUVEAUTÉS");
            newsTitle.Font = new Font("Segoe UI", 9f, FontStyle.Bold);

            news = new TextBox();
            news.SetBounds(24, 216, 592, 160);
            news.Multiline = true;
            news.ReadOnly = true;
            news.ScrollBars = ScrollBars.Vertical;
            news.BorderStyle = BorderStyle.FixedSingle;
            news.BackColor = PanelColor;
            news.ForeColor = TextColor;
            news.Font = new Font("Segoe UI", 9.5f);
            news.TabStop = false;
            Controls.Add(news);

            statusLabel = AddLabel(24, 386, 592, 22, TextColor, "");

            bar = new ProgressStrip();
            bar.SetBounds(24, 412, 592, 6);
            bar.BackColor = PanelColor;
            bar.ForeColor = Gold;
            bar.Visible = false;
            Controls.Add(bar);

            checkButton = AddButton("Rechercher une mise à jour", 24, 434, 210, 40);
            checkButton.Click += async (s, e) => await CheckForUpdates();

            playButton = AddButton("JOUER", 436, 428, 180, 52);
            playButton.Font = new Font(TitleFont(), 16f, FontStyle.Bold);
            playButton.Click += (s, e) => Play();
            AcceptButton = playButton;

            closeBox = new CheckBox();
            closeBox.SetBounds(24, 488, 330, 24);
            closeBox.Text = "Fermer le lanceur au démarrage du jeu";
            closeBox.ForeColor = Dim;
            closeBox.Checked = ReadCloseOnPlay();
            closeBox.CheckedChanged += (s, e) => SaveCloseOnPlay(closeBox.Checked);
            Controls.Add(closeBox);

            var link = new LinkLabel();
            link.SetBounds(360, 491, 256, 20);
            link.TextAlign = ContentAlignment.MiddleRight;
            link.Font = new Font("Segoe UI", 8.5f);
            string linkText = "Versions sur GitHub";
            link.Text = linkText + "   ·   Lanceur " + new Version(Program.Version).ToString(2);
            link.LinkArea = new LinkArea(0, linkText.Length);
            link.LinkColor = Dim;
            link.ActiveLinkColor = Gold;
            link.ForeColor = Dim;
            link.LinkClicked += (s, e) => OpenUrl("https://github.com/" + Repo + "/releases");
            Controls.Add(link);

            ResumeLayout(false);

            Shown += async (s, e) =>
            {
                ShowCachedNotes();
                ShowVersions();
                SetBusy(false);
                playButton.Focus();
                RemoveOldLauncher();
                await CheckForUpdates();
            };
        }

        Label AddLabel(int x, int y, int w, int h, Color color, string text)
        {
            var label = new Label();
            label.SetBounds(x, y, w, h);
            label.ForeColor = color;
            label.Text = text;
            Controls.Add(label);
            return label;
        }

        Button AddButton(string text, int x, int y, int w, int h)
        {
            var b = new Button();
            b.SetBounds(x, y, w, h);
            b.Text = text;
            b.FlatStyle = FlatStyle.Flat;
            b.FlatAppearance.BorderColor = DarkGold;
            b.BackColor = PanelColor;
            b.ForeColor = TextColor;
            b.Cursor = Cursors.Hand;
            b.UseVisualStyleBackColor = false;
            Controls.Add(b);
            return b;
        }

        void SetStatus(string text, Color color)
        {
            statusLabel.Text = text;
            statusLabel.ForeColor = color;
        }

        void SetBusy(bool value)
        {
            busy = value;
            if (!value) bar.Visible = false;
            checkButton.Enabled = !value;
            bool canPlay = !value && InstalledVersion() != null;
            playButton.Enabled = canPlay;
            playButton.BackColor = canPlay ? Gold : PanelColor;
            playButton.ForeColor = canPlay ? Color.FromArgb(30, 20, 6) : Dim;
            playButton.FlatAppearance.BorderColor = canPlay ? Color.FromArgb(255, 236, 140) : Color.FromArgb(60, 56, 50);
        }

        void ShowVersions()
        {
            string installed = InstalledVersion();
            versionLabel.Text = "Installée : " + (installed ?? "pas encore") + "        Dernière : " + (latestTag ?? "inconnue");
        }

        void ShowCachedNotes()
        {
            try { if (File.Exists(notesFile)) news.Text = File.ReadAllText(notesFile); } catch (Exception) { }
        }

        void ShowNotes(List<Release> releases)
        {
            var sb = new StringBuilder();
            foreach (Release r in releases.Take(8))
            {
                string date = r.Date.Length >= 10 ? r.Date.Substring(0, 10) : r.Date;
                sb.Append(r.Tag).Append("    ").Append(date).Append("\r\n");
                sb.Append(CleanNotes(r.Notes)).Append("\r\n\r\n");
            }
            news.Text = releases.Count == 0 ? "Aucune version n’a encore été publiée." : sb.ToString().TrimEnd();
            try
            {
                Directory.CreateDirectory(root);
                File.WriteAllText(notesFile, news.Text);
            }
            catch (Exception) { }
        }

        // Les notes de version sont en Markdown : on les affiche en texte simple.
        static string CleanNotes(string markdown)
        {
            var sb = new StringBuilder();
            foreach (string raw in markdown.Replace("\r", "").Split('\n'))
            {
                string line = Regex.Replace(raw, @"\[([^\]]+)\]\([^)]*\)", "$1").Replace("**", "").Replace("`", "").TrimEnd();
                if (line.StartsWith("#")) line = line.TrimStart('#').Trim().ToUpperInvariant();
                sb.Append("   ").Append(line).Append("\r\n");
            }
            return sb.ToString().TrimEnd();
        }

        // --- Mises à jour ------------------------------------------------------------------

        async Task CheckForUpdates()
        {
            if (busy) return;
            SetBusy(true);
            SetStatus("Recherche d’une mise à jour…", TextColor);

            List<Release> releases;
            try
            {
                releases = await FetchReleases();
            }
            catch (Exception)
            {
                SetBusy(false);
                string have = InstalledVersion();
                if (have != null) SetStatus("GitHub est injoignable. Tu peux quand même jouer à la version " + have + ".", Warn);
                else SetStatus("GitHub est injoignable. Connecte-toi à Internet pour installer le jeu.", Warn);
                return;
            }

            ShowNotes(releases);
            Release latest = releases.FirstOrDefault(r => r.Game != null);
            latestTag = latest == null ? null : latest.Tag;
            ShowVersions();
            if (latest == null)
            {
                SetBusy(false);
                SetStatus("Aucune version du jeu n’a encore été publiée.", Dim);
                return;
            }

            if (latest.Launcher != null && await UpdateLauncher(latest.Launcher)) return;

            string installed = InstalledVersion();
            if (installed == latest.Tag)
            {
                SetBusy(false);
                SetStatus("Le jeu est à jour.", Good);
                return;
            }
            if (Process.GetProcessesByName(GameProcess).Length > 0)
            {
                SetBusy(false);
                SetStatus("La version " + latest.Tag + " est sortie. Ferme le jeu, puis clique sur « Rechercher une mise à jour ».", Warn);
                return;
            }

            try
            {
                await InstallGame(latest);
                SetBusy(false);
                SetStatus(installed == null ? "LAN MJC " + latest.Tag + " est installé. Bonne partie !" : "Mis à jour en " + latest.Tag + ".", Good);
            }
            catch (Exception ex)
            {
                SetBusy(false);
                string message = "Le téléchargement a échoué : " + ex.Message;
                if (installed != null) message += " Tu peux jouer à la version " + installed + ".";
                SetStatus(message, Warn);
            }
            ShowVersions();
        }

        async Task<List<Release>> FetchReleases()
        {
            var request = new HttpRequestMessage(HttpMethod.Get, "https://api.github.com/repos/" + Repo + "/releases?per_page=10");
            request.Headers.Accept.ParseAdd("application/vnd.github+json");
            using (var timeout = new CancellationTokenSource(TimeSpan.FromSeconds(20)))
            using (HttpResponseMessage response = await http.SendAsync(request, timeout.Token))
            {
                response.EnsureSuccessStatusCode();
                string json = await response.Content.ReadAsStringAsync();
                var serializer = new JavaScriptSerializer();
                serializer.MaxJsonLength = int.MaxValue;
                var releases = new List<Release>();
                foreach (object item in (object[])serializer.DeserializeObject(json))
                {
                    var r = (Dictionary<string, object>)item;
                    if (Flag(r, "draft") || Flag(r, "prerelease")) continue;
                    var release = new Release { Tag = Str(r, "tag_name"), Notes = Str(r, "body"), Date = Str(r, "published_at") };
                    foreach (object a in (object[])r["assets"])
                    {
                        var d = (Dictionary<string, object>)a;
                        var asset = new Asset { Name = Str(d, "name"), Url = Str(d, "browser_download_url"), Size = Convert.ToInt64(d["size"]) };
                        string digest = Str(d, "digest");
                        if (digest.StartsWith("sha256:")) asset.Sha256 = digest.Substring(7).ToLowerInvariant();
                        if (asset.Name == LauncherAsset) release.Launcher = asset;
                        else if (asset.Name.StartsWith("LAN-MJC-") && asset.Name.EndsWith("-windows.zip")) release.Game = asset;
                    }
                    releases.Add(release);
                }
                return releases;
            }
        }

        static string Str(Dictionary<string, object> d, string key)
        {
            object v;
            return d.TryGetValue(key, out v) && v != null ? v.ToString() : "";
        }

        static bool Flag(Dictionary<string, object> d, string key)
        {
            object v;
            return d.TryGetValue(key, out v) && v is bool && (bool)v;
        }

        async Task InstallGame(Release release)
        {
            Directory.CreateDirectory(root);
            string zip = Path.Combine(root, "telechargement.zip");
            string staging = Path.Combine(root, "preparation");
            string old = Path.Combine(root, "jeu.ancien");

            await Download(release.Game, zip, "Téléchargement de LAN MJC " + release.Tag);
            SetStatus("Installation de la version " + release.Tag + "…", TextColor);
            await Task.Run(() =>
            {
                Verify(release.Game, zip);
                DeleteDirectory(staging);
                ZipFile.ExtractToDirectory(zip, staging);
                if (!File.Exists(Path.Combine(staging, GameExe))) throw new Exception("le téléchargement ne contient pas " + GameExe + ".");
                DeleteDirectory(old);
                if (Directory.Exists(gameDir)) Directory.Move(gameDir, old);
                try
                {
                    Directory.Move(staging, gameDir);
                }
                catch (Exception)
                {
                    if (Directory.Exists(old)) Directory.Move(old, gameDir);
                    throw;
                }
                DeleteDirectory(old);
                File.Delete(zip);
            });
            File.WriteAllText(versionFile, release.Tag);
        }

        // Remplace ce lanceur par celui de la version publiée s'il est plus récent, puis redémarre.
        // Renvoie true quand le redémarrage est lancé.
        async Task<bool> UpdateLauncher(Asset asset)
        {
            string exe = Application.ExecutablePath;
            if (asset.Sha256 == null) return false;
            if (await Task.Run(() => Sha256Of(exe)) == asset.Sha256) return false;

            string fresh = exe + ".new", old = exe + ".old";
            try
            {
                await Download(asset, fresh, "Téléchargement du nouveau lanceur");
                Verify(asset, fresh);
                var theirs = new Version(FileVersionInfo.GetVersionInfo(fresh).FileVersion);
                if (theirs <= new Version(Program.Version))
                {
                    File.Delete(fresh);
                    return false;
                }
                if (File.Exists(old)) File.Delete(old);
                File.Move(exe, old);
                File.Move(fresh, exe);
            }
            catch (Exception)
            {
                // Dossier du lanceur en lecture seule, ou téléchargement raté : on garde celui-ci.
                try { if (!File.Exists(exe) && File.Exists(old)) File.Move(old, exe); } catch (Exception) { }
                try { File.Delete(fresh); } catch (Exception) { }
                return false;
            }
            Process.Start(exe);
            Close();
            return true;
        }

        // L'ancien lanceur peut encore être en train de se fermer quand le nouveau démarre.
        async void RemoveOldLauncher()
        {
            string old = Application.ExecutablePath + ".old";
            for (int i = 0; i < 20 && File.Exists(old); i++)
            {
                try { File.Delete(old); return; } catch (Exception) { }
                await Task.Delay(500);
            }
        }

        async Task Download(Asset asset, string path, string label)
        {
            bar.Value = 0f;
            bar.Visible = true;
            using (HttpResponseMessage response = await http.GetAsync(asset.Url, HttpCompletionOption.ResponseHeadersRead))
            {
                response.EnsureSuccessStatusCode();
                long total = response.Content.Headers.ContentLength ?? asset.Size;
                using (Stream input = await response.Content.ReadAsStreamAsync())
                using (FileStream output = File.Create(path))
                {
                    var buffer = new byte[81920];
                    long done = 0;
                    int read;
                    DateTime shown = DateTime.MinValue;
                    while ((read = await input.ReadAsync(buffer, 0, buffer.Length)) > 0)
                    {
                        await output.WriteAsync(buffer, 0, read);
                        done += read;
                        if ((DateTime.UtcNow - shown).TotalMilliseconds > 100)
                        {
                            shown = DateTime.UtcNow;
                            ShowProgress(label, done, total);
                        }
                    }
                    ShowProgress(label, done, total);
                }
            }
        }

        void ShowProgress(string label, long done, long total)
        {
            const double MB = 1024.0 * 1024.0;
            if (total > 0)
            {
                bar.Value = (float)done / total;
                SetStatus(string.Format("{0}…   {1:0.0} / {2:0.0} Mo", label, done / MB, total / MB), TextColor);
            }
            else
            {
                SetStatus(string.Format("{0}…   {1:0.0} Mo", label, done / MB), TextColor);
            }
        }

        static void Verify(Asset asset, string path)
        {
            if (asset.Sha256 != null)
            {
                if (Sha256Of(path) != asset.Sha256) throw new Exception("le fichier a été abîmé en route. Réessaie.");
            }
            else if (asset.Size > 0 && new FileInfo(path).Length != asset.Size)
            {
                throw new Exception("le fichier est incomplet. Réessaie.");
            }
        }

        static string Sha256Of(string path)
        {
            using (FileStream stream = File.OpenRead(path))
            using (SHA256 sha = SHA256.Create())
            {
                return BitConverter.ToString(sha.ComputeHash(stream)).Replace("-", "").ToLowerInvariant();
            }
        }

        static void DeleteDirectory(string path)
        {
            if (Directory.Exists(path)) Directory.Delete(path, true);
        }

        // --- Jeu et réglages --------------------------------------------------------------

        string InstalledVersion()
        {
            try
            {
                if (!File.Exists(Path.Combine(gameDir, GameExe)) || !File.Exists(versionFile)) return null;
                return File.ReadAllText(versionFile).Trim();
            }
            catch (Exception)
            {
                return null;
            }
        }

        void Play()
        {
            string exe = Path.Combine(gameDir, GameExe);
            if (busy || !File.Exists(exe)) return;
            try
            {
                var start = new ProcessStartInfo(exe);
                start.WorkingDirectory = gameDir;
                Process.Start(start);
            }
            catch (Exception ex)
            {
                SetStatus("Impossible de lancer le jeu : " + ex.Message, Warn);
                return;
            }
            if (closeBox.Checked) Close();
            else SetStatus("LAN MJC est lancé. Que les trahisons commencent !", Good);
        }

        bool ReadCloseOnPlay()
        {
            try { return !File.Exists(settingsFile) || File.ReadAllText(settingsFile).Trim() != "fermer_au_lancement=0"; }
            catch (Exception) { return true; }
        }

        void SaveCloseOnPlay(bool value)
        {
            try
            {
                Directory.CreateDirectory(root);
                File.WriteAllText(settingsFile, value ? "fermer_au_lancement=1" : "fermer_au_lancement=0");
            }
            catch (Exception) { }
        }

        static void OpenUrl(string url)
        {
            try { Process.Start(url); } catch (Exception) { }
        }
    }

    // Une fine barre dorée pour la progression des téléchargements.
    class ProgressStrip : Control
    {
        float value;

        public ProgressStrip()
        {
            SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.UserPaint, true);
        }

        public float Value
        {
            get { return value; }
            set { this.value = Math.Max(0f, Math.Min(1f, value)); Invalidate(); }
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            e.Graphics.Clear(BackColor);
            using (var brush = new SolidBrush(ForeColor))
                e.Graphics.FillRectangle(brush, 0, 0, (int)(ClientSize.Width * value), ClientSize.Height);
        }
    }

    // La bannière : nuit bleue, filets dorés, blason et titre gravé.
    class Header : Control
    {
        Bitmap shield;

        public Header()
        {
            SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.UserPaint | ControlStyles.ResizeRedraw, true);
            try
            {
                using (Stream s = Assembly.GetExecutingAssembly().GetManifestResourceStream("blason.png"))
                using (var lu = new Bitmap(s))
                    shield = new Bitmap(lu); // copie : GDI+ veut garder le flux ouvert sinon
            }
            catch (Exception) { }
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            float scale = g.DpiX / 96f;
            int w = ClientSize.Width, h = ClientSize.Height;

            using (var sky = new LinearGradientBrush(new Rectangle(0, 0, w, h), Color.FromArgb(28, 40, 78), Color.FromArgb(6, 9, 20), 90f))
                g.FillRectangle(sky, 0, 0, w, h);
            var rng = new Random(11);
            for (int i = 0; i < 50; i++)
            {
                int a = rng.Next(40, 140);
                using (var star = new SolidBrush(Color.FromArgb(a, 230, 236, 255)))
                    g.FillRectangle(star, rng.Next(w), rng.Next((int)(h * 0.7)), scale, scale);
            }

            // Double filet doré en bas de la bannière.
            using (var gold = new Pen(LauncherForm.Gold, 2 * scale))
            using (var dark = new Pen(LauncherForm.DarkGold, 1 * scale))
            {
                g.DrawLine(gold, 0, h - 6 * scale, w, h - 6 * scale);
                g.DrawLine(dark, 0, h - 2 * scale, w, h - 2 * scale);
            }

            float iconSize = 104 * scale;
            float x = 22 * scale;
            if (shield != null)
            {
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.DrawImage(shield, new Rectangle((int)x, (int)((h - iconSize) / 2 - 4 * scale), (int)iconSize, (int)iconSize));
                x += iconSize + 16 * scale;
            }

            g.TextRenderingHint = TextRenderingHint.AntiAliasGridFit;
            string family = LauncherForm.TitleFont();
            using (var title = new Font(family, 38f, FontStyle.Bold))
            using (var subtitle = new Font(family, 11.5f))
            using (var shadow = new SolidBrush(Color.FromArgb(170, 0, 0, 0)))
            using (var light = new SolidBrush(Color.FromArgb(225, 214, 180)))
            {
                float y = 22 * scale;
                SizeF size = g.MeasureString("LAN MJC", title);
                var box = new RectangleF(x, y, size.Width, size.Height);
                using (var goldText = new LinearGradientBrush(box, Color.FromArgb(255, 244, 170), Color.FromArgb(196, 132, 20), 90f))
                {
                    g.DrawString("LAN MJC", title, shadow, x + 3 * scale, y + 3 * scale);
                    g.DrawString("LAN MJC", title, goldText, x, y);
                }
                const string tagline = "Quêtes secrètes  ·  Warcraft III  ·  Alliance libre";
                float sy = y + size.Height - 6 * scale;
                g.DrawString(tagline, subtitle, shadow, x + 4 * scale, sy + 1 * scale);
                g.DrawString(tagline, subtitle, light, x + 3 * scale, sy);
            }
        }
    }
}
