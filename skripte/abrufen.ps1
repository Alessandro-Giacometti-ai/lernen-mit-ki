# Holt neue und geänderte Seiten aus OneNote Desktop als HTML nach _roh.
# Benutzt OneNotes eigene Export-Funktion (wie Datei > Exportieren). Die XML-Ausgabe GetPageContent
# brachte OneNote bei einzelnen Seiten zum Absturz, der Export bei denselben Seiten nicht.
# Liest OneNote nur. Löscht nichts. Schreibt nur in _roh des Lernordners.
# Arbeitet in Paketen: einfach wieder aufrufen, bis "noch offen 0" gemeldet wird.
param(
    [Parameter(Mandatory)][string]$Lernordner,
    [switch]$NurZeigen,
    [int]$MaxSeiten = 150,
    [string]$Notizbuch,     # ein Name oder mehrere, mit Komma getrennt
    [switch]$FehlerNochmal  # Seiten, die früher fehlschlugen, erneut versuchen. Nur auf Wunsch des Nutzers.
)
$ErrorActionPreference = 'Stop'
trap { Write-Output ('Unerwarteter Fehler: ' + $_.Exception.Message); exit 1 }
$utf8 = New-Object Text.UTF8Encoding($false)
$roh = Join-Path $Lernordner '_roh'
$listenDatei = Join-Path $roh '_seiten.json'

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
    Write-Output 'Der Lernordner liegt nicht auf diesem PC (Netzwerkpfad oder Netzlaufwerk), oder der Pfad ist ungültig. Bitte einen Ordner auf diesem PC wählen, zum Beispiel im Benutzerordner.'
    exit 18
}

# Ein Lernordner ist neu und leer, oder er enthält nur, was dieses Lernsystem anlegt.
# In einen fremden, gefüllten Ordner schreiben die Skripte nicht: Sie würden dort Dateien wie index.md ersetzen.
$eigene = '_roh', 'notizen', 'netz', 'lernstand', 'eigenes', 'index.md', 'fundstellen.md', 'fachliste.json', 'lernplan.md', 'diagnose.txt'
if ((Test-Path -LiteralPath $Lernordner) -and @(Get-ChildItem -LiteralPath $Lernordner -Force | Where-Object { $eigene -notcontains $_.Name } | Select-Object -First 1).Count -gt 0) {
    Write-Output 'In diesem Ordner liegen schon andere Dateien. Bitte einen neuen, leeren Ordner als Lernordner wählen.'
    exit 15
}

# ---- OneNote fragen
# Das Skript startet OneNote nie selbst. Läuft es nicht, soll der Nutzer es öffnen.
if (-not (Get-Process -Name ONENOTE -ErrorAction SilentlyContinue)) {
    Write-Output 'OneNote ist nicht gestartet. Bitte OneNote für den Desktop öffnen und dann erneut versuchen.'
    exit 11
}
try {
    $on = New-Object -ComObject OneNote.Application
    $x = ''
    $on.GetHierarchy('', 4, [ref]$x)   # 4 = bis zur Ebene der Seiten
    $doc = [xml]$x
} catch {
    Write-Output 'OneNote antwortet nicht. Bitte OneNote für den Desktop starten und anmelden.'
    exit 11
}
$ns = New-Object Xml.XmlNamespaceManager($doc.NameTable)
$ns.AddNamespace('o', $doc.DocumentElement.NamespaceURI)
$alle = @($doc.SelectNodes('//o:Notebook', $ns))
if ($alle.Count -eq 0) {
    Write-Output 'In OneNote ist kein Notizbuch geöffnet. Bitte mindestens ein Notizbuch öffnen.'
    exit 12
}
$gewaehlt = $alle
if ($Notizbuch) {
    $namen = @($Notizbuch -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    $unbekannt = @($namen | Where-Object { $n = $_; -not ($alle | Where-Object { $_.name -eq $n }) })
    if ($unbekannt.Count -gt 0) {
        Write-Output ('Dieses Notizbuch gibt es nicht: ' + ($unbekannt -join ', ') + '. Geöffnet sind:')
        $alle | ForEach-Object { Write-Output ('  ' + $_.name) }
        exit 16
    }
    $gewaehlt = @($alle | Where-Object { $namen -contains $_.name })
}

# ---- bekannte Seiten lesen
$bekannt = @{}        # kurz -> Eintrag
$kurzVonStruktur = @{} # ID aus der Struktur -> kurz, spart den Link-Aufruf, solange OneNote die ID behält
$reihenfolge = New-Object Collections.ArrayList
if (Test-Path -LiteralPath $listenDatei) {
    $gelesen = Get-Content -LiteralPath $listenDatei -Raw -Encoding UTF8 | ConvertFrom-Json
    foreach ($e in @($gelesen)) {
        # Die Kennung wird Teil von Dateinamen. Steht in der Liste etwas anderes als zwölf Hex-Zeichen,
        # hat jemand die Datei verändert: Der Eintrag zählt nicht.
        if ([string]$e.kurz -notmatch '^[0-9a-f]{12}$') { continue }
        $bekannt[$e.kurz] = $e
        [void]$reihenfolge.Add($e.kurz)
        if ($e.struktur) { $kurzVonStruktur[$e.struktur] = $e.kurz }
    }
}

$sha = [Security.Cryptography.SHA1]::Create()
function Kurz-Aus([string]$text) {
    return ([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($text))) -replace '-', '').Substring(0, 12).ToLower()
}
function Kurz-Von($seite, [string]$notizbuchName) {
    if ($kurzVonStruktur.ContainsKey($seite.ID)) { return $kurzVonStruktur[$seite.ID] }
    # Die ID aus der Struktur wechselt beim Neuöffnen eines Notizbuchs. Die Kennungen im Link bleiben.
    # Die page-id allein reicht nicht: verteilte Kopien einer Seite tragen dieselbe. Mit der section-id ist sie eindeutig.
    try {
        $link = ''
        $on.GetHyperlinkToObject($seite.ID, '', [ref]$link)
        if ($link -match 'section-id=\{([^}]+)\}') {
            $abschnittId = $Matches[1]
            if ($link -match 'page-id=\{([^}]+)\}') { return (Kurz-Aus ($abschnittId + '|' + $Matches[1])) }
        }
    } catch { }
    return (Kurz-Aus ($notizbuchName + '|' + $seite.dateTime))
}

# ---- Seiten durchgehen
$gesperrt = 0
$gesehen = @{}
$zuHolen = New-Object Collections.ArrayList
$unveraendert = 0
$uebersicht = @()
foreach ($nb in $gewaehlt) {
    $nSeiten = 0; $nNeu = 0; $nGeaendert = 0
    foreach ($sec in $nb.SelectNodes('.//o:Section', $ns)) {
        if ($sec.isInRecycleBin -eq 'true') { continue }
        $teile = @([string]$sec.name)
        $im_papierkorb = $false
        $cur = $sec.ParentNode
        while ($cur -and $cur.LocalName -eq 'SectionGroup') {
            if ($cur.isRecycleBin -eq 'true') { $im_papierkorb = $true }
            $teile = , ([string]$cur.name) + $teile
            $cur = $cur.ParentNode
        }
        if ($im_papierkorb) { continue }
        if ($sec.encrypted -eq 'true' -or $sec.locked -eq 'true') { $gesperrt++; continue }
        $abschnitt = $teile -join '/'
        foreach ($p in $sec.SelectNodes('o:Page', $ns)) {
            $kurz = Kurz-Von $p ([string]$nb.name)
            # Zwei Seiten mit derselben Kennung dürfen sich nicht überschreiben: die zweite bekommt einen eigenen Namen
            $n = 2; $basis = $kurz
            while ($gesehen.ContainsKey($kurz)) { $kurz = Kurz-Aus ($basis + '#' + $n); $n++ }
            $gesehen[$kurz] = $true
            $nSeiten++
            $titel = [string]$p.name
            if ([string]::IsNullOrWhiteSpace($titel)) { $titel = 'Ohne Titel' }
            $stand = [string]$p.lastModifiedTime
            $e = $bekannt[$kurz]
            $holen = $false
            if (-not $e) {
                $nNeu++; $holen = $true
                $e = [pscustomobject]@{ kurz = $kurz; titel = $titel; notizbuch = [string]$nb.name; abschnitt = $abschnitt; stand = ''; erstellt = [string]$p.dateTime; status = 'offen'; struktur = [string]$p.ID }
                $bekannt[$kurz] = $e
                [void]$reihenfolge.Add($kurz)
            } else {
                if ([string]$e.stand -ne $stand) { if ($e.status -eq 'geholt') { $nGeaendert++ }; $holen = $true }
                elseif ($e.status -ne 'geholt') { $holen = $true }
                elseif (-not (Test-Path -LiteralPath (Join-Path $roh ($kurz + '.htm')))) { $holen = $true }
                $e.titel = $titel; $e.notizbuch = [string]$nb.name; $e.abschnitt = $abschnitt
                if ($e.PSObject.Properties['struktur']) { $e.struktur = [string]$p.ID } else { $e | Add-Member -NotePropertyName struktur -NotePropertyValue ([string]$p.ID) }
            }
            if ($holen) { [void]$zuHolen.Add(@{ Eintrag = $e; Id = [string]$p.ID; Stand = $stand }) } else { $unveraendert++ }
        }
    }
    $uebersicht += ('{0}: {1} Seiten, {2} neu, {3} geändert' -f $nb.name, $nSeiten, $nNeu, $nGeaendert)
}

if ($NurZeigen) {
    $uebersicht | ForEach-Object { Write-Output $_ }
    Write-Output ('Zusammen: {0} Seiten, davon {1} zu holen, {2} gesperrte Abschnitte ausgelassen' -f $gesehen.Count, $zuHolen.Count, $gesperrt)
    exit 0
}

# ---- holen
New-Item -ItemType Directory -Force -Path $roh | Out-Null
$rohVoll = (Resolve-Path -LiteralPath $roh).Path   # OneNote braucht einen vollen Pfad
$neuOrdner = Join-Path $rohVoll '_neu'
# Entfernt eine eigene Exportdatei oder einen eigenen Exportordner. Eine Verknüpfung auf einen anderen
# Ordner wird nie verfolgt: Sonst würde dessen Inhalt gelöscht.
function Entfernen([string]$pfad) {
    $ding = Get-Item -LiteralPath $pfad -Force
    if ($ding.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw ('Verknüpfung statt Ordner, nicht angefasst: ' + $pfad) }
    if ($ding.PSIsContainer) {
        foreach ($k in Get-ChildItem -LiteralPath $pfad -Force -Recurse) { if ($k.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw ('Verknüpfung im Exportordner, nicht angefasst: ' + $k.FullName) } }
    }
    Remove-Item -Recurse -Force -LiteralPath $pfad
}
New-Item -ItemType Directory -Force -Path (Join-Path $Lernordner 'notizen') | Out-Null
# OneNote zeigt bei jedem Export kurz sein Fortschrittsfenster. Über die Schnittstelle lässt sich das
# nicht abschalten. Darum blendet ein kleiner Helfer genau dieses Fenster von OneNote aus, solange
# das Paket läuft. Er fasst kein anderes Fenster an. Geht das Einrichten des Helfers nicht
# (zum Beispiel auf einem eingeschränkten Gerät), läuft der Abruf ohne ihn, dann blinkt das Fenster.
$fensterHelfer = $false
try {
    Add-Type -TypeDefinition @'
using System;
using System.Text;
using System.Threading;
using System.Runtime.InteropServices;
public static class LmkFortschritt {
    delegate bool Rueckruf(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] static extern bool EnumWindows(Rueckruf r, IntPtr l);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
    [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr h, int wie);
    static volatile bool laeuft;
    static uint ziel;
    static Rueckruf rueckruf = Pruefen;
    public static int Versteckt;
    static bool Pruefen(IntPtr h, IntPtr l) {
        uint pid;
        GetWindowThreadProcessId(h, out pid);
        if (pid == ziel && IsWindowVisible(h)) {
            StringBuilder klasse = new StringBuilder(128);
            GetClassName(h, klasse, 128);
            if (klasse.ToString().EndsWith("CProgressDialogWindow")) { ShowWindow(h, 0); Versteckt++; }
        }
        return true;
    }
    public static void Start(uint pid) {
        ziel = pid; laeuft = true;
        Thread t = new Thread(delegate() { while (laeuft) { EnumWindows(rueckruf, IntPtr.Zero); Thread.Sleep(5); } });
        t.IsBackground = true;
        t.Start();
    }
    public static void Stopp() { laeuft = false; }
}
'@
    [LmkFortschritt]::Start([uint32](Get-Process -Name ONENOTE | Select-Object -First 1).Id)
    $fensterHelfer = $true
} catch { }

$geholt = 0; $fehlerLauf = 0; $abbruch = $false; $gruende = @{}
$nr = 0
# Seiten, die früher fehlschlugen, werden nicht von selbst wiederholt. Am 29.11.2026 brachte
# eine solche Seite OneNote bei jedem Versuch zum Absturz. Erneut nur mit -FehlerNochmal.
$sortiert = @($zuHolen | Where-Object { $_.Eintrag.status -ne 'fehler' -and $_.Eintrag.status -ne 'absturz' })
if ($FehlerNochmal) { $sortiert += @($zuHolen | Where-Object { $_.Eintrag.status -eq 'fehler' }) }
foreach ($h in $sortiert) {
    $e = $h.Eintrag
    $nr++
    if ($nr -gt $MaxSeiten -or $abbruch) { if ($e.status -ne 'fehler' -and $e.status -ne 'absturz') { $e.status = 'offen' }; continue }
    $ok = $false; $grund = ''; $weg = $false
    for ($versuch = 1; $versuch -le 3 -and -not $ok -and -not $abbruch; $versuch++) {
        try {
            # OneNote überschreibt beim Export nichts. Darum zuerst in einen Zwischenordner,
            # dann die alte Fassung genau dieser Seite ersetzen.
            if (Test-Path -LiteralPath $neuOrdner) { Entfernen $neuOrdner }
            New-Item -ItemType Directory -Force -Path $neuOrdner | Out-Null
            $on.Publish($h.Id, (Join-Path $neuOrdner ($e.kurz + '.htm')), 7, '')   # 7 = HTML, Bilder in einem Ordner daneben
            Get-ChildItem -LiteralPath $rohVoll -Force | Where-Object { $_.Name -eq ($e.kurz + '.htm') -or ($_.PSIsContainer -and $_.Name.StartsWith($e.kurz) -and $_.Name -ne '_neu') } | ForEach-Object { Entfernen $_.FullName }
            Get-ChildItem -LiteralPath $neuOrdner | Move-Item -Destination $rohVoll
            $ok = $true
        } catch {
            $grund = $_.Exception.Message
            # Verbindung zu OneNote weg: OneNote ist abgestürzt oder wurde geschlossen. Sofort aufhören,
            # nicht neu verbinden. Ein neues Verbinden würde OneNote starten.
            if ($grund -match '0x800706BA|0x800706BE|0x80010108|RPC|Remoteprozedur') { $abbruch = $true; $weg = $true }
            elseif ($versuch -lt 3) { Start-Sleep -Seconds $versuch }
        }
    }
    if ($ok) { $e.status = 'geholt'; $e.stand = $h.Stand; $geholt++ }
    else {
        # 'absturz': bei dieser Seite ging OneNote weg. Sie wird nie mehr versucht, auch nicht mit -FehlerNochmal.
        $e.status = $(if ($weg) { 'absturz' } else { 'fehler' }); $gruende[$e.kurz] = $grund; $fehlerLauf++
        # Fünf Fehler in einem Lauf: dann stimmt etwas Grundsätzliches nicht, nicht weiter probieren
        if ($fehlerLauf -ge 5) { $abbruch = $true }
    }
}

if ($fensterHelfer) { [LmkFortschritt]::Stopp() }

# ---- Stand schreiben
$liste = @($reihenfolge | ForEach-Object { $bekannt[$_] })
$json = '[]'
if ($liste.Count -gt 0) { $json = ConvertTo-Json -InputObject $liste -Depth 5 }
[IO.File]::WriteAllText($listenDatei, $json + "`n", $utf8)
$fehlerZeilen = @($liste | Where-Object { $_.status -eq 'fehler' -or $_.status -eq 'absturz' } | ForEach-Object {
    $g = $gruende[$_.kurz]; if (-not $g) { $g = 'Fehler aus einem früheren Lauf' }
    '{0} ({1}): {2}' -f $_.kurz, $_.status, $g
})
[IO.File]::WriteAllText((Join-Path $roh '_fehler.txt'), ($fehlerZeilen -join "`n"), $utf8)

$offen = @($liste | Where-Object { $_.status -eq 'offen' }).Count
if ($abbruch) { Write-Output 'OneNote antwortet nicht mehr, vermutlich ist es bei einer Seite abgestürzt. Der Stand ist gesichert. Bitte OneNote selbst neu starten ("Normal starten"), erst danach den Abruf erneut aufrufen. Die betroffene Seite wird dann ausgelassen.' }
# Die Summe ist immer die letzte Zeile, danach richtet sich der Agent
Write-Output ('geholt {0}, unverändert {1}, Fehler {2}, gesperrt {3}, noch offen {4}' -f $geholt, $unveraendert, $fehlerZeilen.Count, $gesperrt, $offen)
if ($abbruch) { exit 17 }
exit 0
