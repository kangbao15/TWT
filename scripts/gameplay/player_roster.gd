extends RefCounted
class_name TWTPlayerRoster

const HexBoard = preload("res://scripts/core/hex_board.gd")

var owner_id: String
var active_limit: int
var bench_capacity: int
var bench: Array[String] = []
var units: Dictionary = {}
var board

func _init(
    p_owner_id: String,
    p_active_limit: int,
    p_bench_capacity: int = 9,
    board_width: int = 7,
    board_height: int = 4
) -> void:
    owner_id = p_owner_id
    active_limit = maxi(1, p_active_limit)
    bench_capacity = maxi(1, p_bench_capacity)
    board = HexBoard.new(board_width, board_height)

func can_add_unit() -> bool:
    return bench.size() < bench_capacity

func add_unit(instance_id: String, definition_id: String) -> bool:
    if owner_id.is_empty() or instance_id.is_empty() or definition_id.is_empty():
        return false
    if units.has(instance_id):
        return false
    if bench.size() >= bench_capacity:
        return false

    units[instance_id] = definition_id
    bench.append(instance_id)
    return true

func deploy_unit(instance_id: String, cell: Vector2i) -> bool:
    if not bench.has(instance_id):
        return false
    if board.occupied.size() >= active_limit:
        return false
    if not board.place_unit(instance_id, cell):
        return false

    bench.erase(instance_id)
    return true

func recall_unit(cell: Vector2i) -> bool:
    var instance_id: String = board.get_unit_at(cell)
    if instance_id.is_empty() or bench.size() >= bench_capacity:
        return false

    board.remove_unit(cell)
    bench.append(instance_id)
    return true

func move_unit(from_cell: Vector2i, to_cell: Vector2i) -> bool:
    return board.move_unit(from_cell, to_cell)

func remove_unit(instance_id: String) -> bool:
    if not units.has(instance_id):
        return false

    if bench.has(instance_id):
        bench.erase(instance_id)
    else:
        var found_cell := Vector2i(-1, -1)
        for cell in board.occupied:
            if board.occupied[cell] == instance_id:
                found_cell = cell
                break

        if found_cell.x < 0:
            return false

        board.remove_unit(found_cell)

    units.erase(instance_id)
    return true

func get_definition_id(instance_id: String) -> String:
    return str(units.get(instance_id, ""))

func get_active_count() -> int:
    return board.occupied.size()

func get_bench_count() -> int:
    return bench.size()