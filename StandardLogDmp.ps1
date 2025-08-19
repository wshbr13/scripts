# Ordner vorbereiten
New-Item -ItemType Directory -Path "C:\temp" -Force -ErrorAction SilentlyContinue | Out-Null
New-Item -ItemType Directory -Path "C:\temp\Standard Logs" -Force -ErrorAction SilentlyContinue | Out-Null
Set-Location "C:\temp\Standard Logs"

# Helper: Append als UTF-8
function Add-U8 { param([string]$Path,[string]$Text) Add-Content -Path $Path -Value $Text -Encoding UTF8 }

# --- Recent Files (heute) ---
$recentFile = "Recent Dumps.txt"
Add-U8 $recentFile "Recent Files Dump (Today)`n*"
$recentPath = "C:\Users\$env:USERNAME\AppData\Roaming\Microsoft\Windows\Recent"
if (Test-Path $recentPath) {
    Get-ChildItem -Path $recentPath -Force -Recurse -ErrorAction SilentlyContinue |
        Where-Object { $_.CreationTime -gt (Get-Date).AddDays(-1) } |
        Sort-Object -Property LastWriteTime -Descending |
        Add-Content -Path $recentFile -Encoding UTF8
} else {
    Add-U8 $recentFile "(Pfad nicht gefunden: $recentPath)"
}

# --- Temp (heute) ---
$tempFile = "Temp Dumps.txt"
Add-U8 $tempFile "Temp Dump (Today)`n*"
$tempPath = "C:\Users\$env:USERNAME\AppData\Local\Temp"
if (Test-Path $tempPath) {
    Get-ChildItem -Path $tempPath -Force -Recurse -ErrorAction SilentlyContinue |
        Where-Object { $_.CreationTime -gt (Get-Date).AddDays(-1) } |
        Sort-Object -Property LastWriteTime -Descending |
        Add-Content -Path $tempFile -Encoding UTF8
} else {
    Add-U8 $tempFile "(Pfad nicht gefunden: $tempPath)"
}

# --- Prefetch: gefiltert nach bestimmten Namen (Dateinamen, nicht Datei-Inhalt) ---
$prefFile = "Prefetch_Dumps.txt"
$prefetchPath = "C:\Windows\Prefetch"

Add-U8 $prefFile "`nFiltered Prefetch Dump`n"
if (Test-Path $prefetchPath) {
    Get-ChildItem -Path $prefetchPath -Force -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match '(?i)(usbdeview|loader|chrome|setup)' } |
        Add-Content -Path $prefFile -Encoding UTF8
} else {
    Add-U8 $prefFile "(Pfad nicht gefunden: $prefetchPath)"
}

Add-U8 $prefFile "`nPossible Bypass Prefetch Dump`n*"
if (Test-Path $prefetchPath) {
    Get-ChildItem -Path $prefetchPath -Force -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match '(?i)(unins|cleaner|DefenderU|curl|wmic|conhost|pip\.exe|xcopy|taskkill|vhd|chrome|setup|vds)' } |
        Add-Content -Path $prefFile -Encoding UTF8
}

$prefTodayFile = "Prefetch Dumps.txt"
Add-U8 $prefTodayFile "`nPrefetch Dump (Today)`n*"
if (Test-Path $prefetchPath) {
    Get-ChildItem -Path $prefetchPath -Force -ErrorAction SilentlyContinue |
        Where-Object { $_.CreationTime -gt (Get-Date).AddDays(-1) } |
        Sort-Object -Property LastWriteTime -Descending |
        Add-Content -Path $prefTodayFile -Encoding UTF8
} else {
    Add-U8 $prefTodayFile "(Pfad nicht gefunden: $prefetchPath)"
}

# --- Systeminfos ---
$sysFile = "Systeminfos.txt"
Add-U8 $sysFile "`nCurrent List of Drive Letters`n"
# WMIC ist veraltet; Get-Volume/Win32_LogicalDisk ist robuster
Get-CimInstance Win32_LogicalDisk |
    Select-Object DeviceID, VolumeName, FileSystem, Size, FreeSpace |
    Format-Table -AutoSize | Out-String | Add-Content -Path $sysFile -Encoding UTF8

Add-U8 $sysFile "`n--- Restart Times of important processes ---`nNo Process above should be restarted after GTA"
Get-Process "searchindexer","carss","lsass","explorer","sgrmbroker","cmd","gta5" -ErrorAction SilentlyContinue |
    Select-Object Name, StartTime |
    Sort-Object -Property StartTime -Descending |
    Format-Table -AutoSize | Out-String | Add-Content -Path $sysFile -Encoding UTF8

Add-U8 $sysFile "`n-List Recording Software running`n"
Get-Process "mirillis","cap","playclaw","XSplit","Screencast","camtasia","datory","nvcontainer","obs64","bdcam","RadeonSoftware","Fraps","CanRecorder","XSplit.Core","ShareX","Action","lightstream","streamlabs","webrtcvad","openbroadcastsoftware","movavi.screen.recorder","icecreamscreenrecorder","smartpixel","d3dgear","gadwinprintscreen","apowersoftfreescreenrecorder","bandicamlauncher","hypercam","loiloilgamerecorder","nchexpressions","captura","vokoscreenNG","simple.screen.recorder","recordsydesktop","kazam","gtk-recordmydesktop","screenstudio","screenkey","jupyter-notebook" -ErrorAction SilentlyContinue |
    Select-Object ProcessName |
    Sort-Object ProcessName |
    Add-Content -Path $sysFile -Encoding UTF8

Add-U8 $sysFile "`n-Systeminfo Dump`n"
systeminfo | Add-Content -Path $sysFile -Encoding UTF8

# --- Crash Dumps/MER (optional, nur wenn vorhanden) ---
$crashFile = "Crash Dumps.txt"
$crashPath = "C:\Users\$env:USERNAME\AppData\Local\CrashDumps"
if (Test-Path $crashPath) {
    dir $crashPath -ErrorAction SilentlyContinue | Sort-Object -Property LastWriteTime -Descending |
        Add-Content -Path $crashFile -Encoding UTF8
} else {
    Add-U8 $crashFile "(Pfad nicht gefunden: $crashPath)"
}

$merPath = "C:\ProgramData\Microsoft\Windows\WER\ReportArchive"
if (Test-Path $merPath) {
    dir $merPath -ErrorAction SilentlyContinue | Sort-Object -Property LastWriteTime -Descending |
        Select-Object * | Add-Content -Path $crashFile -Encoding UTF8
}
