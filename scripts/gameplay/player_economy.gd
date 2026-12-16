extends RefCounted
class_name TWTPlayerEconomy

const MAX_LEVEL: int = 9

# Configurable balancing values.
var starting_gold: int = 0
var round_income: int = 5
var interest_per_gold: int = 10
var max_interest: int = 5
var xp_purchase_amount: int = 4
var xp_purchase_cost: int = 4

# XP needed to advance from each level.
var xp_thresholds: Array[int] = [
    2, 2, 6, 10, 20, 32, 50, 70
]

var gold: int
var level: int = 1
var xp: int = 0

func _init(initial_gold: int = 0) -> void:
    gold = maxi(0, initial_gold)

func grant_gold(amount: int) -> bool:
    if amount <= 0:
        return false

    gold += amount
    return true

func spend_gold(amount: int) -> bool:
    if amount <= 0 or gold < amount:
        return false

    gold -= amount
    return true

func get_interest() -> int:
    if interest_per_gold <= 0:
        return 0

    return mini(
        maxi(0, max_interest),
        gold / interest_per_gold
    )

func collect_round_income() -> int:
    var income := maxi(0, round_income) + get_interest()
    gold += income
    return income

func get_xp_to_next_level() -> int:
    if level >= MAX_LEVEL:
        return 0

    return xp_thresholds[level - 1]

func add_xp(amount: int) -> int:
    if amount <= 0 or level >= MAX_LEVEL:
        return 0

    xp += amount
    var levels_gained := 0

    while level < MAX_LEVEL:
        var required := get_xp_to_next_level()

        if xp < required:
            break

        xp -= required
        level += 1
        levels_gained += 1

    if level >= MAX_LEVEL:
        xp = 0

    return levels_gained

func buy_xp() -> bool:
    if level >= MAX_LEVEL:
        return false

    if not spend_gold(xp_purchase_cost):
        return false

    add_xp(xp_purchase_amount)
    return true

func get_unit_limit() -> int:
    return level

func configure(
    p_round_income: int,
    p_interest_per_gold: int,
    p_max_interest: int,
    p_xp_purchase_amount: int,
    p_xp_purchase_cost: int
) -> void:
    round_income = maxi(0, p_round_income)
    interest_per_gold = maxi(1, p_interest_per_gold)
    max_interest = maxi(0, p_max_interest)
    xp_purchase_amount = maxi(1, p_xp_purchase_amount)
    xp_purchase_cost = maxi(1, p_xp_purchase_cost)