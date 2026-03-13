extends Node
class_name FactionDiplomacy

enum Relation {
	WAR,
	BAD,
	NEUTRAL,
	GOOD,
	ALLIANCE
}

static var _initialized: bool = false
static var _relations: Dictionary = {}

static func _ensure_defaults() -> void:
	if _initialized:
		return
	_initialized = true

	# Defaults for current project factions.
	set_relation(&"ally", &"ally", Relation.ALLIANCE)
	set_relation(&"raider", &"raider", Relation.ALLIANCE)
	set_relation(&"ally", &"raider", Relation.WAR)

static func set_relation(
	faction_a: StringName,
	faction_b: StringName,
	relation: int,
	bidirectional: bool = true
) -> void:
	_ensure_defaults()
	var safe_relation: int = clampi(relation, Relation.WAR, Relation.ALLIANCE)
	_set_one_way(faction_a, faction_b, safe_relation)
	if bidirectional:
		_set_one_way(faction_b, faction_a, safe_relation)

static func get_relation(faction_a: StringName, faction_b: StringName) -> int:
	_ensure_defaults()
	if faction_a == faction_b:
		return Relation.ALLIANCE

	var row: Dictionary = _relations.get(faction_a, {})
	if row.has(faction_b):
		return int(row[faction_b])
	return Relation.NEUTRAL

static func is_hostile(relation: int) -> bool:
	return relation <= Relation.BAD

static func can_support(relation: int) -> bool:
	return relation >= Relation.GOOD

static func relation_name(relation: int) -> String:
	match clampi(relation, Relation.WAR, Relation.ALLIANCE):
		Relation.WAR:
			return "Guerra"
		Relation.BAD:
			return "Mala"
		Relation.NEUTRAL:
			return "Neutra"
		Relation.GOOD:
			return "Buena"
		Relation.ALLIANCE:
			return "Alianza"
	return "Neutra"

static func _set_one_way(faction_a: StringName, faction_b: StringName, relation: int) -> void:
	var row: Dictionary = _relations.get(faction_a, {})
	row[faction_b] = relation
	_relations[faction_a] = row
