#!/bin/sh
# Testlauf für skripte/uebersicht.sh. Braucht kein OneNote und keinen Mac.
# Aufruf: sh test/test-mac.sh
# Läuft unter jeder Shell, die es auf dem Gerät gibt (sh, bash, dash, zsh, busybox), je einmal.
set -u
LC_ALL=C
export LC_ALL
repo=$(cd "$(dirname "$0")/.." && pwd)
skript="$repo/skripte/uebersicht.sh"
rot=0

pruefe() {   # pruefe "<Name>" <Wert 0 heisst bestanden>
    if [ "$2" -eq 0 ]; then printf 'bestanden      %s\n' "$1"
    else printf 'durchgefallen  %s\n' "$1"; rot=$((rot + 1)); fi
}
enthaelt() { printf '%s\n' "$1" | grep -F -q -- "$2"; }
summen() { (cd "$1" && find . -type f -exec cksum {} + | sort); find "$1" | sort; }

lauf() {   # eine Shell, ein frischer Wegwerf-Ordner
    shell=$1
    weg=$(mktemp -d "${TMPDIR:-/tmp}/lmk-mac-test.XXXXXX") || exit 1
    lern="$weg/Lern ordner mit Ä"
    mkdir -p "$lern/eigenes/wirtschaft" "$lern/eigenes/Deutsch" "$lern/notizen/_bilder" "$lern/lernstand"
    printf 'Angebot und Nachfrage\nsteigt der Preis\n' > "$lern/eigenes/wirtschaft/markt.txt"
    printf '# Titel\n\nein zwei   drei\n' > "$lern/eigenes/Deutsch/Erörterung.MD"
    head -c 2049 /dev/zero > "$lern/eigenes/wirtschaft/folien.pdf"
    printf 'x' > "$lern/eigenes/wirtschaft/bild.png"
    printf 'x' > "$lern/eigenes/.versteckt"
    printf 'x' > "$lern/.DS_Store"
    printf 'geheim\n' > "$weg/geheim.txt"
    ln -s "$weg/geheim.txt" "$lern/eigenes/wirtschaft/verknuepfung.txt"
    printf 'x y\n' > "$lern/eigenes/wirtschaft/zeile
Heute: 1999-01-01, Montag.txt"
    # Notizdateien in der Form, die umwandeln.ps1 unter Windows schreibt
    printf -- '---\ntitel: "Preisbildung"\nnotizbuch: "Wirtschaft"\nabschnitt: "Markt"\nstand: 2030-10-20T10:00:00.000Z\nkurz: a00000000002\n---\n\n# Preisbildung\n\nDer Preis bildet sich am Markt.\n![Bild 1](_bilder/a00000000002-1.png)\n> Text im Bild: Kurve\n' > "$lern/notizen/a00000000002.md"
    printf -- '---\ntitel: "Angebot und \\"Nachfrage\\""\nnotizbuch: "Wirtschaft"\nabschnitt: "Markt"\nstand: 2030-10-28T09:00:00.000Z\nkurz: a00000000001\n---\n\n# Angebot\n\neins zwei\n' > "$lern/notizen/a00000000001.md"
    printf -- '---\r\ntitel: "Kaufvertrag"\r\nnotizbuch: "Wirtschaft"\r\nabschnitt: "Semester 5/Recht"\r\nstand: 2030-10-01T09:00:00.000Z\r\nkurz: a00000000004\r\n---\r\n\r\n# Kaufvertrag\r\n\r\nAntrag und Annahme\r\n' > "$lern/notizen/a00000000004.md"
    printf 'kein Kopf\n' > "$lern/notizen/kaputt.md"

    vorher=$(summen "$weg")
    aus=$($shell "$skript" "$lern" --heute 2030-11-01); wert=$?
    pruefe 'endet mit 0' "$wert"
    enthaelt "$aus" 'eigenes/wirtschaft/markt.txt | Text | 6 Wörter'; pruefe 'Textdatei mit Wortzahl und Pfad ab eigenes/' $?
    enthaelt "$aus" 'eigenes/Deutsch/Erörterung.MD | Text | 5 Wörter'; pruefe 'Umlaut im Namen, Endung gross geschrieben' $?
    enthaelt "$aus" 'eigenes/wirtschaft/folien.pdf | PDF | 3 KB'; pruefe 'PDF mit aufgerundeter Grösse' $?
    enthaelt "$aus" 'eigenes/wirtschaft/bild.png | andere Datei | 1 KB'; pruefe 'andere Datei wird genannt' $?
    enthaelt "$aus" 'versteckt'; [ $? -ne 0 ]; pruefe 'versteckte Dateien fehlen' $?
    enthaelt "$aus" 'verknuepfung'; [ $? -ne 0 ]; pruefe 'einer Verknüpfung nach aussen wird nicht gefolgt' $?
    [ "$(printf '%s\n' "$aus" | grep -c '^Heute: ')" -eq 1 ]; pruefe 'Zeilenumbruch im Dateinamen täuscht keine Datumszeile vor' $?
    [ "$(printf '%s\n' "$aus" | tail -n 2 | head -n 1)" = 'Heute: 2030-11-01, Freitag' ]; pruefe 'zweitletzte Zeile nennt Datum und Wochentag' $?
    [ "$(printf '%s\n' "$aus" | tail -n 1)" = 'Eigene Dateien 5, Notizseiten aus OneNote 4' ]; pruefe 'letzte Zeile zählt Dateien und Notizseiten' $?

    for paar in '2026-12-16 Mittwoch' '2026-11-29 Sonntag' '2024-02-29 Donnerstag' '2000-01-01 Samstag' '2027-01-09 Samstag' '2028-03-01 Mittwoch'; do
        d=${paar% *}; w=${paar#* }
        enthaelt "$($shell "$skript" "$lern" --heute "$d")" "Heute: $d, $w"; pruefe "Wochentag $d ist $w" $?
    done
    enthaelt "$($shell "$skript" "$lern")" "Heute: $(date +%Y-%m-%d), "; pruefe 'ohne --heute gilt das Datum des Geräts' $?

    z=$($shell "$skript" "$lern" --zeige 'Wirtschaft / Markt'); wert=$?
    [ "$wert" -eq 0 ] && [ "$(printf '%s\n' "$z" | wc -l)" -eq 2 ]; pruefe '--zeige listet die zwei Seiten des Abschnitts' $?
    enthaelt "$z" 'a00000000002.md | Preisbildung | Stand 2030-10-20 | 11 Wörter'; pruefe '--zeige: Wortzahl ohne Titelzeile und Bildzeile, mit Text im Bild' $?
    enthaelt "$z" 'a00000000001.md | Angebot und "Nachfrage" | Stand 2030-10-28 | 2 Wörter'; pruefe '--zeige: Anführungszeichen im Titel' $?
    [ "$(printf '%s\n' "$z" | head -n 1 | cut -c1-15)" = 'a00000000001.md' ]; pruefe '--zeige sortiert nach Titel' $?
    z=$($shell "$skript" "$lern" --zeige 'Wirtschaft/Semester 5/Recht'); wert=$?
    [ "$wert" -eq 0 ] && enthaelt "$z" 'a00000000004.md | Kaufvertrag | Stand 2030-10-01 | 3 Wörter'; pruefe '--zeige: Schreibweise ohne Leerzeichen, Abschnitt mit Schrägstrich, Zeilenenden von Windows' $?
    z=$($shell "$skript" "$lern" --zeige 'Gibt/Esnicht'); wert=$?
    [ "$wert" -eq 21 ] && enthaelt "$z" '  Wirtschaft/Markt' && enthaelt "$z" '  Wirtschaft/Semester 5/Recht'; pruefe '--zeige mit unbekanntem Abschnitt endet mit 21 und nennt die vorhandenen' $?

    [ "$vorher" = "$(summen "$weg")" ]; pruefe 'kein Lauf hat eine Datei angelegt, geändert oder entfernt' $?

    printf 'meins\n' > "$lern/meine-notiz.txt"
    z=$($shell "$skript" "$lern"); wert=$?
    [ "$wert" -eq 15 ] && ! enthaelt "$z" 'eigenes/'; pruefe 'fremde Datei im Ordner: endet mit 15 und listet nichts' $?
    z=$($shell "$skript" "$lern" --zeige 'Wirtschaft / Markt'); [ $? -eq 15 ]; pruefe 'fremde Datei im Ordner: auch --zeige endet mit 15' $?
    $shell "$skript" "$weg/gibt-es-nicht" > /dev/null; [ $? -eq 20 ]; pruefe 'Ordner fehlt: endet mit 20' $?
    mkdir "$weg/leer"
    z=$($shell "$skript" "$weg/leer/" --heute 2030-11-01); wert=$?
    [ "$wert" -eq 0 ] && [ "$(printf '%s\n' "$z" | wc -l)" -eq 2 ] && enthaelt "$z" 'Eigene Dateien 0, Notizseiten aus OneNote 0'; pruefe 'leerer Ordner: nur Datum und Zählzeile' $?
    $shell "$skript" > /dev/null; [ $? -eq 1 ]; pruefe 'ohne Ordner: Hinweis zum Aufruf, Wert 1' $?
    $shell "$skript" "$weg/leer" --heute 2030-13-01 > /dev/null; [ $? -eq 1 ]; pruefe 'unmögliches Datum: Wert 1' $?

    # Der Wegwerf-Ordner stammt von diesem Testlauf.
    rm -rf "$weg"
}

gelaufen=''
for shell in sh bash dash zsh 'busybox sh'; do
    command -v "${shell%% *}" > /dev/null 2>&1 || continue
    printf '\n== %s\n' "$shell"
    lauf "$shell"
    gelaufen="$gelaufen $shell,"
done
printf '\nGeprüft mit:%s auf %s\n' "${gelaufen%,}" "$(uname -s)"
if [ "$rot" -gt 0 ]; then printf '%d durchgefallen\n' "$rot"; exit 1; fi
printf 'alles bestanden\n'
exit 0
