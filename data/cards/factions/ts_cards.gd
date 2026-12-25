extends RefCounted
class_name TsCards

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
	# --- 15001: Staff of Change ---
	C.card(db, ID.TS_STAFF_OF_CHANGE, "Staff of Change", T.STARTER, [1, 0, 0], [U.TZAANGORS, U.RUBRICIAN_FRIGATES],
		[
			C.choice([
				C.tokens(TGT.SELF, 1, TOK.OFFENSE),
				C.tokens(TGT.SELF, 1, TOK.DEFENSE),
			]),
			C.when(COND.IS_ATTACKING, [C.fx(E.SWAP_OPPONENT_FACEDOWN_CARD, TGT.OPPONENT)]),
		],
		[
			C.choice([
				C.gain_dice(TGT.SELF, 1),
				C.tokens(TGT.SELF, 2, TOK.DEFENSE),
			]),
		]
	)

	# --- 15002: Change of Plans ---
	C.card(db, ID.TS_CHANGE_OF_PLANS, "Change of Plans", T.STARTER, [0, 0, 1], [U.TZAANGORS, U.RUBRICIAN_FRIGATES],
		[
			C.when(COND.IS_ATTACKING, [
				C.choice([
					C.gain_dice(TGT.SELF, 1),
					C.lose_specific_dice(TGT.OPPONENT, 1, DICE.MORALE),
				]),
			]),
			C.when(COND.IS_DEFENDING, [C.fx(E.CHANGE_OF_PLANS_DEFEND_PLAY_CARD, TGT.SELF)]),
		],
		[
			C.gain_dice(TGT.SELF, 1),
			C.tokens(TGT.SELF, 2, TOK.DEFENSE),
		]
	)

	# --- 15003: Embrace the Chaos ---
	C.card(db, ID.TS_EMBRACE_THE_CHAOS, "Embrace the Chaos", T.STARTER, [0, 0, 1], [U.TZAANGORS, U.RUBRICIAN_FRIGATES],
		[
			C.gain_dice(TGT.SELF, 1),
			C.choice([
				C.reroll(TGT.SELF, 2, DICE.OFFENSE),
				C.reroll(TGT.SELF, 2, DICE.DEFENSE),
				C.reroll(TGT.SELF, 2, DICE.MORALE),
				C.pass_action(),
			]),
		],
		[
			C.when(COND.HAS_AT_LEAST_2_UNITS, [
				C.when(COND.HAS_ROUTED_UNITS, [
					C.optional([C.fx(E.EMBRACE_THE_CHAOS_SELF_RETREAT, TGT.SELF)]),
				]),
			]),
			C.when(COND.OPPONENT_HAS_NO_ROUTED_UNITS, [
				C.fx(E.EMBRACE_THE_CHAOS_OPP_PENALTY, TGT.OPPONENT),
			]),
		]
	)

	# --- 15004: Replace Casualties ---
	C.card(db, ID.TS_REPLACE_CASUALTIES, "Replace Casualties", T.STARTER, [0, 1, 1], [U.TZAANGORS, U.RUBRICIAN_FRIGATES],
		[C.optional([C.convert_dice(TGT.SELF, 1, DICE.OFFENSE, DICE.MORALE)])],
		[C.fx(E.PRIME_REPLACE_CASUALTIES, TGT.SELF, 0)]
	)

	# --- 15005: Riddled by Dust ---
	C.card(db, ID.TS_RIDDLED_BY_DUST, "Riddled by Dust", T.STARTER, [1, 0, 0], [U.TZAANGORS, U.RUBRIC_MARINES, U.RUBRICIAN_FRIGATES],
		[C.fx(E.RIDDLED_BY_DUST_GENERAL_ABILITY, TGT.OPPONENT)],
		[C.tokens(TGT.SELF, 2, TOK.OFFENSE)]
	)

	# --- 15006: Swarm of Tzaangor (CL0) ---
	C.card(db, ID.TS_SWARM_OF_TZAANGOR, "Swarm of Tzaangor", T.TIER_0, [1, 0, 0], [U.TZAANGORS],
		[C.spawn_reinforcement(1)],
		[C.fx(E.GAIN_TOKEN_PER_SPECIFIC_UNROUTED_UNITS, TGT.SELF, 1, TOK.OFFENSE, {"gain_per_unit_type": [U.TZAANGORS]})]
	)

	# --- 15007: Terrifying Illusion (CL0) ---
	C.card(db, ID.TS_TERRIFYING_ILLUSION, "Terrifying Illusion", T.TIER_0, [0, 1, 0], [U.TZAANGORS, U.RUBRIC_MARINES, U.RUBRICIAN_FRIGATES],
		[
			C.choice([
				C.gain_specific_dice(TGT.SELF, 1, DICE.OFFENSE),
				C.gain_specific_dice(TGT.SELF, 1, DICE.DEFENSE),
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			]),
			C.when(COND.OPPONENT_HAS_ROUTABLE_UNITS, [
				C.when(COND.HAS_SPENDABLE_MORALE_DICE, [
					C.optional([
						C.lose_specific_dice(TGT.SELF, 1, DICE.MORALE),
						C.rout_lowest(TGT.OPPONENT),
					]),
				]),
			]),
		],
		[
			C.when(COND.OPPONENT_HAS_AT_LEAST_2_UNITS, [
				C.fx(E.RETREAT_LOWEST_TIER, TGT.OPPONENT, 1, 0, {"destruction_mode": DESTROY.ROUTED}),
			]),
		]
	)

	# --- 15008: All Is Dust (CL0) ---
	C.card(db, ID.TS_ALL_IS_DUST, "All Is Dust", T.TIER_0, [1, 0, 1], [U.RUBRIC_MARINES, U.RUBRICIAN_FRIGATES],
		[C.fx(E.PRIME_REVIVE_UNIT_TYPE_ROUTED_ON_DESTROY, TGT.SELF, 1, 0, {"gain_per_unit_type": [U.RUBRIC_MARINES]})],
		[
			C.choice([
				C.gain_dice(TGT.SELF, 1),
				C.tokens(TGT.SELF, 2, TOK.OFFENSE),
			]),
		]
	)

	# --- 15009: Dark Portal (CL0) ---
	C.card(db, ID.TS_DARK_PORTAL, "Dark Portal", T.TIER_0, [1, 1, 0], [U.TZAANGORS, U.RUBRIC_MARINES, U.RUBRICIAN_FRIGATES],
		[
			C.when(COND.IS_GROUND_COMBAT, [
				C.choice([
					C.spawn_unit(U.TZAANGORS, 1),
					C.spawn_unit(U.RUBRIC_MARINES, 1),
				]),
			]),
			# Optional strategic teleport-out to friendly world skipped in combat-only sim
		],
		[
			C.optional([C.convert_dice(TGT.SELF, 1, DICE.OFFENSE, DICE.MORALE)]),
			C.optional([C.spend_dice_for_tokens(DICE.DEFENSE, TOK.DEFENSE, 2, 1)]),
		]
	)

	# --- 15010: Renewal of Death (CL2) ---
	C.card(db, ID.TS_RENEWAL_OF_DEATH, "Renewal of Death", T.TIER_2, [1, 1, 1], [U.EXALTED_SORCERERS],
		[
			C.tokens(TGT.SELF, 2, TOK.OFFENSE),
			C.fx(E.PRIME_RESCUE_DESTROYED_UNITS_THIS_ROUND, TGT.SELF),
		],
		[
			C.fx(E.INCREASE_UNITS_HEALTH_FOR_THIS_ROUND, TGT.SELF, 1, 0, {"gain_per_unit_type": [U.RUBRIC_MARINES]}),
			C.delay_end([C.fx(E.RESTORE_UNITS_HEALTH_MODIFIER, TGT.SELF)]),
			C.optional([
				C.destroy_lowest(TGT.SELF, 1),
				C.spawn_reinforcement(2),
			]),
		]
	)

	# --- 15011: Return to Dust (CL2) ---
	C.card(db, ID.TS_RETURN_TO_DUST, "Return to Dust", T.TIER_2, [2, 0, 1], [U.EXALTED_SORCERERS, U.SILVER_TOWERS],
		[
			C.when(COND.IS_NOT_LAST_COMBAT_ROUND, [
				C.choice([
					C.tokens(TGT.SELF, 2, TOK.OFFENSE),
					C.fx(E.PRIME_GAIN_TOKENS_NEXT_ROUND_PER_DAMAGE_SUFFERED, TGT.SELF, 1, TOK.OFFENSE, {"max_value": 4}),
				]),
			], [
				C.tokens(TGT.SELF, 2, TOK.OFFENSE),
			]),
		],
		[
			C.fx(E.INCREASE_UNITS_HEALTH_FOR_THIS_ROUND, TGT.SELF, 1, 0, {"gain_per_unit_type": [U.RUBRIC_MARINES]}),
			C.delay_end([C.fx(E.RESTORE_UNITS_HEALTH_MODIFIER, TGT.SELF)]),
			C.fx(E.PRIME_SPEND_DIE_TO_REVIVE_ROUTED_ON_DESTROY, TGT.SELF, 1, 0, {"max_value": 1}),
		]
	)

	# --- 15012: Dark Influence (CL2) ---
	C.card(db, ID.TS_DARK_INFLUENCE, "Dark Influence", T.TIER_2, [0, 2, 0], [U.EXALTED_SORCERERS, U.SILVER_TOWERS],
		[
			C.when(COND.OPPONENT_HAS_ROUTABLE_UNITS, [
				C.when(COND.HAS_SPENDABLE_MORALE_DICE, [
					C.optional([
						C.lose_specific_dice(TGT.SELF, 1, DICE.MORALE),
						C.rout_lowest(TGT.OPPONENT),
					]),
				]),
			]),
			C.choice([
				C.convert_dice(TGT.OPPONENT, 1, DICE.OFFENSE, DICE.MORALE),
				C.convert_dice(TGT.OPPONENT, 1, DICE.DEFENSE, DICE.MORALE),
				C.pass_action(),
			]),
		],
		[
			C.fx(E.INCREASE_UNITS_HEALTH_FOR_THIS_ROUND, TGT.SELF, 1, 0, {"gain_per_unit_type": [U.RUBRIC_MARINES]}),
			C.delay_end([C.fx(E.RESTORE_UNITS_HEALTH_MODIFIER, TGT.SELF)]),
			C.fx(E.SPEND_OPPONENT_DICE_TO_DESTROY_SPECIFIC_TIER, TGT.OPPONENT, 1, DICE.MORALE, {"specific_unit_tier": 0}),
		]
	)

	# --- 15013: Deadly Demise (CL3) ---
	C.card(db, ID.TS_DEADLY_DEMISE, "Deadly Demise", T.TIER_3, [3, 0, 0], [U.LORDS_OF_CHANGE, U.SILVER_TOWERS],
		[
			C.gain_dice(TGT.SELF, 1),
			C.choice([
				C.reroll(TGT.SELF, 3, DICE.OFFENSE),
				C.reroll(TGT.SELF, 3, DICE.DEFENSE),
				C.reroll(TGT.SELF, 3, DICE.MORALE),
				C.pass_action(),
			]),
		],
		[
			C.tokens(TGT.SELF, 2, TOK.OFFENSE),
			C.fx(E.PRIME_DESTROY_ENEMY_ON_UNIT_TYPE_DESTROYED, TGT.SELF, 1, 0, {"gain_per_unit_type": [U.LORDS_OF_CHANGE]}),
		]
	)

	# --- 15014: Chaotic Future (CL3) ---
	C.card(db, ID.TS_CHAOTIC_FUTURE, "Chaotic Future", T.TIER_3, [1, 1, 1], [U.LORDS_OF_CHANGE, U.SILVER_TOWERS],
		[C.tokens(TGT.SELF, 2, TOK.DEFENSE)],
		[
			C.optional([
				C.fx(E.REROLL_ALL_DICE_AND_GAIN_MATCHING_TOKENS, TGT.SELF),
				C.choice([
					C.reroll_all(TGT.SELF, DICE.OFFENSE),
					C.reroll_all(TGT.SELF, DICE.DEFENSE),
					C.reroll_all(TGT.SELF, DICE.MORALE),
					C.fx(E.REROLL_ALL_TWO_POOLS, TGT.SELF, 0, DICE.OFFENSE, {"gain_dice_type": DICE.DEFENSE}),
					C.fx(E.REROLL_ALL_TWO_POOLS, TGT.SELF, 0, DICE.OFFENSE, {"gain_dice_type": DICE.MORALE}),
					C.fx(E.REROLL_ALL_TWO_POOLS, TGT.SELF, 0, DICE.DEFENSE, {"gain_dice_type": DICE.MORALE}),
					C.pass_action(),
				]),
			]),
		]
	)
