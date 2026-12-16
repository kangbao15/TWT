extends RefCounted

var width: int
var height: int
var occupied: Dictionary = {}

func _init(board_width: int = 7, board_height: int = 4) -> void:
    width = maxi(1, board_width)
    height = maxi(1, board_height)

func is_valid_cell(cell: Vector2i) -> bool:
    return (
        cell.x >= 0 and cell.x < width
        and cell.y >= 0 and cell.y < height
    )

func get_neighbors(cell: Vector2i) -> Array[Vector2i]:
    var result: Array[Vector2i] = []
    if not is_valid_cell(cell):
        return result

    var directions: Array[Vector2i] = [
        Vector2i(1, 0),
        Vector2i(-1, 0),
        Vector2i(0, 1),
        Vector2i(0, -1),
        Vector2i(1, -1),
        Vector2i(-1, 1)
    ]

    for direction in directions:
        var neighbor: Vector2i = cell + direction
        if is_valid_cell(neighbor):
            result.append(neighbor)

    return result

func is_occupied(cell: Vector2i) -> bool:
    return occupied.has(cell)

func place_unit(unit_id: String, cell: Vector2i) -> bool:
    if unit_id.is_empty() or not is_valid_cell(cell):
        return false
    if occupied.has(cell) or occupied.values().has(unit_id):
        return false

    occupied[cell] = unit_id
    return true

func remove_unit(cell: Vector2i) -> String:
    if not occupied.has(cell):
        return ""

    var unit_id: String = occupied[cell]
    occupied.erase(cell)
    return unit_id

func move_unit(from_cell: Vector2i, to_cell: Vector2i) -> bool:
    if not is_valid_cell(from_cell) or not is_valid_cell(to_cell):
        return false
    if not occupied.has(from_cell) or occupied.has(to_cell):
        return false

    occupied[to_cell] = occupied[from_cell]
    occupied.erase(from_cell)
    return true

func get_unit_at(cell: Vector2i) -> String:
    return str(occupied.get(cell, ""))