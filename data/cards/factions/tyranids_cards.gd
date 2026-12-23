extends RefCounted
class_name TyranidsCards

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
	# --- 6001: Hormagaunt Brood ---
	C.card(db, ID.TYRANID_HORMAGAUNT_BROOD, "Hormagaunt Brood", T.STARTER, [1, 0, 0], [U.GAUNTS, U.DEVOURER_BIO_SHIPS],
		[C.tokens(TGT.SELF, 1, TOK.DEFENSE)],
		[C.when(COND.IS_GROUND_COMBAT_AND_HAS_AT_LEAST_2_UNITS, [C.fx(E.DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS, TGT.SELF, 3, 0, {"destruction_mode": DESTROY.UNROUTED, "gain_token_type": TOK.OFFENSE, "specific_unit_tier": 0})], [C.when(COND.IS_VOID_COMBAT_AND_HAS_AT_LEAST_2_UNITS, [C.fx(E.DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS, TGT.SELF, 3, 0, {"destruction_mode": DESTROY.UNROUTED, "gain_token_type": TOK.OFFENSE, "specific_unit_tier": 0})])])]
	)

	# --- 6002: Genestealer Hybrids ---
	C.card(db, ID.TYRANID_GENESTEALER_HYBRIDS, "Genestealer Hybrids", T.STARTER, [1, 0, 0], [U.GAUNTS, U.DEVOURER_BIO_SHIPS],
		[],
		[C.fx(E.STEAL_HIGHEST_DICE_TYPE, TGT.OPPONENT, 1)]
	)

	# --- 6003: Hive Tyrant ---
	C.card(db, ID.TYRANID_HIVE_TYRANT, "Hive Tyrant", T.STARTER, [1, 0, 0], [U.TYRANID_WARRIORS, U.DEVOURER_BIO_SHIPS],
		[C.fx(E.PLAY_RANDOM_CARD_DO_NOT_RESOLVE_ABILITIES, TGT.SELF)],
		[
			C.rally(1),
			C.choice([
				C.convert_dice(TGT.SELF, 1, DICE.MORALE, DICE.OFFENSE),
				C.convert_dice(TGT.SELF, 1, DICE.MORALE, DICE.DEFENSE),
			]),
		]
	)

	# --- 6004: Burrowing Organisms ---
	C.card(db, ID.TYRANID_BURROWING_ORGANISMS, "Burrowing Organisms", T.STARTER, [0, 1, 0], [],
		[C.when(COND.IS_ATTACKING, [C.tokens(TGT.SELF, 2, TOK.DEFENSE)], [C.spawn_reinforcement(1)])],
		[]
	)

	# --- 6005: Rain of Spores ---
	C.card(db, ID.TYRANID_RAIN_OF_SPORES, "Rain of Spores", T.STARTER, [0, 1, 0], [],
		[],
		[]
	)

	# --- 6006: Winged Horror ---
	C.card(db, ID.TYRANID_WINGED_HORROR, "Winged Horror", T.TIER_0, [2, 0, 0], [U.TYRANID_WARRIORS, U.DEVOURER_BIO_SHIPS],
		[C.when(COND.HAS_AT_LEAST_2_UNITS_AND_HAS_TIER_0_UNIT, [C.fx(E.DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS, TGT.SELF, 3, 0, {"destruction_mode": DESTROY.UNROUTED, "gain_token_type": TOK.OFFENSE, "specific_unit_tier": 0})])],
		[C.fx(E.GAIN_EXTRA_ICONS_FOR_NEXT_ROUND, TGT.SELF, 2, DICE.OFFENSE)]
	)

	# --- 6007: Ripper Swarms ---
	C.card(db, ID.TYRANID_RIPPER_SWARMS, "Ripper Swarms", T.TIER_0, [2, 0, 0], [U.GAUNTS, U.DEVOURER_BIO_SHIPS],
		[C.tokens(TGT.SELF, 2, TOK.OFFENSE)],
		[]
	)

	# --- 6008: Termagant Brood ---
	C.card(db, ID.TYRANID_TERMAGANT_BROOD, "Termagant Brood", T.TIER_0, [1, 1, 0], [],
		[
			C.when(COND.HAS_AT_LEAST_3_TIER_0_UNITS, [C.fx(E.GAIN_TOKEN_PER_SPECIFIC_UNROUTED_UNITS, TGT.SELF, 0, TOK.OFFENSE, {"gain_per_unit_type": [U.GAUNTS, U.DEVOURER_BIO_SHIPS]})], [C.spawn_reinforcement(1)]),
			C.fx(E.TAKE_TERMAGANT_BROOD_ABILITY_2_SNAPSHOT, TGT.SELF),
			C.delay_end([C.fx(E.RESOLVE_TERMAGANT_BROOD_ABILITY_2, TGT.SELF, 1)]),
		],
		[]
	)

	# --- 6009: Warrior Brood ---
	C.card(db, ID.TYRANID_WARRIOR_BROOD, "Warrior Brood", T.TIER_0, [1, 1, 0], [U.TYRANID_WARRIORS, U.LEVIATHAN_HIVE_SHIPS],
		[
			C.when(COND.HAS_AT_LEAST_2_UNITS_AND_HAS_TIER_0_UNIT, [
				C.fx(E.DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS, TGT.SELF, 2, 0, {"destruction_mode": DESTROY.UNROUTED, "gain_token_type": TOK.DEFENSE, "specific_unit_tier": 0}),
				C.fx(E.ADD_ADDITIONAL_DAMAGE_REDUCTION_FOR_NEXT_ROUND, TGT.SELF, 2),
			]),
		],
		[
			C.choice([
				C.reroll_all(TGT.SELF, DICE.OFFENSE),
				C.reroll_all(TGT.SELF, DICE.DEFENSE),
				C.reroll_all(TGT.SELF, DICE.MORALE),
			]),
		]
	)

	# --- 6010: Scything Talons ---
	C.card(db, ID.TYRANID_SCYTHING_TALONS, "Scything Talons", T.TIER_2, [2, 1, 0], [U.CARNIFEXES, U.LEVIATHAN_HIVE_SHIPS],
		[C.fx(E.ADD_ADDITIONAL_DAMAGE_ON_SUFFERING_DAMAGE, TGT.OPPONENT, 3)],
		[
			C.when(COND.HAS_AT_LEAST_2_UNITS, [
				C.fx(E.DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS, TGT.SELF, 3, 0, {"destruction_mode": DESTROY.UNROUTED, "gain_token_type": TOK.OFFENSE, "specific_unit_tier": 2}),
				C.tokens(TGT.SELF, 2, TOK.DEFENSE),
			]),
		]
	)

	# --- 6011: Crushing Claws ---
	C.card(db, ID.TYRANID_CRUSHING_CLAWS, "Crushing Claws", T.TIER_2, [1, 2, 0], [U.CARNIFEXES, U.LEVIATHAN_HIVE_SHIPS],
		[C.when(COND.HAS_AT_LEAST_2_UNITS_AND_HAS_TIER_0_UNIT, [C.fx(E.DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS, TGT.SELF, 3, 0, {"destruction_mode": DESTROY.UNROUTED, "gain_token_type": TOK.OFFENSE, "specific_unit_tier": 0})])],
		[
			C.when(COND.HAS_MORALE_DICE, [
				C.lose_specific_dice(TGT.SELF, 1, DICE.MORALE),
				C.lose_specific_dice(TGT.OPPONENT, 2, DICE.DEFENSE),
			], [
				C.lose_specific_dice(TGT.SELF, 1, DICE.OFFENSE),
				C.lose_specific_dice(TGT.OPPONENT, 2, DICE.DEFENSE),
			]),
		]
	)

	# --- 6012: Synaptic Control ---
	C.card(db, ID.TYRANID_SYNAPTIC_CONTROL, "Synaptic Control", T.TIER_2, [1, 1, 0], [U.TYRANID_WARRIORS, U.LEVIATHAN_HIVE_SHIPS],
		[
			C.fx(E.GAIN_DICE, TGT.SELF, 1, DICE.OFFENSE),
			C.spawn_reinforcement(1),
		],
		[
			C.rally(1),
			C.choice([
				C.fx(E.GAIN_TOKENS_FOR_UNROUTED_UNITS_IN_EXCESS_TO_OPPONENT, TGT.SELF, 1, TOK.OFFENSE),
				C.fx(E.GAIN_TOKENS_FOR_UNROUTED_UNITS_IN_EXCESS_TO_OPPONENT, TGT.SELF, 1, TOK.DEFENSE),
			]),
		]
	)

	# --- 6013: Glory of the Swarm ---
	C.card(db, ID.TYRANID_GLORY_OF_THE_SWARM, "Glory of the Swarm", T.TIER_3, [3, 1, 0], [U.HIEROPHANT_BIO_TITANS, U.LEVIATHAN_HIVE_SHIPS],
		[
			C.choice([
				C.convert_dice(TGT.SELF, 8, DICE.MORALE, DICE.OFFENSE),
				C.convert_dice(TGT.SELF, 8, DICE.MORALE, DICE.DEFENSE),
			]),
		],
		[
			C.rally_all(),
			C.fx(E.ACTIVATE_MAXIMIZED_CASUALTIES_TARGETING, TGT.OPPONENT),
		]
	)

	# --- 6014: Overwhelming Presence ---
	C.card(db, ID.TYRANID_OVERWHELMING_PRESENCE, "Overwhelming Presence", T.TIER_3, [1, 2, 0], [U.HIEROPHANT_BIO_TITANS, U.LEVIATHAN_HIVE_SHIPS],
		[
			C.when(COND.HAS_AT_LEAST_2_UNITS_AND_HAS_TIER_0_UNIT, [
				C.choice([
					C.fx(E.DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS, TGT.SELF, 3, 0, {"destruction_mode": DESTROY.UNROUTED, "gain_token_type": TOK.OFFENSE, "specific_unit_tier": 0}),
					C.fx(E.DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS, TGT.SELF, 3, 0, {"destruction_mode": DESTROY.UNROUTED, "gain_token_type": TOK.DEFENSE, "specific_unit_tier": 0}),
				]),
			]),
		],
		[
			C.lose_dice(TGT.OPPONENT, 1),
			C.lose_dice(TGT.OPPONENT, 1),
			C.lose_dice(TGT.OPPONENT, 1),
		]
	)
