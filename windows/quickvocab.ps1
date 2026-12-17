# QuickVocab for Windows: hover to name UI elements. UI Automation only: no screenshots, no network.
# Keep this file ASCII: Windows PowerShell 5.1 misreads UTF-8 without a BOM.
param([switch]$SelfTest)
$ErrorActionPreference = 'Stop'
$path = Join-Path $PSScriptRoot '..\glossary\terms.json'
$glossary = Get-Content -Raw -Encoding UTF8 $path | ConvertFrom-Json

# Windows PowerShell 5.1 hands a JSON array over as ONE object; foreach unrolls it (found by CI: 1 concept instead of 99).
$raw = Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot '..\glossary\concepts.json') | ConvertFrom-Json
$concepts = @(foreach ($c in $raw) { $c })
$stop = 'what','that','this','with','when','word','term','called','does','have','from','thing','make','like','your','about','which','where','there','their'
function Get-Norm($s) { -join ($s.ToLower().ToCharArray() | Where-Object { [char]::IsLetterOrDigit($_) -or $_ -eq '+' -or $_ -eq '*' }) }
# Typed lookup: exact name beats prefix beats words inside the definition; a question in plain words scores by shared words.
function Search-Concepts($q) {
  $n = Get-Norm $q
  if (-not $n) { return @() }
  $ws = @($q.ToLower() -split '[^a-z]+' | Where-Object { $_.Length -gt 3 -and $stop -notcontains $_ })
  $scored = foreach ($c in $concepts) {
    $names = @($c.term) + @($c.aka) | ForEach-Object { Get-Norm $_ }
    $s = 0
    if ($names -contains $n) { $s = 4 }
    elseif (@($names | Where-Object { $_.StartsWith($n) }).Count) { $s = 3 }
    elseif (@($names | Where-Object { $_.Contains($n) }).Count) { $s = 2 }
    elseif ((Get-Norm $c.what).Contains($n) -or $c.area.Contains($n)) { $s = 1 }
    $hay = ($c.what + ' ' + $c.say + ' ' + ($c.aka -join ' ')).ToLower()
    $o = @($ws | Where-Object { $hay.Contains($_.TrimEnd('s')) }).Count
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
  static Proc proc = Callback; static IntPtr hook; static bool down; public static bool Clicked; public static int L, T, R, B;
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
      if (x >= L && x < R && y >= T && y < B) return CallNextHookEx(hook, code, w, l);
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
  $r = @(Search-Concepts 'agg')
  Check ($concepts.Count -eq 99) "all 99 concepts load, got $($concepts.Count)"
  Check ($r.Count -gt 0 -and $r[0].term -eq 'Aggro') ('prefix search: got ' + $r.Count + ' results: ' + (($r | Select-Object -First 3 | ForEach-Object { $_.term }) -join ', ') + ' | concepts loaded: ' + $concepts.Count + ' | type ' + $concepts.GetType().Name)
  $asks = @{ 'limit how many requests one user can make' = 'Rate limiting'; 'keeping a copy of slow results' = 'Cache'
             'two things waiting on each other' = 'Deadlock'; 'enemy wants to attack me' = 'Aggro'
             'wait before I can use the ability again' = 'Cooldown'; 'snapping back because of lag' = 'Rubber banding'
             'run on a schedule' = 'Cron job'; 'on screen health and ammo' = 'HUD' }
  foreach ($q in $asks.Keys) { Check (@(Search-Concepts $q | Select-Object -First 3 | ForEach-Object { $_.term }) -contains $asks[$q]) "ask: $q" }
  foreach ($k in $roles.Values) { Check ($glossary.PSObject.Properties[$k]) "glossary has $k" }
  'selftest ok'
  exit 0
}

# shortcut: system DPI only, so the outline can drift on a second monitor with different scaling; move to per-monitor DPI if it does.
[void][Overlay]::SetProcessDPIAware()

$card = New-Object Overlay
$card.BackColor = [Drawing.Color]::FromArgb(32, 32, 32)
$text = New-Object Windows.Forms.Label
$text.AutoSize = $true
$text.MaximumSize = New-Object Drawing.Size 420, 0
$text.ForeColor = [Drawing.Color]::White
$text.Font = New-Object Drawing.Font 'Segoe UI', 11
$text.Location = New-Object Drawing.Point 12, 10
$text.UseMnemonic = $false
$card.Controls.Add($text)
$edges = 1..4 | ForEach-Object { $f = New-Object Overlay; $f.BackColor = [Drawing.Color]::Orange; $f }

$state = @{ On = $true; Say = ''; Held = 0; Inspect = $false; Pinned = $false }
function Hide-All { $card.Hide(); $edges | ForEach-Object { $_.Hide() } }
function Stop-Inspect { [ClickTrap]::Stop(); $state.Inspect = $false; $state.Pinned = $false; $tray.Text = 'QuickVocab'; Sync-UI }
$lookup = New-Object Windows.Forms.Form
$lookup.Text = 'QuickVocab'; $lookup.Size = New-Object Drawing.Size 500, 420; $lookup.StartPosition = 'CenterScreen'; $lookup.TopMost = $true
$box = New-Object Windows.Forms.TextBox
$box.Dock = 'Top'; $box.Font = New-Object Drawing.Font 'Segoe UI', 12
$out = New-Object Windows.Forms.Label
$out.Dock = 'Fill'; $out.Padding = New-Object Windows.Forms.Padding 8; $out.Font = New-Object Drawing.Font 'Segoe UI', 10; $out.UseMnemonic = $false
$bar = New-Object Windows.Forms.Panel
$bar.Dock = 'Top'; $bar.Height = 36
$liveBox = New-Object Windows.Forms.CheckBox
$liveBox.Text = 'Live view'; $liveBox.Checked = $true; $liveBox.Location = New-Object Drawing.Point 8, 8; $liveBox.AutoSize = $true
$clickBox = New-Object Windows.Forms.CheckBox
$clickBox.Text = 'Pin on click'; $clickBox.Location = New-Object Drawing.Point 110, 8; $clickBox.AutoSize = $true
$quitBtn = New-Object Windows.Forms.Button
$quitBtn.Text = 'Quit'; $quitBtn.Anchor = 'Top,Right'; $quitBtn.Location = New-Object Drawing.Point 400, 4
$quitBtn.add_Click({ Exit-QuickVocab })
$liveBox.add_Click({ if ($liveBox.Checked -ne $state.On) { Switch-QuickVocab } })
$clickBox.add_Click({ if ($clickBox.Checked -ne $state.Inspect) { Switch-Inspect } })
$bar.Controls.AddRange(@($liveBox, $clickBox, $quitBtn))
$hint = "Point at anything on screen: its name appears in a card by your pointer.`n`nOr type above: a word (hitbox, middleware) or a question (enemy wants to attack me).`n`nPin on click: your click pins the name and copies the request instead of pressing the button. Esc turns it off."
$out.Text = $hint
$lookup.Controls.Add($out); $lookup.Controls.Add($box); $lookup.Controls.Add($bar)
$box.add_TextChanged({
  $hits = @(Search-Concepts $box.Text | Select-Object -First 4)
  $lq = [string][char]0x201C; $rq = [string][char]0x201D
  $out.Text = if (-not $box.Text) { $hint } elseif (-not $hits.Count) { "Nothing yet for $lq$($box.Text)$rq. Add it to glossary\concepts.json." }
              else { ($hits | ForEach-Object { "$($_.term)  ($($_.area))`n$($_.what)`n$lq$($_.say)$rq" }) -join "`n`n" }
  if ($hits.Count) { $state.Say = $hits[0].say }
})
$lookup.add_FormClosing({ param($s, $e) $e.Cancel = $true; $s.Hide() })
function Open-Lookup { $lookup.Show(); $lookup.Activate(); $box.Focus() }
function Sync-UI { $liveBox.Checked = $state.On; $clickBox.Checked = $state.Inspect }
function Exit-QuickVocab { $tray.Visible = $false; [Windows.Forms.Application]::Exit() }
function Switch-Inspect {
  if ($state.Inspect) { Stop-Inspect; return }
  if (-not [ClickTrap]::Start()) { return }
  $state.On = $true; $state.Inspect = $true; $tray.Text = 'QuickVocab: inspecting (Esc to exit)'
  Sync-UI
  $tray.ShowBalloonTip(3000, 'Pin on click', 'Click to pin a name (the request is copied). Esc exits. Ctrl+click passes through.', 'Info')
}
function Switch-QuickVocab { Stop-Inspect; $state.On = -not $state.On; if (-not $state.On) { Hide-All }; Sync-UI }
function Copy-Request { if ($state.On -and $state.Say) { [Windows.Forms.Clipboard]::SetText($state.Say) } }

$tray = New-Object Windows.Forms.NotifyIcon
$tray.Icon = [Drawing.SystemIcons]::Information
$tray.Text = 'QuickVocab'
$menu = New-Object Windows.Forms.ContextMenuStrip
$menu.Items.Add('Live view off / on  (Ctrl+Alt+V)').add_Click({ Switch-QuickVocab })
$menu.Items.Add('Look up a term...  (Ctrl+Alt+L)').add_Click({ Open-Lookup })
$menu.Items.Add('Pin on click  (Ctrl+Alt+I)').add_Click({ Switch-Inspect })
$menu.Items.Add('Open window').add_Click({ Open-Lookup })
$menu.Items.Add('Quit QuickVocab  (Ctrl+Alt+Q)').add_Click({ Exit-QuickVocab })
$tray.ContextMenuStrip = $menu
$tray.Visible = $true
$tray.add_DoubleClick({ Open-Lookup })

# Never reads ValuePattern, so typed text and passwords are not touched.
function Get-Node($e) {
  $c = $e.Current
  @{ Type = $c.ControlType.ProgrammaticName -replace '^ControlType\.'; Label = $c.Name; Class = $c.ClassName
     Web = 'Chrome','Gecko' -contains $c.FrameworkId; Password = $c.IsPassword; Rect = $c.BoundingRectangle; Pid = $c.ProcessId }
}
function Update-Overlay {
  $m = [Windows.Forms.Cursor]::Position
  $el = [Windows.Automation.AutomationElement]::FromPoint((New-Object Windows.Point $m.X, $m.Y))
  $walker = [Windows.Automation.TreeWalker]::ControlViewWalker
  $chain = @()
  while ($el -and $chain.Count -lt 10) {
    if ($el -eq [Windows.Automation.AutomationElement]::RootElement) { break }
    $n = Get-Node $el
    if ($n.Pid -eq $PID) { return }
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
  $text.Text = "$($term.Name)`n$($term.Say)`n$(($crumbs | Select-Object -Last 4) -join ' > ')"
  $w = $text.PreferredWidth + 24; $h = $text.PreferredHeight + 20
  $screen = [Windows.Forms.Screen]::FromPoint($m).WorkingArea
  $x = $m.X + 18; if ($x + $w -gt $screen.Right) { $x = $m.X - 18 - $w }
  $y = $m.Y + 22; if ($y + $h -gt $screen.Bottom) { $y = $m.Y - 18 - $h }
  $card.SetBounds($x, $y, $w, $h)
  $card.Show()

  $r = $chain[$i].Rect
  if ($r.IsEmpty) { $edges | ForEach-Object { $_.Hide() }; return }
  $l = [int]$r.X; $t = [int]$r.Y; $rw = [int]$r.Width; $rh = [int]$r.Height
  $strips = @(@(($l-2), ($t-2), ($rw+4), 2), @(($l-2), ($t+$rh), ($rw+4), 2), @(($l-2), $t, 2, $rh), @(($l+$rw), $t, 2, $rh))
  for ($k = 0; $k -lt 4; $k++) { $s = $strips[$k]; $edges[$k].Show(); $edges[$k].SetBounds($s[0], $s[1], $s[2], $s[3]) }
}

$timer = New-Object Windows.Forms.Timer
$timer.Interval = 150
$timer.add_Tick({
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
