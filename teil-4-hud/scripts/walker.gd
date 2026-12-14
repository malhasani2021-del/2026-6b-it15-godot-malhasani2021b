extends Enemy
## Typ 1 "Walker" (Patrouille): läuft hin und her, dreht an Wänden und Kanten um.
## Kein eigener Zustandsautomat; besiegbar durch Draufspringen.


func _update_behavior(_delta: float) -> void:
	_patrol(speed)
