extends RefCounted

enum Phase {
    WAITING,
    PREPARATION,
    COMBAT,
    ROUND_RESULT,
    MATCH_OVER
}

var phase: Phase = Phase.WAITING
var round_number: int = 0
var player_ids: Array[String] = []
var player_health: Dictionary = {}
var last_round_winner: String = ""

func start_match(ids: Array[String]) -> bool:
    if phase != Phase.WAITING or ids.size() < 2:
        return false

    player_ids = ids.duplicate()
    player_health.clear()

    for player_id in player_ids:
        if player_id.is_empty() or player_health.has(player_id):
            player_ids.clear()
            player_health.clear()
            return false
        player_health[player_id] = 100

    round_number = 0
    phase = Phase.PREPARATION
    return true

func begin_combat() -> bool:
    if phase != Phase.PREPARATION:
        return false

    phase = Phase.COMBAT
    return true

func finish_round(winner_id: String = "") -> bool:
    if phase != Phase.COMBAT:
        return false
    if not winner_id.is_empty() and not player_health.has(winner_id):
        return false

    last_round_winner = winner_id
    phase = Phase.ROUND_RESULT
    return true

func begin_next_round() -> bool:
    if phase != Phase.ROUND_RESULT:
        return false

    round_number += 1
    phase = Phase.PREPARATION
    return true

func end_match() -> void:
    phase = Phase.MATCH_OVER