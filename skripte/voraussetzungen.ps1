# Prüft, ob der automatische Abruf aus OneNote auf diesem PC möglich ist.
# Mit -Bericht: schreibt diagnose.txt ohne Notizinhalte in den Lernordner.
# Liest OneNote nur. Schreibt nur im Lernordner.
param(
    [Parameter(Mandatory)][string]$Lernordner,
    [switch]$Bericht
)
$ErrorActionPreference = 'Stop'
$utf8 = New-Object Text.UTF8Encoding($false)
$zeilen = @()
$wert = 0

function Melde([string]$text) { $script:zeilen += $text; Write-Output $text }
function Ende {
    if ($Bericht -and $script:wert -ne 15 -and $script:wert -ne 18 -and (Test-Path -LiteralPath $Lernordner)) {
        $version = ''
        $versionsDatei = Join-Path (Split-Path -Parent $PSScriptRoot) 'VERSION'
        if (Test-Path -LiteralPath $versionsDatei) { $version = (Get-Content -LiteralPath $versionsDatei -TotalCount 1) }
        $kopf = @(
            ('Version des Repos: ' + $version)
            ('Windows: ' + [Environment]::OSVersion.VersionString)
            ('PowerShell: ' + $PSVersionTable.PSVersion.ToString())
            ('Rückgabewert: ' + $script:wert)
            ''
        )
        [IO.File]::WriteAllText((Join-Path $Lernordner 'diagnose.txt'), (($kopf + $script:zeilen) -join "`r`n") + "`r`n", $utf8)
    }
    exit $script:wert
}

# 1 Windows
if ($env:OS -ne 'Windows_NT') {
    $wert = 10; Melde 'Das ist kein Windows. Der automatische Abruf aus OneNote geht nur unter Windows.'; Ende
}
Melde 'Windows: in Ordnung'

# 2 PowerShell
if ($PSVersionTable.PSVersion -lt [version]'5.1') {
    $wert = 14; Melde 'PowerShell ist älter als 5.1. Bitte Windows aktualisieren.'; Ende
}
Melde 'PowerShell: in Ordnung'

# Der Lernordner liegt auf diesem PC. Auf einem Netzwerkpfad würden die Notizen an einen anderen Rechner gehen.
# Geprüft werden nur der Text des Pfads und die Art des Laufwerks. Eine Verbindung wird dafür nicht geöffnet.
$lokal = $false
try {
    $voll = [IO.Path]::GetFullPath($Lernordner)
    if (-not $voll.StartsWith('\\')) {
        $lokal = $true
        if ($voll -match '^[A-Za-z]:' -and (New-Object IO.DriveInfo([IO.Path]::GetPathRoot($voll))).DriveType -eq [IO.DriveType]::Network) { $lokal = $false }
    }
} catch { }
if (-not $lokal) {
    $wert = 18; Melde 'Der Lernordner liegt nicht auf diesem PC (Netzwerkpfad oder Netzlaufwerk), oder der Pfad ist ungültig. Bitte einen Ordner auf diesem PC wählen, zum Beispiel im Benutzerordner.'; Ende
}

# Lernordner: neu und leer, oder er enthält nur, was dieses Lernsystem anlegt.
# In einen fremden, gefüllten Ordner schreiben die Skripte nicht: Sie würden dort Dateien wie index.md ersetzen.
$eigene = '_roh', 'notizen', 'netz', 'lernstand', 'eigenes', 'index.md', 'fundstellen.md', 'fachliste.json', 'lernplan.md', 'diagnose.txt'
if ((Test-Path -LiteralPath $Lernordner) -and @(Get-ChildItem -LiteralPath $Lernordner -Force | Where-Object { $eigene -notcontains $_.Name } | Select-Object -First 1).Count -gt 0) {
    $wert = 15; Melde 'In diesem Ordner liegen schon andere Dateien. Bitte einen neuen, leeren Ordner als Lernordner wählen.'; Ende
}
Melde 'Lernordner: neu oder ein Lernordner'

# 3 Gerätesperre: prüft der Agent an der Meldung von PowerShell, denn bei einer Sperre startet dieses Skript gar nicht.

# 4 OneNote antwortet
$on = $null; $doc = $null
# Das Skript startet OneNote nie selbst. Läuft es nicht, soll der Nutzer es öffnen.
if (-not (Get-Process -Name ONENOTE -ErrorAction SilentlyContinue)) {
    $wert = 11; Melde 'OneNote ist nicht gestartet. Bitte OneNote für den Desktop öffnen und anmelden, dann erneut versuchen.'; Ende
}
try {
    $on = New-Object -ComObject OneNote.Application
    $x = ''
    $on.GetHierarchy('', 4, [ref]$x)   # 4 = bis zur Ebene der Seiten
    $doc = [xml]$x
} catch {
    $wert = 11
    Melde 'OneNote antwortet nicht. Es braucht OneNote für den Desktop (aus Microsoft 365 oder Office), gestartet und angemeldet. Die alte App "OneNote for Windows 10" aus dem Microsoft Store und OneNote im Browser reichen nicht.'
    Ende
}
Melde 'OneNote: in Ordnung'

# 5 Notizbuch offen
$ns = New-Object Xml.XmlNamespaceManager($doc.NameTable)
$ns.AddNamespace('o', $doc.DocumentElement.NamespaceURI)
$notizbuecher = $doc.SelectNodes('//o:Notebook', $ns)
if ($notizbuecher.Count -eq 0) {
    $wert = 12; Melde 'In OneNote ist kein Notizbuch geöffnet. Bitte mindestens ein Notizbuch öffnen.'; Ende
}
Melde ('Notizbücher offen: ' + $notizbuecher.Count)

# 6 Lernordner beschreibbar
try {
    New-Item -ItemType Directory -Force -Path $Lernordner | Out-Null
    $probe = Join-Path $Lernordner '_probe.tmp'
    [IO.File]::WriteAllText($probe, 'probe', $utf8)
    Remove-Item -LiteralPath $probe -Force   # einzige Datei, die ein Skript je entfernt, und sie stammt von hier
} catch {
    $wert = 13; Melde 'In den Lernordner lässt sich nicht schreiben. Bitte einen anderen Ordner wählen.'; Ende
}
Melde 'Lernordner: in Ordnung'

if ($Bericht) {
    $kein = 'not(ancestor::o:SectionGroup[@isRecycleBin="true"]) and not(@isInRecycleBin="true")'
    $abschnitte = $doc.SelectNodes("//o:Notebook//o:Section[$kein]", $ns)
    $seiten = $doc.SelectNodes("//o:Notebook//o:Section[$kein]/o:Page", $ns)
    $neueste = ''
    foreach ($s in $seiten) { if ([string]$s.lastModifiedTime -gt $neueste) { $neueste = [string]$s.lastModifiedTime } }
    $zeilen += ('Abschnitte ohne Papierkorb: ' + $abschnitte.Count)
    $zeilen += ('Seiten ohne Papierkorb: ' + $seiten.Count)
    $zeilen += ('Neuestes Änderungsdatum: ' + $neueste)
    $liste = Join-Path $Lernordner '_roh\_seiten.json'
    if (Test-Path -LiteralPath $liste) {
        $gelesen = Get-Content -LiteralPath $liste -Raw -Encoding UTF8 | ConvertFrom-Json
        foreach ($g in (@($gelesen) | Group-Object status)) { $zeilen += ('Seitenliste, Status {0}: {1}' -f $g.Name, $g.Count) }
    }
    Write-Output 'Bericht geschrieben: diagnose.txt im Lernordner'
}
Ende
