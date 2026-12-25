extends RefCounted
class_name CardRegistry

# Re-export CardID so CardRegistry.CardID.* remains 100% compatible everywhere
const CardID = CardBuilder.CardID

static var _cached_db: Dictionary = {}


static func get_database() -> Dictionary:
	if not _cached_db.is_empty():
		return _cached_db

	var db: Dictionary = {}

	# --- CARD 0000: Dummy / Discarded Slot ---
	CardBuilder.card(db, 0, "Discarded Slot", CardData.CardTier.STARTER, [0, 0, 0])

	# --- FACTION CARD REGISTRATIONS ---
	SpaceMarinesCards.register(db)
	ChaosCards.register(db)
	OrksCards.register(db)
	EldarCards.register(db)
	ImperialGuardCards.register(db)
	TyranidsCards.register(db)
	NecronsCards.register(db)
	TauCards.register(db)
	# Shadow of War (9-12)
	SistersCards.register(db)
	AdmechCards.register(db)
	DarkEldarCards.register(db)
	InquisitionCards.register(db)
	# The Dying Light (13-16)
	CustodesCards.register(db)
	GscCards.register(db)
	TsCards.register(db)
	VotannCards.register(db)

	validate_database(db)
	_cached_db = db
	return _cached_db


## Runs once at startup (~1 ms) to fail fast on card authoring or cross-registry errors.
static func validate_database(db: Dictionary) -> void:
	for card_id in db:
		var card: CardData = db[card_id]
		assert(card != null, "CardRegistry Error: Null CardData at ID %d!" % card_id)
		assert(card.card_tier != CardData.CardTier.UNASSIGNED,
			"CardRegistry Error: Card '%s' (ID %d) has UNASSIGNED card_tier!" % [card.card_name, card_id])

		for fx in card.general_ability:
			_validate_effect(card, fx)
		for fx in card.unit_ability:
			_validate_effect(card, fx)

	# Cross-check that every card ID referenced in FactionRegistry exists in CardRegistry
	var factions_db: Dictionary = FactionRegistry.get_cached_database()
	for faction_id in factions_db:
		var faction: Dictionary = factions_db[faction_id]
		var fname: String = faction.get("name", str(faction_id))
		for deck_key in ["starting_combat_deck", "upgrade_deck"]:
			for cid in faction.get(deck_key, []):
				assert(db.has(cid), "CardRegistry Error: Faction '%s' %s references missing CardID %d!" % [fname, deck_key, cid])


static func _validate_effect(card: CardData, fx: CardEffect) -> void:
	assert(fx != null, "CardRegistry Error: Null CardEffect on '%s' (ID %d)!" % [card.card_name, card.card_id])

	match fx.effect_type:
		CardData.EffectType.CHOICE:
			assert(not fx.choices.is_empty(), "CardRegistry Error: '%s' (ID %d) has empty CHOICE!" % [card.card_name, card.card_id])
		CardData.EffectType.CONDITIONAL:
			assert(fx.condition_type != CardData.ConditionType.NONE,
				"CardRegistry Error: '%s' (ID %d) CONDITIONAL has ConditionType.NONE!" % [card.card_name, card.card_id])
			assert(not fx.choices.is_empty() or not fx.else_choices.is_empty(),
				"CardRegistry Error: '%s' (ID %d) CONDITIONAL has no then/else effects!" % [card.card_name, card.card_id])
		CardData.EffectType.DELAY_UNTIL_START_OF_DAMAGE_STEP, CardData.EffectType.DELAY_UNTIL_END_OF_DAMAGE_STEP, CardData.EffectType.DELAY_UNTIL_START_OF_NEXT_ROUND:
			assert(not fx.choices.is_empty(), "CardRegistry Error: '%s' (ID %d) DELAY has empty choices!" % [card.card_name, card.card_id])
		CardData.EffectType.CONVERT_DICE_TO_SPECIFIC_DICE:
			assert(fx.value > 0, "CardRegistry Error: '%s' (ID %d) CONVERT_DICE_TO_SPECIFIC_DICE has value <= 0!" % [card.card_name, card.card_id])
			assert(fx.gain_dice_type in [CardData.DicePoolType.OFFENSE, CardData.DicePoolType.DEFENSE, CardData.DicePoolType.MORALE],
				"CardRegistry Error: '%s' (ID %d) CONVERT_DICE_TO_SPECIFIC_DICE missing valid gain_dice_type!" % [card.card_name, card.card_id])
		CardData.EffectType.CONVERT_DICE_TO_RANDOM_DIFFERENT_DICE:
			assert(fx.value > 0, "CardRegistry Error: '%s' (ID %d) CONVERT_DICE_TO_RANDOM_DIFFERENT_DICE has value <= 0!" % [card.card_name, card.card_id])
			assert(fx.pool_type in [CardData.DicePoolType.OFFENSE, CardData.DicePoolType.DEFENSE, CardData.DicePoolType.MORALE],
				"CardRegistry Error: '%s' (ID %d) CONVERT_DICE_TO_RANDOM_DIFFERENT_DICE missing valid pool_type!" % [card.card_name, card.card_id])
		CardData.EffectType.SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS:
			assert(fx.gain_token_type in [CardData.CombatTokenType.OFFENSE, CardData.CombatTokenType.DEFENSE],
				"CardRegistry Error: '%s' (ID %d) SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS missing valid gain_token_type!" % [card.card_name, card.card_id])
		CardData.EffectType.SPEND_TOKEN_TO_GAIN_SPECIFIC_DICE:
			assert(fx.value > 0, "CardRegistry Error: '%s' (ID %d) SPEND_TOKEN_TO_GAIN_SPECIFIC_DICE has value <= 0!" % [card.card_name, card.card_id])
			assert(fx.pool_type in [CardData.CombatTokenType.OFFENSE, CardData.CombatTokenType.DEFENSE],
				"CardRegistry Error: '%s' (ID %d) SPEND_TOKEN_TO_GAIN_SPECIFIC_DICE missing valid CombatTokenType!" % [card.card_name, card.card_id])
			assert(fx.gain_dice_type in [CardData.DicePoolType.OFFENSE, CardData.DicePoolType.DEFENSE, CardData.DicePoolType.MORALE],
				"CardRegistry Error: '%s' (ID %d) SPEND_TOKEN_TO_GAIN_SPECIFIC_DICE missing valid gain_dice_type!" % [card.card_name, card.card_id])
		CardData.EffectType.GAIN_TOKENS_FOR_SPECIFIC_DICE_IN_EXCESS_TO_OPPONENT:
			assert(fx.pool_type in [CardData.DicePoolType.OFFENSE, CardData.DicePoolType.DEFENSE, CardData.DicePoolType.MORALE],
				"CardRegistry Error: '%s' (ID %d) GAIN_TOKENS_FOR_SPECIFIC_DICE_IN_EXCESS_TO_OPPONENT missing valid DicePoolType!" % [card.card_name, card.card_id])
			assert(fx.gain_token_type in [0, CardData.CombatTokenType.OFFENSE, CardData.CombatTokenType.DEFENSE],
				"CardRegistry Error: '%s' (ID %d) GAIN_TOKENS_FOR_SPECIFIC_DICE_IN_EXCESS_TO_OPPONENT missing valid gain_token_type!" % [card.card_name, card.card_id])
		CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS, \
		CardData.EffectType.GAIN_TOKEN_PER_UNROUTED_UNIT, \
		CardData.EffectType.GAIN_TOKEN_PER_SPECIFIC_UNROUTED_UNITS, \
		CardData.EffectType.GAIN_TOKENS_FOR_OPPONENT_UNROUTED_UNITS_IN_EXCESS, \
		CardData.EffectType.GAIN_TOKENS_EQUAL_TO_HIGHEST_UNIT_MORALE:
			assert(fx.pool_type in [CardData.CombatTokenType.OFFENSE, CardData.CombatTokenType.DEFENSE],
				"CardRegistry Error: '%s' (ID %d) token effect has invalid CombatTokenType (%d)!" % [card.card_name, card.card_id, fx.pool_type])
		CardData.EffectType.GAIN_TOKEN_PER_DIFFERENT_TIER_UNROUTED_UNITS, \
		CardData.EffectType.GAIN_TOKENS_FOR_UNROUTED_UNITS_IN_EXCESS_TO_OPPONENT:
			assert(fx.pool_type in [0, CardData.CombatTokenType.OFFENSE, CardData.CombatTokenType.DEFENSE],
				"CardRegistry Error: '%s' (ID %d) splittable token effect has invalid pool_type (%d)!" % [card.card_name, card.card_id, fx.pool_type])
		CardData.EffectType.DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS:
			assert(fx.specific_unit_tier >= -1,
				"CardRegistry Error: '%s' (ID %d) DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS has invalid specific_unit_tier!" % [card.card_name, card.card_id])
			assert(fx.gain_token_type in [CardData.CombatTokenType.OFFENSE, CardData.CombatTokenType.DEFENSE],
				"CardRegistry Error: '%s' (ID %d) DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS missing valid gain_token_type!" % [card.card_name, card.card_id])
		CardData.EffectType.ROUT_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS:
			assert(fx.specific_unit_tier >= 0,
				"CardRegistry Error: '%s' (ID %d) tier-unit-to-tokens effect missing specific_unit_tier!" % [card.card_name, card.card_id])
			assert(fx.gain_token_type in [CardData.CombatTokenType.OFFENSE, CardData.CombatTokenType.DEFENSE],
				"CardRegistry Error: '%s' (ID %d) tier-unit-to-tokens effect missing valid gain_token_type!" % [card.card_name, card.card_id])
		CardData.EffectType.REROLL_SPLIT_TWO_POOLS:
			assert(fx.pool_type in [CardData.DicePoolType.OFFENSE, CardData.DicePoolType.DEFENSE, CardData.DicePoolType.MORALE],
				"CardRegistry Error: '%s' (ID %d) REROLL_SPLIT_TWO_POOLS missing valid pool_type!" % [card.card_name, card.card_id])
			assert(fx.gain_dice_type in [CardData.DicePoolType.OFFENSE, CardData.DicePoolType.DEFENSE, CardData.DicePoolType.MORALE],
				"CardRegistry Error: '%s' (ID %d) REROLL_SPLIT_TWO_POOLS missing valid gain_dice_type!" % [card.card_name, card.card_id])
		CardData.EffectType.SPEND_ANY_DICE_FOR_TOKENS:
			assert(fx.gain_token_type in [CardData.CombatTokenType.OFFENSE, CardData.CombatTokenType.DEFENSE],
				"CardRegistry Error: '%s' (ID %d) SPEND_ANY_DICE_FOR_TOKENS missing valid gain_token_type!" % [card.card_name, card.card_id])
		CardData.EffectType.TRIARCH_PRAETORIANS_UNIT_ABILITY:
			assert(fx.gain_dice_type in [CardData.DicePoolType.OFFENSE, CardData.DicePoolType.DEFENSE, CardData.DicePoolType.MORALE],
				"CardRegistry Error: '%s' (ID %d) TRIARCH_PRAETORIANS_UNIT_ABILITY missing valid gain_dice_type!" % [card.card_name, card.card_id])
			assert(not fx.gain_per_unit_type.is_empty(),
				"CardRegistry Error: '%s' (ID %d) TRIARCH_PRAETORIANS_UNIT_ABILITY missing gain_per_unit_type!" % [card.card_name, card.card_id])
		CardData.EffectType.STEAL_SPECIFIC_DICE:
			assert(fx.pool_type in [CardData.DicePoolType.OFFENSE, CardData.DicePoolType.DEFENSE, CardData.DicePoolType.MORALE],
				"CardRegistry Error: '%s' (ID %d) STEAL_SPECIFIC_DICE missing valid DicePoolType!" % [card.card_name, card.card_id])
		CardData.EffectType.ECSTATIC_CARNAGE_SPEND_FOR_DIE_AND_TOKEN:
			assert(fx.gain_dice_type in [CardData.DicePoolType.OFFENSE, CardData.DicePoolType.DEFENSE, CardData.DicePoolType.MORALE],
				"CardRegistry Error: '%s' (ID %d) ECSTATIC_CARNAGE_SPEND_FOR_DIE_AND_TOKEN missing valid gain_dice_type!" % [card.card_name, card.card_id])
			assert(fx.gain_token_type in [CardData.CombatTokenType.OFFENSE, CardData.CombatTokenType.DEFENSE],
				"CardRegistry Error: '%s' (ID %d) ECSTATIC_CARNAGE_SPEND_FOR_DIE_AND_TOKEN missing valid gain_token_type!" % [card.card_name, card.card_id])
		CardData.EffectType.SWIFT_APPROACH_ABILITY:
			assert(fx.pool_type in [0, CardData.CombatTokenType.OFFENSE, CardData.CombatTokenType.DEFENSE],
				"CardRegistry Error: '%s' (ID %d) SWIFT_APPROACH_ABILITY missing valid pool_type!" % [card.card_name, card.card_id])
		CardData.EffectType.ANCESTORS_ARE_WATCHING_SPAWN, \
		CardData.EffectType.DISCARD_HAND_CARD_FOR_TOKENS:
			assert(fx.pool_type in [CardData.CombatTokenType.OFFENSE, CardData.CombatTokenType.DEFENSE],
				"CardRegistry Error: '%s' (ID %d) token effect missing valid CombatTokenType!" % [card.card_name, card.card_id])
		CardData.EffectType.REROLL_ALL_TWO_POOLS:
			assert(fx.pool_type in [CardData.DicePoolType.OFFENSE, CardData.DicePoolType.DEFENSE, CardData.DicePoolType.MORALE],
				"CardRegistry Error: '%s' (ID %d) REROLL_ALL_TWO_POOLS missing valid pool_type!" % [card.card_name, card.card_id])
			assert(fx.gain_dice_type in [CardData.DicePoolType.OFFENSE, CardData.DicePoolType.DEFENSE, CardData.DicePoolType.MORALE],
				"CardRegistry Error: '%s' (ID %d) REROLL_ALL_TWO_POOLS missing valid gain_dice_type!" % [card.card_name, card.card_id])
		CardData.EffectType.RALLY_SPECIFIC_UNIT_TYPE, \
		CardData.EffectType.GAIN_DICE_PER_SPECIFIC_UNROUTED_UNITS:
			assert(fx.value > 0,
				"CardRegistry Error: '%s' (ID %d) specific-unit effect has value <= 0!" % [card.card_name, card.card_id])
			assert(not fx.gain_per_unit_type.is_empty(),
				"CardRegistry Error: '%s' (ID %d) specific-unit effect missing gain_per_unit_type!" % [card.card_name, card.card_id])
		CardData.EffectType.SPEND_DICE_TO_ROUT_ENEMY_MAX_TIER, \
		CardData.EffectType.SPEND_DICE_TO_RETREAT_ENEMY_SPECIFIC_TIER, \
		CardData.EffectType.SPEND_OPPONENT_DICE_TO_DESTROY_SPECIFIC_TIER:
			assert(fx.pool_type in [CardData.DicePoolType.OFFENSE, CardData.DicePoolType.DEFENSE, CardData.DicePoolType.MORALE],
				"CardRegistry Error: '%s' (ID %d) spend-dice enemy unit effect missing valid DicePoolType!" % [card.card_name, card.card_id])
			assert(fx.specific_unit_tier >= 0,
				"CardRegistry Error: '%s' (ID %d) spend-dice enemy unit effect missing specific_unit_tier!" % [card.card_name, card.card_id])
		CardData.EffectType.SPEND_ANY_DICE_TO_REMOVE_OPPONENT_DICE:
			assert(fx.pool_type in [CardData.DicePoolType.OFFENSE, CardData.DicePoolType.DEFENSE, CardData.DicePoolType.MORALE],
				"CardRegistry Error: '%s' (ID %d) SPEND_ANY_DICE_TO_REMOVE_OPPONENT_DICE missing valid pool_type!" % [card.card_name, card.card_id])
			assert(fx.gain_dice_type in [CardData.DicePoolType.OFFENSE, CardData.DicePoolType.DEFENSE, CardData.DicePoolType.MORALE],
				"CardRegistry Error: '%s' (ID %d) SPEND_ANY_DICE_TO_REMOVE_OPPONENT_DICE missing valid gain_dice_type!" % [card.card_name, card.card_id])
		CardData.EffectType.PRIME_REVIVE_UNIT_TYPE_ROUTED_ON_DESTROY, \
		CardData.EffectType.PRIME_DESTROY_ENEMY_ON_UNIT_TYPE_DESTROYED, \
		CardData.EffectType.REPLACE_UNIT_TYPE_WITH_UNIT_TYPE:
			assert(not fx.gain_per_unit_type.is_empty(),
				"CardRegistry Error: '%s' (ID %d) unit-type effect missing gain_per_unit_type!" % [card.card_name, card.card_id])

	for child in fx.choices:
		_validate_effect(card, child)
	for child in fx.else_choices:
		_validate_effect(card, child)
