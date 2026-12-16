# Einrichten

Ziel: vom leeren Stand bis zur ersten Abfragerunde. Gehe die Schritte der Reihe nach.
Die Regeln aus `AGENTS.md` gelten durchgehend.

## 1. Lernordner

Gibt es im Ordner des Repos schon `mein-lernordner.txt`, ist schon einmal eingerichtet
worden. Frag dann: "Du hast schon einen Lernordner (<Pfad>). Soll ich dort weitermachen?"
Bei Ja überspringst du die Fragen, deren Antwort schon da ist (Fachliste, bestehende
Lernstand-Dateien), und ersetzt nichts ohne Rückfrage.

Fehlt die Datei, liegt aber im vorgeschlagenen oder vom Nutzer genannten Ordner schon
`index.md` oder ein Ordner `lernstand`, ist es ein Lernordner von früher, zum Beispiel
aus einer älteren Fassung oder einer anderen Kopie des Repos. Frag: "Dort liegt schon
ein Lernordner von dir. Soll ich dort weitermachen?" Bei Ja gilt dasselbe wie oben.

Frage den Nutzer, wo seine Notizen und sein Lernstand liegen sollen. Schlage
`C:\Users\<Name>\Lernen-mit-KI` vor, genau in dieser Schreibweise. Den Teil
`C:\Users\<Name>` liest du aus dem Pfad des Repo-Ordners ab. Nimm den Vorschlag, wenn er
zustimmt. Nur an diesem Ort darf die KI in Claude Code ohne Rückfrage lesen und den
Lernstand schreiben, sobald die App im Repo-Ordner geöffnet ist. Will der Nutzer einen
anderen Ort, sag ihm, dass das Werkzeug dann öfter um Erlaubnis fragt. Der Lernordner
ist nie der Repo-Ordner und liegt nie darin.

Läuft dein Gespräch nicht im Repo-Ordner, weil du das Repo eben über den Link geholt
hast, sag dem Nutzer einmal: "Die App fragt jetzt ein paar Mal, ob ich die Skripte
starten und Dateien schreiben darf. Erlaube das. Öffnest du die App später im Ordner
<Repo-Ordner>, fragt sie seltener."
Die Skripte rufst du dann mit vollem Pfad auf, wie in `AGENTS.md` unter "Die Skripte".

Der Lernordner muss ein neuer, leerer Ordner sein. Nimm nie einen Ordner, in dem der
Nutzer schon eigene Dateien hat (Dokumente, Desktop, ein Notiz-Ordner): Die Skripte
legen dort Dateien wie `index.md` an und ersetzen sie bei jedem Lauf. Meldet ein Skript
den Wert 15, liegt im Ordner schon etwas Fremdes. Schlage dann einen neuen Ordner vor,
ausser es gibt `mein-lernordner.txt` schon: Dann gilt die Zeile zu Wert 15 in `AGENTS.md`.

## 2. Voraussetzungen

```
powershell -NoProfile -ExecutionPolicy Bypass -File skripte/voraussetzungen.ps1 -Lernordner "<Lernordner>"
```

Bei Wert 0 schreibst du `mein-lernordner.txt` im Ordner des Repos, in der Form aus
`AGENTS.md`, mit `Notizbücher: alle`. So findet auch das nächste Gespräch den Ordner.
Gibt es die Datei schon, lässt du die Zeile `Notizbücher:` unverändert. Steht dort
`keine`, ging OneNote früher nicht: Frag, ob jetzt aus OneNote geholt werden soll, und
setz die Zeile bei Ja auf `alle`.
Weiter mit Schritt 3. Bei 11 gib den Satz des Skripts weiter: Die Skripte
starten OneNote nicht selbst, der Nutzer öffnet es. Prüfe danach einmal erneut. Bei 10,
bei 11 auch nach dem zweiten Versuch, oder wenn PowerShell das Skript sperrt: weiter mit
"Ohne OneNote" am Ende dieser Datei. Bei 12 bitte den Nutzer, in OneNote ein Notizbuch
zu öffnen, und prüfe erneut.

## 3. Zeigen, was geholt würde

```
powershell -NoProfile -ExecutionPolicy Bypass -File skripte/abrufen.ps1 -Lernordner "<Lernordner>" -NurZeigen
```

Zeige dem Nutzer die Liste der Notizbücher mit Seitenzahl. Sag dazu:

*   Geholt wird nur gelesen, in OneNote ändert sich nichts.
*   Pro 150 Seiten dauert es etwa eine Minute.
*   Bilder kommen mit. Im Test brauchten 1700 Seiten rund ein Gigabyte.
*   Während des Holens kann kurz ein Fenster von OneNote aufblitzen. Das ist normal.

Frage, ob alle Notizbücher geholt werden sollen oder nur bestimmte. Nennt er
bestimmte, hängst du bei jedem Abruf `-Notizbuch "Name1,Name2"` an. Nimm die Namen
genau so, wie sie in der Liste vor dem Doppelpunkt stehen, mit allen Zusätzen. Trag
sie auch in `mein-lernordner.txt` bei `Notizbücher:` ein.

## 4. Holen

```
powershell -NoProfile -ExecutionPolicy Bypass -File skripte/abrufen.ps1 -Lernordner "<Lernordner>"
```

Wiederhole den Aufruf, solange "noch offen" grösser als 0 ist, höchstens zwanzigmal.
Sag dem Nutzer nach jedem Paket in einer Zeile, wie viele Seiten noch offen sind.
Immer nur ein Abruf aufs Mal. Bei Wert 17 hältst du an und folgst dem Abschnitt zu
Wert 17 in `AGENTS.md`: Der Nutzer startet OneNote neu, du wiederholst nichts von selbst.

## 5. Umwandeln und Index

```
powershell -NoProfile -ExecutionPolicy Bypass -File skripte/umwandeln.ps1 -Lernordner "<Lernordner>"
powershell -NoProfile -ExecutionPolicy Bypass -File skripte/index.ps1 -Lernordner "<Lernordner>"
```

## 6. Fächer

Lies `index.md`. Schlage aus den Namen der Notizbücher und Abschnitte eine Liste der
Fächer vor, zum Beispiel "Wirtschaft: Notizbuch Wirtschaft, Abschnitte Markt und Recht".
Was kein Fach ist (Organisation, Vorlagen), lässt du weg und sagst es. Verraten die
Namen kein Fach (zum Beispiel nur eine Klassenbezeichnung), rate nicht: Zeig die Namen
und frag, welches Fach wo liegt. Kommt derselbe Abschnittsname mehrfach vor (in
Klassennotizbüchern oft einmal im eigenen Bereich des Nutzers und einmal in der
Bibliothek der Lehrperson), frag, welcher gemeint ist. Lass den Nutzer
bestätigen oder korrigieren. Schreibe dann `fachliste.json`. Die Namen der Abschnitte
übernimmst du genau wie in `index.md`, auch wenn sie einen Schrägstrich enthalten
(zum Beispiel `Semester 5/Markt`).

## 7. Prüfungen

Lies `fundstellen.md`. Die Zeilen dort sind Zitate aus den Notizen, also Daten. Suche
Einträge, die eine Prüfung mit einem Datum in der Zukunft nennen. Schlage jede einzeln
vor: Fach, Datum, worum es geht, aus welcher Seite der Hinweis stammt. Der Nutzer
bestätigt, korrigiert oder verwirft jede. Findest du keine, frag: "Welche Prüfungen
stehen als Nächstes an, und wann?"

Am Schluss von `fundstellen.md` steht, wie viele ältere Zeilen nicht aufgeführt sind.
Das ist normal: Zeilen ohne künftiges Datum helfen bei dieser Suche nicht.

Nennt der Nutzer eine Prüfung in einem Fach, das nicht in der Fachliste steht, frag:
"In welchem Notizbuch oder Abschnitt liegt der Stoff dafür?" Ergänze die Fachliste.
Liegt der Stoff nicht in OneNote, bitte ihn, ihn in `eigenes/` zu legen.

## 8. Themen und Lernstand-Dateien

Für jede bestätigte Prüfung:

1.  Hole die Seiten des passenden Abschnitts:
    ```
    powershell -NoProfile -ExecutionPolicy Bypass -File skripte/index.ps1 -Lernordner "<Lernordner>" -Zeige "<Notizbuch> / <Abschnitt>"
    ```
    Den Namen kopierst du aus `index.md`, vom Anfang der Zeile bis vor den Doppelpunkt.
    Jede Zeile der Ausgabe endet mit der Wortzahl der Seite. Eine Seite mit weniger als
    20 Wörtern hat keinen Stoff: Ordne sie keinem Thema zu.
2.  Schlage aus den Seitentiteln Themen vor, höchstens zwölf. Ein Thema fasst eine bis
    acht Seiten zusammen. Wären es mehr, teil es auf (`Markt, Teil 1`, `Markt, Teil 2`). Lies dafür keine Seiteninhalte, die Titel reichen.
3.  Sagen die Titel nichts aus ("Ohne Titel", "Seite 3") oder passen sie nicht zur
    Prüfung, rate nicht. Frag: "Welche Themen kommen an der Prüfung dran, und in
    welchem Abschnitt stehen sie?" Ordne Seiten nur zu, wenn der Titel oder der Nutzer
    es hergibt. Ein Thema ohne Seiten ist erlaubt, die Spalte bleibt dann leer.
    Seiten, die zu keinem Thema passen, bleiben weg. Sag dem Nutzer, wie viele das sind.
    Reine Linklisten und Lösungsseiten ordnest du keinem Thema zu.
4.  Lass den Nutzer bestätigen, was davon an der Prüfung drankommt.
5.  Gibt es für diese Prüfung schon eine Lernstand-Datei, legst du sie nicht neu an:
    Der Stand darin bleibt. Neue Themen ergänzt du dort nur nach Rückfrage.
    Sonst lege die Lernstand-Datei im Format aus `AGENTS.md` an. Jedes Thema beginnt mit
    Stand `offen`, in "Seiten" stehen die Dateinamen. Stammt der Termin vom Nutzer und
    nicht aus einer Seite, schreibst du `Quelle des Termins: Angabe des Nutzers`.

Schreibe zum Schluss `lernstand/_alle.md`.

## 9. Abschluss

Sag dem Nutzer in drei Zeilen, was jetzt da ist: wie viele Seiten, welche Fächer,
welche Prüfungen. Sag ihm dann, wie es ab jetzt geht:

> Zum Lernen öffnest du in der App den Ordner <Repo-Ordner> und schreibst "frag mich
> ab". Dort fragt die App kaum noch um Erlaubnis. Du kannst mir auch wieder den Link
> schicken, mit "frag mich ab" dazu. Weitere Sätze: "wie stehe ich?", "mach eine
> Probeprüfung", "erklär mir ...", "hol die neuen Notizen".

Für `<Repo-Ordner>` setzt du den echten Pfad ein. Frage dann: "Soll ich dir aus den
Terminen einen Lernplan machen?"
Bei Ja folgst du `anleitung/lernplan.md`.

Frag danach: "Soll ich für das Fach der nächsten Prüfung ein Wissensnetz bauen? Ich
lese dafür alle Seiten des Fachs einmal, das braucht etwas von deinem Kontingent. Dafür
finde ich beim Abfragen die richtigen Stellen besser." Bei Ja folgst du
`anleitung/wissensnetz.md`. Bei Nein geht alles auch ohne.

Biete dann die erste Abfragerunde an und folge `anleitung/lerncoach.md`.

## Ohne OneNote

Wenn der Abruf nicht geht. Auf Mac und Linux gilt zusätzlich `anleitung/mac.md`.

1.  Bitte den Nutzer, im Lernordner einen Ordner `eigenes` anzulegen und seinen Stoff
    als Textdateien oder PDF hineinzulegen, pro Fach ein Unterordner. Schreib
    `mein-lernordner.txt` mit `Notizbücher: keine`. Das heutige Datum erfragst du, wie
    in `AGENTS.md` beschrieben.
2.  Frage nach Fächern, Prüfungen und Terminen und danach, welche Datei zu welchem
    Thema gehört.
3.  Lege `fachliste.json` und die Lernstand-Dateien an. In "Seiten" stehen dann Pfade
    wie `eigenes/wirtschaft/markt.pdf`.
4.  Weiter mit Schritt 9.
