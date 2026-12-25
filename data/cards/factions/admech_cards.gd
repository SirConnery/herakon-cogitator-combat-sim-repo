extends RefCounted
class_name AdmechCards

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
	# --- 10001: Skitarii Rangers ---
	C.card(db, ID.ADMECH_SKITARII_RANGERS, "Skitarii Rangers", T.STARTER, [0, 1, 0], [U.SKITARII, U.ADMECH_ENDURANCE_LIGHT_CRUISERS],
		[
			C.choice([
				C.gain_dice(TGT.SELF, 1),
				C.fx(E.SKITARII_RANGERS_GENERAL_ABILITY, TGT.SELF),
			]),
		],
		[C.tokens(TGT.SELF, 1, TOK.DEFENSE)]
	)

	# --- 10002: Tech-Priest Engineer ---
	C.card(db, ID.ADMECH_TECH_PRIEST_ENGINEER, "Tech-Priest Engineer", T.STARTER, [0, 0, 1], [U.SKITARII, U.ADMECH_ENDURANCE_LIGHT_CRUISERS],
		[
			C.choice([
				C.rally(1),
				C.fx(E.GAIN_OFF_AND_DEF_TOKENS, TGT.SELF, 1),
			]),
		],
		[C.gain_specific_dice(TGT.SELF, 1, DICE.DEFENSE)]
	)

	# --- 10003: Skitarii Vanguard ---
	C.card(db, ID.ADMECH_SKITARII_VANGUARD, "Skitarii Vanguard", T.STARTER, [0, 1, 0], [U.SKITARII, U.ADMECH_ENDURANCE_LIGHT_CRUISERS],
		[C.tokens(TGT.SELF, 2, TOK.DEFENSE)],
		[C.fx(E.ALLOW_ASSIGN_DAMAGE_TO_ROUTED_THIS_ROUND, TGT.SELF)]
	)

	# --- 10004: Sicarian Infiltrators ---
	# Attacking facedown card peek is enabled automatically in engine during choice resolution for this card
	C.card(db, ID.ADMECH_SICARIAN_INFILTRATORS, "Sicarian Infiltrators", T.STARTER, [0, 0, 0], [U.SKITARII, U.ADMECH_ENDURANCE_LIGHT_CRUISERS],
		[
			C.choice([
				C.gain_specific_dice(TGT.SELF, 1, DICE.OFFENSE),
				C.gain_specific_dice(TGT.SELF, 1, DICE.DEFENSE),
			]),
		],
		[
			C.choice([
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
				C.tokens(TGT.SELF, 2, TOK.OFFENSE),
				C.tokens(TGT.SELF, 2, TOK.DEFENSE),
			]),
		]
	)

	# --- 10005: Sicarian Ruststalkers ---
	C.card(db, ID.ADMECH_SICARIAN_RUSTSTALKERS, "Sicarian Ruststalkers", T.STARTER, [1, 0, 0], [U.SKITARII, U.ADMECH_ENDURANCE_LIGHT_CRUISERS],
		[C.gain_specific_dice(TGT.SELF, 1, DICE.OFFENSE)],
		[
			C.choice([
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
				C.fx(E.GAIN_OFFENSE_EQUAL_TO_MAX_UNROUTED_TIER, TGT.SELF),
			]),
		]
	)

	# --- 10006: Transcendent Cogitation ---
	C.card(db, ID.ADMECH_TRANSCENDENT_COGITATION, "Transcendent Cogitation", T.TIER_0, [0, 1, 1], [U.SKITARII, U.ADMECH_ENDURANCE_LIGHT_CRUISERS],
		[],
		[
			C.choice([
				C.fx(E.STEAL_SPECIFIC_DICE, TGT.OPPONENT, 1, DICE.OFFENSE),
				C.fx(E.STEAL_SPECIFIC_DICE, TGT.OPPONENT, 1, DICE.DEFENSE),
				C.fx(E.STEAL_SPECIFIC_DICE, TGT.OPPONENT, 1, DICE.MORALE),
			]),
		]
	)

	# --- 10007: Enhanced Bionics ---
	C.card(db, ID.ADMECH_ENHANCED_BIONICS, "Enhanced Bionics", T.TIER_0, [0, 2, 0], [U.KATAPHRON_BATTLE_SERVITORS, U.ADMECH_ENDURANCE_LIGHT_CRUISERS],
		[
			C.choice([
				C.gain_specific_dice(TGT.SELF, 1, DICE.OFFENSE),
				C.tokens(TGT.SELF, 1, TOK.OFFENSE),
			]),
		],
		[C.fx(E.GAIN_TOKENS_UNLESS_OPPONENT_SPENDS_DICE, TGT.SELF, 2, DICE.DEFENSE, {"gain_token_type": TOK.DEFENSE, "max_spend": 1})]
	)

	# --- 10008: Aggression Override ---
	C.card(db, ID.ADMECH_AGGRESSION_OVERRIDE, "Aggression Override", T.TIER_0, [2, 0, 0], [U.KATAPHRON_BATTLE_SERVITORS, U.ADMECH_ENDURANCE_LIGHT_CRUISERS],
		[
			C.when(COND.HAS_8_DICE, [
				C.tokens(TGT.SELF, 1, TOK.DEFENSE),
			], [
				C.gain_specific_dice(TGT.SELF, 1, DICE.DEFENSE),
			]),
		],
		[C.fx(E.GAIN_TOKENS_UNLESS_OPPONENT_SPENDS_DICE, TGT.SELF, 2, DICE.OFFENSE, {"gain_token_type": TOK.OFFENSE, "max_spend": 1})]
	)

	# --- 10009: Siphoned Vigour ---
	C.card(db, ID.ADMECH_SIPHONED_VIGOUR, "Siphoned Vigour", T.TIER_0, [1, 1, 0], [],
		[
			C.choice([
				C.rally(1),
				C.convert_dice(TGT.SELF, 1, DICE.OFFENSE, DICE.MORALE),
				C.convert_dice(TGT.SELF, 1, DICE.DEFENSE, DICE.MORALE),
				C.pass_action(),
			]),
			C.choice([
				C.gain_dice(TGT.SELF, 1),
				C.fx(E.SIPHONED_VIGOUR_COPY_UNIT_OR_GAIN_DICE, TGT.SELF),
			]),
		],
		[]
	)

	# --- 10010: Machine Superiority ---
	C.card(db, ID.ADMECH_MACHINE_SUPERIORITY, "Machine Superiority", T.TIER_2, [1, 1, 1], [U.ONAGER_DUNECRAWLERS, U.ARK_MECHANICUS_BATTLESHIPS],
		[
			C.choice([
				C.gain_dice(TGT.SELF, 1),
				C.tokens(TGT.SELF, 2, TOK.OFFENSE),
				C.tokens(TGT.SELF, 2, TOK.DEFENSE),
			]),
			C.fx(E.RALLY_ALL_FRIENDLY_UNITS, TGT.SELF),
		],
		[
			C.choice([
				C.convert_dice(TGT.OPPONENT, 2, DICE.OFFENSE, DICE.DEFENSE),
				C.convert_dice(TGT.OPPONENT, 2, DICE.OFFENSE, DICE.MORALE),
				C.convert_dice(TGT.OPPONENT, 2, DICE.DEFENSE, DICE.OFFENSE),
				C.convert_dice(TGT.OPPONENT, 2, DICE.DEFENSE, DICE.MORALE),
				C.convert_dice(TGT.OPPONENT, 2, DICE.MORALE, DICE.OFFENSE),
				C.convert_dice(TGT.OPPONENT, 2, DICE.MORALE, DICE.DEFENSE),
				C.pass_action(),
			]),
		]
	)

	# --- 10011: Manoeuvrable Craft ---
	C.card(db, ID.ADMECH_MANOEUVRABLE_CRAFT, "Manoeuvrable Craft", T.TIER_2, [1, 1, 1], [U.ONAGER_DUNECRAWLERS, U.ARK_MECHANICUS_BATTLESHIPS],
		[
			C.choice([
				C.convert_dice(TGT.SELF, 2, DICE.OFFENSE, DICE.MORALE),
				C.convert_dice(TGT.SELF, 1, DICE.OFFENSE, DICE.MORALE),
				C.pass_action(),
			]),
			C.when(COND.HAS_SPENDABLE_MORALE_DICE, [
				C.optional([C.spend_dice_for_tokens(DICE.MORALE, TOK.DEFENSE, 3, 1)]),
			]),
		],
		[C.fx(E.RETAIN_TOKENS_AT_END_OF_ROUND, TGT.SELF, 0, TOK.DEFENSE)]
	)

	# --- 10012: Elimination Volley ---
	C.card(db, ID.ADMECH_ELIMINATION_VOLLEY, "Elimination Volley", T.TIER_2, [2, 0, 0], [U.SKITARII, U.KATAPHRON_BATTLE_SERVITORS, U.ONAGER_DUNECRAWLERS],
		[C.tokens(TGT.SELF, 1, TOK.OFFENSE)],
		[C.fx(E.ROUT_HIGHEST_TIER_UP_TO_OWN_MAX_UNROUTED_TIER, TGT.OPPONENT, 1)]
	)

	# --- 10013: Machine Spirit's Revenge ---
	# Structure destruction alternative skipped (structures are not simulated)
	C.card(db, ID.ADMECH_MACHINE_SPIRITS_REVENGE, "Machine Spirit's Revenge", T.TIER_3, [0, 2, 2], [U.WARLORD_BATTLE_TITANS, U.ARK_MECHANICUS_BATTLESHIPS],
		[
			C.when(COND.HAS_8_DICE, [
				C.tokens(TGT.SELF, 1, TOK.DEFENSE),
			], [
				C.gain_specific_dice(TGT.SELF, 1, DICE.DEFENSE),
			]),
			C.choice([
				C.convert_dice(TGT.SELF, 2, DICE.OFFENSE, DICE.DEFENSE),
				C.convert_dice(TGT.SELF, 1, DICE.OFFENSE, DICE.DEFENSE),
				C.pass_action(),
			]),
		],
		[
			C.fx(E.PRIME_NO_DAMAGE_TAKEN_ROUT_OPPONENT, TGT.SELF),
			C.optional([C.fx(E.SPEND_ANY_DICE_TO_DESTROY_SPECIFIC_TIER, TGT.OPPONENT, 2, 0, {"specific_unit_tier": 0})]),
		]
	)

	# --- 10014: Rage of the Machine ---
	C.card(db, ID.ADMECH_RAGE_OF_THE_MACHINE, "Rage of the Machine", T.TIER_3, [2, 1, 1], [U.WARLORD_BATTLE_TITANS, U.ARK_MECHANICUS_BATTLESHIPS],
		[C.tokens(TGT.SELF, 3, TOK.OFFENSE)],
		[C.fx(E.RETAIN_TOKENS_AT_END_OF_ROUND, TGT.SELF, 0, TOK.OFFENSE)]
	)
