# Sicherheit

Dieses Repo lässt eine KI vier Skripte auf deinem PC starten. Hier steht, was sie tun
und was nicht.

## Was gelesen wird

*   Aus OneNote: die Liste deiner Notizbücher, Abschnitte und Seiten und der Inhalt der
    Seiten. Gelesen wird über die Automation, die OneNote für den Desktop selbst
    anbietet. Die Skripte rufen dort nur die Liste ab und lassen OneNote jede Seite
    exportieren, so wie du es über "Datei > Exportieren" selbst tun könntest.
*   Der Papierkorb von OneNote und passwortgeschützte Abschnitte werden ausgelassen.

## Was geschrieben wird

*   Nur in deinen Lernordner, den du beim Einrichten wählst.
*   In OneNote wird nichts geändert und nichts gelöscht.
*   Die Skripte löschen nichts von dir. Sie entfernen nur, was sie selbst angelegt
    haben: eine Probedatei von `voraussetzungen.ps1`, und in `_roh` die alte Fassung
    einer Seite, wenn `abrufen.ps1` dieselbe Seite neu holt.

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
an irgendwen zurück. Deine Notizen gehen nur an das KI-Werkzeug, das du selbst
benutzt, und nur die Teile, die es liest: eine Übersicht und beim Abfragen die Seiten
des Themas.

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

*   Erlaube der KI nur die vier Skripte, nicht pauschal alle Befehle.
*   Will die KI etwas anderes starten, sag Nein.

## Unterlagen von Lehrpersonen

Was deine Lehrpersonen verteilen, unterliegt den Regeln deiner Schule. Kläre, ob du es
in ein KI-Werkzeug laden darfst.

## Eine Schwachstelle melden

Öffne ein Issue in diesem Repo und beschreibe, was passiert ist. Füge keine Notizen
und keine persönlichen Daten ein.
