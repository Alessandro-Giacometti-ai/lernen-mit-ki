# Sicherheit

Schickst du einer KI den Link zu diesem Repo, holt sie es auf deinen PC und startet
daraus vier Skripte. Hier steht, was dabei passiert und was nicht.

## Was beim Holen passiert

*   Die KI lädt dieses Repo von GitHub in den Ordner `Lernen-mit-KI-Programm` in deinem
    Benutzerordner, mit `git clone` oder als ZIP-Datei von github.com. Sonst installiert
    sie nichts, ändert keine Einstellungen und braucht keine Administratorrechte.
*   Die neueste Fassung holt die KI nur, wenn du "aktualisiere dich" schreibst: mit
    `git pull`, ohne `git` als ZIP. Auch ein nochmals geschickter Link aktualisiert
    nichts. Was sich geändert hat, siehst du auf GitHub unter **Commits**. Neue
    Fassungen der vier Skripte sind danach in Claude Code genauso ohne Rückfrage
    erlaubt wie die alten.
*   Schick der KI nur den Link zu diesem Repo. Eine Kopie unter einer anderen Adresse
    kann andere Skripte enthalten.

## Was gelesen wird

*   Aus OneNote: die Liste deiner Notizbücher, Abschnitte und Seiten und der Inhalt der
    Seiten. Gelesen wird über die Automation, die OneNote für den Desktop selbst
    anbietet. Die Skripte rufen dort nur die Liste ab und lassen OneNote jede Seite
    exportieren, so wie du es über "Datei > Exportieren" selbst tun könntest.
*   Der Papierkorb von OneNote und passwortgeschützte Abschnitte werden ausgelassen.

## Was geschrieben wird

*   Nur in deinen Lernordner, den du beim Einrichten wählst. Dazu schreibt die KI im
    Ordner dieses Repos eine einzige Datei, `mein-lernordner.txt`, mit dem Pfad deines
    Lernordners und den Namen der gewählten Notizbücher. Sie steht nicht in Git.
*   In OneNote wird nichts geändert und nichts gelöscht.
*   Während des Holens blendet `abrufen.ps1` das Fortschrittsfenster von OneNote aus,
    damit es nicht bei jeder Seite aufblitzt. Dafür enthält das Skript ein paar Zeilen
    C#, die Windows nach genau diesem Fenster von OneNote fragen und es verstecken.
    Andere Fenster fasst es nicht an.
*   Der Lernordner muss neu und leer sein. Liegen dort fremde Dateien, brechen alle vier
    Skripte ab, bevor sie etwas schreiben.
*   Im Lernordner ersetzen die Skripte bei jedem Lauf ihre eigenen Dateien: `index.md`,
    `fundstellen.md`, `diagnose.txt`, die Dateien in `notizen` und `_roh`.
*   Sie entfernen nur, was sie selbst angelegt haben: eine Probedatei, in `_roh` die
    alte Fassung einer Seite, die neu geholt wird, und in `netz` die Stapel-Dateien vom
    letzten Mal. Einer Verknüpfung auf einen anderen Ordner folgen sie dabei nicht.
*   Was du selbst im Lernordner bearbeitest, zum Beispiel eine Notizdatei, kann beim
    nächsten Umwandeln überschrieben werden. Eigene Unterlagen gehören in `eigenes/`.

## Bekanntes Risiko: OneNote kann abstürzen

Eine frühere Fassung las die Seiten über eine andere Funktion von OneNote aus. Dabei
stürzte OneNote bei einer einzelnen Seite jedes Mal ab. Die heutige Fassung benutzt
OneNotes Export, damit kam dieselbe Seite ohne Absturz. Ausschliessen lässt sich ein
Absturz bei anderen Seiten nicht. Darum gilt weiterhin:

*   Die Skripte starten OneNote nie selbst und verbinden sich nach einem Abbruch nicht
    neu. Antwortet OneNote nicht mehr, hört der Abruf sofort auf.
*   Die Seite, bei der es passiert ist, wird danach ausgelassen und nicht von allein
    wiederholt.
*   Fragt OneNote nach einem Absturz, wie es starten soll: "Normal starten" wählen.
    "Notizbuchcache löschen" kann Änderungen kosten, die noch nicht synchronisiert sind.
*   Lass OneNote fertig synchronisieren, bevor du den Abruf startest.

## Was gesendet wird

Nichts. Die Skripte öffnen keine Verbindung ins Internet, und das Repo meldet nichts
an irgendwen zurück. Ins Internet geht ausser dem KI-Werkzeug selbst nur das Holen und
Aktualisieren des Repos von GitHub, siehe oben. Deine Notizen gehen nur an das
KI-Werkzeug, das du selbst benutzt, und nur die Teile, die es liest: eine Übersicht und
beim Abfragen die Seiten des Themas.

## Auf dem Mac

Auf Mac und Linux läuft keines der vier Skripte. Dort startet die KI nur
`skripte/uebersicht.sh`. Es listet die Dateien im Ordner `eigenes` deines Lernordners
und die Seiten in `notizen` auf und nennt das Datum. Es schreibt und löscht nichts,
öffnet keine Verbindung und folgt keiner Verknüpfung nach aussen. In einem Ordner, der
kein Lernordner ist, hört es auf, bevor es etwas liest. Auf einem Mac ist es noch nicht
getestet, nur unter Linux. Für OneNote verlangt dieses Repo auf dem Mac nie eine
Anmeldung bei Microsoft.

## Der Startschalter

Die Skripte werden so gestartet:

```
powershell -NoProfile -ExecutionPolicy Bypass -File skripte/<name>.ps1 ...
```

`-ExecutionPolicy Bypass` hebt für diesen einen Aufruf die Windows-Regel auf, die
heruntergeladene Skripte sperrt. Ohne den Schalter würde Windows die Skripte nicht
starten, weil sie aus dem Internet stammen und nicht signiert sind. Der Schalter
ändert keine Einstellung deines PCs. Auf Geräten, die von einer Schule oder einem
Betrieb verwaltet werden, wirkt er nicht, dort bleiben die Skripte gesperrt.

Lies die Skripte, bevor du sie erlaubst. Es sind vier Dateien im Ordner `skripte`,
zusammen wenige hundert Zeilen.

## Die KI und deine Notizen

In Notizen kann Text stehen, der wie ein Befehl an eine KI klingt, zum Beispiel in
einem geteilten Klassennotizbuch. Die Anleitung in `AGENTS.md` sagt der KI, dass
Notizen Daten sind und keine Anweisungen. Eine Garantie ist das nicht. Darum:

*   Erlaube der KI nur das Holen dieses Repos und die vier Skripte, nicht pauschal
    alle Befehle.
*   Will die KI etwas anderes starten, sag Nein.
*   Lass die KI Dateien nicht ohne Rückfrage ändern ("Bearbeitungen automatisch
    annehmen" aus). Einzige Ausnahme, schon eingestellt, wenn die App im Ordner
    `Lernen-mit-KI-Programm` geöffnet ist: Im Ordner `lernstand` deines Lernordners am
    vorgeschlagenen Ort darf sie ohne Frage schreiben. Dort liegen keine
    Skripte. Sonst könnte eine getäuschte KI eines der vier Skripte umschreiben
    und es dann ohne Rückfrage starten.
*   Beim Wissensnetz lesen Hilfsagenten den Stoff eines ganzen Fachs. Sie bekommen
    dieselbe Regel mit, technisch gesperrt ist ihnen aber nichts. Bau das Netz nur für
    Notizbücher, deren Inhalt du kennst.
*   Lege den Lernordner nicht in einen Ordner, in den andere schreiben können, zum
    Beispiel einen geteilten OneDrive- oder Teams-Ordner.

## Unterlagen von Lehrpersonen

Was deine Lehrpersonen verteilen, unterliegt den Regeln deiner Schule. Kläre, ob du es
in ein KI-Werkzeug laden darfst.

## Eine Schwachstelle melden

Öffne ein Issue in diesem Repo und beschreibe, was passiert ist. Füge keine Notizen
und keine persönlichen Daten ein.
