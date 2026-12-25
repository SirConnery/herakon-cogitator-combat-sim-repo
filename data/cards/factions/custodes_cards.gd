extends RefCounted
class_name CustodesCards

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
	# --- 13001: Dacatarai Stance ---
	C.card(db, ID.CUSTODES_DACATARAI_STANCE, "Dacatarai Stance", T.STARTER, [1, 0, 1], [U.CUSTODIAN_GUARDS, U.CLASSIFIED_CRUISERS],
		[
			C.gain_dice(TGT.SELF, 1),
			C.when(COND.OPPONENT_HAS_MORE_UNROUTED_UNITS, [C.tokens(TGT.SELF, 2, TOK.DEFENSE)]),
		],
		[C.fx(E.ADD_ADDITIONAL_DAMAGE_ON_SUFFERING_DAMAGE, TGT.OPPONENT, 2)]
	)

	# --- 13002: Rendax Stance ---
	C.card(db, ID.CUSTODES_RENDAX_STANCE, "Rendax Stance", T.STARTER, [0, 1, 1], [U.CUSTODIAN_GUARDS, U.CLASSIFIED_CRUISERS],
		[
			C.choice([
				C.gain_dice(TGT.SELF, 1),
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			]),
			C.when(COND.OPPONENT_HAS_UNROUTED_NON_TIER_0_UNIT, [
				C.tokens(TGT.SELF, 1, TOK.OFFENSE),
				C.tokens(TGT.SELF, 1, TOK.DEFENSE),
			]),
		],
		[C.delay_start([C.when(COND.HAS_OFFENCE_DICE_OR_TOKEN, [C.rout_lowest(TGT.OPPONENT)])])]
	)

	# --- 13003: Fight Through Fire ---
	C.card(db, ID.CUSTODES_FIGHT_THROUGH_FIRE, "Fight Through Fire", T.STARTER, [2, 0, 0], [U.CUSTODIAN_GUARDS, U.CLASSIFIED_CRUISERS],
		[C.rout_lowest(TGT.OPPONENT)],
		[
			C.when(COND.IS_NOT_LAST_COMBAT_ROUND, [
				C.delay_next_round([
					C.fx(E.FIGHT_THROUGH_FIRE_NEXT_ROUND_CONVERT, TGT.SELF),
				]),
			]),
		]
	)

	# --- 13004: Stand Your Ground ---
	C.card(db, ID.CUSTODES_STAND_YOUR_GROUND, "Stand Your Ground", T.STARTER, [0, 1, 1], [U.CUSTODIAN_GUARDS],
		[
			C.gain_dice(TGT.SELF, 1),
			C.rally(1),
		],
		[
			C.when(COND.HAS_SPENDABLE_MORALE_DICE, [
				C.optional([
					C.lose_specific_dice(TGT.SELF, 1, DICE.MORALE),
					C.fx(E.PROTECT_UNIT_FROM_ROUT_AND_RETREAT, TGT.SELF, 0),
				]),
			]),
		]
	)

	# --- 13005: Undying Conviction ---
	C.card(db, ID.CUSTODES_UNDYING_CONVICTION, "Undying Conviction", T.STARTER, [1, 1, 0], [U.CUSTODIAN_GUARDS, U.BLADE_CHAMPIONS, U.CLASSIFIED_CRUISERS],
		[
			C.gain_dice(TGT.SELF, 1),
			C.when(COND.OPPONENT_HAS_MORE_UNROUTED_UNITS, [
				C.choice([
					C.tokens(TGT.SELF, 1, TOK.OFFENSE),
					C.tokens(TGT.SELF, 1, TOK.DEFENSE),
					C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
				]),
			]),
		],
		[
			C.choice([
				C.tokens(TGT.SELF, 1, TOK.OFFENSE),
				C.tokens(TGT.SELF, 1, TOK.DEFENSE),
			]),
			C.when(COND.HAS_SPENDABLE_MORALE_DICE, [
				C.optional([
					C.lose_specific_dice(TGT.SELF, 1, DICE.MORALE),
					C.fx(E.PROTECT_UNIT_FROM_ABILITY_DESTRUCTION, TGT.SELF),
				]),
			]),
		]
	)

	# --- 13006: Brave Charge (CL1 / 1st Upgrade Band) ---
	C.card(db, ID.CUSTODES_BRAVE_CHARGE, "Brave Charge", T.TIER_0, [2, 0, 1], [U.BLADE_CHAMPIONS],
		[
			C.gain_specific_dice(TGT.SELF, 1, DICE.OFFENSE),
			C.optional([C.convert_dice(TGT.SELF, 1, DICE.MORALE, DICE.OFFENSE)]),
		],
		[C.fx(E.GAIN_TOKENS_FOR_OPPONENT_UNROUTED_UNITS_IN_EXCESS, TGT.SELF, 1, TOK.OFFENSE)]
	)

	# --- 13007: Inspiring Leader (CL1 / 1st Upgrade Band) ---
	C.card(db, ID.CUSTODES_INSPIRING_LEADER, "Inspiring Leader", T.TIER_0, [0, 1, 2], [U.BLADE_CHAMPIONS, U.CLASSIFIED_CRUISERS],
		[
			C.choice([
				C.gain_dice(TGT.SELF, 1),
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			]),
			C.choice([
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
				C.rally(1),
			]),
		],
		[
			C.choice([
				C.convert_dice(TGT.SELF, 2, DICE.MORALE, DICE.OFFENSE),
				C.convert_dice(TGT.SELF, 1, DICE.MORALE, DICE.OFFENSE),
				C.convert_dice(TGT.SELF, 2, DICE.MORALE, DICE.DEFENSE),
				C.convert_dice(TGT.SELF, 1, DICE.MORALE, DICE.DEFENSE),
				C.pass_action(),
			]),
		]
	)

	# --- 13008: Purge the Weak (CL1 / 1st Upgrade Band) ---
	C.card(db, ID.CUSTODES_PURGE_THE_WEAK, "Purge the Weak", T.TIER_0, [1, 1, 1], [U.BLADE_CHAMPIONS, U.CLASSIFIED_CRUISERS],
		[C.fx(E.PURGE_THE_WEAK_GENERAL_ABILITY, TGT.SELF, 1, TOK.OFFENSE, {"max_value": 3})],
		[C.fx(E.PRIME_PURGE_THE_WEAK_FIRST_ROUT, TGT.SELF)]
	)

	# --- 13009: Defend Our Honour (CL1 / 1st Upgrade Band) ---
	C.card(db, ID.CUSTODES_DEFEND_OUR_HONOUR, "Defend Our Honour", T.TIER_0, [0, 2, 1], [U.BLADE_CHAMPIONS, U.CLASSIFIED_CRUISERS],
		[
			C.choice([
				C.fx(E.GAIN_TOKENS_EQUAL_TO_HIGHEST_UNIT_MORALE, TGT.SELF, 1, TOK.OFFENSE),
				C.fx(E.GAIN_TOKENS_EQUAL_TO_HIGHEST_UNIT_MORALE, TGT.SELF, 1, TOK.DEFENSE),
			]),
		],
		[C.fx(E.PROTECT_UNIT_FROM_ROUT_AND_RETREAT, TGT.SELF, 1, 0, {"gain_per_unit_type": [U.BLADE_CHAMPIONS, U.CLASSIFIED_CRUISERS]})]
	)

	# --- 13010: The Golden Death (CL3 / 2nd Upgrade Band) ---
	C.card(db, ID.CUSTODES_THE_GOLDEN_DEATH, "The Golden Death", T.TIER_2, [3, 0, 1], [U.CONTEMPTOR_GALATUS_DREADNOUGHTS],
		[
			C.gain_dice(TGT.SELF, 1),
			C.optional([C.spend_dice_for_tokens(DICE.OFFENSE, TOK.OFFENSE, 3, 1)]), # Optional opponent retreat skipped
		],
		[C.optional([C.fx(E.ROUT_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS, TGT.SELF, 3, 0, {"specific_unit_tier": 3, "gain_token_type": TOK.OFFENSE})])]
	)

	# --- 13011: Immovable Sentinel (CL3 / 2nd Upgrade Band) ---
	C.card(db, ID.CUSTODES_IMMOVABLE_SENTINEL, "Immovable Sentinel", T.TIER_2, [1, 2, 1], [U.CONTEMPTOR_GALATUS_DREADNOUGHTS, U.MOIRAIDEIS],
		[
			C.choice([
				C.gain_dice(TGT.SELF, 1),
				C.tokens(TGT.SELF, 1, TOK.DEFENSE),
			]),
			C.gain_dice(TGT.SELF, 1), # Optional opponent retreat skipped
		],
		[
			C.fx(E.PREVENT_ROUTING_EXACT_TIER_THIS_ROUND, TGT.SELF, 3),
			C.fx(E.PROTECT_ALL_UNITS_FROM_ABILITY_DESTRUCTION, TGT.SELF),
		]
	)

	# --- 13012: Moved by Honour (CL3 / 2nd Upgrade Band) ---
	C.card(db, ID.CUSTODES_MOVED_BY_HONOUR, "Moved by Honour", T.TIER_2, [2, 1, 1], [U.CONTEMPTOR_GALATUS_DREADNOUGHTS, U.MOIRAIDEIS],
		[
			C.gain_dice(TGT.SELF, 1),
			C.choice([
				C.tokens(TGT.SELF, 1, TOK.OFFENSE),
				C.tokens(TGT.SELF, 1, TOK.DEFENSE),
			]),
			C.rally(1),
		],
		[
			C.when(COND.HAS_AT_LEAST_2_UNITS, [
				C.when(COND.HAS_ROUTED_UNITS, [
					C.optional([
						C.fx(E.RETREAT_LOWEST_TIER, TGT.SELF, 1, 0, {"destruction_mode": DESTROY.ROUTED}),
						C.tokens(TGT.SELF, 2, TOK.OFFENSE),
					]),
				]),
			]),
		]
	)

	# --- 13013: Praise to the Emperor! (CL4 / 3rd Upgrade Band) ---
	C.card(db, ID.CUSTODES_PRAISE_TO_THE_EMPEROR, "Praise to the Emperor!", T.TIER_3, [2, 2, 1], [U.TRAJANN_VALORIS],
		[C.gain_dice(TGT.SELF, 3)],
		[
			C.fx(E.SET_DICE_LIMIT_FOR_COMBAT, TGT.SELF, 12),
			C.gain_dice(TGT.SELF, 1),
		]
	)

	# --- 13014: The Emperor's Spear (CL4 / 3rd Upgrade Band) ---
	C.card(db, ID.CUSTODES_THE_EMPERORS_SPEAR, "The Emperor's Spear", T.TIER_3, [0, 0, 4], [U.TRAJANN_VALORIS],
		[
			C.rally(1),
			C.fx(E.DRAW_COMBAT_CARDS, TGT.SELF, 1),
		],
		[C.fx(E.THE_EMPERORS_SPEAR_UNIT_ABILITY, TGT.SELF)]
	)
