# Lernplan

Nur auf Wunsch des Nutzers. Der Plan verteilt die Themen aller Prüfungen auf die Tage
bis zur letzten Prüfung.

## Ablauf

1.  Lies `lernstand/_alle.md` und die Lernstand-Dateien. Sonst nichts.
2.  Frage, eine Frage aufs Mal:
    *   "Wie viele Minuten kannst du an einem normalen Tag lernen?"
    *   "An welchen Wochentagen oder Daten kannst du nicht?"
3.  Baue den Plan nach diesen Regeln:
    *   Die Prüfung mit dem nächsten Datum kommt zuerst.
    *   Themen mit Stand `offen` vor `wackelt`. Themen mit `sitzt` bekommen nur eine
        kurze Wiederholung in den drei Tagen vor der Prüfung.
    *   Pro Thema rechnest du 20 Minuten für `offen`, 10 für `wackelt`, 5 für `sitzt`.
    *   Der Tag vor einer Prüfung gehört nur dieser Prüfung.
    *   Reicht die Zeit nicht für alle Themen, sag das offen und frag, was wegfallen soll.
        Kürze nicht still.
4.  Schreibe `lernplan.md` im Lernordner:

    ```
    # Lernplan bis 2026-12-16

    Lernzeit pro Tag: 40 Minuten. Frei: Sonntag.

    | Datum | Prüfung | Thema | Minuten |
    |---|---|---|---|
    | 2026-11-30 | Wirtschaft | Angebot und Nachfrage | 20 |
    ```

5.  Zeige dem Nutzer die nächsten sieben Tage und frag, ob es so passt.

## Nachführen

Gibt es `lernplan.md` schon, frag vor dem Ersetzen. Nach einer Abfragerunde fragst du
nur dann, ob der Plan angepasst werden soll, wenn sich ein Stand geändert hat.
