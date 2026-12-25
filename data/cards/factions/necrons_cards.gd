extends RefCounted
class_name NecronsCards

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
	# --- 7001: Attack Subroutines ---
	C.card(db, ID.NECRON_ATTACK_SUBROUTINES, "Attack Subroutines", T.STARTER, [2, 0, 0], [U.NECRON_WARRIORS, U.HARVEST_SHIPS],
		[],
		[C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE)]
	)

	# --- 7002: Warrior Phalanx ---
	C.card(db, ID.NECRON_WARRIOR_PHALANX, "Warrior Phalanx", T.STARTER, [0, 2, 0], [U.NECRON_WARRIORS, U.HARVEST_SHIPS],
		[],
		[C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE)]
	)

	# --- 7003: Foretelling Cryptek ---
	C.card(db, ID.NECRON_FORETELLING_CRYPTEK, "Foretelling Cryptek", T.STARTER, [0, 0, 1], [],
		[
			C.choice([
				C.gain_specific_dice(TGT.SELF, 1, DICE.OFFENSE),
				C.gain_specific_dice(TGT.SELF, 1, DICE.DEFENSE),
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			]),
			C.when(COND.IS_GROUND_COMBAT, [
				C.when(COND.HAS_SPENDABLE_MORALE_DICE, [
					C.optional([
						C.lose_specific_dice(TGT.SELF, 1, DICE.MORALE),
						C.spawn_unit(U.IMMORTALS, 1),
					]),
				]),
			]),
		],
		[]
	)

	# --- 7004: Flayed Ones ---
	C.card(db, ID.NECRON_FLAYED_ONES, "Flayed Ones", T.STARTER, [1, 0, 0], [U.NECRON_WARRIORS, U.HARVEST_SHIPS],
		[C.tokens(TGT.SELF, 2, TOK.OFFENSE)],
		[
			C.when(COND.OPPONENT_HAS_MORALE_DICE, [
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
				C.lose_specific_dice(TGT.OPPONENT, 1, DICE.MORALE),
			]),
		]
	)

	# --- 7005: Everlasting Conquest ---
	C.card(db, ID.NECRON_EVERLASTING_CONQUEST, "Everlasting Conquest", T.STARTER, [0, 0, 0], [U.NECRON_WARRIORS, U.IMMORTALS, U.HARVEST_SHIPS],
		[
			C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			C.rally(1),
		],
		[
			C.choice([
				C.fx(E.GAIN_DICE_PER_SPECIFIC_DICE, TGT.SELF, 1, DICE.MORALE, {"gain_dice_type": DICE.OFFENSE}),
				C.fx(E.GAIN_DICE_PER_SPECIFIC_DICE, TGT.SELF, 1, DICE.MORALE, {"gain_dice_type": DICE.DEFENSE}),
				C.fx(E.GAIN_DICE_PER_SPECIFIC_DICE, TGT.SELF, 1, DICE.MORALE, {"gain_dice_type": 0}),
			]),
		]
	)

	# --- 7006: Canoptek Swarm ---
	C.card(db, ID.NECRON_CANOPTEK_SWARM, "Canoptek Swarm", T.TIER_0, [1, 0, 1], [],
		[
			C.gain_dice(TGT.SELF, 1),
			C.spawn_reinforcement(1),
		],
		[]
	)

	# --- 7007: Destroyers ---
	C.card(db, ID.NECRON_DESTROYERS, "Destroyers", T.TIER_0, [2, 0, 1], [U.IMMORTALS, U.HARVEST_SHIPS],
		[
			C.choice([
				C.spend_dice_for_tokens(DICE.DEFENSE, TOK.OFFENSE, 2, 1),
				C.spend_dice_for_tokens(DICE.MORALE, TOK.OFFENSE, 2, 1),
				C.pass_action(),
			]),
		],
		[C.when(COND.OPPONENT_HAS_ROUTED_UNITS, [C.tokens(TGT.SELF, 2, TOK.OFFENSE)])]
	)

	# --- 7008: Lychguard ---
	C.card(db, ID.NECRON_LYCHGUARD, "Lychguard", T.TIER_0, [0, 2, 1], [U.IMMORTALS, U.HARVEST_SHIPS],
		[
			C.when(COND.HAS_ROUTABLE_UNITS, [
				C.when(COND.OPPONENT_HAS_ROUTABLE_UNITS, [
					C.optional([
						C.fx(E.ROUT_LOWEST_TIER, TGT.SELF, 1),
						C.fx(E.ROUT_LOWEST_TIER, TGT.OPPONENT, 1),
					]),
				]),
			]),
		],
		[C.when(COND.OPPONENT_HAS_ROUTED_UNITS, [C.tokens(TGT.SELF, 2, TOK.DEFENSE)])]
	)

	# --- 7009: Overlord's Will ---
	C.card(db, ID.NECRON_OVERLORDS_WILL, "Overlord's Will", T.TIER_0, [0, 0, 3], [],
		[
			C.rally(1),
			C.choice([
				C.reroll(TGT.SELF, 2, DICE.OFFENSE),
				C.reroll(TGT.SELF, 2, DICE.DEFENSE),
				C.reroll(TGT.SELF, 2, DICE.MORALE),
				C.pass_action(),
			]),
		],
		[]
	)

	# --- 7010: Monolith Phalanx ---
	C.card(db, ID.NECRON_MONOLITH_PHALANX, "Monolith Phalanx", T.TIER_2, [2, 1, 0], [U.MONOLITHS, U.CAIRN_TOMB_SHIPS],
		[C.fx(E.PRIME_NO_DAMAGE_TAKEN_RETREAT_UNIT, TGT.SELF, 1)],
		[C.tokens(TGT.SELF, 3, TOK.DEFENSE)]
	)

	# --- 7011: Doomsday Phalanx ---
	C.card(db, ID.NECRON_DOOMSDAY_PHALANX, "Doomsday Phalanx", T.TIER_2, [3, 0, 0], [U.MONOLITHS, U.CAIRN_TOMB_SHIPS],
		[C.lose_specific_dice(TGT.OPPONENT, 1, DICE.DEFENSE)],
		[C.delay_start([C.fx(E.DESTROY_ON_ROUT_OR_SPEND, TGT.OPPONENT, 1, DICE.DEFENSE)])]
	)

	# --- 7012: Triarch Praetorians ---
	C.card(db, ID.NECRON_TRIARCH_PRAETORIANS, "Triarch Praetorians", T.TIER_2, [1, 1, 1], [U.NECRON_WARRIORS, U.HARVEST_SHIPS],
		[
			C.choice([
				C.rally(1),
				C.spawn_reinforcement(1),
			]),
		],
		[
			C.choice([
				C.fx(E.TRIARCH_PRAETORIANS_UNIT_ABILITY, TGT.SELF, 1, 0, {"gain_dice_type": DICE.OFFENSE, "gain_per_unit_type": [U.NECRON_WARRIORS, U.HARVEST_SHIPS]}),
				C.fx(E.TRIARCH_PRAETORIANS_UNIT_ABILITY, TGT.SELF, 1, 0, {"gain_dice_type": DICE.DEFENSE, "gain_per_unit_type": [U.NECRON_WARRIORS, U.HARVEST_SHIPS]}),
				C.fx(E.TRIARCH_PRAETORIANS_UNIT_ABILITY, TGT.SELF, 1, 0, {"gain_dice_type": DICE.MORALE, "gain_per_unit_type": [U.NECRON_WARRIORS, U.HARVEST_SHIPS]}),
				C.pass_action(),
			]),
		]
	)

	# --- 7013: Shard of the Deceiver ---
	C.card(db, ID.NECRON_SHARD_OF_THE_DECEIVER, "Shard of the Deceiver", T.TIER_3, [1, 1, 2], [U.CTAN_SHARDS],
		[C.fx(E.PLAY_TOP_CARD_OF_COMBAT_DECK_DO_NOT_RESOLVE_ABILITIES, TGT.SELF)],
		[]
	)

	# --- 7014: Shard of the Nightbringer ---
	C.card(db, ID.NECRON_SHARD_OF_THE_NIGHTBRINGER, "Shard of the Nightbringer", T.TIER_3, [2, 1, 0], [U.CTAN_SHARDS, U.CAIRN_TOMB_SHIPS],
		[
			C.choice([
				C.tokens(TGT.SELF, 3, TOK.OFFENSE),
				C.fx(E.DESTROY_SPECIFIC_TIER_PRIORITIZE_UNROUTED_FIRST, TGT.OPPONENT, 1, 0, {"specific_unit_tier": 0}),
			]),
		],
		[
			C.choice([
				C.fx(E.DESTROY_SPECIFIC_TIER_PRIORITIZE_UNROUTED_FIRST, TGT.OPPONENT, 1, 0, {"specific_unit_tier": 1}),
				C.fx(E.DESTROY_SPECIFIC_TIER_PRIORITIZE_UNROUTED_FIRST, TGT.OPPONENT, 1, 0, {"specific_unit_tier": 0}),
			]),
		]
	)
