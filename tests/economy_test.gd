extends SceneTree

const Economy = preload("res://scripts/gameplay/player_economy.gd")

func _initialize() -> void:
    var economy = Economy.new(20)

    assert(economy.gold == 20)
    assert(economy.level == 1)
    assert(economy.get_unit_limit() == 1)

    # Gold transactions.
    assert(economy.grant_gold(5))
    assert(economy.gold == 25)
    assert(not economy.grant_gold(0))
    assert(not economy.grant_gold(-5))
    assert(not economy.spend_gold(0))
    assert(not economy.spend_gold(100))
    assert(economy.spend_gold(5))
    assert(economy.gold == 20)

    # Interest and round income.
    assert(economy.get_interest() == 2)
    assert(economy.collect_round_income() == 7)
    assert(economy.gold == 27)

    # Interest cap.
    economy.gold = 1000
    assert(economy.get_interest() == economy.max_interest)

    # XP and level progression.
    economy.gold = 20
    assert(economy.add_xp(1) == 0)
    assert(economy.xp == 1)
    assert(economy.add_xp(1) == 1)
    assert(economy.level == 2)
    assert(economy.get_unit_limit() == 2)
    assert(economy.xp == 0)

    # Buying XP.
    economy.configure(5, 10, 5, 4, 4)
    var old_gold: int = economy.gold
    assert(economy.buy_xp())
    assert(economy.gold == old_gold - 4)
    assert(economy.level == 3)
    assert(economy.xp == 2)

    # Cannot buy XP without enough gold.
    economy.gold = 0
    assert(not economy.buy_xp())
    assert(economy.gold == 0)

    # Reach maximum level.
    economy.level = 8
    economy.xp = 0
    assert(economy.add_xp(70) == 1)
    assert(economy.level == Economy.MAX_LEVEL)
    assert(economy.get_unit_limit() == Economy.MAX_LEVEL)
    assert(economy.xp == 0)
    assert(not economy.buy_xp())

    print("TWT ECONOMY TEST: ALL PASSED")
    quit(0)
