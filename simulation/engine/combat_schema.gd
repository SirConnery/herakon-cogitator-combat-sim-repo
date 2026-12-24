extends Object
class_name CombatSchema

# ==============================================================================
# ZERO-COST SIMULATION SCHEMA ENUMS (Compile directly to integer literals)
# ==============================================================================

enum Side { ATTACKER = 0, DEFENDER = 1 }
enum Stat { OFFENCE = 0, DEFENCE = 1, MORALE = 2 }
enum PoolType { GENERIC = 0, OFFENCE = 1, DEFENCE = 2, MORALE = 3 }
enum AbilityBlock { GENERAL = 0, UNIT = 1 }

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
	MATERIEL_COST = 9,
	RETREATED = 10,
	RETURNED = 11,
}

## Flat runtime Side Array layout (Attacker / Defender).
## Indices 0, 1, 2 match Stat.OFFENCE, Stat.DEFENCE, Stat.MORALE directly!
enum S {
	OFFENCE = 0,
	DEFENCE = 1,
	MORALE = 2,
	NAME = 3,
	FACTION_ID = 4,
	UNITS = 5,
	DECK = 6,
	HAND = 7,
	PLAY_AREA = 8,
	UNIT_ABILITIES_UNLOCKED = 9,
	EXTRA_ICONS = 10,
	NEXT_ROUND_EXTRA_ICONS = 11,
	ADD_DMG_INC = 12,
	ADD_DMG_RED = 13,
	NEXT_ROUND_ADD_DMG_INC = 14,
	NEXT_ROUND_ADD_DMG_RED = 15,
	ADD_DMG_ON_SUFFERING = 16,
	MAXIMIZE_CASUALTIES = 17,
	CANNOT_ROUT_MAX_TIER = 18,
	CANNOT_GAIN_DEF_TOKENS = 19,
	ROUT_DESTRUCTION_FX = 20,
	NO_DMG_RETREAT_FX = 21,
	SNAPSHOTS = 22,
	PARENT_STATE = 23,
	NO_ROUT_OR_RETREAT_UNIT = 24,
	NO_ABILITY_DESTROY_UNIT = 25,
	PURGE_THE_WEAK_ACTIVE = 26,
	NO_ROUT_EXACT_TIER = 27,
	ALL_UNITS_NO_ABILITY_DESTROY = 28,
	MAX_DICE_CAP = 29,
	SPEND_DICE_TO_DESTROY_ROUTED_FX = 30,
	REINFORCE_ON_GROUND_DESTROY_FX = 31,
	SKIP_UNIT_ABILITY = 32,
	FORCED_NEXT_CARD_ID = 33,
	REPLACE_CASUALTIES_FX = 34,
	REVIVE_UNIT_ROUTED_FX = 35,
	NEXT_ROUND_TOKENS_ON_DMG_FX = 36,
	SPEND_DIE_REVIVE_ROUTED_FX = 37,
	DESTROY_ENEMY_ON_UNIT_DESTROYED_FX = 38,
	CANNOT_RALLY_OR_REINFORCE = 39,
	MARTYRDOM_FX = 40,
	ASSIGN_DAMAGE_ONE_AT_A_TIME = 41,
	KEEP_OFF_TOKENS_ON_DESTROY_CARD = 42,
	CAN_ASSIGN_DAMAGE_TO_ROUTED = 43,
	RETAIN_DEF_TOKENS_CARD = 44,
	RETAIN_OFF_TOKENS_CARD = 45,
	NO_DMG_ROUT_CARD = 46,
	CANNOT_GAIN_OFF_TOKENS = 47,
	CANNOT_GAIN_OR_SPEND_MORALE = 48,
	BLOCK_NEXT_CARD_GENERAL = 49,
	BLOCK_NEXT_CARD_UNIT = 50,
	COMBAT_BONUS_HP = 51,
	ANY_DAMAGE_DESTROYS = 52,
	RESCUE_DESTROYED_THIS_ROUND = 53,
}

## Flat runtime Match State Array layout.
## Indices 0, 1 match Side.ATTACKER, Side.DEFENDER directly!
enum M {
	ATTACKER = 0,
	DEFENDER = 1,
	CARD_DB = 2,
	IS_GROUND = 3,
	ROUND_INDEX = 4,
	EXTRA_DAMAGE_STEPS = 5,
	ALL_DAMAGE_IMMUNE = 6,
	ATK_NEWLY_ROUTED = 7,
	DEF_NEWLY_ROUTED = 8,
	DELAYED_START = 9,
	DELAYED_END = 10,
	RNG = 11,
	DELAYED_NEXT_ROUND = 12,
	UNITS_DESTROYED_THIS_ROUND = 13,
	IGNORE_OFFENCE_DICE = 14,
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
	TIER = 4,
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

## Flat 7-element delayed effect queue entry layout
enum DelayedItem {
	FX = 0,
	TOKEN_POOLS = 1,
	SIDE = 2,
	SIDE_ID = 3,
	CARD_ID = 4,
	UNITS_VALID = 5,
	ON_EVENT = 6,
}

# ==============================================================================
# HOISTED CONSTANT LOOKUP TABLES (Zero per-call allocations)
# ==============================================================================
const ROLE_NAMES := ["Attacker", "Defender"]
const STAT_BY_POOL := {1: Stat.OFFENCE, 2: Stat.DEFENCE, 3: Stat.MORALE}
const STAT_LABELS := ["Offense", "Defense", "Morale"]
const POOL_LABELS := {1: "Offense", 2: "Defense", 3: "Morale"}
const POOL_LABELS_UK := {1: "Offence", 2: "Defence", 3: "Morale"}
const EXTRA_ICON_LABELS := {1: "Offense ⚔️", 2: "Defense 🛡️", 3: "Morale 🎖️"}
const POOL_ICON_KEYS := {1: "sword_icon", 2: "shield_icon", 3: "medal_icon"}
const DEFAULT_MAX_DICE: int = 8


# ==============================================================================
# LOCK-FREE PER-WORKER RNG HELPERS
# ==============================================================================

static func roll_custom_die_index(rng: RandomNumberGenerator = null) -> int:
	var roll: int = (rng.randi() % 6) if rng != null else (randi() % 6)
	if roll <= 2:
		return 0 # Offence
	elif roll <= 4:
		return 1 # Defence
	return 2     # Morale


static func rand_index(limit: int, rng: RandomNumberGenerator = null) -> int:
	return (rng.randi() % limit) if rng != null else (randi() % limit)


## Fisher-Yates in-place shuffle using a thread-local RandomNumberGenerator (avoids global RNG lock).
static func shuffle_array(arr: Array, rng: RandomNumberGenerator = null) -> void:
	if rng == null:
		arr.shuffle()
		return
	for i in range(arr.size() - 1, 0, -1):
		var j: int = rng.randi() % (i + 1)
		var tmp = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp


static func get_rng(side: Array) -> RandomNumberGenerator:
	var state = side[S.PARENT_STATE]
	if state != null:
		return state[M.RNG]
	return null


# ==============================================================================
# CORE FACTORY HELPERS
# ==============================================================================

## Single authoritative factory for runtime flat-Array units from a FactionRegistry blueprint.
static func create_unit(blueprint: Dictionary) -> Array:
	var max_hp: int = blueprint["health_value"]
	return [
		blueprint["unit_name"],           # U.NAME
		blueprint["tier"],                # U.TIER
		blueprint["unit_type"],           # U.TYPE
		blueprint["is_ship"],             # U.IS_SHIP
		blueprint["combat_value"],        # U.COMBAT
		max_hp,                           # U.MAX_HP
		blueprint["morale_value"],        # U.MORALE
		max_hp,                           # U.HP
		false,                            # U.ROUTED
		blueprint.get("materiel_cost", 0),# U.MATERIEL_COST
		false,                            # U.RETREATED
		false,                            # U.RETURNED
	]


static func create_unit_raw(unit_name: String, unit_type: int, tier: int, combat: int, health: int, morale: int, is_ship: bool, materiel_cost: int = 0) -> Array:
	return [
		unit_name,     # U.NAME
		tier,          # U.TIER
		unit_type,     # U.TYPE
		is_ship,       # U.IS_SHIP
		combat,        # U.COMBAT
		health,        # U.MAX_HP
		morale,        # U.MORALE
		health,        # U.HP
		false,         # U.ROUTED
		materiel_cost, # U.MATERIEL_COST
		false,         # U.RETREATED
		false,         # U.RETURNED
	]


## Single authoritative factory for a flat runtime Side Array (Attacker or Defender).
static func create_side(side_name: String, faction_id: int, units: Array[Array], combat_deck: Array, cards_in_hand: Array) -> Array:
	return [
		0,                    # S.OFFENCE
		0,                    # S.DEFENCE
		0,                    # S.MORALE
		side_name,            # S.NAME
		faction_id,           # S.FACTION_ID
		units,                # S.UNITS
		combat_deck,          # S.DECK
		cards_in_hand,        # S.HAND
		[0, 0, 0],            # S.PLAY_AREA
		[false, false, false],# S.UNIT_ABILITIES_UNLOCKED
		[0, 0, 0],            # S.EXTRA_ICONS
		null,                 # S.NEXT_ROUND_EXTRA_ICONS
		0,                    # S.ADD_DMG_INC
		0,                    # S.ADD_DMG_RED
		0,                    # S.NEXT_ROUND_ADD_DMG_INC
		0,                    # S.NEXT_ROUND_ADD_DMG_RED
		0,                    # S.ADD_DMG_ON_SUFFERING
		false,                # S.MAXIMIZE_CASUALTIES
		-1,                   # S.CANNOT_ROUT_MAX_TIER
		false,                # S.CANNOT_GAIN_DEF_TOKENS
		null,                 # S.ROUT_DESTRUCTION_FX
		null,                 # S.NO_DMG_RETREAT_FX
		null,                 # S.SNAPSHOTS (lazy Dictionary)
		null,                 # S.PARENT_STATE
		null,                 # S.NO_ROUT_OR_RETREAT_UNIT
		null,                 # S.NO_ABILITY_DESTROY_UNIT
		false,                # S.PURGE_THE_WEAK_ACTIVE
		-1,                   # S.NO_ROUT_EXACT_TIER
		false,                # S.ALL_UNITS_NO_ABILITY_DESTROY
		DEFAULT_MAX_DICE,     # S.MAX_DICE_CAP
		null,                 # S.SPEND_DICE_TO_DESTROY_ROUTED_FX ([cost, stat_idx, card_id])
		null,                 # S.REINFORCE_ON_GROUND_DESTROY_FX ([min_destroyed_tier, spawn_count, spawn_tier, card_id])
		false,                # S.SKIP_UNIT_ABILITY
		0,                    # S.FORCED_NEXT_CARD_ID
		null,                 # S.REPLACE_CASUALTIES_FX ([spawn_tier, card_id, triggered])
		null,                 # S.REVIVE_UNIT_ROUTED_FX ([allowed_unit_types, remaining_triggers, card_id])
		null,                 # S.NEXT_ROUND_TOKENS_ON_DMG_FX ([multiplier, token_type, max_cap, card_id, dmg_accumulated])
		null,                 # S.SPEND_DIE_REVIVE_ROUTED_FX ([dice_cost, remaining_triggers, card_id])
		null,                 # S.DESTROY_ENEMY_ON_UNIT_DESTROYED_FX ([allowed_unit_types, remaining_triggers, card_id])
		false,                # S.CANNOT_RALLY_OR_REINFORCE
		null,                 # S.MARTYRDOM_FX ([dice_gain, pool_type, card_id])
		false,                # S.ASSIGN_DAMAGE_ONE_AT_A_TIME
		0,                    # S.KEEP_OFF_TOKENS_ON_DESTROY_CARD (card_id when active)
		false,                # S.CAN_ASSIGN_DAMAGE_TO_ROUTED
		0,                    # S.RETAIN_DEF_TOKENS_CARD (card_id when active)
		0,                    # S.RETAIN_OFF_TOKENS_CARD (card_id when active)
		0,                    # S.NO_DMG_ROUT_CARD (card_id when active)
		false,                # S.CANNOT_GAIN_OFF_TOKENS
		false,                # S.CANNOT_GAIN_OR_SPEND_MORALE (combat-persistent)
		false,                # S.BLOCK_NEXT_CARD_GENERAL (consumed by next revealed card)
		false,                # S.BLOCK_NEXT_CARD_UNIT (consumed by next revealed card)
		0,                    # S.COMBAT_BONUS_HP (combat-persistent +HP, e.g. Truesilver Armour)
		false,                # S.ANY_DAMAGE_DESTROYS (round-scoped, e.g. Grey Knight Deep Strike)
		false,                # S.RESCUE_DESTROYED_THIS_ROUND (round-scoped, e.g. TS Renewal of Death)
	]


## Single authoritative factory for a flat runtime Match State Array.
static func create_match_state(atk_side: Array, def_side: Array, card_db: Dictionary, is_ground: bool, rng: RandomNumberGenerator = null) -> Array:
	return [
		atk_side,  # M.ATTACKER
		def_side,  # M.DEFENDER
		card_db,   # M.CARD_DB
		is_ground, # M.IS_GROUND
		0,         # M.ROUND_INDEX
		0,         # M.EXTRA_DAMAGE_STEPS
		false,     # M.ALL_DAMAGE_IMMUNE
		[],        # M.ATK_NEWLY_ROUTED
		[],        # M.DEF_NEWLY_ROUTED
		[],        # M.DELAYED_START
		[],        # M.DELAYED_END
		rng,       # M.RNG
		[],        # M.DELAYED_NEXT_ROUND
		0,         # M.UNITS_DESTROYED_THIS_ROUND
		false,     # M.IGNORE_OFFENCE_DICE
	]


static func role_name(side_id: int) -> String:
	return ROLE_NAMES[side_id]


static func get_opponent_side(side: Array, side_id: int) -> Array:
	var state = side[S.PARENT_STATE]
	if state == null:
		return []
	return state[1 - side_id]


static func get_snapshots(side: Array) -> Dictionary:
	var snaps = side[S.SNAPSHOTS]
	if snaps == null:
		snaps = {}
		side[S.SNAPSHOTS] = snaps
	return snaps
