extends Resource
class_name TWTUnitPool

@export var unit_definitions: Array[TWTUnitDefinition] = []

func get_definition(definition_id: String) -> TWTUnitDefinition:
    for definition in unit_definitions:
        if definition != null and definition.unit_id == definition_id:
            return definition
    return null

func get_available_definitions() -> Array[TWTUnitDefinition]:
    var result: Array[TWTUnitDefinition] = []
    for definition in unit_definitions:
        if definition != null and not definition.unit_id.is_empty():
            result.append(definition)
    return result
