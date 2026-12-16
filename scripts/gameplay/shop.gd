extends RefCounted
class_name TWTShop

var config: TWTShopConfig
var pool: TWTUnitPool
var offers: Array[String] = []
var refresh_count: int = 0

func _init(p_config: TWTShopConfig, p_pool: TWTUnitPool) -> void:
    config = p_config
    pool = p_pool
    offers.resize(maxi(1, config.slot_count))
    for i in range(offers.size()):
        offers[i] = ""

func refresh(economy: TWTPlayerEconomy) -> bool:
    if config == null or pool == null or economy == null:
        return false

    if refresh_count > 0 or not config.initial_refresh_free:
        if not economy.spend_gold(config.refresh_cost):
            return false

    var available := pool.get_available_definitions()
    if available.is_empty():
        return false

    offers.clear()
    for i in range(maxi(1, config.slot_count)):
        var chosen: TWTUnitDefinition = available[randi() % available.size()]
        offers.append(chosen.unit_id)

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
