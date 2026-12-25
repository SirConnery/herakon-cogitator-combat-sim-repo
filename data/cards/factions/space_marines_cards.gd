extends RefCounted
class_name SpaceMarinesCards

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
	# --- 1001: Ambush ---
	C.card(db, ID.SM_AMBUSH, "Ambush", T.STARTER, [1, 0, 0], [U.SCOUTS, U.STRIKE_CRUISERS],
		[C.tokens(TGT.SELF, 2, TOK.OFFENSE)],
		[C.fx(E.DESTROY_ON_ROUT_OR_SPEND, TGT.OPPONENT, 1, DICE.MORALE)]
	)

	# --- 1002: Reconnaissance ---
	C.card(db, ID.SM_RECONNAISSANCE, "Reconnaissance", T.STARTER, [0, 1, 0], [],
		[
			C.choice([
				C.tokens(TGT.SELF, 2, TOK.OFFENSE),
				C.tokens(TGT.SELF, 2, TOK.DEFENSE),
			]),
		],
		[]
	)

	# --- 1003: Fury of Ultramar ---
	C.card(db, ID.SM_FURY_OF_THE_ULTRAMAR, "Fury of Ultramar", T.STARTER, [1, 0, 0], [U.SPACE_MARINES, U.STRIKE_CRUISERS],
		[
			C.reroll(TGT.OPPONENT, 1, DICE.DEFENSE),
			C.choice([
				C.reroll(TGT.SELF, 1, DICE.DEFENSE),
				C.pass_action(),
			]),
		],
		[
			C.choice([
				C.tokens(TGT.OPPONENT, -2, TOK.DEFENSE),
				C.lose_specific_dice(TGT.OPPONENT, 1, DICE.DEFENSE),
			]),
		]
	)

	# --- 1004: Blessed Power Armour ---
	C.card(db, ID.SM_BLESSED_POWER_ARMOUR, "Blessed Power Armour", T.STARTER, [0, 1, 0], [U.SPACE_MARINES, U.STRIKE_CRUISERS],
		[C.tokens(TGT.SELF, 2, TOK.DEFENSE)],
		[
			C.choice([
				C.convert_dice(TGT.SELF, 2, DICE.OFFENSE, DICE.DEFENSE),
				C.convert_dice(TGT.SELF, 2, DICE.MORALE, DICE.DEFENSE),
				C.convert_dice(TGT.SELF, 2, DICE.RANDOM, DICE.DEFENSE),
				C.pass_action(),
			]),
		]
	)

	# --- 1005: Faith in the Emperor ---
	C.card(db, ID.SM_COMBAT_FAITH_IN_EMPEROR, "Faith in the Emperor", T.STARTER, [0, 0, 1], [U.SCOUTS, U.SPACE_MARINES, U.STRIKE_CRUISERS],
		[C.gain_dice(TGT.SELF, 1)],
		[
			C.choice([
				C.rally(1),
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			]),
		]
	)

	# --- 1006: Hold the Line ---
	C.card(db, ID.SM_HOLD_THE_LINE, "Hold the Line", T.TIER_0, [0, 1, 1], [U.SPACE_MARINES, U.STRIKE_CRUISERS],
		[
			C.tokens(TGT.SELF, 2, TOK.DEFENSE),
			C.when(COND.IS_DEFENDING, [C.rally(1)]),
		],
		[
			C.choice([
				C.gain_specific_dice(TGT.SELF, 1, DICE.DEFENSE),
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			]),
		]
	)

	# --- 1007: Glory and Death ---
	C.card(db, ID.SM_GLORY_AND_DEATH, "Glory and Death", T.TIER_0, [1, 0, 1], [U.SPACE_MARINES, U.STRIKE_CRUISERS],
		[
			C.tokens(TGT.SELF, 2, TOK.OFFENSE),
			C.when(COND.IS_ATTACKING, [C.rally(1)]),
		],
		[C.fx(E.CHOICE, TGT.OPPONENT, 0, 0, {"choices": [C.lose_specific_dice(TGT.OPPONENT, 1, DICE.DEFENSE), C.lose_specific_dice(TGT.OPPONENT, 1, DICE.MORALE)]})]
	)

	# --- 1008: Drop Pod Assault ---
	C.card(db, ID.SM_DROP_POD_ASSAULT, "Drop Pod Assault", T.TIER_0, [1, 1, 0], [U.SPACE_MARINES],
		[C.gain_dice(TGT.SELF, 1)],
		[
			C.when(COND.IS_GROUND_COMBAT_AND_HAS_MORALE_DICE, [
				C.lose_specific_dice(TGT.SELF, 1, DICE.MORALE),
				C.spawn_unit(U.SPACE_MARINES, 1),
			]),
		]
	)

	# --- 1009: Veteran Scouts ---
	C.card(db, ID.SM_VETERAN_SCOUTS, "Veteran Scouts", T.TIER_0, [1, 1, 1], [U.SCOUTS, U.STRIKE_CRUISERS],
		[
			C.choice([
				C.fx(E.GAIN_TOKEN_PER_SPECIFIC_DICE, TGT.SELF, 1, DICE.MORALE, {"max_spend": TOK.OFFENSE}),
				C.fx(E.GAIN_TOKEN_PER_SPECIFIC_DICE, TGT.SELF, 1, DICE.MORALE, {"max_spend": TOK.DEFENSE}),
				C.fx(E.GAIN_TOKEN_PER_SPECIFIC_DICE, TGT.SELF, 1, DICE.MORALE, {"max_spend": 0}),
			]),
		],
		[]
	)

	# --- 1010: Show No Fear ---
	C.card(db, ID.SM_SHOW_NO_FEAR, "Show No Fear", T.TIER_2, [0, 2, 1], [U.SPACE_MARINES, U.STRIKE_CRUISERS],
		[C.fx(E.PREVENT_ROUTING_THIS_ROUND, TGT.SELF)],
		[
			C.when(COND.HAS_MORALE_AND_RALLYABLE_UNITS, [
				C.lose_specific_dice(TGT.SELF, 1, DICE.MORALE),
				C.rally_all(),
			]),
		]
	)

	# --- 1011: Break the Line ---
	C.card(db, ID.SM_BREAK_THE_LINE, "Break the Line", T.TIER_2, [1, 2, 0], [U.LAND_RAIDERS, U.BATTLE_BARGES],
		[
			C.when(COND.HAS_SPENDABLE_MORALE_DICE, [
				C.choice([
					C.convert_dice(TGT.SELF, 3, DICE.MORALE, DICE.OFFENSE),
					C.convert_dice(TGT.SELF, 3, DICE.MORALE, DICE.DEFENSE),
					C.convert_dice_random(TGT.SELF, 3, DICE.MORALE),
					C.pass_action(),
				]),
			]),
		],
		[C.fx(E.DISCARD_WORST_FACEUP_CARD, TGT.OPPONENT, 1)]
	)

	# --- 1012: Armoured Advance ---
	C.card(db, ID.SM_ARMOURED_ADVANCE, "Armoured Advance", T.TIER_2, [2, 1, 0], [U.LAND_RAIDERS, U.BATTLE_BARGES],
		[C.gain_dice(TGT.SELF, 1)],
		[C.fx(E.ADDITIONAL_ASSESS_DAMAGE_STEP_THIS_ROUND, TGT.SELF)]
	)

	# --- 1013: Emperor's Might ---
	C.card(db, ID.SM_EMPERORS_MIGHT, "Emperor's Might", T.TIER_3, [3, 0, 0], [U.WARLORD_TITANS, U.BATTLE_BARGES],
		[C.gain_dice(TGT.SELF, 2)],
		[
			C.choice([
				C.spend_dice_for_tokens(DICE.OFFENSE, TOK.OFFENSE, 2),
				C.spend_dice_for_tokens(DICE.OFFENSE, TOK.OFFENSE, 2, 1),
				C.pass_action(),
			]),
		]
	)

	# --- 1014: Emperor's Glory ---
	C.card(db, ID.SM_EMPERORS_GLORY, "Emperor's Glory", T.TIER_3, [0, 2, 2], [U.WARLORD_TITANS, U.BATTLE_BARGES],
		[C.gain_dice(TGT.SELF, 2)],
		[
			C.rally_all(),
			C.choice([
				C.fx(E.CONVERT_SAFE_DICE_TO_MORALE, TGT.SELF, 0),
				C.fx(E.CONVERT_SAFE_DICE_TO_MORALE, TGT.SELF, 1),
				C.pass_action(),
			]),
		]
	)
