extends RefCounted
class_name TauCards

const C = preload("res://data/cards/card_builder.gd")
const ID = CardBuilder.CardID
const T = CardData.CardTier
const E = CardData.EffectType
const TGT = CardData.TargetType
const DICE = CardData.DicePoolType
const TOK = CardData.CombatTokenType
const COND = CardData.ConditionType
const U = CardData.UnitType


static func register(db: Dictionary) -> void:
	# --- 8001: Kroot Hunting Packs ---
	C.card(db, ID.TAU_KROOT_HUNTING_PACKS, "Kroot Hunting Packs", T.STARTER, [1, 0, 0], [U.FIRE_WARRIORS, U.PROTECTOR_CRUISERS],
		[
			C.when(COND.HAS_LESS_LIVING_UNITS_THAN_ENEMY, [
				C.tokens(TGT.SELF, 1, TOK.DEFENSE),
				C.lose_specific_dice(TGT.OPPONENT, 1, DICE.OFFENSE),
			], [C.tokens(TGT.SELF, 1, TOK.OFFENSE)]),
		],
		[C.fx(E.GAIN_DICE, TGT.SELF, 1, DICE.OFFENSE)]
	)

	# --- 8002: Stealth Teams ---
	C.card(db, ID.TAU_STEALTH_TEAMS, "Stealth Teams", T.STARTER, [1, 0, 0], [U.FIRE_WARRIORS, U.PROTECTOR_CRUISERS],
		[C.tokens(TGT.SELF, 1, TOK.DEFENSE)],
		[C.lose_dice(TGT.OPPONENT, 1)]
	)

	# --- 8003: Crossfire ---
	C.card(db, ID.TAU_CROSSFIRE, "Crossfire", T.STARTER, [1, 0, 0], [U.FIRE_WARRIORS, U.CRISIS_BATTLE_SUITS, U.PROTECTOR_CRUISERS],
		[C.delay_start([C.tokens(TGT.OPPONENT, -3, TOK.OFFENSE)])],
		[C.tokens(TGT.SELF, 2, TOK.OFFENSE)]
	)

	# --- 8004: Tactical Retreat ---
	C.card(db, ID.TAU_TACTICAL_RETREAT, "Tactical Retreat", T.STARTER, [0, 1, 0], [U.FIRE_WARRIORS, U.PROTECTOR_CRUISERS],
		[],
		[C.tokens(TGT.SELF, 2, TOK.DEFENSE)]
	)

	# --- 8005: Pathfinder Teams ---
	C.card(db, ID.TAU_PATHFINDER_TEAMS, "Pathfinder Teams", T.STARTER, [0, 0, 0], [U.FIRE_WARRIORS, U.PROTECTOR_CRUISERS],
		[C.fx(E.PLAY_RANDOM_CARD_AND_RESOLVE_ABILITIES, TGT.SELF, 1)],
		[]
	)

	# --- 8006: Mont'ka ---
	C.card(db, ID.TAU_MONT_KA, "Mont'ka", T.TIER_0, [1, 0, 0], [U.CRISIS_BATTLE_SUITS, U.PROTECTOR_CRUISERS],
		[],
		[C.when(COND.HAS_AT_LEAST_2_MORALE_DICE, [C.spend_dice_for_tokens(DICE.MORALE, TOK.OFFENSE, 2, 2)], [C.spend_dice_for_tokens(DICE.DEFENSE, TOK.OFFENSE, 2, 2)])]
	)

	# --- 8007: Kauyon ---
	C.card(db, ID.TAU_KAUYON, "Kauyon", T.TIER_0, [0, 2, 0], [],
		[C.tokens(TGT.SELF, 1, TOK.DEFENSE)],
		[]
	)

	# --- 8008: Evasion ---
	C.card(db, ID.TAU_EVASION, "Evasion", T.TIER_0, [0, 1, 1], [U.FIRE_WARRIORS, U.PROTECTOR_CRUISERS],
		[C.gain_dice(TGT.SELF, 1)],
		[
			C.fx(E.TAKE_TAU_EVASION_SNAPSHOT, TGT.SELF),
			C.delay_end([C.fx(E.RESOLVE_TAU_EVASION, TGT.SELF, 1)]),
		]
	)

	# --- 8009: Feigned Retreat ---
	C.card(db, ID.TAU_FEIGNED_RETREAT, "Feigned Retreat", T.TIER_0, [0, 2, 0], [U.FIRE_WARRIORS, U.PROTECTOR_CRUISERS],
		[
			C.reroll_all(TGT.OPPONENT, DICE.DEFENSE),
			C.reroll(TGT.SELF, 2, DICE.DEFENSE),
		],
		[C.tokens(TGT.SELF, 2, TOK.OFFENSE)]
	)

	# --- 8010: Firefight ---
	C.card(db, ID.TAU_FIREFIGHT, "Firefight", T.TIER_2, [3, 0, 0], [U.CRISIS_BATTLE_SUITS, U.HAMMERHEAD_GUNSHIPS, U.CUSTODIAN_CARRIERS],
		[C.delay_start([C.tokens(TGT.OPPONENT, -3, TOK.OFFENSE)])],
		[
			C.tokens(TGT.SELF, 1, TOK.DEFENSE),
			C.choice([
				C.lose_specific_dice(TGT.OPPONENT, 1, DICE.OFFENSE),
				C.lose_specific_dice(TGT.OPPONENT, 1, DICE.MORALE),
			]),
		]
	)

	# --- 8011: Regroup ---
	C.card(db, ID.TAU_REGROUP, "Regroup", T.TIER_2, [1, 1, 1], [U.HAMMERHEAD_GUNSHIPS, U.CUSTODIAN_CARRIERS],
		[
			C.when(COND.HAS_8_DICE_AND_HAS_ROUTED_UNITS, [
				C.lose_dice(TGT.SELF, 2),
				C.rally(1),
			]),
		],
		[C.gain_dice(TGT.SELF, 2)]
	)

	# --- 8012: Fire And Movement ---
	C.card(db, ID.TAU_FIRE_AND_MOVEMENT, "Fire And Movement", T.TIER_2, [2, 1, 0], [U.HAMMERHEAD_GUNSHIPS, U.CUSTODIAN_CARRIERS],
		[
			C.choice([
				C.reroll_all(TGT.SELF, DICE.OFFENSE),
				C.reroll_all(TGT.SELF, DICE.DEFENSE),
				C.reroll_all(TGT.SELF, DICE.MORALE),
			]),
		],
		[]
	)

	# --- 8013: Supremacy ---
	C.card(db, ID.TAU_SUPREMACY, "Supremacy", T.TIER_3, [3, 1, 0], [U.SUPREMACY_ARMOURS, U.CUSTODIAN_CARRIERS],
		[
			C.tokens(TGT.SELF, 2, TOK.OFFENSE),
			C.convert_dice_random(TGT.SELF, 2, DICE.MORALE),
		],
		[
			C.fx(E.CHANGE_ALL_OPPONENTS_HEALTH_VALUE_FOR_THIS_ROUND, TGT.OPPONENT, 3),
			C.delay_end([C.fx(E.RESTORE_ALL_OPPONENTS_HEALTH_VALUES_TO_ORIGINAL, TGT.SELF)]),
		]
	)

	# --- 8014: For The Greater Good ---
	C.card(db, ID.TAU_FOR_THE_GREATER_GOOD, "For The Greater Good", T.TIER_3, [2, 0, 3], [U.SUPREMACY_ARMOURS, U.CUSTODIAN_CARRIERS],
		[C.reroll_all(TGT.OPPONENT, DICE.OFFENSE)],
		[C.fx(E.FOR_THE_GREATER_GOOD_UNIT_ABILITY, TGT.OPPONENT, 3, DICE.MORALE)]
	)
