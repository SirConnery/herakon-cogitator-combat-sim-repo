extends RefCounted
class_name SistersCards

const C = preload("res://data/cards/card_builder.gd")
const ID = CardBuilder.CardID
const T = CardData.CardTier
const E = CardData.EffectType
const TGT = CardData.TargetType
const DICE = CardData.DicePoolType
const TOK = CardData.CombatTokenType
const COND = CardData.ConditionType
const U = CardData.UnitType
const FILTER = CardData.UnitFilterMode


static func register(db: Dictionary) -> void:
	# --- 9001: Driven Onwards ---
	C.card(db, ID.SOB_DRIVEN_ONWARDS, "Driven Onwards", T.STARTER, [0, 0, 0], [U.SISTERS_REPENTIA, U.SOB_ENDURANCE_LIGHT_CRUISERS],
		[C.gain_specific_dice(TGT.SELF, 2, DICE.OFFENSE)],
		[
			C.fx(E.PRIME_DESTROY_ENEMY_ON_UNIT_TYPE_DESTROYED, TGT.SELF, -1, 1, {
				"gain_per_unit_type": [U.SISTERS_REPENTIA, U.SOB_ENDURANCE_LIGHT_CRUISERS],
				"specific_unit_tier": 0,
			}),
		]
	)

	# --- 9002: Beacon of Faith ---
	C.card(db, ID.SOB_BEACON_OF_FAITH, "Beacon of Faith", T.STARTER, [0, 0, 1], [U.SISTERS_REPENTIA, U.SOB_ENDURANCE_LIGHT_CRUISERS],
		[],
		[
			C.when(COND.IS_GROUND_COMBAT, [
				C.fx(E.REPLACE_UNIT_TYPE_WITH_UNIT_TYPE, TGT.SELF, 1, U.BATTLE_SISTERS, {"gain_per_unit_type": [U.SISTERS_REPENTIA]}),
				C.gain_dice(TGT.SELF, 2),
			], [
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
				C.tokens(TGT.SELF, 2, TOK.DEFENSE),
			]),
		]
	)

	# --- 9003: Guided Retribution ---
	C.card(db, ID.SOB_GUIDED_RETRIBUTION, "Guided Retribution", T.STARTER, [0, 0, 0], [U.SISTERS_REPENTIA, U.SOB_ENDURANCE_LIGHT_CRUISERS],
		[],
		[
			C.choice([
				C.tokens(TGT.SELF, 1, TOK.OFFENSE),
				C.tokens(TGT.SELF, 1, TOK.DEFENSE),
			]),
			C.fx(E.PLAY_RANDOM_CARD_AND_RESOLVE_ABILITIES, TGT.SELF, 1),
		]
	)

	# --- 9004: Holy Trinity ---
	C.card(db, ID.SOB_HOLY_TRINITY, "Holy Trinity", T.STARTER, [0, 1, 1], [U.BATTLE_SISTERS, U.SOB_ENDURANCE_LIGHT_CRUISERS],
		[C.optional([C.fx(E.HOLY_TRINITY_GENERAL_ABILITY, TGT.OPPONENT, 3, DICE.OFFENSE)])],
		[C.fx(E.HOLY_TRINITY_UNIT_ABILITY, TGT.SELF)]
	)

	# --- 9005: Sanctified Charge ---
	C.card(db, ID.SOB_SANCTIFIED_CHARGE, "Sanctified Charge", T.STARTER, [0, 0, 0], [U.SISTERS_REPENTIA, U.SOB_ENDURANCE_LIGHT_CRUISERS],
		[
			C.when(COND.HAS_8_DICE, [
				C.choice([
					C.fx(E.SANCTIFIED_CHARGE_STEP, TGT.SELF, 1, DICE.OFFENSE),
					C.fx(E.SANCTIFIED_CHARGE_STEP, TGT.SELF, 1, DICE.DEFENSE),
					C.fx(E.SANCTIFIED_CHARGE_STEP, TGT.SELF, 1, DICE.MORALE),
				]),
			], [
				C.fx(E.SANCTIFIED_CHARGE_STEP, TGT.SELF, 1, 0),
			]),
			C.when(COND.HAS_8_DICE, [
				C.choice([
					C.fx(E.SANCTIFIED_CHARGE_STEP, TGT.SELF, 2, DICE.OFFENSE),
					C.fx(E.SANCTIFIED_CHARGE_STEP, TGT.SELF, 2, DICE.DEFENSE),
					C.fx(E.SANCTIFIED_CHARGE_STEP, TGT.SELF, 2, DICE.MORALE),
				]),
			], [
				C.fx(E.SANCTIFIED_CHARGE_STEP, TGT.SELF, 2, 0),
			]),
		],
		[C.fx(E.SANCTIFIED_CHARGE_UNIT_ABILITY, TGT.SELF)]
	)

	# --- 9006: Zealot's Passion ---
	C.card(db, ID.SOB_ZEALOTS_PASSION, "Zealot's Passion", T.TIER_0, [1, 1, 1], [U.BATTLE_SISTERS, U.SOB_ENDURANCE_LIGHT_CRUISERS],
		[
			C.tokens(TGT.SELF, 1, TOK.OFFENSE),
			C.lose_specific_dice(TGT.OPPONENT, 1, DICE.MORALE),
		],
		[
			C.fx(E.PREVENT_OPPONENT_RALLY_AND_REINFORCEMENTS_THIS_ROUND, TGT.OPPONENT),
			C.when(COND.IS_DEFENDING, [C.rally(1)]),
		]
	)

	# --- 9007: Martyrdom ---
	C.card(db, ID.SOB_MARTYRDOM, "Martyrdom", T.TIER_0, [0, 1, 1], [U.BATTLE_SISTERS, U.SOB_ENDURANCE_LIGHT_CRUISERS],
		[
			C.choice([
				C.convert_dice(TGT.SELF, 2, DICE.OFFENSE, DICE.MORALE),
				C.convert_dice(TGT.SELF, 1, DICE.OFFENSE, DICE.MORALE),
				C.pass_action(),
			]),
		],
		[C.fx(E.PRIME_MARTYRDOM_EXCESS_DAMAGE_STOP, TGT.SELF, 1, DICE.DEFENSE)]
	)

	# --- 9008: Spiritual Fortitude ---
	C.card(db, ID.SOB_SPIRITUAL_FORTITUDE, "Spiritual Fortitude", T.TIER_0, [0, 1, 0], [U.BATTLE_SISTERS, U.SOB_ENDURANCE_LIGHT_CRUISERS],
		[
			C.choice([
				C.lose_specific_dice(TGT.OPPONENT, 1, DICE.OFFENSE),
				C.lose_specific_dice(TGT.OPPONENT, 1, DICE.MORALE),
			]),
			C.when(COND.IS_DEFENDING, [C.tokens(TGT.OPPONENT, -2, TOK.OFFENSE)]),
		],
		[C.gain_dice(TGT.SELF, 2)]
	)

	# --- 9009: Angelic Descent ---
	C.card(db, ID.SOB_ANGELIC_DESCENT, "Angelic Descent", T.TIER_0, [1, 0, 1], [U.BATTLE_SISTERS, U.SOB_ENDURANCE_LIGHT_CRUISERS],
		[C.fx(E.GAIN_TOKEN_PER_UNROUTED_UNIT, TGT.SELF, 1, TOK.DEFENSE, {"max_spend": FILTER.ALL_UNITS, "max_value": 3})],
		[
			C.tokens(TGT.SELF, 2, TOK.OFFENSE),
			C.fx(E.FORCE_OPPONENT_ASSIGN_DAMAGE_ONE_AT_A_TIME, TGT.OPPONENT),
		]
	)

	# --- 9010: Martyr's Immolation ---
	C.card(db, ID.SOB_MARTYRS_IMMOLATION, "Martyr's Immolation", T.TIER_2, [2, 0, 1], [U.BATTLE_SISTERS, U.EXORCIST_TANKS, U.SOB_ENDURANCE_LIGHT_CRUISERS, U.APOCALYPSE_CLASS_BATTLESHIPS],
		[C.fx(E.MARTYRS_IMMOLATION_GENERAL_ABILITY, TGT.SELF)],
		[
			C.when(COND.HAS_ACTIVE_SOB_HIGH_TIER, [
				C.fx(E.MARTYRS_IMMOLATION_UNIT_ABILITY, TGT.SELF),
			], [
				C.optional([C.spend_dice_for_tokens(DICE.DEFENSE, TOK.OFFENSE, 2, 1)]),
			]),
		]
	)

	# --- 9011: Armoured in Faith ---
	C.card(db, ID.SOB_ARMOURED_IN_FAITH, "Armoured in Faith", T.TIER_2, [1, 2, 0], [U.BATTLE_SISTERS, U.EXORCIST_TANKS, U.SOB_ENDURANCE_LIGHT_CRUISERS, U.APOCALYPSE_CLASS_BATTLESHIPS],
		[
			C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			C.tokens(TGT.SELF, 1, TOK.DEFENSE),
		],
		[
			C.when(COND.HAS_ACTIVE_SOB_HIGH_TIER, [
				C.when(COND.HAS_ACTIVE_SOB_LOW_TIER, [
					C.choice([
						C.fx(E.ARMOURED_IN_FAITH_UNIT_ABILITY, TGT.SELF),
						C.rally(1),
					]),
				], [
					C.fx(E.ARMOURED_IN_FAITH_UNIT_ABILITY, TGT.SELF),
				]),
			], [
				C.rally(1),
			]),
		]
	)

	# --- 9012: Devastating Refrain ---
	# Bastion branch skipped (structures are not simulated)
	C.card(db, ID.SOB_DEVASTATING_REFRAIN, "Devastating Refrain", T.TIER_2, [1, 1, 1], [U.SISTERS_REPENTIA, U.BATTLE_SISTERS, U.SOB_ENDURANCE_LIGHT_CRUISERS],
		[C.fx(E.GAIN_TOKEN_PER_LIVING_UNIT, TGT.OPPONENT, 1, TOK.OFFENSE, {"max_value": 4})],
		[C.gain_dice(TGT.SELF, 1)]
	)

	# --- 9013: Divine Blessing ---
	C.card(db, ID.SOB_DIVINE_BLESSING, "Divine Blessing", T.TIER_3, [1, 1, 2], [U.LIVING_SAINT, U.APOCALYPSE_CLASS_BATTLESHIPS],
		[
			C.choice([
				C.fx(E.SPEND_DEF_OR_MORALE_TO_REMOVE_OPP_OFFENCE, TGT.SELF, 99, DICE.MORALE),
				C.fx(E.SPEND_DEF_OR_MORALE_TO_REMOVE_OPP_OFFENCE, TGT.SELF, 1, DICE.MORALE),
				C.fx(E.SPEND_DEF_OR_MORALE_TO_REMOVE_OPP_OFFENCE, TGT.SELF, 99, DICE.DEFENSE),
				C.fx(E.SPEND_DEF_OR_MORALE_TO_REMOVE_OPP_OFFENCE, TGT.SELF, 1, DICE.DEFENSE),
				C.fx(E.SPEND_DEF_OR_MORALE_TO_REMOVE_OPP_OFFENCE, TGT.SELF, 99, 0),
				C.pass_action(),
			]),
		],
		[C.gain_dice(TGT.SELF, 4)]
	)

	# --- 9014: Divine Smiting ---
	C.card(db, ID.SOB_DIVINE_SMITING, "Divine Smiting", T.TIER_3, [1, 2, 1], [U.LIVING_SAINT, U.APOCALYPSE_CLASS_BATTLESHIPS],
		[
			C.choice([
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
				C.convert_dice(TGT.SELF, 2, DICE.OFFENSE, DICE.MORALE),
				C.convert_dice(TGT.SELF, 1, DICE.OFFENSE, DICE.MORALE),
				C.convert_dice(TGT.SELF, 2, DICE.DEFENSE, DICE.MORALE),
				C.convert_dice(TGT.SELF, 1, DICE.DEFENSE, DICE.MORALE),
				C.convert_dice(TGT.SELF, 2, DICE.RANDOM, DICE.MORALE),
			]),
		],
		[
			C.fx(E.GAIN_TOKEN_PER_SPECIFIC_DICE, TGT.SELF, 1, DICE.MORALE, {"max_spend": TOK.OFFENSE}),
			C.fx(E.IGNORE_ALL_OFFENCE_DICE_THIS_ROUND, TGT.SELF),
		]
	)
