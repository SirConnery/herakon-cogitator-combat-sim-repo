extends Object
class_name CombatSchema

# ==============================================================================
# ZERO-COST SIMULATION SCHEMA ENUMS (Compile directly to integer literals)
# ==============================================================================

enum Side { ATTACKER, DEFENDER }
enum Stat { OFFENCE, DEFENCE, MORALE }
enum PoolType { GENERIC, OFFENCE, DEFENCE, MORALE }
enum AbilityBlock { GENERAL, UNIT }

## Flat runtime unit Array layout (lock-free, no ObjectDB mutex across WorkerThreadPool)
enum U {
	NAME = 0,
	TIER = 1,
	TYPE = 2,
	IS_SHIP = 3,
	COMBAT = 4,
	MAX_HP = 5,
	MORALE = 6,
	HP = 7,
	ROUTED = 8,
}

## Flattened CardEffect Array layout (built in SimController._flatten_single_effect)
enum Fx {
	TYPE = 0,
	TARGET = 1,
	VALUE = 2,
	POOL = 3,
	ABILITY_BLOCK = 4,
	REQ_UNIT_TYPES = 5,
	MAX_SPEND = 6,
	CONDITION = 7,
	DESTRUCTION_MODE = 8,
	GAIN_TOKEN_TYPE = 9,
	ELSE_CHOICES = 10,
	MAX_VALUE = 11,
	GAIN_PER_UNIT_TYPE = 12,
	GAIN_DICE_TYPE = 13,
	SPECIFIC_UNIT_TIER = 14,
}

## Flattened CardData Array layout (built in SimController._flatten_card_database)
enum CardField {
	OFFENCE = 0,
	DEFENCE = 1,
	MORALE = 2,
	EFFECTS = 3,
}

## Flat 4-element combat token scratchpad layout
enum TokenSlot {
	ATK_OFF = 0,
	ATK_DEF = 1,
	DEF_OFF = 2,
	DEF_DEF = 3,
}

## Flat 6-element damage step calculation context layout
enum DmgCtx {
	ATK_OFF = 0,
	ATK_DEF = 1,
	DEF_OFF = 2,
	DEF_DEF = 3,
	DMG_TO_DEF = 4,
	DMG_TO_ATK = 5,
}

## Flat 3-element icon vector layout (card_icons / extra_icons)
enum IconSlot {
	OFFENCE = 0,
	DEFENCE = 1,
	MORALE = 2,
}


# ==============================================================================
# CORE FACTORY & PRIMITIVE HELPERS
# ==============================================================================

static func roll_custom_die_index() -> int:
	var roll: int = randi() % 6
	if roll <= 2:
		return 0 # Offence
	elif roll <= 4:
		return 1 # Defence
	return 2     # Morale


## Single authoritative factory for runtime flat-Array units from a FactionRegistry blueprint.
static func create_unit(blueprint: Dictionary) -> Array:
	var max_hp: int = blueprint["health_value"]
	return [
		blueprint["unit_name"],    # U.NAME
		blueprint["tier"],         # U.TIER
		blueprint["unit_type"],    # U.TYPE
		blueprint["is_ship"],      # U.IS_SHIP
		blueprint["combat_value"], # U.COMBAT
		max_hp,                    # U.MAX_HP
		blueprint["morale_value"], # U.MORALE
		max_hp,                    # U.HP
		false,                     # U.ROUTED
	]


## Direct flat-Array unit constructor when raw stats are supplied explicitly.
static func create_unit_raw(unit_name: String, unit_type: int, tier: int, combat: int, health: int, morale: int, is_ship: bool) -> Array:
	return [
		unit_name, # U.NAME
		tier,      # U.TIER
		unit_type, # U.TYPE
		is_ship,   # U.IS_SHIP
		combat,    # U.COMBAT
		health,    # U.MAX_HP
		morale,    # U.MORALE
		health,    # U.HP
		false,     # U.ROUTED
	]


static func get_opponent_side_key(role: String) -> int:
	return Side.DEFENDER if role == "Attacker" else Side.ATTACKER


static func get_opponent_role(role: String) -> String:
	return "Defender" if role == "Attacker" else "Attacker"


static func get_opponent_side(side: Dictionary, role: String) -> Dictionary:
	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty():
		return {}
	return parent_state.get(Side.DEFENDER if role == "Attacker" else Side.ATTACKER, {})
