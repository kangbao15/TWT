extends SceneTree

const Shop = preload("res://scripts/gameplay/shop.gd")
const ShopConfig = preload("res://data/config/shop_config.gd")
const UnitPool = preload("res://data/units/unit_pool.gd")
const UnitDefinition = preload("res://scripts/core/unit_definition.gd")
const Economy = preload("res://scripts/gameplay/player_economy.gd")
const PlayerRoster = preload("res://scripts/gameplay/player_roster.gd")

func _initialize() -> void:
    var config = ShopConfig.new()
    config.slot_count = 3
    config.refresh_cost = 2
    config.initial_refresh_free = true

    var unit_a = UnitDefinition.new()
    unit_a.unit_id = "wolf_scout"
    unit_a.display_name = "Wolf Scout"
    unit_a.cost = 2

    var unit_b = UnitDefinition.new()
    unit_b.unit_id = "wolf_guard"
    unit_b.display_name = "Wolf Guard"
    unit_b.cost = 3

    var pool = UnitPool.new()
    pool.unit_definitions.append(unit_a)
    pool.unit_definitions.append(unit_b)

    var economy = Economy.new(20)
    var roster = PlayerRoster.new("player_a", 3, 3)
    var shop = Shop.new(config, pool)
    shop.set_random_seed(12345)

    # Initial refresh is free.
    assert(shop.refresh(economy))
    assert(shop.refresh_count == 1)
    assert(economy.gold == 20)

    for i in range(3):
        assert(not shop.get_offer(i).is_empty())

    assert(shop.get_offer(-1).is_empty())
    assert(shop.get_offer(3).is_empty())

    # Invalid purchase must not change anything.
    assert(not shop.buy(-1, economy, roster))
    assert(not shop.buy(3, economy, roster))
    assert(economy.gold == 20)
    assert(roster.get_bench_count() == 0)

    # Buy a valid unit.
    var first_offer = shop.get_offer(0)
    var first_definition = pool.get_definition(first_offer)
    assert(first_definition != null)

    var first_cost = first_definition.cost
    assert(shop.buy(0, economy, roster))
    assert(economy.gold == 20 - first_cost)
    assert(roster.get_bench_count() == 1)
    assert(shop.get_offer(0).is_empty())

    var first_instance = roster.bench[0]
    assert(roster.get_definition_id(first_instance) == first_offer)

    # Cannot buy an already consumed offer.
    var gold_before = economy.gold
    assert(not shop.buy(0, economy, roster))
    assert(economy.gold == gold_before)

    # Sell from bench and receive the unit cost.
    assert(shop.sell(first_instance, economy, roster))
    assert(economy.gold == 20)
    assert(roster.get_bench_count() == 0)
    assert(roster.get_definition_id(first_instance).is_empty())

    # Cannot sell the same unit twice.
    assert(not shop.sell(first_instance, economy, roster))
    assert(economy.gold == 20)

    # Paid refresh.
    assert(shop.refresh(economy))
    assert(shop.refresh_count == 2)
    assert(economy.gold == 18)

    # Buy another unit and deploy it.
    var second_offer = shop.get_offer(1)
    assert(not second_offer.is_empty())
    assert(shop.buy(1, economy, roster))

    var second_instance = roster.bench[0]
    assert(roster.deploy_unit(second_instance, Vector2i(1, 1)))
    assert(roster.get_active_count() == 1)
    assert(roster.get_bench_count() == 0)

    # Sell directly from the board.
    var second_cost = pool.get_definition(second_offer).cost
    gold_before = economy.gold
    assert(shop.sell(second_instance, economy, roster))
    assert(economy.gold == gold_before + second_cost)
    assert(roster.get_active_count() == 0)

    # Insufficient gold must preserve the offer.
    economy.gold = 0
    var preserved_offer = shop.get_offer(2)
    assert(not preserved_offer.is_empty())
    assert(not shop.buy(2, economy, roster))
    assert(economy.gold == 0)
    assert(shop.get_offer(2) == preserved_offer)

    # Full bench must reject purchases without charging.
    economy.gold = 20
    var full_roster = PlayerRoster.new("player_full", 1, 1)
    assert(full_roster.add_unit("existing_unit", "wolf_scout"))
    assert(not full_roster.can_add_unit())

    gold_before = economy.gold
    assert(not shop.buy(2, economy, full_roster))
    assert(economy.gold == gold_before)
    assert(full_roster.get_bench_count() == 1)

    # Empty pool must not charge or destroy existing offers.
    var empty_pool = UnitPool.new()
    var empty_shop = Shop.new(config, empty_pool)
    var empty_economy = Economy.new(20)

    assert(not empty_shop.refresh(empty_economy))
    assert(empty_shop.refresh_count == 0)
    assert(empty_economy.gold == 20)

    # Failed paid refresh must preserve existing offers and gold.
    economy.gold = 0
    var old_offer = shop.get_offer(2)
    assert(not shop.refresh(economy))
    assert(economy.gold == 0)
    assert(shop.get_offer(2) == old_offer)

    print("TWT SHOP TEST: ALL PASSED")
    quit(0)