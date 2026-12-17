# Teil 5/8 – Menüs: Hauptmenü, Pause, Game Over & Einstellungen (Aufgabe 15.14)

Baut auf Teil 4 auf. Neu dazugekommen:

- **Hauptmenü** mit Spielen, Einstellungen und Beenden. Es ist jetzt die Startszene, und der Titel dreht sich wie beim Schwerkraft-Flip.
- **Pausemenü** mit Esc: Weiter, Neustart, Einstellungen, Hauptmenü. Das Spiel wird mit `get_tree().paused` angehalten.
- **Game-Over- und Sieg-Bildschirm** mit Punkten, Münzen, Highscore und der Meldung „Neuer Highscore!“
- **Einstellungen**: Lautstärke-Regler für den Master-Bus und ein Vollbild-Schalter
- **Speichern**: Der Highscore liegt in `user://savegame.cfg`, die Einstellungen in `user://settings.cfg`. Beides bleibt nach dem Neustart erhalten.
- **Ein gemeinsames Theme** (`assets/game_theme.tres`) mit der Schrift Fredoka für alle Menüs und das HUD
- alle Menüs mit **Tastatur und Maus** bedienbar

## Wichtige Dateien

| Datei | Inhalt |
| :--- | :--- |
| `scenes/main_menu.tscn`, `scripts/main_menu.gd` | Hauptmenü |
| `scenes/pause_menu.tscn`, `scripts/pause_menu.gd` | Pausemenü |
| `scenes/game_over.tscn`, `scripts/game_over.gd` | Game Over und Sieg |
| `scenes/settings_menu.tscn`, `scripts/settings_menu.gd` | Einstellungsmenü |
| `scripts/settings.gd` | Autoload: Einstellungen laden, anwenden, speichern |
| `scripts/game_state.gd` | Pause, Szenenwechsel, Highscore speichern und laden |
| `assets/game_theme.tres` | gemeinsames Theme |

## Starten

Repository als ZIP laden, in Godot 4.3 oder neuer auf **Importieren** gehen und die `project.godot` aus diesem Ordner auswählen. Mit F5 starten.
