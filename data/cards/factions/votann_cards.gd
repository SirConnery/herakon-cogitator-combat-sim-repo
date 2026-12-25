extends RefCounted
class_name VotannCards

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
	# --- 16001: Weavefield Protection ---
	C.card(db, ID.VOTANN_WEAVEFIELD_PROTECTION, "Weavefield Protection", T.STARTER, [0, 1, 0], [],
		[
			C.fx(E.GAIN_TOKEN_PER_UNROUTED_UNIT, TGT.SELF, 1, TOK.DEFENSE, {"max_spend": FILTER.ALL_UNITS}),
			C.spend_token_for_dice(TOK.DEFENSE, DICE.DEFENSE, 1),
		],
		[]
	)

	# --- 16002: Medipack Supplies ---
	C.card(db, ID.VOTANN_MEDIPACK_SUPPLIES, "Medipack Supplies", T.STARTER, [0, 0, 1], [U.HEARTHKYN_WARRIORS, U.BASTION_COMMERCE_VESSELS],
		[
			C.gain_specific_dice(TGT.SELF, 1, DICE.DEFENSE),
			C.fx(E.INCREASE_UNITS_HEALTH_FOR_THIS_ROUND, TGT.SELF, 1),
			C.delay_end([C.fx(E.RESTORE_UNITS_HEALTH_MODIFIER, TGT.SELF)]),
		],
		[
			C.when(COND.HAS_DEFENCE_DICE_AND_HAS_ROUTED_UNITS, [
				C.optional([
					C.lose_specific_dice(TGT.SELF, 1, DICE.DEFENSE),
					C.rally(1),
					C.tokens(TGT.SELF, 1, TOK.DEFENSE),
				]),
			]),
		]
	)

	# --- 16003: Call for Backup ---
	C.card(db, ID.VOTANN_CALL_FOR_BACKUP, "Call for Backup", T.STARTER, [0, 0, 1], [U.HEARTHKYN_WARRIORS, U.BASTION_COMMERCE_VESSELS],
		[
			C.optional([C.fx(E.SPEND_SPECIFIC_DICE_TO_SPAWN_REINFORCEMENT, TGT.SELF, 1, DICE.DEFENSE)]),
		],
		[C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE)]
	)

	# --- 16004: Suppressive Fire ---
	C.card(db, ID.VOTANN_SUPPRESSIVE_FIRE, "Suppressive Fire", T.STARTER, [1, 0, 0], [U.HEARTHKYN_WARRIORS, U.EINHYR_HEARTHGUARDS, U.BASTION_COMMERCE_VESSELS],
		[C.gain_specific_dice(TGT.SELF, 1, DICE.OFFENSE)],
		[
			C.when(COND.HAS_MORE_OFFENCE_DICE_THAN_OPPONENT, [
				C.choice([
					C.convert_dice(TGT.SELF, 1, DICE.DEFENSE, DICE.OFFENSE),
					C.convert_dice(TGT.SELF, 1, DICE.MORALE, DICE.OFFENSE),
					C.pass_action(),
				]),
			]),
		]
	)

	# --- 16005: Scan for Enemies ---
	C.card(db, ID.VOTANN_SCAN_FOR_ENEMIES, "Scan for Enemies", T.STARTER, [1, 0, 0], [U.HEARTHKYN_WARRIORS, U.BASTION_COMMERCE_VESSELS],
		[
			C.when(COND.IS_NOT_LAST_COMBAT_ROUND, [
				C.choice([
					C.tokens(TGT.SELF, 2, TOK.OFFENSE),
					C.delay_next_round([C.tokens(TGT.SELF, 2, TOK.OFFENSE)]),
				]),
			], [C.tokens(TGT.SELF, 2, TOK.OFFENSE)]),
		],
		[C.fx(E.DISCARD_OPPONENT_TOP_DECK_CARD_AND_GAIN_ICON_AS_DICE, TGT.OPPONENT)]
	)

	# --- 16006: The Hearth Burns ---
	C.card(db, ID.VOTANN_THE_HEARTH_BURNS, "The Hearth Burns", T.TIER_0, [0, 1, 1], [U.HEARTHKYN_WARRIORS, U.EINHYR_HEARTHGUARDS, U.BASTION_COMMERCE_VESSELS],
		[C.gain_specific_dice(TGT.SELF, 2, DICE.MORALE)],
		[
			C.when(COND.HAS_MORE_MORALE_THAN_OPPONENT, [
				C.choice([
					C.fx(E.GAIN_TOKENS_FOR_SPECIFIC_DICE_IN_EXCESS_TO_OPPONENT, TGT.SELF, 1, DICE.MORALE, {"gain_token_type": TOK.OFFENSE}),
					C.fx(E.GAIN_TOKENS_FOR_SPECIFIC_DICE_IN_EXCESS_TO_OPPONENT, TGT.SELF, 1, DICE.MORALE, {"gain_token_type": TOK.DEFENSE}),
					C.fx(E.GAIN_TOKENS_FOR_SPECIFIC_DICE_IN_EXCESS_TO_OPPONENT, TGT.SELF, 1, DICE.MORALE, {"gain_token_type": 0}),
				]),
			]),
		]
	)

	# --- 16007: Scanned Shot ---
	C.card(db, ID.VOTANN_SCANNED_SHOT, "Scanned Shot", T.TIER_0, [1, 0, 1], [U.EINHYR_HEARTHGUARDS, U.BASTION_COMMERCE_VESSELS],
		[C.fx(E.DISCARD_HAND_CARD_FOR_TOKENS, TGT.SELF, 2, TOK.OFFENSE)],
		[C.fx(E.ADD_ADDITIONAL_DAMAGE_INCREASE_FOR_THIS_ROUND, TGT.SELF, 1)]
	)

	# --- 16008: It's Kin ---
	C.card(db, ID.VOTANN_ITS_KIN, "It's Kin", T.TIER_0, [0, 2, 0], [U.HEARTHKYN_WARRIORS, U.HERNKYN_PIONEERS, U.BASTION_COMMERCE_VESSELS],
		[
			C.choice([
				C.convert_dice(TGT.SELF, 1, DICE.DEFENSE, DICE.MORALE),
				C.convert_dice(TGT.SELF, 1, DICE.MORALE, DICE.DEFENSE),
			]),
		],
		[
			C.when(COND.HAS_AT_LEAST_2_OFFENCE_DICE, [
				C.optional([
					C.lose_specific_dice(TGT.SELF, 1, DICE.OFFENSE),
					C.convert_dice(TGT.SELF, 1, DICE.OFFENSE, DICE.MORALE),
				]),
			]),
			C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
		]
	)

	# --- 16009: Pragmatic Withdrawal ---
	C.card(db, ID.VOTANN_PRAGMATIC_WITHDRAWAL, "Pragmatic Withdrawal", T.TIER_0, [2, 0, 0], [U.HEARTHKYN_WARRIORS, U.EINHYR_HEARTHGUARDS, U.BASTION_COMMERCE_VESSELS],
		[], # Optional strategic retreat (skipped in combat-only sim, like T'au Tactical Retreat)
		[
			C.choice([
				C.spend_dice_for_tokens(DICE.OFFENSE, TOK.OFFENSE, 3, 1),
				C.spend_dice_for_tokens(DICE.MORALE, TOK.OFFENSE, 3, 1),
				C.pass_action(),
			]),
		]
	)

	# --- 16010: Iron Concussion ---
	C.card(db, ID.VOTANN_IRON_CONCUSSION, "Iron Concussion", T.TIER_0, [1, 1, 0], [U.EINHYR_HEARTHGUARDS, U.BASTION_COMMERCE_VESSELS],
		[
			C.choice([
				C.gain_specific_dice(TGT.SELF, 1, DICE.OFFENSE),
				C.gain_specific_dice(TGT.SELF, 1, DICE.DEFENSE),
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			]),
			C.fx(E.DISCARD_RANDOM_CARD_FROM_HAND, TGT.OPPONENT),
		],
		[
			C.lose_specific_dice(TGT.OPPONENT, 1, DICE.MORALE),
			C.tokens(TGT.OPPONENT, -1, TOK.DEFENSE),
		]
	)

	# --- 16011: Armour of the Forge ---
	C.card(db, ID.VOTANN_ARMOUR_OF_THE_FORGE, "Armour of the Forge", T.TIER_2, [0, 2, 1], [U.HERNKYN_PIONEERS, U.STRONGHOLD_COMMERCE_VESSELS],
		[
			C.gain_specific_dice(TGT.SELF, 1, DICE.DEFENSE),
			C.choice([
				C.spend_dice_for_tokens(DICE.DEFENSE, TOK.DEFENSE, 1, 2),
				C.spend_dice_for_tokens(DICE.DEFENSE, TOK.DEFENSE, 1, 1),
				C.pass_action(),
			]),
		],
		[
			C.choice([
				C.gain_specific_dice(TGT.SELF, 1, DICE.DEFENSE),
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			]),
		]
	)

	# --- 16012: Teleport Crest ---
	C.card(db, ID.VOTANN_TELEPORT_CREST, "Teleport Crest", T.TIER_2, [2, 0, 1], [U.HERNKYN_PIONEERS, U.STRONGHOLD_COMMERCE_VESSELS],
		[
			C.gain_specific_dice(TGT.SELF, 1, DICE.OFFENSE),
			C.tokens(TGT.SELF, 1, TOK.OFFENSE),
			C.choice([
				C.reroll(TGT.SELF, 1, DICE.OFFENSE),
				C.reroll(TGT.SELF, 1, DICE.DEFENSE),
				C.reroll(TGT.SELF, 1, DICE.MORALE),
				C.pass_action(),
			]),
		],
		[
			C.tokens(TGT.SELF, 2, TOK.DEFENSE),
			C.fx(E.SWAP_WORST_FACEUP_CARD_WITH_HAND_CARD, TGT.SELF),
		]
	)

	# --- 16013: Swift Approach ---
	C.card(db, ID.VOTANN_SWIFT_APPROACH, "Swift Approach", T.TIER_2, [1, 1, 1], [U.HERNKYN_PIONEERS, U.STRONGHOLD_COMMERCE_VESSELS],
		[
			C.choice([
				C.fx(E.SWIFT_APPROACH_ABILITY, TGT.SELF, 3, TOK.OFFENSE),
				C.fx(E.SWIFT_APPROACH_ABILITY, TGT.SELF, 3, TOK.DEFENSE),
			]),
		],
		[C.fx(E.SWIFT_APPROACH_ABILITY, TGT.SELF, 2, 0)]
	)

	# --- 16014: Void in Our Veins ---
	C.card(db, ID.VOTANN_VOID_IN_OUR_VEINS, "Void in Our Veins", T.TIER_2, [2, 1, 0], [U.STRONGHOLD_COMMERCE_VESSELS],
		[
			C.rally(1),
			C.choice([
				C.convert_dice(TGT.SELF, 1, DICE.MORALE, DICE.OFFENSE),
				C.convert_dice(TGT.SELF, 1, DICE.MORALE, DICE.DEFENSE),
				C.pass_action(),
			]),
		],
		[C.spawn_unit(U.BASTION_COMMERCE_VESSELS, 1)]
	)

	# --- 16015: Ancestors Are Watching ---
	# 50/50 stage-scaled real unit moves in from adjacent area -> if it moves in, gain +3 (Offense) or +3 (Defense)
	C.card(db, ID.VOTANN_ANCESTORS_ARE_WATCHING, "Ancestors Are Watching", T.TIER_3, [2, 2, 0], [U.HEKATON_LAND_FORTRESSES, U.STRONGHOLD_COMMERCE_VESSELS],
		[],
		[
			C.choice([
				C.fx(E.ANCESTORS_ARE_WATCHING_SPAWN, TGT.SELF, 3, TOK.OFFENSE),
				C.fx(E.ANCESTORS_ARE_WATCHING_SPAWN, TGT.SELF, 3, TOK.DEFENSE),
			]),
		]
	)

	# --- 16016: Eye of the Ancestors ---
	C.card(db, ID.VOTANN_EYE_OF_THE_ANCESTORS, "Eye of the Ancestors", T.TIER_3, [1, 1, 2], [U.HEKATON_LAND_FORTRESSES, U.STRONGHOLD_COMMERCE_VESSELS],
		[
			C.choice([
				C.gain_specific_dice(TGT.SELF, 1, DICE.OFFENSE),
				C.gain_specific_dice(TGT.SELF, 1, DICE.DEFENSE),
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			]),
			C.fx(E.DRAW_COMBAT_CARDS, TGT.SELF, 1),
		],
		[
			C.choice([
				C.lose_specific_dice(TGT.OPPONENT, 1, DICE.OFFENSE),
				C.lose_specific_dice(TGT.OPPONENT, 1, DICE.DEFENSE),
				C.lose_specific_dice(TGT.OPPONENT, 1, DICE.MORALE),
			]),
			C.choice([
				C.lose_specific_dice(TGT.OPPONENT, 1, DICE.OFFENSE),
				C.lose_specific_dice(TGT.OPPONENT, 1, DICE.DEFENSE),
				C.lose_specific_dice(TGT.OPPONENT, 1, DICE.MORALE),
			]),
			C.choice([
				C.lose_specific_dice(TGT.OPPONENT, 1, DICE.OFFENSE),
				C.lose_specific_dice(TGT.OPPONENT, 1, DICE.DEFENSE),
				C.lose_specific_dice(TGT.OPPONENT, 1, DICE.MORALE),
			]),
		]
	)

	# --- 16017: Return to Ancestors ---
	C.card(db, ID.VOTANN_RETURN_TO_ANCESTORS, "Return to Ancestors", T.TIER_3, [3, 0, 0], [U.HEKATON_LAND_FORTRESSES, U.STRONGHOLD_COMMERCE_VESSELS],
		[
			C.choice([
				C.convert_dice(TGT.SELF, 2, DICE.DEFENSE, DICE.OFFENSE),
				C.convert_dice(TGT.SELF, 1, DICE.DEFENSE, DICE.OFFENSE),
				C.convert_dice(TGT.SELF, 2, DICE.MORALE, DICE.OFFENSE),
				C.convert_dice(TGT.SELF, 1, DICE.MORALE, DICE.OFFENSE),
				C.pass_action(),
			]),
		],
		[C.fx(E.PRIME_MATERIEL_REFUND_MINUS_ONE, TGT.SELF)]
	)
