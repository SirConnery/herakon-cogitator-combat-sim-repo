extends RefCounted
class_name GscCards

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
	# --- 14001: Cultists Arise ---
	C.card(db, ID.GSC_CULTISTS_ARISE, "Cultists Arise", T.STARTER, [1, 0, 0], [U.NEOPHYTE_HYBRIDS],
		[
			C.choice([
				C.convert_dice(TGT.SELF, 1, DICE.OFFENSE, DICE.MORALE),
				C.convert_dice(TGT.SELF, 1, DICE.DEFENSE, DICE.MORALE),
				C.pass_action(),
			]),
			C.when(COND.HAS_MORE_MORALE_THAN_OPPONENT, [
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			]),
		],
		[
			C.choice([
				C.fx(E.GAIN_TOKEN_PER_SPECIFIC_DICE, TGT.SELF, 1, DICE.MORALE, {"max_spend": TOK.OFFENSE, "max_value": 3}),
				C.fx(E.GAIN_TOKEN_PER_SPECIFIC_DICE, TGT.SELF, 1, DICE.MORALE, {"max_spend": TOK.DEFENSE, "max_value": 3}),
				C.fx(E.GAIN_TOKEN_PER_SPECIFIC_DICE, TGT.SELF, 1, DICE.MORALE, {"max_spend": 0, "max_value": 3}),
			]),
		]
	)

	# --- 14002: Aberrant Behaviour ---
	C.card(db, ID.GSC_ABERRANT_BEHAVIOUR, "Aberrant Behaviour", T.STARTER, [0, 1, 0], [U.NEOPHYTE_HYBRIDS],
		[
			C.tokens(TGT.SELF, 1, TOK.DEFENSE),
			C.lose_specific_dice(TGT.OPPONENT, 1, DICE.OFFENSE),
		],
		[
			C.choice([
				C.tokens(TGT.SELF, 1, TOK.DEFENSE),
				C.convert_dice(TGT.SELF, 1, DICE.OFFENSE, DICE.MORALE),
				C.convert_dice(TGT.SELF, 1, DICE.DEFENSE, DICE.MORALE),
				C.pass_action(),
			]),
		]
	)

	# --- 14003: Cult Ambush ---
	C.card(db, ID.GSC_CULT_AMBUSH, "Cult Ambush", T.STARTER, [0, 0, 1], [U.NEOPHYTE_HYBRIDS],
		[
			C.choice([
				C.tokens(TGT.SELF, 1, TOK.OFFENSE),
				C.tokens(TGT.SELF, 1, TOK.DEFENSE),
			]),
			C.optional([C.fx(E.SPEND_MORALE_TO_REINFORCE_UNLESS_OPP_SPENDS, TGT.SELF)]),
		],
		[
			C.when(COND.HAS_MORE_UNROUTED_UNITS_THAN_OPPONENT, [
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			]),
			C.when(COND.OPPONENT_HAS_ROUTABLE_UNITS, [
				C.when(COND.HAS_SPENDABLE_MORALE_DICE, [
					C.optional([
						C.lose_specific_dice(TGT.SELF, 1, DICE.MORALE),
						C.fx(E.ROUT_LOWEST_TIER_OR_SPEND_DICE, TGT.OPPONENT, 1, DICE.MORALE),
					]),
				]),
			]),
		]
	)

	# --- 14004: Locus Bodyguard ---
	C.card(db, ID.GSC_LOCUS_BODYGUARD, "Locus Bodyguard", T.STARTER, [1, 0, 0], [U.NEOPHYTE_HYBRIDS],
		[],
		[C.spawn_reinforcement(1)]
	)

	# --- 14005: Rise as Many ---
	C.card(db, ID.GSC_RISE_AS_MANY, "Rise as Many", T.STARTER, [0, 0, 1], [U.NEOPHYTE_HYBRIDS],
		[
			C.fx(E.RALLY_SPECIFIC_UNIT_TYPE, TGT.SELF, 2, 0, {"gain_per_unit_type": [U.NEOPHYTE_HYBRIDS]}),
			C.choice([
				C.convert_dice(TGT.SELF, 1, DICE.OFFENSE, DICE.MORALE),
				C.convert_dice(TGT.SELF, 1, DICE.DEFENSE, DICE.MORALE),
				C.pass_action(),
			]),
		],
		[
			C.fx(E.GAIN_DICE_PER_SPECIFIC_UNROUTED_UNITS, TGT.SELF, 1, DICE.MORALE, {
				"gain_per_unit_type": [U.NEOPHYTE_HYBRIDS],
				"max_value": 2,
			}),
		]
	)

	# --- 14006: Undivided Devotion (CL0) ---
	C.card(db, ID.GSC_UNDIVIDED_DEVOTION, "Undivided Devotion", T.TIER_0, [0, 1, 1], [U.HYBRID_METAMORPHS],
		[
			C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			C.choice([
				C.fx(E.UNDIVIDED_DEVOTION_SPEND_TWO, TGT.SELF),
				C.spend_dice_for_tokens(DICE.MORALE, TOK.OFFENSE, 2, 1),
				C.pass_action(),
			]),
		],
		[C.rally(1)]
	)

	# --- 14007: Relentless Zeal (CL0) ---
	C.card(db, ID.GSC_RELENTLESS_ZEAL, "Relentless Zeal", T.TIER_0, [1, 0, 1], [U.HYBRID_METAMORPHS],
		[
			C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			C.optional([C.spend_dice_for_tokens(DICE.MORALE, TOK.OFFENSE, 2, 1)]),
			C.optional([C.fx(E.ROUT_UNIT_TO_RALLY_HIGHER_TIER, TGT.SELF)]),
		],
		[
			C.optional([
				C.rout_lowest(TGT.SELF),
				C.tokens(TGT.SELF, 3, TOK.OFFENSE),
			]),
		]
	)

	# --- 14008: Pureborn Uprising (CL0) ---
	C.card(db, ID.GSC_PUREBORN_UPRISING, "Pureborn Uprising", T.TIER_0, [1, 1, 0], [U.HYBRID_METAMORPHS],
		[
			C.choice([
				C.convert_dice(TGT.SELF, 1, DICE.OFFENSE, DICE.MORALE),
				C.convert_dice(TGT.SELF, 1, DICE.DEFENSE, DICE.MORALE),
				C.pass_action(),
			]),
			C.rally(1),
		],
		[C.optional([C.spend_dice_for_tokens(DICE.MORALE, TOK.DEFENSE, 2, 1)])]
	)

	# --- 14009: Cult Is Here (CL0) ---
	C.card(db, ID.GSC_CULT_IS_HERE, "Cult Is Here", T.TIER_0, [1, 0, 1], [U.HYBRID_METAMORPHS],
		[
			C.when(COND.HAS_HEADROOM_AND_CAN_GAIN_MORALE, [
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			], [
				C.choice([
					C.convert_dice(TGT.SELF, 1, DICE.OFFENSE, DICE.MORALE),
					C.convert_dice(TGT.SELF, 1, DICE.DEFENSE, DICE.MORALE),
					C.pass_action(),
				]),
			]),
			C.optional([C.fx(E.SPEND_SPECIFIC_DICE_TO_SPAWN_REINFORCEMENT, TGT.SELF, 1, DICE.MORALE)]),
		],
		[
			C.optional([C.fx(E.SPEND_SPECIFIC_DICE_TO_SPAWN_REINFORCEMENT, TGT.SELF, 1, DICE.MORALE)]),
		]
	)

	# --- 14010: Purestrain Stalker (CL2) ---
	C.card(db, ID.GSC_PURESTRAIN_STALKER, "Purestrain Stalker", T.TIER_2, [2, 0, 0], [U.PURESTRAIN_GENESTEALERS],
		[
			C.tokens(TGT.SELF, 2, TOK.OFFENSE),
			C.fx(E.PRIME_SPEND_DICE_TO_DESTROY_ROUTED, TGT.SELF, 1, DICE.MORALE),
		],
		[
			C.when(COND.OPPONENT_HAS_ROUTABLE_UNITS, [
				C.when(COND.HAS_SPENDABLE_MORALE_DICE, [
					C.optional([
						C.lose_specific_dice(TGT.SELF, 1, DICE.MORALE),
						C.rout_lowest(TGT.OPPONENT),
					]),
				]),
			]),
		]
	)

	# --- 14011: Whispers of the Magus (CL2) ---
	C.card(db, ID.GSC_WHISPERS_OF_THE_MAGUS, "Whispers of the Magus", T.TIER_2, [1, 1, 1], [U.PURESTRAIN_GENESTEALERS],
		[
			C.when(COND.IS_NOT_LAST_COMBAT_ROUND, [
				C.choice([
					C.delay_end([C.convert_dice(TGT.SELF, 1, DICE.OFFENSE, DICE.MORALE)]),
					C.delay_end([C.convert_dice(TGT.SELF, 1, DICE.DEFENSE, DICE.MORALE)]),
					C.pass_action(),
				]),
			], [
				C.delay_end([C.convert_dice(TGT.SELF, 1, DICE.RANDOM, DICE.MORALE)]),
			]),
			C.optional([C.fx(E.SPEND_DICE_TO_ROUT_ENEMY_MAX_TIER, TGT.OPPONENT, 1, DICE.MORALE, {"specific_unit_tier": 1})]),
		],
		[
			C.gain_dice(TGT.SELF, 1),
			C.optional([C.fx(E.SPEND_DICE_TO_RETREAT_ENEMY_SPECIFIC_TIER, TGT.OPPONENT, 1, DICE.MORALE, {
				"specific_unit_tier": 0,
				"destruction_mode": DESTROY.UNROUTED,
			})]),
		]
	)

	# --- 14012: Primus Directive (CL2) ---
	C.card(db, ID.GSC_PRIMUS_DIRECTIVE, "Primus Directive", T.TIER_2, [2, 0, 1], [U.PURESTRAIN_GENESTEALERS],
		[
			C.optional([C.convert_dice(TGT.SELF, 1, DICE.MORALE, DICE.OFFENSE)]),
			C.optional([C.fx(E.SPEND_SPECIFIC_DICE_TO_SPAWN_REINFORCEMENT, TGT.SELF, 1, DICE.OFFENSE)]),
		],
		[
			C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			C.choice([
				C.fx(E.SPEND_ANY_DICE_TO_REMOVE_OPPONENT_DICE, TGT.OPPONENT, 99, DICE.MORALE, {"gain_dice_type": DICE.OFFENSE}),
				C.fx(E.SPEND_ANY_DICE_TO_REMOVE_OPPONENT_DICE, TGT.OPPONENT, 2, DICE.MORALE, {"gain_dice_type": DICE.OFFENSE}),
				C.fx(E.SPEND_ANY_DICE_TO_REMOVE_OPPONENT_DICE, TGT.OPPONENT, 1, DICE.MORALE, {"gain_dice_type": DICE.OFFENSE}),
				C.pass_action(),
			]),
		]
	)

	# --- 14013: Beauty of the Patriarch (CL3) ---
	C.card(db, ID.GSC_BEAUTY_OF_THE_PATRIARCH, "Beauty of the Patriarch", T.TIER_3, [1, 1, 1], [U.THE_PATRIARCH],
		[
			C.choice([
				C.gain_specific_dice(TGT.SELF, 4, DICE.MORALE),
				C.convert_dice(TGT.SELF, 4, DICE.DEFENSE, DICE.MORALE),
				C.convert_dice(TGT.SELF, 2, DICE.DEFENSE, DICE.MORALE),
				C.convert_dice(TGT.SELF, 1, DICE.DEFENSE, DICE.MORALE),
				C.convert_dice(TGT.SELF, 4, DICE.OFFENSE, DICE.MORALE),
				C.convert_dice(TGT.SELF, 2, DICE.OFFENSE, DICE.MORALE),
				C.convert_dice(TGT.SELF, 1, DICE.OFFENSE, DICE.MORALE),
				C.convert_dice(TGT.SELF, 4, DICE.RANDOM, DICE.MORALE),
				C.pass_action(),
			]),
		],
		[C.fx(E.PRIME_START_OF_DAMAGE_STEP_DEF_PER_MORALE, TGT.SELF)]
	)

	# --- 14014: The Purebrood (CL3) ---
	C.card(db, ID.GSC_THE_PUREBROOD, "The Purebrood", T.TIER_3, [2, 1, 0], [U.THE_PATRIARCH],
		[C.fx(E.PRIME_REINFORCEMENT_ON_GROUND_UNIT_DESTROYED, TGT.SELF, 1, 0, {"specific_unit_tier": 1})],
		[
			C.spawn_reinforcement(2),
			C.fx(E.GAIN_TOKENS_FOR_UNROUTED_UNITS_IN_EXCESS_TO_OPPONENT, TGT.SELF, 1, TOK.OFFENSE),
		]
	)
