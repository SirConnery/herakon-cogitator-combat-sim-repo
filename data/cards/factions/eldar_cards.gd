extends RefCounted
class_name EldarCards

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
	# --- 4001: Hit and Run ---
	C.card(db, ID.ELDAR_HIT_AND_RUN, "Hit and Run", T.STARTER, [1, 0, 0], [U.ASPECT_WARRIORS, U.HELLEBORE_FRIGATES],
		[C.tokens(TGT.SELF, 2, TOK.OFFENSE)],
		[]
	)

	# --- 4002: Howling Banshees ---
	C.card(db, ID.ELDAR_HOWLING_BANSHEES, "Howling Banshees", T.STARTER, [1, 0, 0], [U.ASPECT_WARRIORS, U.HELLEBORE_FRIGATES],
		[C.gain_dice(TGT.SELF, 1)],
		[
			C.when(COND.HAS_SPENDABLE_MORALE_DICE, [
				C.when(COND.OPPONENT_HAS_ROUTABLE_UNITS, [
					C.optional([
						C.lose_specific_dice(TGT.SELF, 1, DICE.MORALE),
						C.rout_lowest(TGT.OPPONENT),
					]),
				]),
			]),
		]
	)

	# --- 4003: Striking Scorpions ---
	C.card(db, ID.ELDAR_STRIKING_SCORPIONS, "Striking Scorpions", T.STARTER, [0, 1, 0], [U.ASPECT_WARRIORS, U.HELLEBORE_FRIGATES],
		[C.gain_dice(TGT.SELF, 1)],
		[C.lose_dice(TGT.OPPONENT, 1)]
	)

	# --- 4004: Ranger Support ---
	C.card(db, ID.ELDAR_RANGER_SUPPORT, "Ranger Support", T.STARTER, [0, 1, 1], [],
		[
			C.when(COND.IS_ATTACKING, [
				C.tokens(TGT.SELF, 1, TOK.OFFENSE),
				C.tokens(TGT.SELF, 1, TOK.DEFENSE),
			]),
		],
		[]
	)

	# --- 4005: Command of the Autarch ---
	C.card(db, ID.ELDAR_COMMAND_OF_THE_AUTARCH, "Command of the Autarch", T.STARTER, [0, 0, 0], [],
		[
			C.choice([
				C.rally(1),
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			]),
			C.fx(E.PLAY_RANDOM_CARD_DO_NOT_RESOLVE_ABILITIES, TGT.SELF),
		],
		[]
	)

	# --- 4006: Fire Dragon's Vengeance ---
	C.card(db, ID.ELDAR_FIRE_DRAGONS_VENGEANCE, "Fire Dragon's Vengeance", T.TIER_0, [2, 0, 0], [U.ASPECT_WARRIORS, U.HELLEBORE_FRIGATES],
		[C.when(COND.IS_ATTACKING, [C.fx(E.PREVENT_OPPONENT_GAINING_DEFENSE_TOKENS_THIS_ROUND, TGT.OPPONENT)])],
		[C.tokens(TGT.SELF, 2, TOK.DEFENSE)]
	)

	# --- 4007: Swooping Hawks ---
	C.card(db, ID.ELDAR_SWOOPING_HAWKS, "Swooping Hawks", T.TIER_0, [0, 2, 0], [U.ASPECT_WARRIORS, U.HELLEBORE_FRIGATES],
		[C.when(COND.IS_DEFENDING, [C.tokens(TGT.OPPONENT, -3, TOK.OFFENSE)])],
		[
			C.when(COND.HAS_SPENDABLE_MORALE_DICE, [
				C.optional([C.spend_dice_for_tokens(DICE.MORALE, TOK.OFFENSE, 2, 1)]),
			]),
		]
	)

	# --- 4008: Wraithguard Advance ---
	C.card(db, ID.ELDAR_WRAITHGUARD_ADVANCE, "Wraithguard Advance", T.TIER_0, [1, 0, 1], [U.WRAITHGUARDS, U.HELLEBORE_FRIGATES, U.VOID_STALKERS],
		[
			C.choice([
				C.gain_dice(TGT.SELF, 1),
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			]),
			C.convert_dice(TGT.SELF, 2, DICE.DEFENSE, DICE.OFFENSE),
		],
		[C.when(COND.OPPONENT_HAS_ROUTABLE_UNITS, [C.when(COND.OPPONENT_HAS_MORALE_DICE, [C.lose_specific_dice(TGT.OPPONENT, 1, DICE.MORALE)], [C.fx(E.ROUT_LOWEST_TIER, TGT.OPPONENT, 1)])])]
	)

	# --- 4009: Wraithguard Support ---
	C.card(db, ID.ELDAR_WRAITHGUARD_SUPPORT, "Wraithguard Support", T.TIER_0, [0, 1, 1], [U.WRAITHGUARDS, U.HELLEBORE_FRIGATES, U.VOID_STALKERS],
		[
			C.choice([
				C.gain_dice(TGT.SELF, 1),
				C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			]),
			C.convert_dice(TGT.SELF, 2, DICE.OFFENSE, DICE.DEFENSE),
		],
		[
			C.when(COND.HAS_MORALE_AND_RALLYABLE_UNITS, [
				C.lose_specific_dice(TGT.SELF, 1, DICE.MORALE),
				C.rally(1),
			]),
		]
	)

	# --- 4010: Fire Prism ---
	C.card(db, ID.ELDAR_FIRE_PRISM, "Fire Prism", T.TIER_2, [2, 1, 0], [U.FALCONS, U.VOID_STALKERS],
		[C.convert_dice(TGT.SELF, 99, DICE.MORALE, DICE.OFFENSE)],
		[C.when(COND.IS_ATTACKING, [C.tokens(TGT.SELF, 2, TOK.OFFENSE)], [C.tokens(TGT.OPPONENT, -5, TOK.DEFENSE)])]
	)

	# --- 4011: Wave Serpent ---
	C.card(db, ID.ELDAR_WAVE_SERPENT, "Wave Serpent", T.TIER_2, [1, 2, 0], [U.FALCONS, U.VOID_STALKERS],
		[
			C.gain_dice(TGT.SELF, 1),
			C.when(COND.CAN_GAIN_DEFENSE_TOKENS_AND_NOT_IMMUNE, [
				C.when(COND.OPPONENT_HAS_MORALE_DICE, [C.lose_specific_dice(TGT.OPPONENT, 1, DICE.MORALE)], [C.tokens(TGT.SELF, 3, TOK.DEFENSE)]),
			]),
		],
		[]
	)

	# --- 4012: Spiritseer's Guidance ---
	C.card(db, ID.ELDAR_SPRITSEERS_GUIDANCE, "Spiritseer's Guidance", T.TIER_2, [1, 1, 1], [],
		[
			C.gain_specific_dice(TGT.SELF, 1, DICE.MORALE),
			C.when(COND.HAS_UNROUTED_UNITS, [
				C.optional([
					C.fx(E.ROUT_LOWEST_TIER, TGT.SELF, 1),
					C.fx(E.ALL_UNITS_GAIN_DAMAGE_IMMUNITY_THIS_ROUND, TGT.SELF, 1),
				]),
			]),
		],
		[]
	)

	# --- 4013: Holofield Emitter ---
	C.card(db, ID.ELDAR_HOLOFIELD_EMITTER, "Holofield Emitter", T.TIER_3, [1, 2, 1], [U.WARLOCK_TITANS, U.VOID_STALKERS],
		[
			C.gain_dice(TGT.SELF, 1),
			C.fx(E.DRAW_COMBAT_CARDS, TGT.SELF, 1),
		],
		[C.fx(E.PLAY_RANDOM_CARD_DO_NOT_RESOLVE_ABILITIES, TGT.SELF)]
	)

	# --- 4014: Psychic Lance ---
	C.card(db, ID.ELDAR_PSYCHIC_LANCE, "Psychic Lance", T.TIER_3, [2, 1, 0], [U.WARLOCK_TITANS, U.VOID_STALKERS],
		[
			C.gain_dice(TGT.SELF, 1),
			C.fx(E.DISCARD_RANDOM_CARD_FROM_HAND, TGT.OPPONENT),
		],
		[C.fx(E.GAIN_TOKENS_UNLESS_OPPONENT_DISCARDS_FACEUP, TGT.SELF, 4, TOK.OFFENSE)]
	)
