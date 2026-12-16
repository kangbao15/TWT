extends SceneTree

const PlayerRoster = preload("res://scripts/gameplay/player_roster.gd")

func _initialize() -> void:
    var player_a = PlayerRoster.new("player_a", 2, 3)
    var player_b = PlayerRoster.new("player_b", 2, 3)

    # Add units to the bench.
    assert(player_a.add_unit("a_001", "unit_alpha"))
    assert(player_a.add_unit("a_002", "unit_beta"))
    assert(player_a.get_bench_count() == 2)

    # Reject duplicate instances and full bench.
    assert(not player_a.add_unit("a_001", "unit_alpha"))
    assert(player_a.add_unit("a_003", "unit_gamma"))
    assert(not player_a.add_unit("a_004", "unit_delta"))

    # Deploy units to the owner's board.
    assert(player_a.deploy_unit("a_001", Vector2i(1, 1)))
    assert(player_a.deploy_unit("a_002", Vector2i(2, 1)))
    assert(player_a.get_active_count() == 2)
    assert(player_a.get_bench_count() == 1)

    # Active unit limit must be enforced.
    assert(not player_a.deploy_unit("a_003", Vector2i(3, 1)))

    # Another player can use the same board coordinates.
    assert(player_b.add_unit("b_001", "unit_alpha"))
    assert(player_b.deploy_unit("b_001", Vector2i(1, 1)))
    assert(player_b.board.get_unit_at(Vector2i(1, 1)) == "b_001")
    assert(player_a.board.get_unit_at(Vector2i(1, 1)) == "a_001")

    # Move and recall.
    assert(player_a.move_unit(Vector2i(1, 1), Vector2i(3, 1)))
    assert(player_a.board.get_unit_at(Vector2i(3, 1)) == "a_001")
    assert(player_a.recall_unit(Vector2i(3, 1)))
    assert(player_a.get_bench_count() == 2)

    # Remove from bench.
    assert(player_a.remove_unit("a_003"))
    assert(player_a.get_definition_id("a_003").is_empty())

    print("TWT ROSTER TEST: ALL PASSED")
    quit(0)