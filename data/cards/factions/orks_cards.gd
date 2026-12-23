extends RefCounted
class_name OrksCards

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
const FILTER = CardData.UnitFilterMode


static func register(db: Dictionary) -> void:
	# --- 3001: Gretchin ---
	C.card(db, ID.ORKS_GRETCHIN, "Gretchin", T.STARTER, [0, 0, 0], [U.ONSLAUGHTS],
		[
			C.tokens(TGT.SELF, 1, TOK.OFFENSE),
			C.tokens(TGT.SELF, 1, TOK.DEFENSE),
			C.reroll(TGT.OPPONENT, 1),
		],
		[
			C.when(COND.HAS_ROUTED_UNITS, [C.destroy_lowest(TGT.SELF, 1, DESTROY.ROUTED)], [C.destroy_lowest(TGT.SELF, 1)]),
			C.when(COND.OPPONENT_HAS_ROUTED_UNITS, [C.destroy_lowest(TGT.OPPONENT, 1, DESTROY.ROUTED)], [C.destroy_lowest(TGT.OPPONENT, 1)]),
		]
	)

	# --- 3002: Mek Boyz ---
	C.card(db, ID.ORKS_MEK_BOYZ, "Mek Boyz", T.STARTER, [0, 0, 1], [U.ORK_BOYZ, U.ONSLAUGHTS],
		[C.gain_dice(TGT.SELF, 1)],
		[C.fx(E.DISCARD_STEAL_ICONS, TGT.OPPONENT)]
	)

	# --- 3003: Ard Boyz ---
	C.card(db, ID.ORKS_ARD_BOYZ, "Ard Boyz", T.STARTER, [0, 2, 0], [U.ORK_BOYZ],
		[C.reroll_all(TGT.SELF, DICE.OFFENSE)],
		[C.fx(E.REROLL_SPECIFIC_DICE_FOR_EACH_UNIT, TGT.OPPONENT, U.ORK_BOYZ, DICE.OFFENSE)]
	)

	# --- 3004: Shoota Boyz ---
	C.card(db, ID.ORKS_SHOOTA_BOYZ, "Shoota Boyz", T.STARTER, [2, 0, 0], [U.ORK_BOYZ],
		[C.reroll_all(TGT.SELF, DICE.DEFENSE)],
		[C.fx(E.REROLL_SPECIFIC_DICE_FOR_EACH_UNIT, TGT.OPPONENT, U.ORK_BOYZ, DICE.DEFENSE)]
	)

	# --- 3005: Slugga Boyz ---
	C.card(db, ID.ORKS_SLUGGA_BOYZ, "Slugga Boyz", T.STARTER, [1, 1, 0], [U.ORK_BOYZ, U.ONSLAUGHTS],
		[
			C.reroll_all(TGT.SELF, DICE.MORALE),
			C.reroll_all(TGT.OPPONENT, DICE.MORALE),
		],
		[C.rally(1)]
	)

	# --- 3006: Waaagh ---
	C.card(db, ID.ORKS_WAAAGH, "Waaagh", T.TIER_0, [0, 0, 3], [U.ORK_BOYZ, U.ONSLAUGHTS],
		[C.rally(1)],
		[C.fx(E.GAIN_TOKEN_PER_UNROUTED_UNIT, TGT.SELF, 1, TOK.OFFENSE, {"max_spend": FILTER.REQUIRED_TYPES})]
	)

	# --- 3007: Sea of Green ---
	C.card(db, ID.ORKS_SEA_OF_GREEN, "Sea of Green", T.TIER_0, [1, 1, 0], [],
		[
			C.spawn_reinforcement(1),
			C.when(COND.HAS_MORE_UNROUTED_UNITS_THAN_ENEMY, [C.fx(E.ROUT_LOWEST_TIER_OR_SPEND_DICE, TGT.OPPONENT, 1, DICE.MORALE)]),
		],
		[]
	)

	# --- 3008: Mega Nobz ---
	C.card(db, ID.ORKS_MEGA_NOBZ, "Mega Nobz", T.TIER_0, [1, 2, 0], [U.NOBZ, U.ONSLAUGHTS],
		[C.reroll_all(TGT.OPPONENT, DICE.DEFENSE)],
		[C.tokens(TGT.SELF, 1, TOK.DEFENSE)]
	)

	# --- 3009: Biker Nobz ---
	C.card(db, ID.ORKS_BIKER_NOBZ, "Biker Nobz", T.TIER_0, [2, 1, 0], [U.NOBZ, U.ONSLAUGHTS],
		[C.reroll_all(TGT.OPPONENT, DICE.OFFENSE)],
		[C.tokens(TGT.SELF, 1, TOK.OFFENSE)]
	)

	# --- 3010: Weirdboyz ---
	C.card(db, ID.ORKS_WEIRDBOYZ, "Weirdboyz", T.TIER_2, [1, 1, 1], [U.ORK_BOYZ, U.ONSLAUGHTS],
		[
			C.reroll(TGT.SELF, 8),
			C.reroll(TGT.OPPONENT, 8),
		],
		[C.fx(E.MIRROR_OPPONENT_TOKEN_GAINS, TGT.SELF)]
	)

	# --- 3011: Party Wagon ---
	C.card(db, ID.ORKS_PARTY_WAGON, "Party Wagon", T.TIER_2, [1, 2, 0], [U.BATTLE_WAGONS, U.KILL_KROOZERS],
		[C.spawn_reinforcement()],
		[
			C.when(COND.HAS_MORE_UNROUTED_UNITS_THAN_ENEMY, [
				C.tokens(TGT.SELF, 2, TOK.OFFENSE),
				C.tokens(TGT.SELF, 2, TOK.DEFENSE),
			]),
		]
	)

	# --- 3012: Rokkit Wagon ---
	C.card(db, ID.ORKS_ROKKIT_WAGON, "Rokkit Wagon", T.TIER_2, [3, 0, 0], [U.BATTLE_WAGONS, U.KILL_KROOZERS],
		[],
		[C.tokens(TGT.SELF, 3, TOK.OFFENSE)]
	)

	# --- 3013: Snapper Gargant ---
	C.card(db, ID.ORKS_SNAPPER_GARGANT, "Snapper Gargant", T.TIER_3, [4, 1, 0], [U.GARGANTS, U.KILL_KROOZERS],
		[],
		[C.fx(E.DISCARD_BEST_FACEUP_CARD, TGT.OPPONENT, 1)]
	)

	# --- 3014: Smasher Gargant ---
	C.card(db, ID.ORKS_SMASHER_GARGANT, "Smasher Gargant", T.TIER_3, [2, 3, 0], [U.GARGANTS, U.KILL_KROOZERS],
		[],
		[C.fx(E.DESTROY_OR_SPEND_DICE_BASED_ON_TIER, TGT.OPPONENT)]
	)
