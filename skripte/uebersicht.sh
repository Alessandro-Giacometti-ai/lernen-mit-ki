#!/bin/sh
# Übersicht über einen Lernordner auf Mac oder Linux, wo die PowerShell-Skripte nicht laufen.
# Liest nur. Schreibt, löscht und verschiebt nichts, startet kein anderes Programm als die
# Werkzeuge des Systems (find, awk, wc, sort, tr, date) und öffnet keine Verbindung.
#
#   sh skripte/uebersicht.sh "<Lernordner>"
#       listet die Dateien in eigenes/ und nennt das heutige Datum mit Wochentag
#   sh skripte/uebersicht.sh "<Lernordner>" --zeige "<Notizbuch> / <Abschnitt>"
#       listet die Seiten eines Abschnitts aus notizen/ (Lernordner von einem Windows-PC)
#
# Stand: unter Linux getestet (test/test-mac.sh), auf einem Mac noch nicht.
set -u
LC_ALL=C
export LC_ALL

aufruf() {
    printf '%s\n' 'Aufruf: sh skripte/uebersicht.sh "<Lernordner>" [--zeige "<Notizbuch> / <Abschnitt>"]'
    exit 1
}

ordner=''
zeige=''
heute=''
while [ $# -gt 0 ]; do
    case "$1" in
        --zeige) [ $# -ge 2 ] || aufruf; zeige=$2; shift 2 ;;
        --heute) [ $# -ge 2 ] || aufruf; heute=$2; shift 2 ;;   # nur für den Test
        -*) aufruf ;;
        *) [ -z "$ordner" ] || aufruf; ordner=$1; shift ;;
    esac
done
[ -n "$ordner" ] || aufruf
case "$ordner" in ?*/) ordner=${ordner%/} ;; esac

if [ ! -d "$ordner" ]; then
    printf '%s\n' 'Diesen Lernordner gibt es noch nicht. Bitte den Ordner anlegen und darin einen Ordner "eigenes" für den Stoff.'
    exit 20
fi

# Ein Lernordner enthält nur, was dieses Lernsystem anlegt. Bei einem anderen Ordner hört das Skript
# auf, bevor es etwas liest: So zeigt es nie den Inhalt eines fremden Ordners.
for eintrag in "$ordner"/* "$ordner"/.[!.]* "$ordner"/..?*; do
    [ -e "$eintrag" ] || [ -L "$eintrag" ] || continue
    case "${eintrag##*/}" in
        _roh|notizen|netz|lernstand|eigenes|index.md|fundstellen.md|fachliste.json|lernplan.md|diagnose.txt|.DS_Store) ;;
        *)
            printf '%s\n' 'In diesem Ordner liegen schon andere Dateien. Bitte einen neuen, leeren Ordner als Lernordner wählen.'
            exit 15 ;;
    esac
done

# Steuerzeichen in Namen und Titeln werden ersetzt: Ein Zeilenumbruch darin soll keine Zeile vortäuschen.
sauber() { tr '\001-\010\013-\037\177' '?'; }   # Tabulator und Zeilenende bleiben

if [ -n "$zeige" ]; then
    notizen="$ordner/notizen"
    alle=''
    if [ -d "$notizen" ] && [ ! -L "$notizen" ]; then
        # Jede Notizdatei beginnt mit einem Kopf zwischen zwei Zeilen "---": titel, notizbuch, abschnitt, stand.
        # Ausgabe: "A <Notizbuch>/<Abschnitt>" für jede Seite, "P <Zeile>" für die Seiten des gesuchten Abschnitts.
        alle=$(ZIEL="$zeige" find "$notizen" -type f -name '*.md' -exec awk '
            function wert(zeile, feld,    w) {
                w = substr(zeile, length(feld) + 3)
                gsub(/^[ \t]+|[ \t]+$/, "", w)
                if (w ~ /^".*"$/) { w = substr(w, 2, length(w) - 2); gsub(/\\"/, "\"", w) }
                return w
            }
            function fertig() {
                if (datei == "" || !kopfende) return
                print "A\t" nb "/" ab
                if (passt) printf "P\t%s | %s | Stand %s | %d Wörter\n", datei, titel, substr(stand, 1, 10), woerter
            }
            { sub(/\r$/, "") }
            FNR == 1 {
                fertig()
                datei = FILENAME; sub(/^.*\//, "", datei)
                kopfende = 0; passt = 0; woerter = 0; titel = ""; nb = ""; ab = ""; stand = ""
                gut = ($0 == "---")
                next
            }
            !gut { next }
            !kopfende && $0 == "---" {
                kopfende = 1
                passt = ((nb "/" ab) == ENVIRON["ZIEL"] || (nb " / " ab) == ENVIRON["ZIEL"])
                next
            }
            !kopfende {
                if (index($0, "titel: ") == 1) titel = wert($0, "titel")
                else if (index($0, "notizbuch: ") == 1) nb = wert($0, "notizbuch")
                else if (index($0, "abschnitt: ") == 1) ab = wert($0, "abschnitt")
                else if (index($0, "stand: ") == 1) stand = wert($0, "stand")
                next
            }
            /^!\[Bild [0-9]+\]\(/ { next }
            /^# / { next }
            { woerter += NF }
            END { fertig() }
        ' {} + | sauber)
    fi
    treffer=$(printf '%s\n' "$alle" | awk -F'\t' '$1 == "P" { print substr($0, 3) }' | sort -t'|' -k2,2 -k1,1)
    if [ -z "$treffer" ]; then
        printf 'Den Abschnitt "%s" gibt es nicht. Vorhanden sind:\n' "$(printf '%s' "$zeige" | sauber)"
        printf '%s\n' "$alle" | awk -F'\t' '$1 == "A" { print "  " substr($0, 3) }' | sort -u
        exit 21
    fi
    printf '%s\n' "$treffer"
    exit 0
fi

# ---- Dateien in eigenes/
eigenes="$ordner/eigenes"
liste=''
if [ -d "$eigenes" ] && [ ! -L "$eigenes" ]; then
    # -type f: Verknüpfungen werden nicht verfolgt, so zeigt die Liste nichts von ausserhalb.
    liste=$(find "$eigenes" -type f ! -name '.*' -exec sh -c '
        basis=$1
        shift
        for f do
            name=$(printf "%s" "${f#"$basis"/}" | tr "\001-\037\177" "?")
            case "$f" in
                *.[Tt][Xx][Tt]|*.[Mm][Dd]|*.[Mm][Aa][Rr][Kk][Dd][Oo][Ww][Nn])
                    w=$(wc -w < "$f")
                    printf "%s | Text | %d Wörter\n" "$name" "$((w))" ;;
                *.[Pp][Dd][Ff])
                    c=$(wc -c < "$f")
                    printf "%s | PDF | %d KB\n" "$name" "$(( (c + 1023) / 1024 ))" ;;
                *)
                    c=$(wc -c < "$f")
                    printf "%s | andere Datei | %d KB\n" "$name" "$(( (c + 1023) / 1024 ))" ;;
            esac
        done
    ' sh "$ordner" {} + | sort)
fi
anzahl=0
if [ -n "$liste" ]; then
    printf '%s\n' "$liste"
    anzahl=$(printf '%s\n' "$liste" | wc -l)
fi

seiten=0
if [ -d "$ordner/notizen" ] && [ ! -L "$ordner/notizen" ]; then
    seiten=$(find "$ordner/notizen" -type f -name '*.md' | wc -l)
fi

# ---- Datum und Wochentag, damit die KI dafür keinen eigenen Befehl braucht
[ -n "$heute" ] || heute=$(date +%Y-%m-%d)
case "$heute" in
    [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) ;;
    *) aufruf ;;
esac
jahr=${heute%%-*}
rest=${heute#*-}
monat=${rest%%-*}
tag=${rest#*-}
# Führende Nullen weg, sonst liest die Shell die Zahl als Oktalzahl
jahr=${jahr#0}; jahr=${jahr#0}; jahr=${jahr#0}
monat=${monat#0}
tag=${tag#0}
if [ "$monat" -lt 1 ] || [ "$monat" -gt 12 ] || [ "$tag" -lt 1 ] || [ "$tag" -gt 31 ]; then aufruf; fi
# Wochentag nach Sakamoto: 0 ist Sonntag
set -- 0 3 2 5 0 3 5 1 4 6 2 4
shift $((monat - 1))
versatz=$1
j=$jahr
if [ "$monat" -lt 3 ]; then j=$((jahr - 1)); fi
nr=$(( (j + j / 4 - j / 100 + j / 400 + versatz + tag) % 7 ))
set -- Sonntag Montag Dienstag Mittwoch Donnerstag Freitag Samstag
shift "$nr"
printf 'Heute: %s, %s\n' "$heute" "$1"
printf 'Eigene Dateien %d, Notizseiten aus OneNote %d\n' "$((anzahl))" "$((seiten))"
exit 0
