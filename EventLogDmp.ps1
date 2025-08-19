# --- Ordner vorbereiten ---
$base = 'C:\temp'
$reg  = Join-Path $base 'Reg'
$elog = Join-Path $base 'eventlogs'
New-Item -ItemType Directory -Path $base,$reg,$elog -Force | Out-Null
Set-Location $elog

# --- Ausgabedateien (voll qualifiziert) ---
$volFile = Join-Path $elog 'C_Volumes.txt'
$secFile = Join-Path $elog 'EC_Eventlogs.txt'
$crsFile = Join-Path $elog 'C_Crashes.txt'
$jrnlFile = Join-Path $elog 'EC_Journal.txt'

# Einheitliche Append-Helfer (UTF-8)
function Append-Line($text, $path) {
    Add-Content -Path $path -Value $text -Encoding UTF8
}
function Append-Events($events, $path) {
    if ($events) {
        $events | Select-Object TimeCreated, Id, Message | Out-String | Add-Content -Path $path -Encoding UTF8
    } else {
        Append-Line "  (keine Einträge gefunden)" $path
    }
}

# ---------------- Kernel-PnP/Configuration (Volumes/Devices) ----------------
Append-Line "`n420: Volume Deleted`n" $volFile
$e = Get-WinEvent -FilterHashtable @{ LogName='Microsoft-Windows-Kernel-PnP/Configuration'; Id=420 } -MaxEvents 30 -ErrorAction SilentlyContinue
Append-Events $e $volFile

Append-Line "`n410: Volume Created`n" $volFile
$e = Get-WinEvent -FilterHashtable @{ LogName='Microsoft-Windows-Kernel-PnP/Configuration'; Id=410 } -MaxEvents 30 -ErrorAction SilentlyContinue
Append-Events $e $volFile

Append-Line "`n400: Device configured`n" $volFile
$e = Get-WinEvent -FilterHashtable @{ LogName='Microsoft-Windows-Kernel-PnP/Configuration'; Id=400 } -MaxEvents 30 -ErrorAction SilentlyContinue
Append-Events $e $volFile

# ---------------- Security / System (Audit-Start/Stop/Clear) ----------------
Append-Line "`n517: The audit log was cleared`n" $secFile
$e = Get-WinEvent -FilterHashtable @{ LogName='Security'; Id=517 } -MaxEvents 200 -ErrorAction SilentlyContinue
Append-Events $e $secFile

Append-Line "`n1102: The audit log was cleared`n" $secFile
$e = Get-WinEvent -FilterHashtable @{ LogName='Security'; Id=1102 } -MaxEvents 200 -ErrorAction SilentlyContinue
Append-Events $e $secFile

Append-Line "`n6005: The event log service was started`n" $secFile
$e = Get-WinEvent -FilterHashtable @{ LogName='System'; Id=6005 } -MaxEvents 2000 -ErrorAction SilentlyContinue
Append-Events $e $secFile

Append-Line "`n6006: The event log service was stopped`n" $secFile
$e = Get-WinEvent -FilterHashtable @{ LogName='System'; Id=6006 } -MaxEvents 2000 -ErrorAction SilentlyContinue
Append-Events $e $secFile

# ---------------- Application (Crashes / Journal) ----------------
Append-Line "`n1001: Application Hang or Crashed`n" $crsFile
$e = Get-WinEvent -FilterHashtable @{ LogName='Application'; Id=1001 } -MaxEvents 200 -ErrorAction SilentlyContinue
Append-Events $e $crsFile

Append-Line "`n3079: The read journal was cleared`n" $jrnlFile
$e = Get-WinEvent -FilterHashtable @{ LogName='Application'; Id=3079 } -MaxEvents 2000 -ErrorAction SilentlyContinue
Append-Events $e $jrnlFile
