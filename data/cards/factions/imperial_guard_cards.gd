extends RefCounted
class_name ImperialGuardCards

const C = preload("res://data/cards/card_builder.gd")
const ID = CardBuilder.CardID
const T = CardData.CardTier
const E = CardData.EffectType
const TGT = CardData.TargetType
const DICE = CardData.DicePoolType
const TOK = CardData.CombatTokenType
const COND = CardData.ConditionType
const U = CardData.UnitType
const DESTROY = CardData.DestructionMode


static func register(db: Dictionary) -> void:
	# --- 5001: Fire Support ---
	C.card(db, ID.IG_FIRE_SUPPORT, "Fire Support", T.STARTER, [1, 0, 0], [U.GUARDSMEN, U.LUNAR_CLASS_CRUISERS],
		[
			C.delay_start([C.when(COND.IS_ATTACKING, [C.tokens(TGT.OPPONENT, -2, TOK.DEFENSE)])]),
			C.when(COND.IS_DEFENDING, [C.tokens(TGT.SELF, 2, TOK.DEFENSE)]),
		],
		[C.optional([C.reroll(TGT.SELF, 1, DICE.DEFENSE)])]
	)

	# --- 5002: For the Emperor! ---
	C.card(db, ID.IG_FOR_THE_EMPEROR, "For the Emperor!", T.STARTER, [1, 0, 0], [U.GUARDSMEN, U.LUNAR_CLASS_CRUISERS],
		[
			C.choice([
				C.reroll(TGT.SELF, 1, DICE.OFFENSE),
				C.reroll(TGT.SELF, 1, DICE.DEFENSE),
				C.reroll(TGT.SELF, 1, DICE.MORALE),
				C.pass_action(),
			]),
		],
		[C.fx(E.GAIN_TOKEN_PER_SPECIFIC_UNROUTED_UNITS, TGT.SELF, 1, TOK.OFFENSE, {"max_value": 3, "gain_per_unit_type": [U.GUARDSMEN, U.LUNAR_CLASS_CRUISERS]})]
	)

	# --- 5003: Incoming! ---
	C.card(db, ID.IG_INCOMING, "Incoming!", T.STARTER, [0, 1, 0], [U.GUARDSMEN, U.LUNAR_CLASS_CRUISERS],
		[C.gain_dice(TGT.SELF, 1)],
		[C.fx(E.GAIN_TOKEN_PER_SPECIFIC_UNROUTED_UNITS, TGT.SELF, 1, TOK.DEFENSE, {"max_value": 3, "gain_per_unit_type": [U.GUARDSMEN, U.LUNAR_CLASS_CRUISERS]})]
	)

	# --- 5004: Iron Discipline ---
	C.card(db, ID.IG_IRON_DISCIPLINE, "Iron Discipline", T.STARTER, [0, 0, 1], [U.GUARDSMEN, U.LUNAR_CLASS_CRUISERS],
		[C.fx(E.GAIN_DICE_PER_DIFFERENT_TIER_UNIT, TGT.SELF, 1)],
		[C.rally(1)]
	)

	# --- 5005: Ratling Marksmen ---
	C.card(db, ID.IG_RATLING_MARKSMEN, "Ratling Marksmen", T.STARTER, [1, 0, 0], [U.GUARDSMEN, U.LUNAR_CLASS_CRUISERS],
		[C.delay_start([C.tokens(TGT.OPPONENT, -2, TOK.OFFENSE)])],
		[C.when(COND.OPPONENT_HAS_ROUTABLE_UNITS, [C.fx(E.ROUT_LOWEST_TIER_OR_SPEND_DICE, TGT.OPPONENT, 1)])]
	)

	# --- 5006: Sentinel Reconnaissance ---
	C.card(db, ID.IG_SENTINEL_RECONNAISSANCE, "Sentinel Reconnaissance", T.TIER_0, [0, 1, 0], [U.OGRYNS, U.LUNAR_CLASS_CRUISERS],
		[C.when(COND.HAS_MORE_UNROUTED_UNITS_THAN_OPPONENT, [C.fx(E.ROUT_LOWEST_TIER_OR_SPEND_DICE, TGT.OPPONENT, 1, 3)])],
		[
			C.choice([
				C.gain_specific_dice(TGT.SELF, 2, DICE.OFFENSE),
				C.gain_specific_dice(TGT.SELF, 2, DICE.DEFENSE),
			]),
		]
	)

	# --- 5007: Ogryn Shock Troops ---
	C.card(db, ID.IG_OGRYN_SHOCK_TROOPS, "Ogryn Shock Troops", T.TIER_0, [2, 0, 0], [U.OGRYNS, U.LUNAR_CLASS_CRUISERS],
		[
			C.choice([
				C.fx(E.REROLL_SPLIT_TWO_POOLS, TGT.SELF, 2, DICE.DEFENSE, {"gain_dice_type": DICE.MORALE, "max_value": 0}),
				C.fx(E.REROLL_SPLIT_TWO_POOLS, TGT.SELF, 1, DICE.DEFENSE, {"gain_dice_type": DICE.MORALE, "max_value": 1}),
				C.fx(E.REROLL_SPLIT_TWO_POOLS, TGT.SELF, 0, DICE.DEFENSE, {"gain_dice_type": DICE.MORALE, "max_value": 2}),
			]),
		],
		[C.fx(E.GAIN_TOKEN_PER_SPECIFIC_UNROUTED_UNITS, TGT.SELF, 1, TOK.DEFENSE, {"max_value": 3, "gain_per_unit_type": [U.GUARDSMEN, U.LUNAR_CLASS_CRUISERS]})]
	)

	# --- 5008: Bullgryn Bulwark ---
	C.card(db, ID.IG_BULLGRYN_BULWARK, "Bullgryn Bulwark", T.TIER_0, [0, 2, 0], [U.OGRYNS, U.LUNAR_CLASS_CRUISERS],
		[
			C.choice([
				C.fx(E.REROLL_SPLIT_TWO_POOLS, TGT.SELF, 2, DICE.OFFENSE, {"gain_dice_type": DICE.MORALE, "max_value": 0}),
				C.fx(E.REROLL_SPLIT_TWO_POOLS, TGT.SELF, 1, DICE.OFFENSE, {"gain_dice_type": DICE.MORALE, "max_value": 1}),
				C.fx(E.REROLL_SPLIT_TWO_POOLS, TGT.SELF, 0, DICE.OFFENSE, {"gain_dice_type": DICE.MORALE, "max_value": 2}),
			]),
		],
		[C.fx(E.GAIN_TOKEN_PER_SPECIFIC_UNROUTED_UNITS, TGT.SELF, 1, TOK.OFFENSE, {"max_value": 3, "gain_per_unit_type": [U.GUARDSMEN, U.LUNAR_CLASS_CRUISERS]})]
	)

	# --- 5009: Mechanised Combat Group ---
	C.card(db, ID.IG_MECHANISED_COMBAT_GROUP, "Mechanised Combat Group", T.TIER_0, [1, 1, 1], [],
		[C.delay_start([C.when(COND.IS_GROUND_COMBAT, [C.fx(E.OPPONENT_LOSES_TOKENS_PER_SPECIFIC_UNIT_PAIR, TGT.OPPONENT, 3, TOK.OFFENSE, {"gain_per_unit_type": [U.GUARDSMEN, U.OGRYNS]})], [C.fx(E.OPPONENT_LOSES_TOKENS_PER_SPECIFIC_UNIT_PAIR, TGT.OPPONENT, 3, TOK.OFFENSE, {"gain_per_unit_type": [U.LUNAR_CLASS_CRUISERS, U.EMPEROR_CLASS_BATTLESHIPS]})])])],
		[]
	)

	# --- 5010: Wyvern Suppression Fire ---
	C.card(db, ID.IG_WYVERN_SUPPRESSION_FIRE, "Wyvern Suppression Fire", T.TIER_2, [1, 2, 0], [U.LEMAN_RUSS_BATTLE_TANKS, U.EMPEROR_CLASS_BATTLESHIPS],
		[C.when(COND.HAS_MORE_TIER_0_UNITS_THAN_OPPONENT, [C.fx(E.ROUT_LOWEST_TIER, TGT.OPPONENT, 1)])],
		[C.when(COND.OPPONENT_HAS_DESTROYABLE_ROUTED_TIER_0_OR_1, [C.fx(E.DESTROY_LOWEST_TIER, TGT.OPPONENT, 1, 0, {"destruction_mode": DESTROY.ROUTED, "max_value": 1})])]
	)

	# --- 5011: Armoured Spearhead ---
	C.card(db, ID.IG_ARMOURED_SPEARHEAD, "Armoured Spearhead", T.TIER_2, [3, 0, 0], [U.LEMAN_RUSS_BATTLE_TANKS, U.EMPEROR_CLASS_BATTLESHIPS],
		[
			C.when(COND.IS_GROUND_COMBAT, [
				C.choice([
					C.fx(E.ARMOURED_SPEARHEAD_GENERAL_ABILITY_GROUND, TGT.SELF, 2),
					C.fx(E.ARMOURED_SPEARHEAD_GENERAL_ABILITY_GROUND, TGT.SELF, 1),
					C.pass_action(),
				]),
			], [
				C.optional([C.fx(E.ARMOURED_SPEARHEAD_GENERAL_ABILITY_VOID, TGT.SELF, 1)]),
			]),
		],
		[C.fx(E.FORCE_OPPONENT_UNIT_DAMAGE_FIRST, TGT.OPPONENT, 0, 0, {"specific_unit_tier": 2, "max_spend": 0})]
	)

	# --- 5012: Combined Arms ---
	C.card(db, ID.IG_COMBINED_ARMS, "Combined Arms", T.TIER_2, [1, 1, 0], [],
		[
			C.when(COND.IS_GROUND_COMBAT, [
				C.choice([
					C.fx(E.GAIN_TOKEN_PER_DIFFERENT_TIER_UNROUTED_UNITS, TGT.SELF, 1, TOK.OFFENSE),
					C.fx(E.GAIN_TOKEN_PER_DIFFERENT_TIER_UNROUTED_UNITS, TGT.SELF, 1, TOK.DEFENSE),
					C.fx(E.GAIN_TOKEN_PER_DIFFERENT_TIER_UNROUTED_UNITS, TGT.SELF, 1, 0),
				]),
			], [
				C.choice([
					C.fx(E.GAIN_TOKEN_PER_DIFFERENT_TIER_UNROUTED_UNITS, TGT.SELF, 2, TOK.OFFENSE),
					C.fx(E.GAIN_TOKEN_PER_DIFFERENT_TIER_UNROUTED_UNITS, TGT.SELF, 2, TOK.DEFENSE),
					C.fx(E.GAIN_TOKEN_PER_DIFFERENT_TIER_UNROUTED_UNITS, TGT.SELF, 2, 0),
				]),
			]),
			C.gain_dice(TGT.SELF, 1),
			C.rally(1),
		],
		[]
	)

	# --- 5013: Hammer of the Emperor ---
	C.card(db, ID.IG_HAMMER_OF_THE_EMPEROR, "Hammer of the Emperor", T.TIER_3, [3, 0, 1], [U.WARHOUND_TITANS, U.EMPEROR_CLASS_BATTLESHIPS],
		[C.lose_specific_dice(TGT.OPPONENT, 1, DICE.DEFENSE)],
		[C.when(COND.IS_GROUND_COMBAT, [C.fx(E.GAIN_TOKEN_PER_DIFFERENT_TIER_UNROUTED_UNITS, TGT.SELF, 2, TOK.OFFENSE, {"max_value": 6})], [C.fx(E.GAIN_TOKEN_PER_DIFFERENT_TIER_UNROUTED_UNITS, TGT.SELF, 3, TOK.OFFENSE)])]
	)

	# --- 5014: Titan Support ---
	C.card(db, ID.IG_TITAN_SUPPORT, "Titan Support", T.TIER_3, [1, 2, 2], [U.WARHOUND_TITANS, U.EMPEROR_CLASS_BATTLESHIPS],
		[C.fx(E.REROLL_PER_DIFFERENT_TIER_UNROUTED_UNITS, TGT.OPPONENT, 1, DICE.OFFENSE)],
		[C.fx(E.PREVENT_ROUTING_THIS_ROUND, TGT.SELF, 2)]
	)
