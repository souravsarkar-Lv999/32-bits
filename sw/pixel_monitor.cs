using System;
using System.Drawing;
using System.IO;
using System.Windows.Forms;

public class PixelMonitor : Form {
    private const int GRID_W = 64;
    private const int GRID_H = 32;
    private const int SCALE  = 10; // 640 x 320 window

    private int[] pixels = new int[GRID_W * GRID_H];
    private Timer refreshTimer;
    private string btnPath;
    private string framePath;

    private static string ResolvePath(string name) {
        if (File.Exists(name)) return Path.GetFullPath(name);
        string baseDir = AppDomain.CurrentDomain.BaseDirectory;
        string p1 = Path.Combine(baseDir, name);
        if (File.Exists(p1)) return p1;
        string p2 = Path.GetFullPath(Path.Combine(baseDir, "..", name));
        if (File.Exists(p2)) return p2;
        string p3 = Path.GetFullPath(Path.Combine(Environment.CurrentDirectory, "..", name));
        if (File.Exists(p3)) return p3;
        return Path.Combine(baseDir, "..", name);
    }

    public PixelMonitor() {
        this.Text = "RISC-V Snake (Live Vivado Hardware Co-Sim)";
        this.ClientSize = new Size(GRID_W * SCALE, GRID_H * SCALE);
        this.FormBorderStyle = FormBorderStyle.FixedSingle;
        this.MaximizeBox = false;
        this.BackColor = Color.Black;
        this.DoubleBuffered = true;

        btnPath = ResolvePath("buttons.txt");
        framePath = ResolvePath("frame_screen.txt");

        // Initialize buttons with 0 (neutral)
        try {
            File.WriteAllText(btnPath, "0");
        } catch { }

        // Key event handler: W, S, A, D and Arrow Keys
        this.KeyDown += (s, e) => {
            int code = 0;
            if (e.KeyCode == Keys.W || e.KeyCode == Keys.Up) code = 1;         // btn_up
            else if (e.KeyCode == Keys.S || e.KeyCode == Keys.Down) code = 2;  // btn_down
            else if (e.KeyCode == Keys.A || e.KeyCode == Keys.Left) code = 4;  // btn_left
            else if (e.KeyCode == Keys.D || e.KeyCode == Keys.Right) code = 8; // btn_right

            if (code != 0) {
                try {
                    File.WriteAllText(btnPath, code.ToString());
                } catch { }
            }
        };

        this.KeyUp += (s, e) => {
            if (e.KeyCode == Keys.W || e.KeyCode == Keys.Up ||
                e.KeyCode == Keys.S || e.KeyCode == Keys.Down ||
                e.KeyCode == Keys.A || e.KeyCode == Keys.Left ||
                e.KeyCode == Keys.D || e.KeyCode == Keys.Right) {
                try {
                    File.WriteAllText(btnPath, "0");
                } catch { }
            }
        };

        // Screen refresh timer: reads Vivado's frame.txt with shared read/write access
        refreshTimer = new Timer();
        refreshTimer.Interval = 30; // ~33 FPS refresh
        refreshTimer.Tick += (s, e) => {
            try {
                if (File.Exists(framePath)) {
                    using (FileStream fs = new FileStream(framePath, FileMode.Open, FileAccess.Read, FileShare.ReadWrite))
                    using (StreamReader sr = new StreamReader(fs)) {
                        string content = sr.ReadToEnd().Trim();
                        int len = Math.Min(content.Length, pixels.Length);
                        for (int i = 0; i < len; i++) {
                            char c = content[i];
                            if (c == '2') pixels[i] = 2;
                            else if (c == '1') pixels[i] = 1;
                            else pixels[i] = 0;
                        }
                    }
                    this.Invalidate();
                }
            } catch { }
        };
        refreshTimer.Start();
    }

    protected override void OnPaint(PaintEventArgs e) {
        Graphics g = e.Graphics;
        Brush whiteBrush = Brushes.White;
        Brush redBrush   = Brushes.Red;

        for (int y = 0; y < GRID_H; y++) {
            for (int x = 0; x < GRID_W; x++) {
                int val = pixels[y * GRID_W + x];
                if (val == 1) {
                    g.FillRectangle(whiteBrush, x * SCALE, y * SCALE, SCALE - 1, SCALE - 1);
                } else if (val == 2) {
                    g.FillRectangle(redBrush, x * SCALE, y * SCALE, SCALE - 1, SCALE - 1);
                }
            }
        }
    }

    [STAThread]
    public static void Main() {
        Application.EnableVisualStyles();
        Application.Run(new PixelMonitor());
    }
}
