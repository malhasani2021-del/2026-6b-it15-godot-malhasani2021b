# Teil 1/8 – Game Design Document (Aufgabe 15.10)

Das vollständige Dokument ist [GDD_Gravity_Gus.docx](GDD_Gravity_Gus.docx). Hier steht das Wichtigste daraus zum direkten Lesen.

## Pitch

**Gravity Gus** ist ein 2D-Jump-&-Run, bei dem du per Tastendruck die Schwerkraft umdrehst und an der Decke weiterlaufen kannst. Plattformen: PC (Windows/macOS) und Web-Export, für Spieler:innen ab ca. 10 Jahren.

## Core Loop

![Core Loop](core-loop.png)

## Regeln

- **Leben:** 3 Leben. Sind alle verloren, ist das Spiel vorbei.
- **Sieg:** die Zielflagge des letzten Levels erreichen.
- **Punkte:** für Münzen und besiegte Gegner. Nach einem Leben-Verlust geht es am letzten Checkpoint weiter.
- **Flip:** Die Schwerkraft-Umkehr hat eine kurze Aufladezeit.

## Gegner und Hindernisse

| Name | Verhalten | Umgang |
| :--- | :--- | :--- |
| Walker | läuft hin und her | draufspringen |
| Flyer | fliegt in Wellen | ausweichen |
| Stacheln | am Boden und an der Decke | überspringen oder flippen |
| Abgründe | Lücken im Boden | Sprung timen |

## Level

Wiese (Einstieg) → Höhle (mehr Gegner, erste Flip-Rätsel) → Turm (engere Sprünge, weniger Checkpoints)

## Benutzeroberfläche

![UI-Skizzen](ui-skizzen.png)

## Umfang

| | |
| :--- | :--- |
| **Must** | Bewegung, 1 Level, 2 Gegner, Leben, Game Over, Schwerkraft-Mechanik |
| **Should** | 3 Level, HUD, Menüs, Sound |
| **Could** | Highscore, Zeitlimit |
| **Won't** | Multiplayer, Boss, Level-Editor |
