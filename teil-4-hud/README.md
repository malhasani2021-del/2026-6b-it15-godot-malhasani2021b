# Teil 4/8 – Ingame-HUD (Aufgabe 15.13)

Baut auf Teil 3 auf. Neu dazugekommen:

- Anzeigen für Leben, Punkte, Münzen, Highscore, Level, Stufe, Welle und Flip-Energie
- Punkte und Münzen werden beim Einsammeln kurz größer
- beim letzten Leben wird der Balken rot und blinkt
- Meldungen für neue Stufen und Wellen, die wieder ausblenden
- das HUD (`scenes/hud.tscn`, `scripts/hud.gd`) reagiert nur auf Signals von `GameState`

## Starten

Repository als ZIP laden, in Godot 4.3 oder neuer auf **Importieren** gehen und die `project.godot` aus diesem Ordner auswählen. Mit F5 starten.
