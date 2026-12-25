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
	ROUND_HP_CAP = 54,
	RETREAT_DESTROYED_IN_DAMAGE_STEP = 55,
	UNITS_RETREATED_THIS_ROUND = 56,
	TOOK_DAMAGE_THIS_ROUND = 57,
	FORCED_FIRST_TARGET_UNIT = 58,
	FORCED_FIRST_TARGET_LOSE_EXCESS = 59,
	CAN_PEEK_OPP_FACEDOWN = 60,
	NO_ROUT_UNIT_BLOCKS_RETREAT = 61,
	START_OF_DAMAGE_STEP_DEF_PER_MORALE_CARD = 62,
	MATERIEL_REFUND_MINUS_ONE = 63,
	MATERIEL_REFUNDED = 64,
	UNITS_DESTROYED_THIS_ROUND = 65,
	ROUND_DESTROYED_MATERIEL = 66,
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
	IS_ROLLOUT = 15,
	ATK_AI_WORLDS = 16,
	DEF_AI_WORLDS = 17,
	AI_SCRATCH_RNGS = 18,
	ACTIVE_RESOLVE_CTX = 19,
	ROUND_PRE_TOKENS = 20,
	GAME_STAGE = 21,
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

## Reusable per-worker rollout scratch buffer layout (eliminates per-rollout Array allocations)
enum ScratchSlot {
	STATE = 0,
	ATK_SIDE = 1,
	DEF_SIDE = 2,
	ATK_UNITS = 3,
	DEF_UNITS = 4,
	ATK_HAND = 5,
	ATK_DECK = 6,
	DEF_HAND = 7,
	DEF_DECK = 8,
	ATK_PLAY = 9,
	DEF_PLAY = 10,
	ATK_UNLOCK = 11,
	DEF_UNLOCK = 12,
	ATK_EXTRA = 13,
	DEF_EXTRA = 14,
	ATK_NEWLY_ROUTED = 15,
	DEF_NEWLY_ROUTED = 16,
	DELAYED_START = 17,
	DELAYED_END = 18,
	DELAYED_NEXT = 19,
	UNIT_POOL = 20,
	TOKEN_POOLS = 21,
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


static func rand_seed(rng: RandomNumberGenerator = null) -> int:
	return rng.randi() if rng != null else randi()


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
		0,                    # S.ROUND_HP_CAP (round-scoped non-destructive HP cap, e.g. Tau Supremacy)
		0,                    # S.RETREAT_DESTROYED_IN_DAMAGE_STEP (0=off, >0=remaining count e.g. DE Raider Tactics, -1=unlimited e.g. Tau Fire & Movement)
		false,                # S.UNITS_RETREATED_THIS_ROUND (round-scoped, e.g. Tau Feigned Retreat)
		false,                # S.TOOK_DAMAGE_THIS_ROUND (round-scoped, e.g. Necron Monolith Phalanx)
		null,                 # S.FORCED_FIRST_TARGET_UNIT (round-scoped unit ref, e.g. Tau Mont'ka / IG Armoured Spearhead)
		false,                # S.FORCED_FIRST_TARGET_LOSE_EXCESS (round-scoped, true for Tau Mont'ka)
		false,                # S.CAN_PEEK_OPP_FACEDOWN (round-scoped attacker peek flag, e.g. AdMech Sicarian Infiltrators)
		false,                # S.NO_ROUT_UNIT_BLOCKS_RETREAT (round-scoped; true for Stand Your Ground, false for Defend Our Honour)
		0,                    # S.START_OF_DAMAGE_STEP_DEF_PER_MORALE_CARD (round-scoped card_id for GSC Beauty of the Patriarch)
		false,                # S.MATERIEL_REFUND_MINUS_ONE (combat-persistent, Votann Return to Ancestors)
		0,                    # S.MATERIEL_REFUNDED (combat-persistent materiel refund counter)
		0,                    # S.UNITS_DESTROYED_THIS_ROUND (round-scoped friendly casualties count)
		0,                    # S.ROUND_DESTROYED_MATERIEL (round-scoped unrescued destroyed materiel for retroactive Renewal of Death)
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
		false,     # M.IS_ROLLOUT
		0,         # M.ATK_AI_WORLDS
		0,         # M.DEF_AI_WORLDS
		null,      # M.AI_SCRATCH_RNGS
		null,      # M.ACTIVE_RESOLVE_CTX
		null,      # M.ROUND_PRE_TOKENS
		1,         # M.GAME_STAGE (0=EARLY, 1=MID, 2=LATE)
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


## Fast flat-array deep clone of a runtime Side Array for forward-simulation rollouts.
## Remaps unit-reference slots onto cloned unit entries and clears PARENT_STATE (wired by clone_state).
static func clone_side(side: Array) -> Array:
	var cloned: Array = side.duplicate()
	var orig_units: Array = side[S.UNITS]
	var cloned_units: Array[Array] = []
	var unit_count: int = orig_units.size()
	cloned_units.resize(unit_count)

	var no_rout_orig = side[S.NO_ROUT_OR_RETREAT_UNIT]
	var no_destroy_orig = side[S.NO_ABILITY_DESTROY_UNIT]
	var forced_first_orig = side[S.FORCED_FIRST_TARGET_UNIT]
	var no_rout_clone = null
	var no_destroy_clone = null
	var forced_first_clone = null

	for i in range(unit_count):
		var u: Array = orig_units[i]
		if u[U.HP] <= 0 and (no_rout_orig == null or not is_same(u, no_rout_orig)) and (no_destroy_orig == null or not is_same(u, no_destroy_orig)) and (forced_first_orig == null or not is_same(u, forced_first_orig)):
			cloned_units[i] = u
		else:
			var u_clone: Array = u.duplicate()
			cloned_units[i] = u_clone
			if no_rout_orig != null and is_same(u, no_rout_orig):
				no_rout_clone = u_clone
			if no_destroy_orig != null and is_same(u, no_destroy_orig):
				no_destroy_clone = u_clone
			if forced_first_orig != null and is_same(u, forced_first_orig):
				forced_first_clone = u_clone

	cloned[S.UNITS] = cloned_units
	cloned[S.DECK] = side[S.DECK].duplicate()
	cloned[S.HAND] = side[S.HAND].duplicate()
	cloned[S.PLAY_AREA] = side[S.PLAY_AREA].duplicate()
	cloned[S.UNIT_ABILITIES_UNLOCKED] = side[S.UNIT_ABILITIES_UNLOCKED].duplicate()
	cloned[S.EXTRA_ICONS] = side[S.EXTRA_ICONS].duplicate()
	if side[S.NEXT_ROUND_EXTRA_ICONS] != null:
		cloned[S.NEXT_ROUND_EXTRA_ICONS] = side[S.NEXT_ROUND_EXTRA_ICONS].duplicate()
	if side[S.ROUT_DESTRUCTION_FX] != null:
		cloned[S.ROUT_DESTRUCTION_FX] = side[S.ROUT_DESTRUCTION_FX].duplicate()
	if side[S.NO_DMG_RETREAT_FX] != null:
		cloned[S.NO_DMG_RETREAT_FX] = side[S.NO_DMG_RETREAT_FX].duplicate()
	if side[S.SNAPSHOTS] != null:
		cloned[S.SNAPSHOTS] = side[S.SNAPSHOTS].duplicate(true)
	cloned[S.PARENT_STATE] = null
	cloned[S.NO_ROUT_OR_RETREAT_UNIT] = no_rout_clone
	cloned[S.NO_ABILITY_DESTROY_UNIT] = no_destroy_clone
	cloned[S.FORCED_FIRST_TARGET_UNIT] = forced_first_clone
	if side[S.SPEND_DICE_TO_DESTROY_ROUTED_FX] != null:
		cloned[S.SPEND_DICE_TO_DESTROY_ROUTED_FX] = side[S.SPEND_DICE_TO_DESTROY_ROUTED_FX].duplicate()
	if side[S.REINFORCE_ON_GROUND_DESTROY_FX] != null:
		cloned[S.REINFORCE_ON_GROUND_DESTROY_FX] = side[S.REINFORCE_ON_GROUND_DESTROY_FX].duplicate()
	if side[S.REPLACE_CASUALTIES_FX] != null:
		cloned[S.REPLACE_CASUALTIES_FX] = side[S.REPLACE_CASUALTIES_FX].duplicate()
	if side[S.REVIVE_UNIT_ROUTED_FX] != null:
		cloned[S.REVIVE_UNIT_ROUTED_FX] = side[S.REVIVE_UNIT_ROUTED_FX].duplicate()
	if side[S.NEXT_ROUND_TOKENS_ON_DMG_FX] != null:
		cloned[S.NEXT_ROUND_TOKENS_ON_DMG_FX] = side[S.NEXT_ROUND_TOKENS_ON_DMG_FX].duplicate()
	if side[S.SPEND_DIE_REVIVE_ROUTED_FX] != null:
		cloned[S.SPEND_DIE_REVIVE_ROUTED_FX] = side[S.SPEND_DIE_REVIVE_ROUTED_FX].duplicate()
	if side[S.DESTROY_ENEMY_ON_UNIT_DESTROYED_FX] != null:
		cloned[S.DESTROY_ENEMY_ON_UNIT_DESTROYED_FX] = side[S.DESTROY_ENEMY_ON_UNIT_DESTROYED_FX].duplicate()
	if side[S.MARTYRDOM_FX] != null:
		cloned[S.MARTYRDOM_FX] = side[S.MARTYRDOM_FX].duplicate()
	return cloned


static func _clone_delayed_queue(orig_queue: Array, cloned_state: Array, rollout_token_pools: Array) -> Array:
	if orig_queue.is_empty():
		return []
	var empty_cb := Callable()
	var cloned_queue: Array = []
	cloned_queue.resize(orig_queue.size())
	for i in range(orig_queue.size()):
		var item: Array = orig_queue[i]
		var s_id: int = item[DelayedItem.SIDE_ID]
		cloned_queue[i] = [
			item[DelayedItem.FX],
			rollout_token_pools,
			cloned_state[s_id],
			s_id,
			item[DelayedItem.CARD_ID],
			item[DelayedItem.UNITS_VALID],
			empty_cb,
		]
	return cloned_queue


## Fast flat-array deep clone of a live Match State for silent AI rollouts.
## Shares read-only CARD_DB, isolates all mutable arrays, and strips on_event logging.
static func clone_state(state: Array, rollout_rng: RandomNumberGenerator, rollout_token_pools: Array) -> Array:
	var cloned_atk: Array = clone_side(state[M.ATTACKER])
	var cloned_def: Array = clone_side(state[M.DEFENDER])
	var cloned_state: Array = [
		cloned_atk,                        # M.ATTACKER
		cloned_def,                        # M.DEFENDER
		state[M.CARD_DB],                  # M.CARD_DB (read-only shared)
		state[M.IS_GROUND],                # M.IS_GROUND
		state[M.ROUND_INDEX],              # M.ROUND_INDEX
		state[M.EXTRA_DAMAGE_STEPS],       # M.EXTRA_DAMAGE_STEPS
		state[M.ALL_DAMAGE_IMMUNE],        # M.ALL_DAMAGE_IMMUNE
		[],                                # M.ATK_NEWLY_ROUTED
		[],                                # M.DEF_NEWLY_ROUTED
		[],                                # M.DELAYED_START (filled below)
		[],                                # M.DELAYED_END (filled below)
		rollout_rng,                       # M.RNG
		[],                                # M.DELAYED_NEXT_ROUND (filled below)
		state[M.UNITS_DESTROYED_THIS_ROUND], # M.UNITS_DESTROYED_THIS_ROUND
		state[M.IGNORE_OFFENCE_DICE],      # M.IGNORE_OFFENCE_DICE
		true,                              # M.IS_ROLLOUT (prevents recursive Tier 3)
		0,                                 # M.ATK_AI_WORLDS
		0,                                 # M.DEF_AI_WORLDS
		null,                              # M.AI_SCRATCH_RNGS
		null,                              # M.ACTIVE_RESOLVE_CTX
		state[M.ROUND_PRE_TOKENS],         # M.ROUND_PRE_TOKENS (read-only 4-int snapshot)
		state[M.GAME_STAGE],               # M.GAME_STAGE
	]
	cloned_atk[S.PARENT_STATE] = cloned_state
	cloned_def[S.PARENT_STATE] = cloned_state
	cloned_state[M.DELAYED_START] = _clone_delayed_queue(state[M.DELAYED_START], cloned_state, rollout_token_pools)
	cloned_state[M.DELAYED_END] = _clone_delayed_queue(state[M.DELAYED_END], cloned_state, rollout_token_pools)
	cloned_state[M.DELAYED_NEXT_ROUND] = _clone_delayed_queue(state[M.DELAYED_NEXT_ROUND], cloned_state, rollout_token_pools)
	return cloned_state


## Ultra-fast round-start Side clone for Tier 1 card selection.
## Relies on _prepare_round() having already reset round-scoped FX/snapshot slots to null,
## skips duplicating already-dead units (immutable once HP <= 0), and accepts pre-sampled hand/deck directly.
static func clone_side_round_start(side: Array, hand_override: Array, deck_override: Array) -> Array:
	var cloned: Array = side.duplicate()
	var orig_units: Array = side[S.UNITS]
	var unit_count: int = orig_units.size()
	var cloned_units: Array[Array] = []
	cloned_units.resize(unit_count)

	for i in range(unit_count):
		var u: Array = orig_units[i]
		cloned_units[i] = u.duplicate() if u[U.HP] > 0 else u

	cloned[S.UNITS] = cloned_units
	cloned[S.DECK] = deck_override
	cloned[S.HAND] = hand_override
	cloned[S.PLAY_AREA] = side[S.PLAY_AREA].duplicate()
	cloned[S.UNIT_ABILITIES_UNLOCKED] = side[S.UNIT_ABILITIES_UNLOCKED].duplicate()
	cloned[S.EXTRA_ICONS] = side[S.EXTRA_ICONS].duplicate()
	cloned[S.PARENT_STATE] = null
	return cloned


## Ultra-fast round-start Match State clone for Tier 1 card selection.
## Skips empty DELAYED_START/DELAYED_END queues and redundant hand/deck duplication.
static func clone_state_round_start(state: Array, rollout_rng: RandomNumberGenerator, rollout_token_pools: Array, atk_hand: Array, atk_deck: Array, def_hand: Array, def_deck: Array) -> Array:
	var cloned_atk: Array = clone_side_round_start(state[M.ATTACKER], atk_hand, atk_deck)
	var cloned_def: Array = clone_side_round_start(state[M.DEFENDER], def_hand, def_deck)
	var cloned_state: Array = [
		cloned_atk,                          # M.ATTACKER
		cloned_def,                          # M.DEFENDER
		state[M.CARD_DB],                    # M.CARD_DB (read-only shared)
		state[M.IS_GROUND],                  # M.IS_GROUND
		state[M.ROUND_INDEX],                # M.ROUND_INDEX
		0,                                   # M.EXTRA_DAMAGE_STEPS
		false,                               # M.ALL_DAMAGE_IMMUNE
		[],                                  # M.ATK_NEWLY_ROUTED
		[],                                  # M.DEF_NEWLY_ROUTED
		[],                                  # M.DELAYED_START
		[],                                  # M.DELAYED_END
		rollout_rng,                         # M.RNG
		[],                                  # M.DELAYED_NEXT_ROUND (filled below if non-empty)
		0,                                   # M.UNITS_DESTROYED_THIS_ROUND
		false,                               # M.IGNORE_OFFENCE_DICE
		true,                                # M.IS_ROLLOUT (prevents recursive Tier 3)
		0,                                   # M.ATK_AI_WORLDS
		0,                                   # M.DEF_AI_WORLDS
		null,                                # M.AI_SCRATCH_RNGS
		null,                                # M.ACTIVE_RESOLVE_CTX
		null,                                # M.ROUND_PRE_TOKENS
		state[M.GAME_STAGE],                 # M.GAME_STAGE
	]
	cloned_atk[S.PARENT_STATE] = cloned_state
	cloned_def[S.PARENT_STATE] = cloned_state
	var orig_next: Array = state[M.DELAYED_NEXT_ROUND]
	if not orig_next.is_empty():
		cloned_state[M.DELAYED_NEXT_ROUND] = _clone_delayed_queue(orig_next, cloned_state, rollout_token_pools)
	return cloned_state


## Allocates one reusable per-worker rollout scratch bundle (zero per-rollout Array allocations).
static func create_rollout_scratch() -> Array:
	var atk_units: Array[Array] = []
	var def_units: Array[Array] = []
	var atk_hand: Array = []
	var atk_deck: Array = []
	var def_hand: Array = []
	var def_deck: Array = []
	var atk_play: Array = [0, 0, 0]
	var def_play: Array = [0, 0, 0]
	var atk_unlock: Array = [false, false, false]
	var def_unlock: Array = [false, false, false]
	var atk_extra: Array = [0, 0, 0]
	var def_extra: Array = [0, 0, 0]
	var atk_side: Array = create_side("", 0, atk_units, atk_deck, atk_hand)
	var def_side: Array = create_side("", 0, def_units, def_deck, def_hand)
	var atk_newly_routed: Array[Array] = []
	var def_newly_routed: Array[Array] = []
	var delayed_start: Array = []
	var delayed_end: Array = []
	var delayed_next: Array = []
	var unit_pool: Array[Array] = []
	unit_pool.resize(16)
	for i in range(16):
		unit_pool[i] = create_unit_raw("", 0, 0, 0, 0, 0, false, 0)
	var token_pools: Array = [0, 0, 0, 0]
	var dst_state: Array = create_match_state(atk_side, def_side, {}, true, null)
	return [
		dst_state,        # ScratchSlot.STATE
		atk_side,         # ScratchSlot.ATK_SIDE
		def_side,         # ScratchSlot.DEF_SIDE
		atk_units,        # ScratchSlot.ATK_UNITS
		def_units,        # ScratchSlot.DEF_UNITS
		atk_hand,         # ScratchSlot.ATK_HAND
		atk_deck,         # ScratchSlot.ATK_DECK
		def_hand,         # ScratchSlot.DEF_HAND
		def_deck,         # ScratchSlot.DEF_DECK
		atk_play,         # ScratchSlot.ATK_PLAY
		def_play,         # ScratchSlot.DEF_PLAY
		atk_unlock,       # ScratchSlot.ATK_UNLOCK
		def_unlock,       # ScratchSlot.DEF_UNLOCK
		atk_extra,        # ScratchSlot.ATK_EXTRA
		def_extra,        # ScratchSlot.DEF_EXTRA
		atk_newly_routed, # ScratchSlot.ATK_NEWLY_ROUTED
		def_newly_routed, # ScratchSlot.DEF_NEWLY_ROUTED
		delayed_start,    # ScratchSlot.DELAYED_START
		delayed_end,      # ScratchSlot.DELAYED_END
		delayed_next,     # ScratchSlot.DELAYED_NEXT
		unit_pool,        # ScratchSlot.UNIT_POOL
		token_pools,      # ScratchSlot.TOKEN_POOLS
	]


static func _copy_delayed_queue_into(orig_queue: Array, dst_queue: Array, dst_state: Array, rollout_token_pools: Array) -> void:
	var n: int = orig_queue.size()
	if n == 0:
		dst_queue.clear()
		return
	var empty_cb := Callable()
	dst_queue.resize(n)
	for i in range(n):
		var item: Array = orig_queue[i]
		var s_id: int = item[DelayedItem.SIDE_ID]
		dst_queue[i] = [
			item[DelayedItem.FX],
			rollout_token_pools,
			dst_state[s_id],
			s_id,
			item[DelayedItem.CARD_ID],
			item[DelayedItem.UNITS_VALID],
			empty_cb,
		]


static func _copy_side_round_start_into(
	src_side: Array,
	dst_side: Array,
	dst_units: Array[Array],
	dst_hand: Array,
	dst_deck: Array,
	dst_play: Array,
	dst_unlock: Array,
	dst_extra: Array,
	hand_src: Array,
	deck_src: Array,
	unit_pool: Array[Array],
	pool_cursor: int,
	dst_state: Array
) -> int:
	dst_side.assign(src_side)

	var orig_units: Array = src_side[S.UNITS]
	var unit_count: int = orig_units.size()
	dst_units.resize(unit_count)
	for i in range(unit_count):
		var u: Array = orig_units[i]
		if u[U.HP] <= 0:
			dst_units[i] = u
		else:
			if pool_cursor >= unit_pool.size():
				unit_pool.append(create_unit_raw("", 0, 0, 0, 0, 0, false, 0))
			var dst_u: Array = unit_pool[pool_cursor]
			pool_cursor += 1
			dst_u.assign(u)
			dst_units[i] = dst_u

	dst_hand.assign(hand_src)
	dst_deck.assign(deck_src)
	dst_play.assign(src_side[S.PLAY_AREA])
	dst_unlock.assign(src_side[S.UNIT_ABILITIES_UNLOCKED])
	dst_extra.assign(src_side[S.EXTRA_ICONS])

	dst_side[S.UNITS] = dst_units
	dst_side[S.HAND] = dst_hand
	dst_side[S.DECK] = dst_deck
	dst_side[S.PLAY_AREA] = dst_play
	dst_side[S.UNIT_ABILITIES_UNLOCKED] = dst_unlock
	dst_side[S.EXTRA_ICONS] = dst_extra
	dst_side[S.PARENT_STATE] = dst_state
	return pool_cursor


## Zero-allocation round-start state copy into a reusable per-worker scratch bundle.
static func copy_state_round_start_into(
	scratch: Array,
	state: Array,
	rollout_rng: RandomNumberGenerator,
	atk_hand_src: Array,
	atk_deck_src: Array,
	def_hand_src: Array,
	def_deck_src: Array
) -> Array:
	var dst_state: Array = scratch[ScratchSlot.STATE]
	var dst_atk: Array = scratch[ScratchSlot.ATK_SIDE]
	var dst_def: Array = scratch[ScratchSlot.DEF_SIDE]
	var unit_pool: Array[Array] = scratch[ScratchSlot.UNIT_POOL]
	var token_pools: Array = scratch[ScratchSlot.TOKEN_POOLS]
	token_pools[0] = 0
	token_pools[1] = 0
	token_pools[2] = 0
	token_pools[3] = 0

	var cursor: int = _copy_side_round_start_into(
		state[M.ATTACKER], dst_atk, scratch[ScratchSlot.ATK_UNITS],
		scratch[ScratchSlot.ATK_HAND], scratch[ScratchSlot.ATK_DECK],
		scratch[ScratchSlot.ATK_PLAY], scratch[ScratchSlot.ATK_UNLOCK], scratch[ScratchSlot.ATK_EXTRA],
		atk_hand_src, atk_deck_src, unit_pool, 0, dst_state
	)
	_copy_side_round_start_into(
		state[M.DEFENDER], dst_def, scratch[ScratchSlot.DEF_UNITS],
		scratch[ScratchSlot.DEF_HAND], scratch[ScratchSlot.DEF_DECK],
		scratch[ScratchSlot.DEF_PLAY], scratch[ScratchSlot.DEF_UNLOCK], scratch[ScratchSlot.DEF_EXTRA],
		def_hand_src, def_deck_src, unit_pool, cursor, dst_state
	)

	var atk_nr: Array = scratch[ScratchSlot.ATK_NEWLY_ROUTED]
	var def_nr: Array = scratch[ScratchSlot.DEF_NEWLY_ROUTED]
	var d_start: Array = scratch[ScratchSlot.DELAYED_START]
	var d_end: Array = scratch[ScratchSlot.DELAYED_END]
	var d_next: Array = scratch[ScratchSlot.DELAYED_NEXT]
	atk_nr.clear()
	def_nr.clear()
	d_start.clear()
	d_end.clear()

	dst_state[M.ATTACKER] = dst_atk
	dst_state[M.DEFENDER] = dst_def
	dst_state[M.CARD_DB] = state[M.CARD_DB]
	dst_state[M.IS_GROUND] = state[M.IS_GROUND]
	dst_state[M.ROUND_INDEX] = state[M.ROUND_INDEX]
	dst_state[M.EXTRA_DAMAGE_STEPS] = 0
	dst_state[M.ALL_DAMAGE_IMMUNE] = false
	dst_state[M.ATK_NEWLY_ROUTED] = atk_nr
	dst_state[M.DEF_NEWLY_ROUTED] = def_nr
	dst_state[M.DELAYED_START] = d_start
	dst_state[M.DELAYED_END] = d_end
	dst_state[M.RNG] = rollout_rng
	_copy_delayed_queue_into(state[M.DELAYED_NEXT_ROUND], d_next, dst_state, token_pools)
	dst_state[M.DELAYED_NEXT_ROUND] = d_next
	dst_state[M.UNITS_DESTROYED_THIS_ROUND] = 0
	dst_state[M.IGNORE_OFFENCE_DICE] = false
	dst_state[M.IS_ROLLOUT] = true
	dst_state[M.ATK_AI_WORLDS] = 0
	dst_state[M.DEF_AI_WORLDS] = 0
	dst_state[M.AI_SCRATCH_RNGS] = null
	dst_state[M.ACTIVE_RESOLVE_CTX] = null
	dst_state[M.ROUND_PRE_TOKENS] = null
	dst_state[M.GAME_STAGE] = state[M.GAME_STAGE]
	return dst_state


static func _copy_side_mid_round_into(
	src_side: Array,
	dst_side: Array,
	dst_units: Array[Array],
	dst_hand: Array,
	dst_deck: Array,
	dst_play: Array,
	dst_unlock: Array,
	dst_extra: Array,
	unit_pool: Array[Array],
	pool_cursor: int,
	dst_state: Array
) -> int:
	dst_side.assign(src_side)

	var orig_units: Array = src_side[S.UNITS]
	var unit_count: int = orig_units.size()
	dst_units.resize(unit_count)

	var no_rout_orig = src_side[S.NO_ROUT_OR_RETREAT_UNIT]
	var no_destroy_orig = src_side[S.NO_ABILITY_DESTROY_UNIT]
	var forced_first_orig = src_side[S.FORCED_FIRST_TARGET_UNIT]
	var no_rout_clone = null
	var no_destroy_clone = null
	var forced_first_clone = null

	for i in range(unit_count):
		var u: Array = orig_units[i]
		if u[U.HP] <= 0 and (no_rout_orig == null or not is_same(u, no_rout_orig)) and (no_destroy_orig == null or not is_same(u, no_destroy_orig)) and (forced_first_orig == null or not is_same(u, forced_first_orig)):
			dst_units[i] = u
		else:
			if pool_cursor >= unit_pool.size():
				unit_pool.append(create_unit_raw("", 0, 0, 0, 0, 0, false, 0))
			var dst_u: Array = unit_pool[pool_cursor]
			pool_cursor += 1
			dst_u.assign(u)
			dst_units[i] = dst_u
			if no_rout_orig != null and is_same(u, no_rout_orig):
				no_rout_clone = dst_u
			if no_destroy_orig != null and is_same(u, no_destroy_orig):
				no_destroy_clone = dst_u
			if forced_first_orig != null and is_same(u, forced_first_orig):
				forced_first_clone = dst_u

	dst_hand.assign(src_side[S.HAND])
	dst_deck.assign(src_side[S.DECK])
	dst_play.assign(src_side[S.PLAY_AREA])
	dst_unlock.assign(src_side[S.UNIT_ABILITIES_UNLOCKED])
	dst_extra.assign(src_side[S.EXTRA_ICONS])

	dst_side[S.UNITS] = dst_units
	dst_side[S.HAND] = dst_hand
	dst_side[S.DECK] = dst_deck
	dst_side[S.PLAY_AREA] = dst_play
	dst_side[S.UNIT_ABILITIES_UNLOCKED] = dst_unlock
	dst_side[S.EXTRA_ICONS] = dst_extra
	dst_side[S.PARENT_STATE] = dst_state
	dst_side[S.NO_ROUT_OR_RETREAT_UNIT] = no_rout_clone
	dst_side[S.NO_ABILITY_DESTROY_UNIT] = no_destroy_clone
	dst_side[S.FORCED_FIRST_TARGET_UNIT] = forced_first_clone

	if src_side[S.NEXT_ROUND_EXTRA_ICONS] != null:
		dst_side[S.NEXT_ROUND_EXTRA_ICONS] = src_side[S.NEXT_ROUND_EXTRA_ICONS].duplicate()
	if src_side[S.ROUT_DESTRUCTION_FX] != null:
		dst_side[S.ROUT_DESTRUCTION_FX] = src_side[S.ROUT_DESTRUCTION_FX].duplicate()
	if src_side[S.NO_DMG_RETREAT_FX] != null:
		dst_side[S.NO_DMG_RETREAT_FX] = src_side[S.NO_DMG_RETREAT_FX].duplicate()
	if src_side[S.SNAPSHOTS] != null:
		dst_side[S.SNAPSHOTS] = src_side[S.SNAPSHOTS].duplicate(true)
	if src_side[S.SPEND_DICE_TO_DESTROY_ROUTED_FX] != null:
		dst_side[S.SPEND_DICE_TO_DESTROY_ROUTED_FX] = src_side[S.SPEND_DICE_TO_DESTROY_ROUTED_FX].duplicate()
	if src_side[S.REINFORCE_ON_GROUND_DESTROY_FX] != null:
		dst_side[S.REINFORCE_ON_GROUND_DESTROY_FX] = src_side[S.REINFORCE_ON_GROUND_DESTROY_FX].duplicate()
	if src_side[S.REPLACE_CASUALTIES_FX] != null:
		dst_side[S.REPLACE_CASUALTIES_FX] = src_side[S.REPLACE_CASUALTIES_FX].duplicate()
	if src_side[S.REVIVE_UNIT_ROUTED_FX] != null:
		dst_side[S.REVIVE_UNIT_ROUTED_FX] = src_side[S.REVIVE_UNIT_ROUTED_FX].duplicate()
	if src_side[S.NEXT_ROUND_TOKENS_ON_DMG_FX] != null:
		dst_side[S.NEXT_ROUND_TOKENS_ON_DMG_FX] = src_side[S.NEXT_ROUND_TOKENS_ON_DMG_FX].duplicate()
	if src_side[S.SPEND_DIE_REVIVE_ROUTED_FX] != null:
		dst_side[S.SPEND_DIE_REVIVE_ROUTED_FX] = src_side[S.SPEND_DIE_REVIVE_ROUTED_FX].duplicate()
	if src_side[S.DESTROY_ENEMY_ON_UNIT_DESTROYED_FX] != null:
		dst_side[S.DESTROY_ENEMY_ON_UNIT_DESTROYED_FX] = src_side[S.DESTROY_ENEMY_ON_UNIT_DESTROYED_FX].duplicate()
	if src_side[S.MARTYRDOM_FX] != null:
		dst_side[S.MARTYRDOM_FX] = src_side[S.MARTYRDOM_FX].duplicate()
	return pool_cursor


## Zero-allocation mid-round state copy into a reusable per-worker scratch bundle (for Tier 3 rollouts).
static func copy_state_into(scratch: Array, state: Array, rollout_rng: RandomNumberGenerator, src_token_pools: Array) -> Array:
	var dst_state: Array = scratch[ScratchSlot.STATE]
	var dst_atk: Array = scratch[ScratchSlot.ATK_SIDE]
	var dst_def: Array = scratch[ScratchSlot.DEF_SIDE]
	var unit_pool: Array[Array] = scratch[ScratchSlot.UNIT_POOL]
	var token_pools: Array = scratch[ScratchSlot.TOKEN_POOLS]
	token_pools[0] = src_token_pools[0]
	token_pools[1] = src_token_pools[1]
	token_pools[2] = src_token_pools[2]
	token_pools[3] = src_token_pools[3]

	var cursor: int = _copy_side_mid_round_into(
		state[M.ATTACKER], dst_atk, scratch[ScratchSlot.ATK_UNITS],
		scratch[ScratchSlot.ATK_HAND], scratch[ScratchSlot.ATK_DECK],
		scratch[ScratchSlot.ATK_PLAY], scratch[ScratchSlot.ATK_UNLOCK], scratch[ScratchSlot.ATK_EXTRA],
		unit_pool, 0, dst_state
	)
	_copy_side_mid_round_into(
		state[M.DEFENDER], dst_def, scratch[ScratchSlot.DEF_UNITS],
		scratch[ScratchSlot.DEF_HAND], scratch[ScratchSlot.DEF_DECK],
		scratch[ScratchSlot.DEF_PLAY], scratch[ScratchSlot.DEF_UNLOCK], scratch[ScratchSlot.DEF_EXTRA],
		unit_pool, cursor, dst_state
	)

	var atk_nr: Array = scratch[ScratchSlot.ATK_NEWLY_ROUTED]
	var def_nr: Array = scratch[ScratchSlot.DEF_NEWLY_ROUTED]
	var d_start: Array = scratch[ScratchSlot.DELAYED_START]
	var d_end: Array = scratch[ScratchSlot.DELAYED_END]
	var d_next: Array = scratch[ScratchSlot.DELAYED_NEXT]
	atk_nr.clear()
	def_nr.clear()

	dst_state[M.ATTACKER] = dst_atk
	dst_state[M.DEFENDER] = dst_def
	dst_state[M.CARD_DB] = state[M.CARD_DB]
	dst_state[M.IS_GROUND] = state[M.IS_GROUND]
	dst_state[M.ROUND_INDEX] = state[M.ROUND_INDEX]
	dst_state[M.EXTRA_DAMAGE_STEPS] = state[M.EXTRA_DAMAGE_STEPS]
	dst_state[M.ALL_DAMAGE_IMMUNE] = state[M.ALL_DAMAGE_IMMUNE]
	dst_state[M.ATK_NEWLY_ROUTED] = atk_nr
	dst_state[M.DEF_NEWLY_ROUTED] = def_nr
	_copy_delayed_queue_into(state[M.DELAYED_START], d_start, dst_state, token_pools)
	_copy_delayed_queue_into(state[M.DELAYED_END], d_end, dst_state, token_pools)
	_copy_delayed_queue_into(state[M.DELAYED_NEXT_ROUND], d_next, dst_state, token_pools)
	dst_state[M.DELAYED_START] = d_start
	dst_state[M.DELAYED_END] = d_end
	dst_state[M.DELAYED_NEXT_ROUND] = d_next
	dst_state[M.RNG] = rollout_rng
	dst_state[M.UNITS_DESTROYED_THIS_ROUND] = state[M.UNITS_DESTROYED_THIS_ROUND]
	dst_state[M.IGNORE_OFFENCE_DICE] = state[M.IGNORE_OFFENCE_DICE]
	dst_state[M.IS_ROLLOUT] = true
	dst_state[M.ATK_AI_WORLDS] = 0
	dst_state[M.DEF_AI_WORLDS] = 0
	dst_state[M.AI_SCRATCH_RNGS] = null
	dst_state[M.ACTIVE_RESOLVE_CTX] = null
	dst_state[M.ROUND_PRE_TOKENS] = state[M.ROUND_PRE_TOKENS]
	dst_state[M.GAME_STAGE] = state[M.GAME_STAGE]
	return dst_state
