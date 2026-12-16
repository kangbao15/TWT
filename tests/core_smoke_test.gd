extends SceneTree

const MatchState = preload("res://scripts/core/match_state.gd")
const HexBoard = preload("res://scripts/core/hex_board.gd")

func _initialize() -> void:
    var state = MatchState.new()

    assert(state.phase == MatchState.Phase.WAITING)
    assert(state.start_match(["player_a", "player_b"]))
    assert(state.phase == MatchState.Phase.PREPARATION)
    assert(state.player_health["player_a"] == 100)
    assert(state.begin_combat())
    assert(not state.begin_combat())
    assert(state.finish_round("player_a"))
    assert(state.last_round_winner == "player_a")
    assert(state.begin_next_round())
    assert(state.round_number == 1)

    var board = HexBoard.new(7, 4)

    assert(board.is_valid_cell(Vector2i(0, 0)))
    assert(board.is_valid_cell(Vector2i(6, 3)))
    assert(not board.is_valid_cell(Vector2i(7, 3)))
    assert(board.place_unit("unit_alpha", Vector2i(2, 1)))
    assert(not board.place_unit("unit_beta", Vector2i(2, 1)))
    assert(not board.place_unit("unit_alpha", Vector2i(3, 1)))
    assert(board.move_unit(Vector2i(2, 1), Vector2i(3, 1)))
    assert(board.get_unit_at(Vector2i(3, 1)) == "unit_alpha")
    assert(board.remove_unit(Vector2i(3, 1)) == "unit_alpha")
    assert(board.occupied.is_empty())

    print("TWT CORE TEST: ALL PASSED")
    quit(0)