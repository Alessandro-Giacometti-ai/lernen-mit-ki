# Lernen mit KI

Deine KI holt deine OneNote-Notizen, findet deine Fächer und Prüfungen und fragt dich
aus deinem eigenen Stoff ab. Du brauchst einen Windows-PC mit OneNote und Claude Code
oder Codex. Das Holen der Notizen dauert etwa eine Minute pro 150 Seiten, dazu kommen
ein paar Fragen der KI an dich.

Du liest das am Handy? Dann speichere dir die Seite. Einrichten geht nur am PC.

## Was du danach hast

*   Deine Notizen als Textdateien auf deinem PC, die eine KI lesen kann
*   Eine Liste deiner Fächer und der nächsten Prüfungen
*   Einen Lerncoach, der dich abfragt, statt dir vorzulesen
*   Pro Prüfung eine Übersicht, was sitzt und was noch nicht
*   Auf Wunsch einen Lernplan bis zur Prüfung
*   Auf Wunsch ein Wissensnetz pro Fach: welche Begriffe wo stehen und was womit
    zusammenhängt. Der Aufbau braucht einmal etwas von deinem Abo-Kontingent.

## Was du brauchst

1.  Einen PC mit Windows 10 oder 11
2.  OneNote für den Desktop, gestartet und mit deinem Konto angemeldet. Das ist das
    OneNote aus Microsoft 365 oder Office. OneNote im Browser reicht nicht.
3.  Claude Code (die Desktop-App von Claude genügt) oder Codex. Beides braucht ein
    bezahltes Abo.

Kein Windows oder kein Abo? Dann lies unten "Ohne Windows oder ohne Abo".

## So richtest du es ein

1.  Installiere die Desktop-App von Claude und melde dich an, falls du sie noch nicht hast.
2.  Lade dieses Repo herunter: oben auf den grünen Knopf **Code** klicken, dann
    **Download ZIP**. Entpacke die Datei, zum Beispiel in deinen Ordner Dokumente.
3.  Öffne OneNote und schau, dass deine Notizbücher offen sind.
4.  Öffne die Claude-App, wähle den Bereich **Code** und dort den entpackten Ordner.
5.  Schreibe: **richte das ein**
6.  Beantworte die Fragen der KI. Sie fragt, wo deine Notizen liegen sollen, welche
    Notizbücher sie holen soll, welche Fächer du hast und welche Prüfungen anstehen.
    Nimm für die Notizen einen neuen, leeren Ordner. Stehen in deinen Notizen keine
    Prüfungstermine, nennst du sie der KI selbst.

Danach schreibst du zum Lernen einfach: **frag mich ab**

## Was die KI dich fragen wird

Die KI bittet dich um Erlaubnis, bevor sie ein Programm auf deinem PC startet. Für
dieses Repo sind das genau vier Skripte aus dem Ordner `skripte`. Erlaube diese vier.

**Erlaube nicht pauschal alle Befehle.** Wenn die KI etwas anderes starten will als
eines dieser vier Skripte, sag Nein und frag nach dem Grund.

## Was die vier Skripte tun

| Skript | Was es tut |
|---|---|
| `voraussetzungen.ps1` | schaut, ob OneNote erreichbar ist |
| `abrufen.ps1` | liest deine Seiten aus OneNote und speichert sie in deinem Lernordner |
| `umwandeln.ps1` | macht daraus Textdateien und legt die Bilder ab |
| `index.ps1` | schreibt eine Übersicht und sucht Zeilen mit Prüfungen und Terminen |

Die Skripte lesen OneNote nur. Sie ändern und löschen dort nichts. Sie schreiben nur
in deinen Lernordner und schicken nichts ins Internet. Mehr dazu in
[SICHERHEIT.md](SICHERHEIT.md).

## Gut zu wissen

*   **Platz:** Bilder aus deinen Notizen kommen mit. Im Test brauchten 1700 Seiten
    rund ein Gigabyte. Bei dir kann es mehr oder weniger sein.
*   **Fortschrittsfenster:** OneNote zeigt bei jeder Seite kurz ein Fortschrittsfenster.
    Das Skript blendet es aus. Blitzt es trotzdem einmal auf, ist das normal.
*   **Zeit:** Für 150 Seiten braucht das Holen etwa eine Minute. Gemessen auf einem
    einzelnen PC, bei dir kann es anders sein.
*   **Bilder, Folien und Handschrift** kommen als Bild mit. Den Text, den OneNote darin
    erkennt, schreibt das Skript dazu. Diese Texterkennung macht Fehler, vor allem bei
    Handschrift.
*   **Passwortgeschützte Abschnitte** werden ausgelassen.
*   **Falls OneNote beim Holen abstürzt:** Im Test mit dem heutigen Weg ist das nicht
    passiert. Sollte es doch vorkommen, hört der Abruf sofort auf und lässt die Seite
    beim nächsten Mal aus. Fragt OneNote danach, wie es starten soll, wähle "Normal
    starten". Lass OneNote vorher fertig synchronisieren.
*   **Abo-Limit:** Das Holen und Umwandeln machen die Skripte, das kostet nichts von
    deinem Limit. Die KI liest nur eine kurze Übersicht und beim Abfragen die Seiten
    des Themas.

## Wo es nicht läuft

*   Auf Mac, iPad und Handy: Dort gibt es keinen Weg, OneNote automatisch auszulesen.
*   Auf Geräten, die von der Schule oder vom Betrieb verwaltet werden und Skripte sperren.
*   Mit der alten App "OneNote for Windows 10" und mit OneNote im Browser.

In all diesen Fällen sagt dir die KI das und bietet den Weg ohne OneNote an.

## Ohne Windows oder ohne Abo

Die Lernmethode geht auch in jedem KI-Chat. Öffne
[anleitung/lerncoach.md](anleitung/lerncoach.md), geh zum Abschnitt "Ohne Agent" und
folge den drei Schritten. Du fügst deinen Stoff selbst ein.

## Deine Unterlagen

Unterlagen von Lehrpersonen gehören nicht dir allein. Halte dich an die Regeln deiner
Schule dazu, was du in ein KI-Werkzeug laden darfst.

## Wenn etwas nicht geht

1.  Schreibe der KI: **mach einen Fehlerbericht**. Sie startet
    `voraussetzungen.ps1 -Bericht` und legt in deinem Lernordner die Datei
    `diagnose.txt` an. Darin stehen keine Notizen, nur Versionen und Zahlen.
2.  Öffne oben den Reiter **Issues**, dann **New issue**, und füge den Inhalt der
    Datei ein.

Dieses Repo ist ein privates Projekt ohne Zusage, dass Fehler behoben werden.

## Lizenz

MIT, siehe [LICENSE](LICENSE).
