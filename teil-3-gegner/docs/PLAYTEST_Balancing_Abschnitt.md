# Abschnitt „Balancing“ (Aufgabe 15.12)

> Diesen Abschnitt in deine bestehende `docs/PLAYTEST.md` **kopieren** (ans Ende) und mit deinen eigenen Beobachtungen ausfüllen.
> Die Aufgabe verlangt einen Playtest mit einer **zweiten Person** (z. B. Banknachbar:in).

## Balancing

**Datum:** [ausfüllen]  
**Getestet mit (zweite Person):** [Name]  
**Spielzeit:** [z. B. 10 Minuten]

### Beobachtungen der zweiten Person

- Zu leicht: [ausfüllen]
- Zu schwer: [ausfüllen]
- Unfair / unklar: [ausfüllen]

### Änderungen (mit Begründung)

| Was war das Problem? | Was habe ich geändert (Wert vorher → nachher)? | Warum? |
|---|---|---|
| [ausfüllen] | [ausfüllen] | [ausfüllen] |
| [ausfüllen] | [ausfüllen] | [ausfüllen] |

### Wo kann man balancen? (Inspector bzw. Skript-Exports)

- **Spawner** (Knoten `EnemySpawner` in `main.tscn`): `start_interval`, `min_interval`, `interval_step`, `max_enemies`, `charger_unlock_score`, `flyer_unlock_score`, `wave_interval`, `wave_start_size`, `max_wave_size`, `min_spawn_distance`
- **Walker** (`walker.tscn`): `speed`, `points`
- **Charger** (`charger.tscn`): `max_health`, `chase_speed`, `detect_range`, `attack_range`, `windup_time`, `dash_speed`, `dash_time`, `stun_time`
- **Flyer** (`flyer.tscn`): `speed`, `patrol_range`, `wave_amplitude`, `wave_frequency`
- **Alle Gegner** (`enemy.gd`): `contact_damage`, `hit_invulnerable_time`
- **Spieler** (`player.tscn`): `invulnerable_time` (Schonzeit nach Treffer)

Schreibe hier nur Änderungen auf, die du wirklich gemacht und getestet hast.
