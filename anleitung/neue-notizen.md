# Neue Notizen holen

Für die Zeit nach dem Einrichten, zum Beispiel nach einer Schulwoche. Steht in
`mein-lernordner.txt` `Notizbücher: keine`, startest du nichts: Bitte den Nutzer,
OneNote zu öffnen und "richte das ein" zu schreiben, oder neuen Stoff in `eigenes/` zu
legen.

1.  Hole, was neu oder geändert ist. Steht in `mein-lernordner.txt` bei `Notizbücher:`
    nicht `alle`, hängst du `-Notizbuch "<diese Namen>"` an.

    ```
    powershell -NoProfile -ExecutionPolicy Bypass -File skripte/abrufen.ps1 -Lernordner "<Lernordner>"
    ```

    Wiederhole, solange "noch offen" grösser als 0 ist, höchstens zwanzigmal.

2.  Wandle um und baue den Index neu:

    ```
    powershell -NoProfile -ExecutionPolicy Bypass -File skripte/umwandeln.ps1 -Lernordner "<Lernordner>"
    powershell -NoProfile -ExecutionPolicy Bypass -File skripte/index.ps1 -Lernordner "<Lernordner>"
    ```

3.  Sag dem Nutzer in einer Zeile, wie viele Seiten neu geholt wurden.

4.  Lies `fundstellen.md`. Nennt ein Eintrag eine Prüfung mit künftigem Datum, für die
    es noch keine Lernstand-Datei gibt, schlage sie vor wie beim Einrichten, Schritt 7
    und 8. Hat sich das Datum einer bestehenden Prüfung geändert, frag, ob du es in der
    Lernstand-Datei anpassen sollst. Der Dateiname bleibt gleich.

5.  Frag, ob neue Seiten zu bestehenden Themen gehören. Wenn ja, ergänze sie in der
    Spalte "Seiten". Die Lernstand-Dateien fasst sonst kein Skript an, der Stand bleibt.

6.  Gibt es im Ordner `netz/` ein Wissensnetz für ein Fach mit neuen Seiten, sag, dass
    es älter ist als die Notizen, und biete an, es neu zu bauen.
