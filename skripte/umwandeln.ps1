# Wandelt die aus OneNote exportierten Seiten (HTML in _roh) in Markdown-Dateien in notizen um.
# Liest und schreibt nur im Lernordner. Läuft unter Windows PowerShell 5.1 und PowerShell 7.
param(
    [Parameter(Mandatory)][string]$Lernordner
)
$ErrorActionPreference = 'Stop'
trap { Write-Output ('Unerwarteter Fehler: ' + $_.Exception.Message); exit 1 }
$utf8 = New-Object Text.UTF8Encoding($false)
$roh = Join-Path $Lernordner '_roh'
$ziel = Join-Path $Lernordner 'notizen'
$bilderOrdner = Join-Path $ziel '_bilder'
$liste = Join-Path $roh '_seiten.json'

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

# In einen fremden, gefüllten Ordner schreiben die Skripte nicht: Sie würden dort Dateien ersetzen.
$eigene = '_roh', 'notizen', 'netz', 'lernstand', 'eigenes', 'index.md', 'fundstellen.md', 'fachliste.json', 'lernplan.md', 'diagnose.txt'
if ((Test-Path -LiteralPath $Lernordner) -and @(Get-ChildItem -LiteralPath $Lernordner -Force | Where-Object { $eigene -notcontains $_.Name } | Select-Object -First 1).Count -gt 0) {
    Write-Output 'In diesem Ordner liegen schon andere Dateien. Bitte einen neuen, leeren Ordner als Lernordner wählen.'
    exit 15
}
if (-not (Test-Path -LiteralPath $liste)) {
    Write-Output 'Es gibt noch keine geholten Seiten. Zuerst abrufen.ps1 laufen lassen.'
    exit 20
}
New-Item -ItemType Directory -Force -Path $bilderOrdner | Out-Null

# PowerShell 7 macht aus Datumstexten in JSON von selbst ein Datum, 5.1 nicht. Beides auf eine Form bringen.
function Zeit-Text($wert) {
    if ($wert -is [datetime]) { return $wert.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.fffZ') }
    return [string]$wert
}

function Attribut([string]$rest, [string]$name) {
    $m = [regex]::Match($rest, '(?is)\b' + $name + '\s*=\s*(?:"([^"]*)"|''([^'']*)''|([^\s>]+))')
    if (-not $m.Success) { return '' }
    return $m.Groups[1].Value + $m.Groups[2].Value + $m.Groups[3].Value
}

# Text, der im Bild erkannt wurde (OneNote liefert ihn mit): eine Zeile, Wiederholungen einmal
function Bildtext([string]$alt) {
    $zeilen = @([Net.WebUtility]::HtmlDecode($alt) -split "[\r\n]+" | ForEach-Object { ($_ -replace '\s+', ' ').Trim() } | Where-Object { $_ })
    $aus = @(); $letzte = $null
    foreach ($z in $zeilen) { if ($z -ne $letzte) { $aus += $z }; $letzte = $z }
    return ($aus -join ' / ')
}

# Geht die HTML-Seite Stück für Stück durch. Gibt Markdown-Zeilen zurück.
function Html-Md([string]$html, $seite, [string]$htmOrdner) {
    $html = $html -replace '(?is)^.*?<body[^>]*>', ''
    $html = $html -replace '(?is)</body>.*$', ''
    $st = @{
        Zeilen = New-Object Collections.ArrayList
        Puffer = New-Object Text.StringBuilder
        Stil = New-Object Collections.Stack      # was beim Schliessen von span, b, i, a angehängt wird
        Listen = New-Object Collections.ArrayList # je Liste: Art und ob sie schon einen Punkt hatte
        Vorsatz = ''                              # Zeichen vor dem nächsten Text: Listenpunkt oder Überschrift
        Einzug = ''
        Tabellen = New-Object Collections.Stack   # je Tabelle: Reihen, laufende Reihe, laufende Zelle
        Grau = $false                             # Absatz in der Farbe von Datum und Uhrzeit unter dem Titel
        Fuss = $false                             # Schlusszeile, die OneNote an jeden Export hängt
        InPunkt = $false
        Bild = 0
        Bilder = @{}
    }

    function Ausgeben([string]$text, [bool]$leerzeile) {
        if ($st.Tabellen.Count -gt 0) {
            $t = $st.Tabellen.Peek()
            if ($null -ne $t.Zelle) { [void]$t.Zelle.Add($text) }
            return
        }
        [void]$st.Zeilen.Add($text)
        if ($leerzeile) { [void]$st.Zeilen.Add('') }
    }
    function Leeren {
        $text = (($st.Puffer.ToString()) -replace '\s+', ' ').Trim()
        [void]$st.Puffer.Clear()
        $grau = $st.Grau; $st.Grau = $false
        $fuss = $st.Fuss; $st.Fuss = $false
        if ($text -eq '' -or $fuss) { return }
        # Titel sowie Datum und Uhrzeit stehen im Export zuoberst. Der Titel kommt aus der Seitenliste.
        # OneNote lässt im Titel der Seitenliste Leerzeichen am Rand stehen, darum der Vergleich ohne sie.
        if ($st.Zeilen.Count -eq 0 -and $st.Tabellen.Count -eq 0 -and ($grau -or $text -eq (([string]$seite.titel -replace '\s+', ' ').Trim()))) { return }
        if ($text -match '^<<(.+)>>$') { $text = '[Anhang nicht übernommen: {0}]' -f $Matches[1] }
        $vor = $st.Vorsatz
        if ($vor) { $st.Vorsatz = '' ; Ausgeben ($st.Einzug + $vor + $text) ($vor[0] -eq '#') }
        elseif ($st.InPunkt) { Ausgeben ($st.Einzug + '  ' + $text) $false }
        else { Ausgeben $text $true }
    }

    $muster = '(?s)<!--.*?-->|<(/?)([a-zA-Z][a-zA-Z0-9]*)((?:"[^"]*"|''[^'']*''|[^>"''])*)>|([^<]+)'
    foreach ($m in [regex]::Matches($html, $muster)) {
        if ($m.Groups[4].Success) {
            $t = [Net.WebUtility]::HtmlDecode($m.Groups[4].Value) -replace [char]0xA0, ' '
            [void]$st.Puffer.Append($t)
            continue
        }
        if (-not $m.Groups[2].Success) { continue }
        $zu = $m.Groups[1].Value -eq '/'
        $tag = $m.Groups[2].Value.ToLower()
        $rest = $m.Groups[3].Value
        switch -Regex ($tag) {
            '^(p|div|nobr)$' {
                Leeren
                if (-not $zu -and $tag -eq 'p') {
                    $stil = Attribut $rest 'style'
                    if ($stil -match 'color:\s*#767676') { $st.Grau = $true }
                    if ($stil -match 'color:\s*#969696') { $st.Fuss = $true }
                }
            }
            '^br$' { Leeren }
            '^h[1-6]$' {
                Leeren
                # Die Seite selbst ist die Überschrift erster Ordnung, alles darin eine tiefer
                if (-not $zu) { $st.Vorsatz = ('#' * ([Math]::Min(6, 1 + [int]$tag.Substring(1)))) + ' ' }
                else { $st.Vorsatz = '' }
            }
            '^(ul|ol)$' {
                Leeren
                if (-not $zu) { [void]$st.Listen.Add(@{ Art = $tag; Punkt = $false }) }
                elseif ($st.Listen.Count -gt 0) {
                    $st.Listen.RemoveAt($st.Listen.Count - 1)
                    if ($st.Listen.Count -eq 0 -and $st.Tabellen.Count -eq 0) { [void]$st.Zeilen.Add('') }
                }
            }
            '^li$' {
                Leeren
                if (-not $zu -and $st.Listen.Count -gt 0) {
                    # OneNote packt Listen in eine leere äussere Liste. Tiefe zählt nur Listen, die schon Punkte haben.
                    $tiefe = @($st.Listen | Select-Object -First ($st.Listen.Count - 1) | Where-Object { $_.Punkt }).Count
                    $eigene = $st.Listen[$st.Listen.Count - 1]
                    $eigene.Punkt = $true
                    $st.Einzug = '  ' * $tiefe
                    $st.Vorsatz = $(if ($eigene.Art -eq 'ol') { '1. ' } else { '- ' })
                    $st.InPunkt = $true
                } else { $st.Vorsatz = ''; $st.Einzug = ''; $st.InPunkt = $false }
            }
            '^table$' {
                Leeren
                if (-not $zu) { $st.Tabellen.Push(@{ Reihen = New-Object Collections.ArrayList; Reihe = $null; Zelle = $null }) }
                elseif ($st.Tabellen.Count -gt 0) {
                    $t = $st.Tabellen.Pop()
                    if ($st.Tabellen.Count -gt 0) {
                        # Tabelle in einer Zelle wird zu Fliesstext: Zellen mit Komma, Reihen als eigene Zeilen
                        foreach ($r in $t.Reihen) { Ausgeben (($r | Where-Object { $_ }) -join ', ') $false }
                    } elseif ($t.Reihen.Count -gt 0) {
                        $breite = ($t.Reihen | ForEach-Object { $_.Count } | Measure-Object -Maximum).Maximum
                        $n = 0
                        foreach ($r in $t.Reihen) {
                            $zellen = @($r) + @('') * ($breite - $r.Count)
                            [void]$st.Zeilen.Add('| ' + ($zellen -join ' | ') + ' |')
                            if ($n -eq 0) { [void]$st.Zeilen.Add('|' + ('---|' * [Math]::Max(1, $breite))) }
                            $n++
                        }
                        [void]$st.Zeilen.Add('')
                    }
                }
            }
            '^tr$' {
                Leeren
                if ($st.Tabellen.Count -gt 0) {
                    $t = $st.Tabellen.Peek()
                    if (-not $zu) { $t.Reihe = New-Object Collections.ArrayList } elseif ($null -ne $t.Reihe) { [void]$t.Reihen.Add($t.Reihe); $t.Reihe = $null }
                }
            }
            '^(td|th)$' {
                Leeren
                if ($st.Tabellen.Count -gt 0) {
                    $t = $st.Tabellen.Peek()
                    if (-not $zu) { $t.Zelle = New-Object Collections.ArrayList }
                    elseif ($null -ne $t.Zelle -and $null -ne $t.Reihe) {
                        [void]$t.Reihe.Add(((($t.Zelle | Where-Object { $_ }) -join '<br>') -replace '\|', '\|'))
                        $t.Zelle = $null
                    }
                }
            }
            '^(span|b|strong|i|em|a)$' {
                if ($zu) { if ($st.Stil.Count -gt 0) { [void]$st.Puffer.Append($st.Stil.Pop()) }; break }
                $ende = ''
                $stil = Attribut $rest 'style'
                if ($tag -eq 'a') {
                    $href = Attribut $rest 'href'
                    # Nur gewöhnliche Adressen werden ein Link, alles andere (zum Beispiel javascript: oder file:) bleibt Text.
                    # Zeichen, die den Link vorzeitig beenden würden, werden kodiert.
                    if ($href -match '^(https?|mailto|onenote):') {
                        $href = $href -replace '\s', '%20' -replace '\(', '%28' -replace '\)', '%29'
                        [void]$st.Puffer.Append('['); $ende = '](' + $href + ')'
                    }
                } elseif ($tag -in 'b', 'strong' -or $stil -match 'font-weight:\s*bold') { [void]$st.Puffer.Append('**'); $ende = '**' }
                elseif ($tag -in 'i', 'em' -or $stil -match 'font-style:\s*italic') { [void]$st.Puffer.Append('*'); $ende = '*' }
                $st.Stil.Push($ende)
            }
            '^img$' {
                Leeren
                $src = [Uri]::UnescapeDataString((Attribut $rest 'src'))
                $zeile = '[Bild nicht übernommen]'
                if ($src -and $src -notmatch '^[a-z]+:') {
                    $quelle = Join-Path $htmOrdner ($src -replace '/', '\')
                    # Ein Bild muss im Exportordner liegen. Ein Pfad, der hinausführt, wird nicht kopiert.
                    $quelle = [IO.Path]::GetFullPath($quelle)
                    $innen = $quelle.StartsWith(([IO.Path]::GetFullPath($htmOrdner).TrimEnd('\') + '\'), [StringComparison]::OrdinalIgnoreCase)
                    if ($innen -and (Test-Path -LiteralPath $quelle -PathType Leaf)) {
                        if (-not $st.Bilder.ContainsKey($src)) {
                            $st.Bild++
                            $name = '{0}-{1}{2}' -f $seite.kurz, $st.Bild, ([IO.Path]::GetExtension($quelle).ToLower())
                            [IO.File]::Copy($quelle, (Join-Path $bilderOrdner $name), $true)
                            $st.Bilder[$src] = @{ Nr = $st.Bild; Name = $name }
                        }
                        $zeile = '![Bild {0}](_bilder/{1})' -f $st.Bilder[$src].Nr, $st.Bilder[$src].Name
                    }
                }
                $text = Bildtext (Attribut $rest 'alt')
                if ($text) { Ausgeben $zeile $false; Ausgeben ('> Text im Bild: ' + $text) $true } else { Ausgeben $zeile $true }
            }
        }
    }
    Leeren
    return $st.Zeilen
}

function Seite-Md($seite) {
    $datei = Join-Path $roh ($seite.kurz + '.htm')
    $html = [IO.File]::ReadAllText($datei, [Text.Encoding]::UTF8)
    $inhalt = (@(Html-Md $html $seite $roh) -join "`n")
    $inhalt = ($inhalt -replace "(`n){3,}", "`n`n").Trim()
    # Titel und Namen stammen aus OneNote. Ein Zeilenumbruch darin könnte im Kopf ein Feld vortäuschen.
    $umbruch = '[\r\n\u0085\u2028\u2029]+'
    $titel = ([string]$seite.titel) -replace $umbruch, ' '
    $notizbuch = ([string]$seite.notizbuch) -replace $umbruch, ' '
    $abschnitt = ([string]$seite.abschnitt) -replace $umbruch, ' '
    $kopf = @(
        '---'
        ('titel: "{0}"' -f ($titel -replace '"', '\"'))
        ('notizbuch: "{0}"' -f ($notizbuch -replace '"', '\"'))
        ('abschnitt: "{0}"' -f ($abschnitt -replace '"', '\"'))
        ('stand: {0}' -f (Zeit-Text $seite.stand))
        ('kurz: {0}' -f $seite.kurz)
        '---'
        ''
        ('# ' + $titel)
        ''
        ''
    ) -join "`n"
    return $kopf + $inhalt + "`n"
}

# 5.1 gibt eine JSON-Liste als ein einziges Objekt weiter, erst die Zuweisung rollt sie aus
$gelesen = Get-Content -LiteralPath $liste -Raw -Encoding UTF8 | ConvertFrom-Json
$seiten = @($gelesen)
$neu = 0; $gleich = 0; $fehler = @()
foreach ($seite in $seiten) {
    if ($seite.status -ne 'geholt') { continue }
    # Die Kennung wird Teil von Dateinamen: nur zwölf Hex-Zeichen gelten, alles andere wird übergangen
    if ([string]$seite.kurz -notmatch '^[0-9a-f]{12}$') { continue }
    $datei = Join-Path $ziel ($seite.kurz + '.md')
    $stand = Zeit-Text $seite.stand
    if (Test-Path -LiteralPath $datei) {
        $alt = Get-Content -LiteralPath $datei -TotalCount 6 -Encoding UTF8 | Where-Object { $_ -like 'stand: *' } | Select-Object -First 1
        if ($alt -eq ('stand: ' + $stand)) { $gleich++; continue }
    }
    try {
        [IO.File]::WriteAllText($datei, (Seite-Md $seite), $utf8)
        $neu++
    } catch {
        $fehler += ('{0}: {1}' -f $seite.kurz, $_.Exception.Message)
    }
}
[IO.File]::WriteAllText((Join-Path $ziel '_fehler.txt'), ($fehler -join "`n"), $utf8)
Write-Output ('umgewandelt {0}, unverändert {1}, Fehler {2}' -f $neu, $gleich, $fehler.Count)
exit 0
