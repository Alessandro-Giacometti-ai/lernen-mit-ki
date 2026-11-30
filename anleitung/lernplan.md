# Lernplan

Nur auf Wunsch des Nutzers. Der Plan verteilt die Themen aller Prüfungen auf die Tage
bis zur letzten Prüfung.

## Ablauf

1.  Lies `lernstand/_alle.md` und die Lernstand-Dateien. Sonst nichts.
2.  Frage, eine Frage aufs Mal:
    *   "Wie viele Minuten kannst du an einem normalen Tag lernen?"
    *   "An welchen Wochentagen oder Daten kannst du nicht?"
3.  Hol das heutige Datum mit Wochentag, wie in `anleitung/lerncoach.md`, Schritt 0.
    Rechne es nicht aus und starte keinen anderen Befehl dafür. Mit OneNote ist das:

    ```
    powershell -NoProfile -ExecutionPolicy Bypass -File skripte/index.ps1 -Lernordner "<Lernordner>"
    ```

    Die zweitletzte Zeile lautet zum Beispiel `Heute: 2026-11-29, Sonntag`.
4.  Baue den Plan nach diesen Regeln:
    *   Der Plan beginnt morgen.
    *   Die Prüfung mit dem nächsten Datum kommt zuerst.
    *   Fülle jeden Tag, bis die Minuten des Nutzers erreicht sind. Mehrere Themen am
        selben Tag sind erlaubt.
    *   Ein Thema ohne Seiten oder ohne Stoff kommt nicht in den Plan. Nenne dem Nutzer
        diese Themen.
    *   Themen mit Stand `offen` vor `wackelt`. Themen mit `sitzt` bekommen nur eine
        kurze Wiederholung in den drei Tagen vor der Prüfung.
    *   Pro Thema rechnest du 20 Minuten für `offen`, 10 für `wackelt`, 5 für `sitzt`.
    *   Ein Thema mit `offen` kommt zweimal in den Plan: zuerst mit 20 Minuten, zwei
        bis vier Tage später noch einmal mit 10 Minuten. Erst das zweite Mal zeigt, ob
        es hängen geblieben ist. Reicht die Zeit dafür nicht, gilt die Regel unten.
    *   Der Tag vor einer Prüfung gehört nur dieser Prüfung: eine Zeile, in der in der
        Spalte "Thema" `Wiederholung: A, B, C` steht, mit allen Themen, die noch nicht
        `sitzt` sind. Fallen zwei solche Regeln auf denselben Tag, geht die frühere
        Prüfung vor.
    *   Sind alle Themen verteilt und bleiben Tage übrig, bleiben sie leer.
    *   Reicht die Zeit nicht für alle Themen, sag das offen und frag, was wegfallen soll.
        Kürze nicht still.
5.  Schreibe `lernplan.md` im Lernordner:

    ```
    # Lernplan bis 2026-12-16

    Lernzeit pro Tag: 40 Minuten. Frei: Sonntag.

    | Datum | Prüfung | Thema | Minuten |
    |---|---|---|---|
    | 2026-11-30 | Wirtschaft | Angebot und Nachfrage | 20 |
    ```

6.  Zeige dem Nutzer die nächsten sieben Tage und frag, ob es so passt.

## Nachführen

Gibt es `lernplan.md` schon, frag vor dem Ersetzen. Wann nach einer Abfragerunde
angepasst wird, steht in `anleitung/lerncoach.md`, Schritt 8. Beim Anpassen beginnt der
neue Plan heute statt morgen, wenn heute noch nicht gelernt wurde.
