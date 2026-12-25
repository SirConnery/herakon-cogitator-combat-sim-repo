extends RefCounted
class_name InquisitionCards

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
	# --- 12001: Blinding Salvo ---
	# Fx.VALUE = 0 blocks General abilities on opponent's next revealed combat card
	C.card(db, ID.INQ_BLINDING_SALVO, "Blinding Salvo", T.STARTER, [1, 1, 0], [],
		[
			C.when(COND.IS_ATTACKING, [
				C.fx(E.BLOCK_OPPONENT_NEXT_CARD_ABILITY_BLOCK, TGT.OPPONENT, 0),
			], [
				C.gain_dice(TGT.SELF, 1),
			]),
		],
		[]
	)

	# --- 12002: Shadow Assignment ---
	C.card(db, ID.INQ_SHADOW_ASSIGNMENT, "Shadow Assignment", T.STARTER, [0, 0, 0], [U.STORMTROOPERS, U.ROGUE_TRADERS],
		[
			C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			C.rally(1),
		],
		[
			C.when(COND.HAS_MORE_MORALE_THAN_OPPONENT, [
				C.fx(E.ROUT_OR_SPEND_EITHER_CHOICE, TGT.OPPONENT, 1, DICE.RANDOM),
			]),
		]
	)

	# --- 12003: Psyker Shield ---
	C.card(db, ID.INQ_PSYKER_SHIELD, "Psyker Shield", T.STARTER, [0, 1, 0], [U.DEATHWATCH, U.ROGUE_TRADERS],
		[C.tokens(TGT.SELF, 2, TOK.DEFENSE)],
		[C.fx(E.SPEND_TOKENS_TO_SPAWN_REINFORCEMENT, TGT.SELF, 2, TOK.DEFENSE)]
	)

	# --- 12004: Unquestionable Wisdom ---
	C.card(db, ID.INQ_UNQUESTIONABLE_WISDOM, "Unquestionable Wisdom", T.STARTER, [0, 0, 1], [U.STORMTROOPERS, U.ROGUE_TRADERS],
		[
			C.choice([
				C.gain_specific_dice(TGT.SELF, 1, DICE.OFFENSE),
				C.gain_specific_dice(TGT.SELF, 1, DICE.DEFENSE),
			]),
		],
		[C.fx(E.DISCARD_HAND_CARD_GAIN_ICONS_THIS_ROUND, TGT.SELF)]
	)

	# --- 12005: Frenzon Implants ---
	# Only spend 2 Offense tokens on Rounds 1-2 when holding >= 2 Morale dice (skip on Round 3)
	C.card(db, ID.INQ_FRENZON_IMPLANTS, "Frenzon Implants", T.STARTER, [1, 0, 0], [U.STORMTROOPERS, U.ROGUE_TRADERS],
		[C.tokens(TGT.SELF, 2, TOK.OFFENSE)],
		[
			C.when(COND.IS_NOT_LAST_COMBAT_ROUND, [
				C.when(COND.HAS_AT_LEAST_2_MORALE_DICE, [
					C.fx(E.SPEND_TOKENS_TO_CONVERT_ALL_DICE, TGT.SELF, 2, TOK.OFFENSE, {"gain_dice_type": DICE.OFFENSE, "max_spend": DICE.MORALE}),
				]),
			]),
		]
	)

	# --- 12006: Sanctioned Psyker ---
	C.card(db, ID.INQ_SANCTIONED_PSYKER, "Sanctioned Psyker", T.TIER_0, [1, 1, 0], [U.STORMTROOPERS, U.ROGUE_TRADERS],
		[C.fx(E.SANCTIONED_PSYKER_GENERAL_ABILITY, TGT.OPPONENT)],
		[C.fx(E.SANCTIONED_PSYKER_UNIT_ABILITY, TGT.OPPONENT, 2)]
	)

	# --- 12007: Unflinching Crusaders ---
	C.card(db, ID.INQ_UNFLINCHING_CRUSADERS, "Unflinching Crusaders", T.TIER_0, [0, 2, 0], [U.DEATHWATCH, U.ROGUE_TRADERS],
		[C.tokens(TGT.SELF, 2, TOK.OFFENSE)],
		[
			C.when(COND.IS_DEFENDING, [C.rally(1)]),
			C.fx(E.UNFLINCHING_CRUSADERS_UNIT_ABILITY, TGT.OPPONENT),
		]
	)

	# --- 12008: Relentless Assault ---
	C.card(db, ID.INQ_RELENTLESS_ASSAULT, "Relentless Assault", T.TIER_0, [2, 0, 0], [U.DEATHWATCH, U.ROGUE_TRADERS],
		[C.tokens(TGT.SELF, 2, TOK.DEFENSE)],
		[
			C.when(COND.IS_ATTACKING, [C.rally(1)]),
			C.optional([C.spend_dice_for_tokens(DICE.DEFENSE, TOK.OFFENSE, 2, 1)]),
		]
	)

	# --- 12009: Faith Guidance ---
	# Fx.VALUE = 1 blocks Unit abilities on opponent's next revealed combat card; Defending skips optional retreat and gains 1 die
	C.card(db, ID.INQ_FAITH_GUIDANCE, "Faith Guidance", T.TIER_0, [0, 0, 3], [],
		[
			C.when(COND.IS_ATTACKING, [
				C.fx(E.BLOCK_OPPONENT_NEXT_CARD_ABILITY_BLOCK, TGT.OPPONENT, 1),
			], [
				C.gain_dice(TGT.SELF, 1),
			]),
		],
		[]
	)

	# --- 12010: Lidless Stare ---
	C.card(db, ID.INQ_LIDLESS_STARE, "Lidless Stare", T.TIER_2, [2, 0, 1], [U.DEATHWATCH, U.BLACK_SHIPS],
		[C.gain_dice(TGT.SELF, 1)],
		[
			C.optional([
				C.fx(E.LOSE_DICE_MORALE_FIRST, TGT.OPPONENT, 3),
				C.fx(E.LOSE_DICE_MORALE_FIRST, TGT.SELF, 3),
				C.gain_dice(TGT.SELF, 1),
			]),
		]
	)

	# --- 12011: Storm Envoy ---
	# Valkyrie (ground) spawns 1 Stormtrooper; Black Ship (void) strategic movement skipped
	C.card(db, ID.INQ_STORM_ENVOY, "Storm Envoy", T.TIER_2, [1, 2, 0], [U.VALKYRIES],
		[C.fx(E.REROLL_PREFERRED_POOL_TO_REMOVE_OPP_DIE, TGT.OPPONENT, 1, DICE.OFFENSE, {"max_spend": DICE.MORALE})],
		[C.spawn_unit(U.STORMTROOPERS, 1)]
	)

	# --- 12012: Hellstrike Missiles ---
	C.card(db, ID.INQ_HELLSTRIKE_MISSILES, "Hellstrike Missiles", T.TIER_2, [2, 1, 0], [U.VALKYRIES, U.BLACK_SHIPS],
		[C.fx(E.REROLL_PREFERRED_POOL_TO_REMOVE_OPP_DIE, TGT.OPPONENT, 1, DICE.DEFENSE, {"max_spend": DICE.MORALE})],
		[C.destroy_highest(TGT.OPPONENT, 1, DESTROY.ROUTED)]
	)

	# --- 12013: Truesilver Armour ---
	C.card(db, ID.INQ_TRUESILVER_ARMOUR, "Truesilver Armour", T.TIER_3, [0, 2, 2], [U.GREY_KNIGHTS, U.BLACK_SHIPS],
		[
			C.when(COND.IS_NOT_LAST_COMBAT_ROUND, [
				C.when(COND.HAS_8_DICE, [
					C.tokens(TGT.SELF, 2, TOK.DEFENSE),
				], [
					C.gain_specific_dice(TGT.SELF, 1, DICE.DEFENSE),
				]),
			], [
				C.when(COND.CAN_GAIN_DEFENSE_TOKENS, [
					C.tokens(TGT.SELF, 2, TOK.DEFENSE),
				], [
					C.gain_specific_dice(TGT.SELF, 1, DICE.DEFENSE),
				]),
			]),
		],
		[C.fx(E.INCREASE_UNITS_HEALTH_FOR_COMBAT, TGT.SELF, 1)]
	)

	# --- 12014: Deep Strike ---
	C.card(db, ID.INQ_DEEP_STRIKE, "Deep Strike", T.TIER_3, [3, 0, 1], [U.GREY_KNIGHTS, U.BLACK_SHIPS],
		[C.fx(E.DEEP_STRIKE_GENERAL_ABILITY, TGT.SELF)],
		[
			C.when(COND.IS_GROUND_COMBAT, [
				C.fx(E.PRIME_ANY_DAMAGE_DESTROYS_OPPONENT_UNITS, TGT.OPPONENT),
			], [
				C.fx(E.ROUT_HIGHEST_TIER, TGT.OPPONENT, 1),
			]),
		]
	)
