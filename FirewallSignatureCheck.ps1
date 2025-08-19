# Ordner vorbereiten
$OutDir = "C:\temp"
$OutFile = Join-Path $OutDir "firewallrules_sign.txt"
$faPath = "HKLM:\SYSTEM\CurrentControlSet\Services\SharedAccess\Parameters\FirewallPolicy\FirewallRules"

if (-not (Test-Path $OutDir)) {
    New-Item -Path $OutDir -ItemType Directory | Out-Null
}

# Firewall-Regeln laden
$faRules = Get-ItemProperty -Path $faPath

# Dateipfade aus den Regeln extrahieren (robust, unterstützt mehrere app= und "...")
$regex = [regex]'(?i)\bapp=("([^"]+)"|[^;|\s]+)'
$filePaths = foreach ($prop in $faRules.PSObject.Properties) {
    $val = [string]$prop.Value
    if ([string]::IsNullOrWhiteSpace($val)) { continue }
    foreach ($m in $regex.Matches($val)) {
        $fp = $m.Groups[1].Value.Trim('"')
        # Umgebungsvariablen wie %SystemRoot% expandieren
        $fp = [Environment]::ExpandEnvironmentVariables($fp)
        $fp
    }
}

# Doppelte entfernen
$uniquePaths = $filePaths | Where-Object { $_ } | Select-Object -Unique

# Signaturen prüfen
$results = foreach ($path in $uniquePaths) {
    try {
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
            "Deleted: $path"
            continue
        }
        $sig = Get-AuthenticodeSignature -FilePath $path -ErrorAction Stop
        if ($sig.Status -eq 'Valid') { "Signed: $path" } else { "Unsigned: $path" }
    } catch {
        "Deleted: $path"
    }
}

# Sortieren und speichern
$results | Sort-Object -Descending | Out-File -FilePath $OutFile -Encoding utf8

"Done"
