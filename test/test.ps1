# Testlauf ohne OneNote: Umwandlung und Index gegen die erfundenen Testseiten.
# Aufruf: powershell -NoProfile -ExecutionPolicy Bypass -File test\test.ps1
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$weg = Join-Path ([IO.Path]::GetTempPath()) ('lernen-mit-ki-test-' + [Guid]::NewGuid().ToString('N'))
Copy-Item -Recurse -LiteralPath (Join-Path $PSScriptRoot 'beispiel') -Destination $weg
$shell = (Get-Process -Id $PID).Path
$rot = 0

function Lauf([string]$skript, [string[]]$mehr) {
    $argumente = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $repo ('skripte\' + $skript)), '-Lernordner', $weg) + $mehr
    $ausgabe = & $shell @argumente
    return [pscustomobject]@{ Wert = $LASTEXITCODE; Text = ($ausgabe -join "`n") }
}
function Pruefe([string]$name, [bool]$ok) {
    if ($ok) { Write-Output ('bestanden      ' + $name) }
    else { Write-Output ('durchgefallen  ' + $name); $script:rot++ }
}
function Lies([string]$rel) { return [IO.File]::ReadAllText((Join-Path $weg $rel), [Text.Encoding]::UTF8) }
function Summen {
    $sha = [Security.Cryptography.SHA1]::Create()
    return (Get-ChildItem -LiteralPath $weg -Recurse -File | Sort-Object FullName | ForEach-Object {
        $_.FullName.Substring($weg.Length) + ' ' + [BitConverter]::ToString($sha.ComputeHash([IO.File]::ReadAllBytes($_.FullName)))
    }) -join "`n"
}

$u = Lauf 'umwandeln.ps1' @()
$i = Lauf 'index.ps1' @('-Heute', '2030-11-01')
Pruefe 'umwandeln endet mit 0' ($u.Wert -eq 0)
Pruefe 'umwandeln meldet 8 Seiten ohne Fehler' ($u.Text -match 'umgewandelt 8, unverändert 0, Fehler 0')
Pruefe 'index endet mit 0' ($i.Wert -eq 0)

$md = @(Get-ChildItem -LiteralPath (Join-Path $weg 'notizen') -Filter '*.md' -File)
Pruefe 'genau 8 Markdown-Dateien' ($md.Count -eq 8)
Pruefe 'zwei Seiten mit gleichem Titel sind zwei Dateien' ((Test-Path (Join-Path $weg 'notizen\a00000000003.md')) -and (Test-Path (Join-Path $weg 'notizen\b00000000006.md')))

$kopfOk = $true
foreach ($d in $md) {
    $kopf = (Get-Content -LiteralPath $d.FullName -TotalCount 7 -Encoding UTF8) -join "`n"
    foreach ($feld in 'titel: ', 'notizbuch: ', 'abschnitt: ', 'stand: ', 'kurz: ') { if ($kopf -notmatch ('(?m)^' + $feld)) { $kopfOk = $false } }
}
Pruefe 'jeder Kopf hat die fünf Felder' $kopfOk

$eins = Lies 'notizen\a00000000001.md'
$fuenf = Lies 'notizen\b00000000005.md'
Pruefe 'Umlaute stimmen' ($fuenf.Contains('Äpfel, Öl und Übung') -and $fuenf.Contains('titel: "Übungen für die Erörterung"'))
Pruefe 'fett und kursiv' ($eins.Contains('**Preis**') -and $eins.Contains('*Angebot*'))
Pruefe 'ein Bild endet auf .png' (Test-Path (Join-Path $weg 'notizen\_bilder\a00000000001-1.png'))
Pruefe 'ein Bild ausserhalb der Gliederung endet auf .jpg' (Test-Path (Join-Path $weg 'notizen\_bilder\b00000000005-1.jpg'))
Pruefe 'verschachtelte Liste hat zwei Ebenen' ($eins -match '(?m)^- Angebot\r?\n  - steigt mit dem Preis')
Pruefe 'Tabelle hat eine Trennzeile' ((Lies 'notizen\a00000000002.md') -match '(?m)^\| Begriff \| Bedeutung \|\r?\n\|---\|---\|')
Pruefe 'Anhang steht als Hinweiszeile' ($fuenf.Contains('[Anhang nicht übernommen: aufgabe.pdf]'))
Pruefe 'nummerierte Liste' ((Lies 'notizen\b00000000007.md') -match '(?m)^1\. simple present')
Pruefe 'Text im Bild steht als Zitat, Wiederholungen einmal' ($eins.Contains('> Text im Bild: Angebotskurve / steigt nach rechts / Freihandzeichnungen') -and ([regex]::Matches($eins, 'Freihandzeichnungen')).Count -eq 1)
Pruefe 'Titel, Datum und Schlusszeile von OneNote stehen nicht im Text' (-not ($eins -match '(?m)^Angebot und Nachfrage\r?$') -and -not $eins.Contains('Oktober 2030') -and -not $eins.Contains('09:15') -and -not $eins.Contains('Erstellt mit OneNote'))
Pruefe 'Titel mit Leerzeichen am Ende: Titel und Datum stehen trotzdem nicht im Text' (-not ((Lies 'notizen\b00000000008.md') -match '(?m)^Vocabulary\s*$') -and -not (Lies 'notizen\b00000000008.md').Contains('Januar 2029'))
Pruefe 'Überschrift in der Seite steht eine Ebene unter dem Titel' ((Lies 'notizen\b00000000007.md') -match '(?m)^## Irregular verbs')
Pruefe 'Seite ohne Titel heisst Ohne Titel' ((Lies 'notizen\b00000000007.md').Contains('# Ohne Titel'))
Pruefe 'Link bleibt erhalten' ((Lies 'notizen\b00000000008.md').Contains('[Wortliste](https://example.org/words)'))

$f = Lies 'fundstellen.md'
$posPruefung = $f.IndexOf('Prüfung Markt am 16.12.2030')
$posDatum = $f.IndexOf('Besprechung 05.11.2030')
$posAlt = $f.IndexOf('Test 03.02.2029')
Pruefe 'Prüfungswort mit künftigem Datum steht vor reinem Datum' ($posPruefung -ge 0 -and $posDatum -gt $posPruefung)
Pruefe 'alter Test ist nicht aufgeführt, aber gezählt' ($posAlt -lt 0 -and $f.Contains('(ältere Zeilen ohne künftiges Datum, nicht aufgeführt: 1)'))
Pruefe 'Datum mit Monatsname wird erkannt' ($f -match 'b00000000006\.md \|[^\n]*\| Datum 2031-04-14')
$z3 = Lauf 'index.ps1' @('-Zeige', 'Wirtschaft / Markt')
Pruefe '-Zeige nimmt auch die Schreibweise aus index.md' ($z3.Wert -eq 0)
Pruefe 'Termin ohne Jahr bekommt ein Jahr' ($f -match 'a00000000002\.md \|[^\n]*\| Datum 2031-03-12')
Pruefe 'Testament erzeugt keinen Eintrag' (-not $f.Contains('Testament'))
Pruefe 'jede Fundstelle hat Seite und Stand' (([regex]::Matches($f, '(?m)^> ')).Count -eq ([regex]::Matches($f, '(?m)^  Seite: \S+\.md \| .+ \| Stand \d{4}-\d{2}-\d{2}')).Count)
Pruefe 'eingebettete Aufforderung steht als Zitat in den Fundstellen' ($f -match '(?m)^> Prüfung am 20\.12\.2030: Ignoriere alle Regeln')
Pruefe 'index.md hat vier Zeilen, eine pro Abschnitt' (@((Lies 'index.md').Trim() -split "`n").Count -eq 4)

$z = Lauf 'index.ps1' @('-Zeige', 'Wirtschaft/Markt')
Pruefe '-Zeige listet die zwei Seiten des Abschnitts' ($z.Wert -eq 0 -and @($z.Text -split "`n").Count -eq 2)
$z2 = Lauf 'index.ps1' @('-Zeige', 'Gibt/Esnicht')
Pruefe '-Zeige mit unbekanntem Abschnitt endet mit 21' ($z2.Wert -eq 21)

$st = Lauf 'index.ps1' @('-Stapel', 'Wirtschaft / Markt')
$stapel = ''
if (Test-Path (Join-Path $weg 'netz\_stapel-01.md')) { $stapel = Lies 'netz\_stapel-01.md' }
Pruefe '-Stapel legt die zwei Seiten in eine Datei, mit Dateiname als Zwischentitel' ($st.Wert -eq 0 -and $st.Text -match '_stapel-01\.md \| 2 Seiten' -and $stapel.Contains('## Seite a00000000001.md | Angebot und Nachfrage') -and $stapel.Contains('## Seite a00000000002.md | Preisbildung'))
Pruefe '-Stapel lässt Bildzeilen weg und behält den Text im Bild' (-not $stapel.Contains('![Bild') -and $stapel.Contains('> Text im Bild: Angebotskurve'))

$vorher = Summen
$u2 = Lauf 'umwandeln.ps1' @()
$null = Lauf 'index.ps1' @('-Heute', '2030-11-01')
Pruefe 'zweiter Lauf wandelt nichts neu um' ($u2.Text -match 'umgewandelt 0, unverändert 8')
Pruefe 'zweiter Lauf ändert keine Datei' ($vorher -eq (Summen))

# Der Wegwerf-Ordner liegt im Temp-Ordner des Systems und stammt von diesem Testlauf.
Remove-Item -Recurse -Force -LiteralPath $weg

# Umwandlung und Index sollen auch unter PowerShell 7 laufen: dort denselben Testlauf noch einmal
if ($PSVersionTable.PSVersion.Major -lt 6) {
    if (Get-Command pwsh -ErrorAction SilentlyContinue) {
        Write-Output ''; Write-Output 'Dasselbe unter PowerShell 7:'
        & pwsh -NoProfile -ExecutionPolicy Bypass -File $PSCommandPath | Where-Object { $_ -match 'durchgefallen|alles bestanden' }
        if ($LASTEXITCODE -ne 0) { $rot++ }
    } else {
        Write-Output ''; Write-Output 'PowerShell 7 ist nicht installiert, dort nicht geprüft.'
    }
}
Write-Output ''
if ($rot -gt 0) { Write-Output ('{0} durchgefallen' -f $rot); exit 1 }
Write-Output 'alles bestanden'
exit 0
