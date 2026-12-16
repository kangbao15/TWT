extends RefCounted
class_name TWTShop

static var _next_instance_id: int = 1

var config: TWTShopConfig
var pool: TWTUnitPool
var offers: Array[String] = []
var refresh_count: int = 0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

func _init(p_config: TWTShopConfig, p_pool: TWTUnitPool) -> void:
    config = p_config
    pool = p_pool

    if config != null:
        offers.resize(maxi(1, config.slot_count))
        offers.fill("")

func set_random_seed(value: int) -> void:
    rng.seed = value

func refresh(economy: TWTPlayerEconomy) -> bool:
    if config == null or pool == null or economy == null:
        return false

    var available := pool.get_available_definitions()
    if available.is_empty():
        return false

    var slot_count := maxi(1, config.slot_count)
    var must_pay := refresh_count > 0 or not config.initial_refresh_free

    if must_pay and not economy.spend_gold(config.refresh_cost):
        return false

    var new_offers: Array[String] = []
    for i in range(slot_count):
        var index := rng.randi_range(0, available.size() - 1)
        new_offers.append(available[index].unit_id)

    offers = new_offers
    refresh_count += 1
    return true

func get_offer(slot: int) -> String:
    if slot < 0 or slot >= offers.size():
        return ""
    return offers[slot]

func clear_offer(slot: int) -> bool:
    if slot < 0 or slot >= offers.size() or offers[slot].is_empty():
        return false

    offers[slot] = ""
    return true

func buy(
    slot: int,
    economy: TWTPlayerEconomy,
    roster: TWTPlayerRoster
) -> bool:
    if config == null or pool == null:
        return false
    if economy == null or roster == null:
        return false
    if slot < 0 or slot >= offers.size():
        return false

    var definition_id := offers[slot]
    if definition_id.is_empty():
        return false

    var definition := pool.get_definition(definition_id)
    if definition == null:
        return false
    if not roster.can_add_unit():
        return false
    if economy.gold < definition.cost:
        return false
    if definition.cost < 0:
        return false

    if not economy.spend_gold(definition.cost):
        return false

    var instance_id := _generate_instance_id(roster.owner_id, roster)

    if not roster.add_unit(instance_id, definition_id):
        economy.grant_gold(definition.cost)
        return false

    offers[slot] = ""
    return true

func sell(
    instance_id: String,
    economy: TWTPlayerEconomy,
    roster: TWTPlayerRoster
) -> bool:
    if pool == null or economy == null or roster == null:
        return false
    if instance_id.is_empty():
        return false

    var definition_id := roster.get_definition_id(instance_id)
    if definition_id.is_empty():
        return false

    var definition := pool.get_definition(definition_id)
    if definition == null:
        return false

    var refund := maxi(0, definition.cost)

    if not roster.remove_unit(instance_id):
        return false

    if refund > 0:
        economy.grant_gold(refund)

    return true

static func _generate_instance_id(
    owner_id: String,
    roster: TWTPlayerRoster
) -> String:
    while true:
        var candidate := "%s_unit_%d" % [owner_id, _next_instance_id]
        _next_instance_id += 1

        if not roster.units.has(candidate):
            return candidate
    return ""