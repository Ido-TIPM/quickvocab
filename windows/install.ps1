# Creates Desktop and Start menu shortcuts to this folder's quickvocab.ps1 and starts it. No admin rights, nothing copied.
$ErrorActionPreference = 'Stop'
$script = Join-Path $PSScriptRoot 'quickvocab.ps1'
Get-ChildItem -Recurse (Split-Path $PSScriptRoot) | Unblock-File   # downloaded zips are marked "from the internet"
$shell = New-Object -ComObject WScript.Shell
foreach ($folder in 'Desktop', 'Programs') {
  $s = $shell.CreateShortcut((Join-Path ([Environment]::GetFolderPath($folder)) 'QuickVocab.lnk'))
  $s.TargetPath = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
  $s.Arguments = "-NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$script`""
  $s.WorkingDirectory = Split-Path $PSScriptRoot; $s.WindowStyle = 7; $s.Description = 'QuickVocab'
  $s.Save()
}
Start-Process (Join-Path ([Environment]::GetFolderPath('Desktop')) 'QuickVocab.lnk')
