# QuickVocab for Windows: hover to name UI elements. UI Automation only: no screenshots, no network.
# Keep this file ASCII: Windows PowerShell 5.1 misreads UTF-8 without a BOM.
param([switch]$SelfTest)
$ErrorActionPreference = 'Stop'
$path = Join-Path $PSScriptRoot '..\glossary\terms.json'
$glossary = Get-Content -Raw -Encoding UTF8 $path | ConvertFrom-Json

# Windows PowerShell 5.1 hands a JSON array over as ONE object; foreach unrolls it (found by CI: 1 concept instead of 99).
$data = Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot '..\glossary\concepts.json')
$raw = $data | ConvertFrom-Json
$concepts = @(foreach ($c in $raw) { $c })
$stop = 'what','that','this','with','when','word','term','called','does','have','from','thing','make','like','your','about','which','where','there','their'
function Get-Norm($s) { -join ($s.ToLower().ToCharArray() | Where-Object { [char]::IsLetterOrDigit($_) -or $_ -eq '+' -or $_ -eq '*' }) }
# Normalize the shared glossary once instead of once per character typed.
$conceptIndex = foreach ($entry in $concepts) {
  [pscustomobject]@{
    Concept = $entry
    Names = @(@($entry.term) + @($entry.aka) | ForEach-Object { Get-Norm $_ })
    Summary = Get-Norm $entry.what
    Hay = ($entry.what + ' ' + $entry.say + ' ' + ($entry.aka -join ' ')).ToLower()
  }
}
# Typed lookup: exact name beats prefix beats words inside the definition; a question in plain words scores by shared words.
function Search-Concepts($q) {
  $n = Get-Norm $q
  if (-not $n) { return @() }
  $ws = @($q.ToLower() -split '[^a-z]+' | Where-Object { $_.Length -gt 3 -and $stop -notcontains $_ })
  $scored = foreach ($entry in $conceptIndex) {
    $c = $entry.Concept
    $names = $entry.Names
    $s = 0
    if ($names -contains $n) { $s = 4 }
    else {
      foreach ($name in $names) {
        if ($name.StartsWith($n)) { $s = 3; break }
        if ($name.Contains($n)) { $s = 2 }
      }
      if (!$s -and ($entry.Summary.Contains($n) -or $c.area.Contains($n))) { $s = 1 }
    }
    $o = 0
    foreach ($word in $ws) { if ($entry.Hay.Contains($word.TrimEnd('s'))) { $o++ } }
    if ($s * 10 + $o -gt 0) { [pscustomobject]@{ C = $c; Score = $s * 10 + $o } }
  }
  @($scored | Sort-Object Score -Descending | ForEach-Object { $_.C })
}

# UI Automation control type -> glossary key (the glossary uses the macOS role names)
$roles = @{
  Button='role:AXButton'; SplitButton='role:AXMenuButton'; CheckBox='role:AXCheckBox'; RadioButton='role:AXRadioButton'
  ComboBox='role:AXComboBox'; Edit='role:AXTextField'; Document='role:AXWebArea'; Text='role:AXStaticText'
  Hyperlink='role:AXLink'; Image='role:AXImage'; Slider='role:AXSlider'; Thumb='role:AXValueIndicator'
  ProgressBar='role:AXProgressIndicator'; Tab='role:AXTabGroup'; TabItem='subrole:AXTabButton'; ToolBar='role:AXToolbar'
  MenuBar='role:AXMenuBar'; Menu='role:AXMenu'; MenuItem='role:AXMenuItem'; Window='role:AXWindow'
  ScrollBar='role:AXScrollBar'; Table='role:AXTable'; DataGrid='role:AXTable'; Tree='role:AXOutline'
  List='role:AXList'; ListItem='role:AXRow'; DataItem='role:AXRow'; TreeItem='role:AXRow'
  Spinner='role:AXIncrementor'; Pane='role:AXGroup'; Group='role:AXGroup'; Custom='role:AXGroup'; ToolTip='class:tooltip'
}
$controls = 'Button','Hyperlink','MenuItem','CheckBox','RadioButton','SplitButton','TabItem'

# Last word of a class is what it is: "card-title" is a title, "user-card" is a card.
function Get-ClassKeys($classes) {
  foreach ($c in ($classes -split '\s+')) {
    $w = @((($c -creplace '([a-z])([A-Z])', '$1 $2').ToLower() -split '[^a-z]+') | Where-Object { $_ })
    if ($w.Count) { 'class:' + $w[-1] }
  }
}
function Get-Term($n) {
  $keys = @()
  if ($n.Web) { $keys += @(Get-ClassKeys $n.Class) }
  if ($n.Password) { $keys += 'subrole:AXSecureTextField' }
  if ($roles[$n.Type]) { $keys += $roles[$n.Type] }
  $label = ''
  if ($n.Label -and $n.Label.Length -le 30) { $label = [string][char]0x201C + $n.Label + [char]0x201D }
  foreach ($k in $keys) {
    $e = $glossary.PSObject.Properties[$k]
    if ($e) {
      $say = if ($label) { $e.Value[1].Replace('{label}', $label) } else { $e.Value[1].Replace('{label} ', '') }
      return @{ Name = $e.Value[0]; Say = $say }
    }
  }
  return @{ Name = $n.Type; Say = "Change this $($n.Type.ToLower())." }
}
# PowerShell's UI Automation reports classic Win32 and WinForms controls as plain panes, so read their window class instead.
# A BUTTON window is also a checkbox, radio button or group box, told apart by its style bits.
function Get-ClassicType($class, $style) {
  if ($class -notmatch '^(?:WindowsForms10\.)?(BUTTON|EDIT|RichEdit\w*|STATIC|COMBOBOX|LISTBOX|msctls_trackbar32|msctls_progress32|SysListView32|SysTreeView32|SysTabControl32)(?:\.|$)') { return $null }
  switch -Wildcard ($Matches[1]) {
    'BUTTON' { $b = $style -band 0xF; if (2,3,5,6 -contains $b) { 'CheckBox' } elseif (4,9 -contains $b) { 'RadioButton' } elseif ($b -eq 7) { 'Group' } else { 'Button' } }
    'EDIT' { 'Edit' }  'RichEdit*' { 'Edit' }  'STATIC' { 'Text' }  'COMBOBOX' { 'ComboBox' }  'LISTBOX' { 'List' }
    'msctls_trackbar32' { 'Slider' }  'msctls_progress32' { 'ProgressBar' }  'SysListView32' { 'List' }  'SysTreeView32' { 'Tree' }  'SysTabControl32' { 'Tab' }
  }
}
# $chain[0] is the deepest element. Text or an icon inside a control means the control.
function Select-Index($chain) {
  $first = $chain[0]
  if ('Text','Image','Group','Pane' -notcontains $first.Type) { return 0 }
  if ($first.Web -and @(Get-ClassKeys $first.Class | Where-Object { $glossary.PSObject.Properties[$_] }).Count) { return 0 }
  for ($i = 0; $i -lt [Math]::Min(4, $chain.Count); $i++) { if ($controls -contains $chain[$i].Type) { return $i } }
  return 0
}

Add-Type -AssemblyName System.Windows.Forms, System.Drawing, UIAutomationClient, UIAutomationTypes, WindowsBase
# Click-through, never-focused windows, so the overlay is never what you are hovering.
Add-Type -ReferencedAssemblies System.Windows.Forms, System.Drawing -TypeDefinition @'
using System; using System.Runtime.InteropServices; using System.Windows.Forms;
public class Overlay : Form {
  public Overlay() { FormBorderStyle = FormBorderStyle.None; ShowInTaskbar = false; TopMost = true; StartPosition = FormStartPosition.Manual; }
  protected override bool ShowWithoutActivation { get { return true; } }
  protected override CreateParams CreateParams { get { var p = base.CreateParams; p.ExStyle |= 0x08000000 | 0x00080000 | 0x20 | 0x80 | 0x8; return p; } }
  protected override void OnHandleCreated(EventArgs e) { base.OnHandleCreated(e); SetLayeredWindowAttributes(Handle, 0, 240, 2); }
  [DllImport("user32.dll")] static extern bool SetLayeredWindowAttributes(IntPtr h, uint key, byte alpha, uint flags);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern short GetAsyncKeyState(int key);
}
// Pin on click: left clicks are captured and pinned instead of reaching the app. Ctrl+click passes through.
public static class ClickTrap {
  delegate IntPtr Proc(int code, IntPtr w, IntPtr l);
  static Proc proc = Callback; static IntPtr hook; static bool down; public static bool Clicked; public static int L, T, R, B; public static int Floor = int.MaxValue;
  [DllImport("user32.dll")] static extern IntPtr SetWindowsHookEx(int id, Proc p, IntPtr mod, uint thread);
  [DllImport("user32.dll")] static extern bool UnhookWindowsHookEx(IntPtr h);
  [DllImport("user32.dll")] static extern IntPtr CallNextHookEx(IntPtr h, int code, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] static extern short GetAsyncKeyState(int key);
  [DllImport("kernel32.dll")] static extern IntPtr GetModuleHandle(string name);
  public static bool Start() { if (hook == IntPtr.Zero) hook = SetWindowsHookEx(14, proc, GetModuleHandle(null), 0); return hook != IntPtr.Zero; }
  public static void Stop() { if (hook != IntPtr.Zero) UnhookWindowsHookEx(hook); hook = IntPtr.Zero; down = false; Clicked = false; }
  static IntPtr Callback(int code, IntPtr w, IntPtr l) {
    if (code >= 0 && ((int)w == 0x201 || (int)w == 0x202)) {
      int x = Marshal.ReadInt32(l), y = Marshal.ReadInt32(l, 4);
      if ((x >= L && x < R && y >= T && y < B) || y >= Floor || (GetAsyncKeyState(0x12) & 0x8000) != 0) return CallNextHookEx(hook, code, w, l);
    }
    if (code >= 0 && (int)w == 0x201 && (GetAsyncKeyState(0x11) & 0x8000) == 0) { down = true; Clicked = true; return (IntPtr)1; }
    if (code >= 0 && (int)w == 0x202 && down) { down = false; return (IntPtr)1; }
    return CallNextHookEx(hook, code, w, l);
  }
}
'@
if ($SelfTest) {
  function Check($ok, $what) { if (-not $ok) { throw "selftest failed: $what" } }
  Check ((Get-Term @{Type='Button'; Label='Save'}).Say -like '*Save* button*') 'label'
  Check ((Get-Term @{Type='Button'}).Say -ceq 'Make the button the primary action.') 'no label'
  Check ((Get-Term @{Type='Group'; Web=$true; Class='p-2 user-card'}).Name -eq 'Card') 'web class'
  Check ((Get-Term @{Type='Group'; Web=$true; Class='card-title'}).Name -eq 'Container') 'last word'
  Check ((Get-Term @{Type='Edit'; Password=$true}).Name -eq 'Password field') 'password'
  Check ((Select-Index @(@{Type='Text'}, @{Type='Button'})) -eq 1) 'control wins'
  Check ((Select-Index @(@{Type='Edit'}, @{Type='Button'})) -eq 0) 'field stays'
  Check ((Get-ClassicType 'WindowsForms10.BUTTON.app.0.141b42a_r6_ad1' 0) -eq 'Button') 'classic button'
  Check ((Get-ClassicType 'Button' 3) -eq 'CheckBox') 'classic checkbox'
  Check ((Get-ClassicType 'Edit' 0) -eq 'Edit') 'classic edit'
  Check ($null -eq (Get-ClassicType 'Chrome_WidgetWin_1' 0)) 'not classic'
  $r = @(Search-Concepts 'agg')
  $expected = [regex]::Matches($data, '"term"\s*:').Count
  Check ($expected -ge 167 -and $concepts.Count -eq $expected) "all $expected concepts load, got $($concepts.Count)"
  Check (@($concepts.term | Sort-Object -Unique).Count -eq $expected) 'distinct concepts'
  Check ($r.Count -gt 0 -and $r[0].term -eq 'Aggro') ('prefix search: got ' + $r.Count + ' results: ' + (($r | Select-Object -First 3 | ForEach-Object { $_.term }) -join ', ') + ' | concepts loaded: ' + $concepts.Count + ' | type ' + $concepts.GetType().Name)
  $asks = @{ 'limit how many requests one user can make' = 'Rate limiting'; 'keeping a copy of slow results' = 'Cache'
             'two things waiting on each other' = 'Deadlock'; 'enemy wants to attack me' = 'Aggro'
             'wait before I can use the ability again' = 'Cooldown'; 'snapping back because of lag' = 'Rubber banding'
             'run on a schedule' = 'Cron job'; 'on screen health and ammo' = 'HUD'
             'how far a hit pushes me' = 'Knockback'; 'time to pick up drops' = 'Loot window'
             'delay before the attack hits' = 'Startup'; 'what it sells for' = 'Resale value'
             'when can I roll out of an attack' = 'Cancel window'; 'one organ each from a boss' = 'Loot draft' }
  foreach ($q in $asks.Keys) { Check (@(Search-Concepts $q | Select-Object -First 3 | ForEach-Object { $_.term }) -contains $asks[$q]) "ask: $q" }
  foreach ($k in $roles.Values) { Check ($glossary.PSObject.Properties[$k]) "glossary has $k" }
  'selftest ok'
  exit 0
}

# The window, card, outline and menu copy app/main.swift: same sizes (Mac points = pixels at 100% scaling), same words.
Add-Type -ReferencedAssemblies System.Windows.Forms, System.Drawing -TypeDefinition @'
using System; using System.Drawing; using System.Drawing.Drawing2D; using System.Runtime.InteropServices; using System.Windows.Forms;
public class Toggle : CheckBox {
  public Toggle() { SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer, true); Cursor = Cursors.Hand; }
  protected override void OnPaint(PaintEventArgs e) {
    var g = e.Graphics; g.Clear(Parent.BackColor); g.SmoothingMode = SmoothingMode.AntiAlias;
    int h = Height - 1, w = Width - 1;
    using (var p = new GraphicsPath()) {
      p.AddArc(0, 0, h, h, 90, 180); p.AddArc(w - h, 0, h, h, 270, 180); p.CloseFigure();
      using (var b = new SolidBrush(Checked ? Color.FromArgb(10, 132, 255) : Color.FromArgb(84, 84, 88))) g.FillPath(b, p);
    }
    int d = h - 4; g.FillEllipse(Brushes.White, Checked ? w - d - 2 : 2, 2, d, d);
  }
}
public static class Native {
  [StructLayout(LayoutKind.Sequential)] public struct Pt { public int X, Y; }
  [DllImport("dwmapi.dll")] public static extern int DwmSetWindowAttribute(IntPtr h, int attr, ref int value, int size);
  [DllImport("user32.dll")] public static extern int GetWindowLong(IntPtr h, int index);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern IntPtr SendMessage(IntPtr h, int msg, IntPtr w, string l);
  [DllImport("user32.dll")] static extern IntPtr WindowFromPoint(Pt p);
  [DllImport("user32.dll")] static extern IntPtr GetAncestor(IntPtr h, uint flags);
  public static IntPtr TopWindowAt(int x, int y) { var p = new Pt(); p.X = x; p.Y = y; return GetAncestor(WindowFromPoint(p), 2); }
}
'@
# shortcut: system DPI only, so the outline can drift on a second monitor with different scaling; move to per-monitor DPI if it does.
[void][Overlay]::SetProcessDPIAware()

# One copy only: starting it again just brings the window back, like clicking the Mac Dock icon.
$first = $false
$mutex = New-Object Threading.Mutex($true, 'QuickVocab.Running', [ref]$first)
$showEvent = New-Object Threading.EventWaitHandle($false, [Threading.EventResetMode]::AutoReset, 'QuickVocab.Show')
if (-not $first) { [void]$showEvent.Set(); exit 0 }
[Windows.Forms.Application]::EnableVisualStyles()

$gr = [Drawing.Graphics]::FromHwnd([IntPtr]::Zero); $zoom = $gr.DpiX / 96; $gr.Dispose()
function Px($v) { [int][Math]::Round($v * $zoom) }
function New-Font($size, $style = 'Regular') { New-Object Drawing.Font('Segoe UI', [single]($size * $zoom), [Drawing.FontStyle]$style, [Drawing.GraphicsUnit]::Pixel) }
function Rgb($r, $g, $b) { [Drawing.Color]::FromArgb($r, $g, $b) }
$ink = Rgb 30 30 30; $white = Rgb 236 236 236; $dim = Rgb 152 152 157; $orange = Rgb 255 159 10
$lq = [string][char]0x201C; $rq = [string][char]0x201D; $dots = [string][char]0x2026; $crumbSep = " $([char]0x203A) "

function Set-Round($control, $radius) {
  $d = (Px $radius) * 2; $w = $control.Width; $h = $control.Height
  $p = New-Object Drawing.Drawing2D.GraphicsPath
  $p.AddArc(0, 0, $d, $d, 180, 90); $p.AddArc($w - $d, 0, $d, $d, 270, 90)
  $p.AddArc($w - $d, $h - $d, $d, $d, 0, 90); $p.AddArc(0, $h - $d, $d, $d, 90, 90); $p.CloseFigure()
  $control.Region = New-Object Drawing.Region $p
}
function New-Label($parent, $text, $x, $y, $w, $h, $size, $color, $style = 'Regular') {
  $l = New-Object Windows.Forms.Label
  $l.Text = $text; $l.UseMnemonic = $false; $l.ForeColor = $color; $l.Font = New-Font $size $style
  $l.SetBounds((Px $x), (Px $y), (Px $w), (Px $h))
  $parent.Controls.Add($l)
  $l
}

$card = New-Object Overlay
$card.BackColor = Rgb 40 40 42
$cardName = New-Label $card '' 12 10 316 24 17 $white 'Bold'
$cardSay = New-Label $card '' 12 36 316 18 13 $white
$cardPath = New-Label $card '' 12 56 316 16 11 $dim
$edges = 1..4 | ForEach-Object { $f = New-Object Overlay; $f.BackColor = $orange; $f }
$frames = 1..4 | ForEach-Object { $f = New-Object Overlay; $f.BackColor = $orange; $f }

# "Aa", like the Mac menu bar
$bmp = New-Object Drawing.Bitmap 32, 32
$g = [Drawing.Graphics]::FromImage($bmp)
$g.Clear($ink); $g.TextRenderingHint = 'AntiAliasGridFit'
$g.DrawString('Aa', (New-Object Drawing.Font('Segoe UI', [single]18, [Drawing.FontStyle]::Bold, [Drawing.GraphicsUnit]::Pixel)), [Drawing.Brushes]::White, 1, 3)
$g.Dispose()
$icon = [Drawing.Icon]::FromHandle($bmp.GetHicon())

$lookup = New-Object Windows.Forms.Form
$lookup.Text = 'QuickVocab'; $lookup.Icon = $icon; $lookup.BackColor = $ink
$lookup.FormBorderStyle = 'FixedSingle'; $lookup.MaximizeBox = $false; $lookup.StartPosition = 'CenterScreen'
$lookup.ClientSize = New-Object Drawing.Size (Px 500), (Px 480)
$dark = 1; [void][Native]::DwmSetWindowAttribute($lookup.Handle, 20, [ref]$dark, 4)

function New-Toggle($name, $x) {
  $t = New-Object Toggle
  $t.AccessibleName = $name; $t.BackColor = $ink
  $t.SetBounds((Px $x), (Px 19), (Px 38), (Px 22))
  $lookup.Controls.Add($t)
  $t
}
$liveBox = New-Toggle 'Live view' 12
$null = New-Label $lookup 'Live view' 56 21 110 20 13 $white
$clickBox = New-Toggle 'Pin on click' 182
$null = New-Label $lookup 'Pin on click' 226 21 110 20 13 $white
$liveBox.Checked = $true

$field = New-Object Windows.Forms.Panel
$field.BackColor = Rgb 50 50 52
$field.SetBounds((Px 12), (Px 56), (Px 476), (Px 28))
Set-Round $field 7
$null = New-Label $field ([string][char]0x2315) 6 3 20 22 16 $dim
$box = New-Object Windows.Forms.TextBox
$box.BorderStyle = 'None'; $box.BackColor = $field.BackColor; $box.ForeColor = $white; $box.Font = New-Font 13
$box.SetBounds((Px 28), (Px 5), (Px 440), (Px 20))
$field.Controls.Add($box)
$lookup.Controls.Add($field)
[void][Native]::SendMessage($box.Handle, 0x1501, [IntPtr]1, "Ask: a word or a question (hitbox, rate limit$dots)")

$hint = "Point at anything on screen: its name appears in a card by your pointer.`n`nOr type above. A word (hitbox, middleware) or a question (enemy wants to attack me, keeping a copy of slow results).`n`nPin on click: your click pins the name and copies the request instead of pressing the button. Esc turns it off."
$out = New-Label $lookup $hint 12 98 476 370 13 $white

$box.add_TextChanged({
  $q = $box.Text
  $matchesForQuery = @(Search-Concepts $q | Select-Object -First 4)
  $blocks = @($matchesForQuery | ForEach-Object { "$($_.term)  ($($_.area))`n$($_.what)`n$lq$($_.say)$rq" })
  if ($blocks.Count) { $state.Say = $matchesForQuery[0].say }
  if ($q.Length -gt 1) {
    $blocks += @($glossary.PSObject.Properties | Where-Object { $_.Value[0].ToLower().Contains($q.ToLower()) } | Select-Object -First 2 |
      ForEach-Object { "$($_.Value[0])  (ui)`n$lq$($_.Value[1])$rq" })
  }
  $out.Text = if (-not $q) { $hint } elseif (-not $blocks.Count) { "Nothing yet for $lq$q$rq. Add it to glossary/concepts.json." } else { $blocks -join "`n`n" }
})

$state = @{ On = $true; Say = ''; Held = 0; Inspect = $false; Pinned = $false }
function Hide-All { $card.Hide(); $edges | ForEach-Object { $_.Hide() } }
function Sync-UI {
  $liveBox.Checked = $state.On; $clickBox.Checked = $state.Inspect
  $onItem.Text = if ($state.On) { 'Turn off  (Ctrl+Alt+V)' } else { 'Turn on  (Ctrl+Alt+V)' }
  $tray.Text = if (-not $state.On) { 'QuickVocab (off)' } elseif ($state.Inspect) { 'QuickVocab: pin on click' } else { 'QuickVocab' }
}
function Stop-Inspect { [ClickTrap]::Stop(); $state.Inspect = $false; $state.Pinned = $false; $frames | ForEach-Object { $_.Hide() }; Sync-UI }
function Switch-Inspect {
  if ($state.Inspect) { Stop-Inspect; return }
  if (-not [ClickTrap]::Start()) { Sync-UI; return }
  $state.On = $true; $state.Inspect = $true
  $a = [Windows.Forms.Screen]::PrimaryScreen.WorkingArea; $t = Px 3
  [ClickTrap]::Floor = $a.Bottom   # taskbar clicks pass through, like the Mac menu bar
  $rects = @(@($a.X, $a.Y, $a.Width, $t), @($a.X, ($a.Bottom - $t), $a.Width, $t), @($a.X, $a.Y, $t, $a.Height), @(($a.Right - $t), $a.Y, $t, $a.Height))
  for ($k = 0; $k -lt 4; $k++) { $r = $rects[$k]; $frames[$k].Show(); $frames[$k].SetBounds($r[0], $r[1], $r[2], $r[3]) }
  Sync-UI
}
function Switch-QuickVocab { if ($state.Inspect) { Stop-Inspect }; $state.On = -not $state.On; if (-not $state.On) { Hide-All }; Sync-UI }
function Copy-Request { if ($state.Say) { [Windows.Forms.Clipboard]::SetText($state.Say) } }
function Open-Lookup { $lookup.Show(); $lookup.WindowState = 'Normal'; $lookup.Activate(); $box.Focus() }
function Exit-QuickVocab { $tray.Visible = $false; [Windows.Forms.Application]::Exit() }

$liveBox.add_Click({ if ($liveBox.Checked -ne $state.On) { Switch-QuickVocab } })
$clickBox.add_Click({ if ($clickBox.Checked -ne $state.Inspect) { Switch-Inspect } })
# Any close but quitting or shutting down only hides: a closed form is disposed and could never be reopened.
$lookup.add_FormClosing({ param($s, $e) if ('ApplicationExitCall', 'WindowsShutDown' -notcontains "$($e.CloseReason)") { $e.Cancel = $true; $s.Hide() } })

$tray = New-Object Windows.Forms.NotifyIcon
$tray.Icon = $icon
$tray.Text = 'QuickVocab'
$menu = New-Object Windows.Forms.ContextMenuStrip
$onItem = $menu.Items.Add('Turn off  (Ctrl+Alt+V)'); $onItem.add_Click({ Switch-QuickVocab })
$menu.Items.Add('Pin on click  (Ctrl+Alt+I)').add_Click({ Switch-Inspect })
$menu.Items.Add("Look up a term$dots  (Ctrl+Alt+L)").add_Click({ Open-Lookup })
[void]$menu.Items.Add('-')
$menu.Items.Add('Quit QuickVocab  (Ctrl+Alt+Q)').add_Click({ Exit-QuickVocab })
$tray.ContextMenuStrip = $menu
$tray.Visible = $true
$tray.add_DoubleClick({ Open-Lookup })

# Never reads ValuePattern, so typed text and passwords are not touched.
function Get-Node($e) {
  $c = $e.Current
  $type = $c.ControlType.ProgrammaticName -replace '^ControlType\.'
  if ('Pane','Custom' -contains $type -and $c.NativeWindowHandle) {
    $classic = Get-ClassicType $c.ClassName ([Native]::GetWindowLong([IntPtr]$c.NativeWindowHandle, -16))
    if ($classic) { $type = $classic }
  }
  @{ Type = $type; Label = $c.Name; Class = $c.ClassName
     Web = 'Chrome','Gecko' -contains $c.FrameworkId; Password = $c.IsPassword; Rect = $c.BoundingRectangle; Pid = $c.ProcessId }
}
function Show-Card($name, $say, $path, $m) {
  $w = Px 340
  $y = Px 10
  foreach ($pair in @(@($cardName, $name), @($cardSay, "$lq$say$rq"), @($cardPath, $path))) {
    $label = $pair[0]; $label.Text = $pair[1]
    $size = [Windows.Forms.TextRenderer]::MeasureText($label.Text, $label.Font, (New-Object Drawing.Size (Px 316), 2000), [Windows.Forms.TextFormatFlags]::WordBreak)
    $label.SetBounds((Px 12), $y, (Px 316), $size.Height)
    $y += $size.Height + (Px 1)
  }
  $h = $y + (Px 10)
  $screen = [Windows.Forms.Screen]::FromPoint($m).WorkingArea
  $x = $m.X + (Px 18); if ($x + $w -gt $screen.Right) { $x = $m.X - (Px 18) - $w }
  $top = $m.Y + (Px 18); if ($top + $h -gt $screen.Bottom) { $top = $m.Y - (Px 18) - $h }
  if (-not $card.Visible) { $card.Show() }
  $card.SetBounds($x, $top, $w, $h)
  Set-Round $card 10
}
function Update-Overlay {
  $m = [Windows.Forms.Cursor]::Position
  if ($lookup.Visible -and [Native]::TopWindowAt($m.X, $m.Y) -eq $lookup.Handle) { Hide-All; return }
  $el = [Windows.Automation.AutomationElement]::FromPoint((New-Object Windows.Point $m.X, $m.Y))
  $walker = [Windows.Automation.TreeWalker]::ControlViewWalker
  $chain = @()
  while ($el -and $chain.Count -lt 10) {
    if ($el -eq [Windows.Automation.AutomationElement]::RootElement) { break }
    $n = Get-Node $el
    if ($n.Pid -eq $PID) { Hide-All; return }
    $chain += $n
    $el = $walker.GetParent($el)
  }
  if (-not $chain.Count) { Hide-All; return }
  $i = Select-Index $chain
  $term = Get-Term $chain[$i]
  $state.Say = $term.Say
  $crumbs = @()
  for ($j = $chain.Count - 1; $j -gt $i; $j--) {
    $name = (Get-Term $chain[$j]).Name
    if ($name -ne 'Container' -and $name -ne $crumbs[-1]) { $crumbs += $name }
  }
  Show-Card $term.Name $term.Say (($crumbs | Select-Object -Last 4) -join $crumbSep) $m

  $r = $chain[$i].Rect
  if ($r.IsEmpty) { $edges | ForEach-Object { $_.Hide() }; return }
  $l = [int]$r.X; $t = [int]$r.Y; $rw = [int]$r.Width; $rh = [int]$r.Height; $b = Px 2
  $strips = @(@(($l-$b), ($t-$b), ($rw+2*$b), $b), @(($l-$b), ($t+$rh), ($rw+2*$b), $b), @(($l-$b), $t, $b, $rh), @(($l+$rw), $t, $b, $rh))
  for ($k = 0; $k -lt 4; $k++) { $s = $strips[$k]; if (-not $edges[$k].Visible) { $edges[$k].Show() }; $edges[$k].SetBounds($s[0], $s[1], $s[2], $s[3]) }
}

$timer = New-Object Windows.Forms.Timer
$timer.Interval = 150
$timer.add_Tick({
  if ($showEvent.WaitOne(0)) { Open-Lookup }
  # Ctrl+Alt+V / I / L / Q, acted on once per press
  $held = 0
  if (([Overlay]::GetAsyncKeyState(0x11) -band 0x8000) -and ([Overlay]::GetAsyncKeyState(0x12) -band 0x8000)) {
    foreach ($key in 0x56, 0x49, 0x4C, 0x51) { if ([Overlay]::GetAsyncKeyState($key) -band 0x8000) { $held = $key } }
  }
  $b = if ($lookup.Visible) { $lookup.Bounds } else { [Drawing.Rectangle]::Empty }
  [ClickTrap]::L = $b.Left; [ClickTrap]::T = $b.Top; [ClickTrap]::R = $b.Right; [ClickTrap]::B = $b.Bottom
  $new = $held -ne $state.Held
  $state.Held = $held
  if ($new -and $held -eq 0x56) { Switch-QuickVocab }
  if ($new -and $held -eq 0x4C) { Open-Lookup }
  if ($new -and $held -eq 0x51) { Exit-QuickVocab }
  if ($state.Inspect -and ([Overlay]::GetAsyncKeyState(0x1B) -band 0x8000)) { Stop-Inspect }
  if ($new -and $held -eq 0x49) { Switch-Inspect }
  # A click pins what it landed on until the next click.
  if ([ClickTrap]::Clicked) { [ClickTrap]::Clicked = $false; $state.Pinned = $false; $pin = $true } else { $pin = $false }
  # Elements can vanish mid-read; skip that tick.
  if ($state.On -and -not $held -and -not $state.Pinned) { try { Update-Overlay } catch { Hide-All } }
  if ($pin) { $state.Pinned = $true; Copy-Request }
})
$timer.Start()
Open-Lookup
[Windows.Forms.Application]::Run()
[ClickTrap]::Stop()
