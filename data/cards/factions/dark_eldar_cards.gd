extends RefCounted
class_name DarkEldarCards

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
	# --- 11001: Prey on the Weak ---
	C.card(db, ID.DE_PREY_ON_THE_WEAK, "Prey on the Weak", T.STARTER, [1, 0, 0], [U.KABALITE_WARRIORS, U.VENOM_BLADE_FRIGATES],
		[
			C.choice([
				C.gain_specific_dice(TGT.SELF, 1, DICE.OFFENSE),
				C.fx(E.SPEND_ANY_DIE_TO_RALLY, TGT.SELF, 1),
			]),
		],
		[C.gain_dice(TGT.SELF, 1)]
	)

	# --- 11002: Agents of Vect ---
	# Strategic-layer reinforcement supply gain/discard skipped; Unit always assumes a supply reinforcement token is available
	C.card(db, ID.DE_AGENTS_OF_VECT, "Agents of Vect", T.STARTER, [0, 1, 0], [U.KABALITE_WARRIORS],
		[C.gain_specific_dice(TGT.SELF, 1, DICE.DEFENSE)],
		[C.spawn_reinforcement(1)]
	)

	# --- 11003: Hunt from the Shadows ---
	# Optional retreats (opponent & self) skipped in combat-only sim
	C.card(db, ID.DE_HUNT_FROM_THE_SHADOWS, "Hunt from the Shadows", T.STARTER, [1, 0, 0], [U.KABALITE_WARRIORS, U.VENOM_BLADE_FRIGATES],
		[],
		[C.fx(E.GAIN_TOKEN_PER_SPECIFIC_UNROUTED_UNITS, TGT.SELF, 1, TOK.OFFENSE, {"gain_per_unit_type": [U.KABALITE_WARRIORS, U.VENOM_BLADE_FRIGATES]})]
	)

	# --- 11004: Fuelled by Hatred ---
	C.card(db, ID.DE_FUELLED_BY_HATRED, "Fuelled by Hatred", T.STARTER, [1, 0, 0], [U.KABALITE_WARRIORS, U.WYCHES, U.VENOM_BLADE_FRIGATES],
		[
			C.tokens(TGT.SELF, 1, TOK.OFFENSE),
			C.optional([C.convert_dice(TGT.SELF, 1, DICE.MORALE, DICE.OFFENSE)]),
		],
		[
			C.tokens(TGT.SELF, 1, TOK.DEFENSE),
			C.choice([
				C.reroll(TGT.OPPONENT, 1, DICE.OFFENSE),
				C.reroll(TGT.OPPONENT, 1, DICE.DEFENSE),
				C.reroll(TGT.OPPONENT, 1, DICE.MORALE),
				C.pass_action(),
			]),
		]
	)

	# --- 11005: Winged Strike ---
	C.card(db, ID.DE_WINGED_STRIKE, "Winged Strike", T.STARTER, [0, 0, 1], [U.WYCHES, U.VENOM_BLADE_FRIGATES],
		[
			C.choice([
				C.tokens(TGT.SELF, 1, TOK.OFFENSE),
				C.fx(E.DRAW_COMBAT_CARDS, TGT.SELF, 1),
			]),
		],
		[
			C.choice([
				C.tokens(TGT.SELF, 2, TOK.DEFENSE),
				C.fx(E.PLAY_RANDOM_CARD_DO_NOT_RESOLVE_ABILITIES, TGT.SELF, 1),
			]),
		]
	)

	# --- 11006: Ecstatic Carnage ---
	C.card(db, ID.DE_ECSTATIC_CARNAGE, "Ecstatic Carnage", T.TIER_0, [2, 0, 0], [U.WYCHES, U.VENOM_BLADE_FRIGATES],
		[C.fx(E.GAIN_TOKENS_UNLESS_OPPONENT_SPENDS_DICE, TGT.SELF, 2, DICE.DEFENSE, {"gain_token_type": TOK.OFFENSE, "max_spend": 1})],
		[
			C.choice([
				C.fx(E.ECSTATIC_CARNAGE_SPEND_FOR_DIE_AND_TOKEN, TGT.SELF, 1, 0, {"gain_dice_type": DICE.OFFENSE, "gain_token_type": TOK.DEFENSE}),
				C.fx(E.ECSTATIC_CARNAGE_SPEND_FOR_DIE_AND_TOKEN, TGT.SELF, 1, 0, {"gain_dice_type": DICE.DEFENSE, "gain_token_type": TOK.OFFENSE}),
				C.pass_action(),
			]),
		]
	)

	# --- 11007: Raider Tactics ---
	C.card(db, ID.DE_RAIDER_TACTICS, "Raider Tactics", T.TIER_0, [1, 1, 0], [],
		[
			C.when(COND.IS_ATTACKING, [
				C.tokens(TGT.SELF, 2, TOK.OFFENSE),
				C.fx(E.PRIME_RETREAT_ON_DAMAGE_DESTROY, TGT.SELF, 1),
			], [
				C.tokens(TGT.SELF, 2, TOK.DEFENSE),
				C.fx(E.DESTROY_ON_ROUT_OR_SPEND, TGT.OPPONENT, 1, DICE.MORALE),
			]),
		],
		[]
	)

	# --- 11008: Fire and Fade ---
	# Optional retreat/move unit ability skipped in combat-only sim (matching Eldar Wave Serpent)
	C.card(db, ID.DE_FIRE_AND_FADE, "Fire and Fade", T.TIER_0, [1, 0, 1], [U.KABALITE_WARRIORS, U.VENOM_BLADE_FRIGATES],
		[
			C.choice([
				C.gain_specific_dice(TGT.SELF, 1, DICE.OFFENSE),
				C.gain_specific_dice(TGT.SELF, 1, DICE.DEFENSE),
			]),
		],
		[]
	)

	# --- 11009: Never Stationary ---
	C.card(db, ID.DE_NEVER_STATIONARY, "Never Stationary", T.TIER_0, [0, 2, 0], [U.WYCHES, U.VENOM_BLADE_FRIGATES],
		[
			C.when(COND.IS_ATTACKING, [
				C.fx(E.PREVENT_OPPONENT_GAINING_OFFENSE_TOKENS_THIS_ROUND, TGT.OPPONENT),
			], [
				C.gain_specific_dice(TGT.SELF, 1, DICE.DEFENSE),
				C.tokens(TGT.OPPONENT, -2, TOK.OFFENSE),
			]),
		],
		[C.optional([C.fx(E.SPEND_SPECIFIC_DICE_TO_SPAWN_REINFORCEMENT, TGT.SELF, 1, DICE.MORALE)])]
	)

	# --- 11010: Crucible of Malediction ---
	C.card(db, ID.DE_CRUCIBLE_OF_MALEDICTION, "Crucible of Malediction", T.TIER_2, [2, 1, 0], [],
		[
			C.lose_specific_dice(TGT.OPPONENT, 1, DICE.MORALE),
			C.fx(E.PREVENT_OPPONENT_GAIN_OR_SPEND_MORALE_FOR_COMBAT, TGT.OPPONENT),
		],
		[]
	)

	# --- 11011: Harrowing Embrace ---
	# Opponent declines optional retreat
	C.card(db, ID.DE_HARROWING_EMBRACE, "Harrowing Embrace", T.TIER_2, [0, 2, 1], [U.RAVAGERS, U.DYING_SUNS_BATTLESHIPS],
		[
			C.choice([
				C.lose_specific_dice(TGT.OPPONENT, 1, DICE.OFFENSE),
				C.lose_specific_dice(TGT.OPPONENT, 1, DICE.MORALE),
			]),
		],
		[C.fx(E.HARROWING_EMBRACE_UNIT_ABILITY, TGT.SELF)]
	)

	# --- 11012: Pick Them Apart ---
	# Opponent declines optional retreat and never self-destroys a unit to deny tokens
	C.card(db, ID.DE_PICK_THEM_APART, "Pick Them Apart", T.TIER_2, [2, 0, 1], [U.RAVAGERS, U.DYING_SUNS_BATTLESHIPS],
		[
			C.choice([
				C.lose_specific_dice(TGT.OPPONENT, 1, DICE.DEFENSE),
				C.lose_specific_dice(TGT.OPPONENT, 1, DICE.MORALE),
			]),
		],
		[
			C.tokens(TGT.SELF, 1, TOK.OFFENSE),
			C.tokens(TGT.SELF, 2, TOK.DEFENSE),
		]
	)

	# --- 11013: Rain of Cruelty ---
	# Strategic movement modeled like Drop Pod Assault / Dark Portal (spawn 1 Ravager in ground, 50/50 ship in void) + gain 2 dice
	C.card(db, ID.DE_RAIN_OF_CRUELTY, "Rain of Cruelty", T.TIER_3, [2, 1, 1], [U.RAVAGERS, U.DYING_SUNS_BATTLESHIPS],
		[
			C.when(COND.IS_GROUND_COMBAT, [
				C.spawn_unit(U.RAVAGERS, 1),
				C.gain_dice(TGT.SELF, 2),
			], [
				C.choice([
					C.spawn_unit(U.VENOM_BLADE_FRIGATES, 1),
					C.spawn_unit(U.DYING_SUNS_BATTLESHIPS, 1),
				]),
				C.gain_dice(TGT.SELF, 2),
			]),
		],
		[
			C.when(COND.IS_GROUND_COMBAT, [
				C.spawn_reinforcement(1),
				C.lose_specific_dice(TGT.OPPONENT, 1, DICE.DEFENSE),
			], [
				C.tokens(TGT.SELF, 2, TOK.OFFENSE),
			]),
		]
	)

	# --- 11014: Malicious Frenzy ---
	C.card(db, ID.DE_MALICIOUS_FRENZY, "Malicious Frenzy", T.TIER_3, [1, 1, 1], [U.RAVAGERS, U.DYING_SUNS_BATTLESHIPS],
		[C.fx(E.MALICIOUS_FRENZY_GENERAL_ABILITY, TGT.SELF)],
		[
			C.lose_specific_dice(TGT.OPPONENT, 1, DICE.OFFENSE),
			C.lose_specific_dice(TGT.OPPONENT, 1, DICE.DEFENSE),
			C.lose_specific_dice(TGT.OPPONENT, 1, DICE.MORALE),
		]
	)
