extends RefCounted
class_name ChaosCards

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
const FILTER = CardData.UnitFilterMode


static func register(db: Dictionary) -> void:
	# --- 2001: Khorne's Rage ---
	C.card(db, ID.CSM_KHORNES_RAGE, "Khorne's Rage", T.STARTER, [1, 0, 0], [U.CHAOS_SPACE_MARINES, U.ICONOCLAST_DESTROYERS],
		[C.spend_dice_for_tokens(DICE.OFFENSE, TOK.OFFENSE, 3, 1)],
		[C.fx(E.ROUT_LOWEST_TIER_OR_SPEND_DICE, TGT.OPPONENT, 1, DICE.DEFENSE)]
	)

	# --- 2002: Foul Worship ---
	C.card(db, ID.CSM_FOUL_WORSHIP, "Foul Worship", T.STARTER, [0, 1, 0], [U.CULTISTS, U.ICONOCLAST_DESTROYERS],
		[C.gain_dice(TGT.SELF, 1)],
		[C.when(COND.OPPONENT_HAS_ROUTED_UNITS, [C.fx(E.GAIN_TOKEN_PER_UNROUTED_UNIT, TGT.SELF, 1, TOK.DEFENSE, {"max_spend": FILTER.REQUIRED_TYPES})])]
	)

	# --- 2003: Impure Zeal ---
	C.card(db, ID.CSM_IMPURE_ZEAL, "Impure Zeal", T.STARTER, [1, 1, 0], [U.CULTISTS, U.ICONOCLAST_DESTROYERS],
		[C.when(COND.HAS_MORE_MORALE_THAN_OPPONENT, [C.rally(1)])],
		[C.fx(E.IMPURE_ZEAL_UNIT_ABILITY, TGT.SELF)]
	)

	# --- 2004: Dark Faith ---
	C.card(db, ID.CSM_DARK_FAITH, "Dark Faith", T.STARTER, [0, 0, 1], [U.CULTISTS, U.ICONOCLAST_DESTROYERS],
		[C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE)],
		[]
	)

	# --- 2005: Lure of Chaos ---
	C.card(db, ID.CSM_LURE_OF_CHAOS, "Lure of Chaos", T.STARTER, [0, 0, 1], [U.CULTISTS, U.ICONOCLAST_DESTROYERS],
		[
			C.when(COND.OPPONENT_HAS_ROUTABLE_UNITS, [
				C.fx(E.ROUT_LOWEST_TIER, TGT.OPPONENT, 1),
				C.gain_dice(TGT.OPPONENT, 1),
			], [C.fx(E.SPAWN_FREE_TIER_0_UNIT, TGT.SELF, 1)]),
		],
		[
			C.choice([
				C.tokens(TGT.SELF, 2, TOK.OFFENSE),
				C.tokens(TGT.SELF, 2, TOK.DEFENSE),
			]),
		]
	)

	# --- 2006: Mark of Khorne ---
	C.card(db, ID.CSM_MARK_OF_KHORNE, "Mark of Khorne", T.TIER_0, [2, 0, 0], [U.CHAOS_SPACE_MARINES, U.ICONOCLAST_DESTROYERS],
		[
			C.choice([
				C.spend_dice_for_tokens(DICE.MORALE, TOK.OFFENSE, 3, 1),
				C.spend_dice_for_tokens(DICE.OFFENSE, TOK.OFFENSE, 3, 1),
				C.pass_action(),
			]),
		],
		[C.when(COND.OPPONENT_HAS_DESTROYABLE_ROUTED_UNITS, [C.when(COND.OPPONENT_HAS_DEFENCE_DICE, [C.lose_specific_dice(TGT.OPPONENT, 1, DICE.DEFENSE)], [C.destroy_lowest(TGT.OPPONENT, 1, DESTROY.ROUTED)])])]
	)

	# --- 2007: Mark of Nurgle ---
	C.card(db, ID.CSM_MARK_OF_NURGLE, "Mark of Nurgle", T.TIER_0, [0, 2, 0], [U.CHAOS_SPACE_MARINES, U.ICONOCLAST_DESTROYERS],
		[
			C.choice([
				C.spend_dice_for_tokens(DICE.MORALE, TOK.DEFENSE, 3, 1),
				C.spend_dice_for_tokens(DICE.DEFENSE, TOK.DEFENSE, 3, 1),
				C.pass_action(),
			]),
		],
		[C.tokens(TGT.SELF, 2, TOK.DEFENSE)]
	)

	# --- 2008: Mark of Slaanesh ---
	C.card(db, ID.CSM_MARK_OF_SLAANESH, "Mark of Slaanesh", T.TIER_0, [1, 1, 0], [U.CHAOS_SPACE_MARINES],
		[
			C.gain_dice(TGT.SELF, 1),
			C.when(COND.HAS_MORE_MORALE_THAN_OPPONENT, [C.fx(E.ROUT_LOWEST_TIER, TGT.OPPONENT, 1)]),
		],
		[C.when(COND.OPPONENT_HAS_ROUTED_UNITS, [C.fx(E.SPAWN_FREE_TIER_0_UNIT, TGT.SELF, 1)])]
	)

	# --- 2009: Mark of Tzeentch ---
	C.card(db, ID.CSM_MARK_OF_TZEENTCH, "Mark of Tzeentch", T.TIER_0, [0, 0, 2], [U.CHAOS_SPACE_MARINES, U.ICONOCLAST_DESTROYERS],
		[
			C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			C.when(COND.HAS_MORE_MORALE_THAN_OPPONENT, [
				C.when(COND.HAS_CULTISTS, [
					C.fx(E.REPLACE_UNIT_TYPE_WITH_UNIT_TYPE, TGT.SELF, 1, U.CHAOS_SPACE_MARINES, {"gain_per_unit_type": [U.CULTISTS]}),
				]),
			]),
		],
		[
			C.when(COND.HAS_SPENDABLE_MORALE_DICE, [
				C.choice([
					C.convert_dice(TGT.SELF, 2, DICE.MORALE, DICE.OFFENSE),
					C.convert_dice(TGT.SELF, 2, DICE.MORALE, DICE.DEFENSE),
					C.convert_dice_random(TGT.SELF, 2, DICE.MORALE),
					C.pass_action(),
				]),
			]),
		]
	)

	# --- 2010: Inhuman Strength ---
	C.card(db, ID.CSM_INHUMAN_STRENGTH, "Inhuman Strength", T.TIER_2, [2, 0, 1], [U.HELBRUTES, U.REPULSIVE_GRAND_CRUISERS],
		[
			C.choice([
				C.gain_specific_dice(TGT.SELF, 1, DICE.OFFENSE),
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			]),
		],
		[
			C.optional([
				C.destroy_lowest(TGT.SELF, 1),
				C.tokens(TGT.SELF, 4, TOK.OFFENSE),
			]),
		]
	)

	# --- 2011: Daemonic Resilience ---
	C.card(db, ID.CSM_DAEMONIC_RESILIENCE, "Daemonic Resilience", T.TIER_2, [0, 2, 1], [U.HELBRUTES, U.REPULSIVE_GRAND_CRUISERS],
		[
			C.choice([
				C.gain_specific_dice(TGT.SELF, 1, DICE.DEFENSE),
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			]),
		],
		[C.tokens(TGT.SELF, 4, TOK.DEFENSE)]
	)

	# --- 2012: Chaos United ---
	C.card(db, ID.CSM_CHAOS_UNITED, "Chaos United", T.TIER_2, [1, 1, 1], [U.CULTISTS, U.CHAOS_SPACE_MARINES, U.HELBRUTES],
		[
			C.choice([
				C.gain_specific_dice(TGT.SELF, 1, DICE.OFFENSE),
				C.gain_specific_dice(TGT.SELF, 1, DICE.DEFENSE),
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			]),
		],
		[C.fx(E.CHAOS_UNITED_UNIT_ABILITY, TGT.SELF)]
	)

	# --- 2013: Death and Despair ---
	C.card(db, ID.CSM_DEATH_AND_DESPAIR, "Death and Despair", T.TIER_3, [2, 0, 1], [U.CHAOS_REAVER_TITANS, U.REPULSIVE_GRAND_CRUISERS],
		[
			C.choice([
				C.gain_specific_dice(TGT.SELF, 2, DICE.OFFENSE),
				C.gain_specific_dice(TGT.SELF, 2, DICE.MORALE),
			]),
			C.fx(E.DEATH_AND_DESPAIR_GENERAL_ABILITY_2, TGT.SELF),
		],
		[C.when(COND.HAS_MORE_MORALE_THAN_OPPONENT, [C.when(COND.OPPONENT_HAS_DESTROYABLE_ROUTED_UNITS, [C.destroy_highest(TGT.OPPONENT, 1, DESTROY.ROUTED)])])]
	)

	# --- 2014: Chaos Victorious ---
	C.card(db, ID.CSM_CHAOS_VICTORIOUS, "Chaos Victorious", T.TIER_3, [1, 1, 1], [U.CHAOS_REAVER_TITANS, U.REPULSIVE_GRAND_CRUISERS],
		[
			C.gain_dice(TGT.SELF, 2),
			C.when(COND.HAS_MORE_MORALE_THAN_OPPONENT, [C.fx(E.ROUT_ALL_COMMAND_LEVEL_0_UNITS, TGT.OPPONENT)]),
		],
		[C.when(COND.OPPONENT_HAS_UNROUTED_UNITS, [C.rout_highest(TGT.OPPONENT)])]
	)
