extends RefCounted
class_name CardBuilder

# ==============================================================================
# MASTER CARD ID ENUM (Re-exported as CardRegistry.CardID for compatibility)
# ==============================================================================
enum CardID {
	# --- SPACE MARINES (SM) ---
	SM_AMBUSH                    = 1001,
	SM_RECONNAISSANCE            = 1002,
	SM_FURY_OF_THE_ULTRAMAR      = 1003,
	SM_BLESSED_POWER_ARMOUR      = 1004,
	SM_COMBAT_FAITH_IN_EMPEROR   = 1005,
	SM_HOLD_THE_LINE             = 1006,
	SM_GLORY_AND_DEATH           = 1007,
	SM_DROP_POD_ASSAULT          = 1008,
	SM_VETERAN_SCOUTS            = 1009,
	SM_SHOW_NO_FEAR              = 1010,
	SM_BREAK_THE_LINE            = 1011,
	SM_ARMOURED_ADVANCE          = 1012,
	SM_EMPERORS_MIGHT            = 1013,
	SM_EMPERORS_GLORY            = 1014,

	# --- CHAOS SPACE MARINES (CSM) ---
	CSM_KHORNES_RAGE             = 2001,
	CSM_FOUL_WORSHIP             = 2002,
	CSM_IMPURE_ZEAL              = 2003,
	CSM_DARK_FAITH               = 2004,
	CSM_LURE_OF_CHAOS            = 2005,
	CSM_MARK_OF_KHORNE           = 2006,
	CSM_MARK_OF_NURGLE           = 2007,
	CSM_MARK_OF_SLAANESH         = 2008,
	CSM_MARK_OF_TZEENTCH         = 2009,
	CSM_INHUMAN_STRENGTH         = 2010,
	CSM_DAEMONIC_RESILIENCE      = 2011,
	CSM_CHAOS_UNITED             = 2012,
	CSM_DEATH_AND_DESPAIR        = 2013,
	CSM_CHAOS_VICTORIOUS         = 2014,

	# --- ORKS (ORKS) ---
	ORKS_GRETCHIN                = 3001,
	ORKS_MEK_BOYZ                = 3002,
	ORKS_ARD_BOYZ                = 3003,
	ORKS_SHOOTA_BOYZ             = 3004,
	ORKS_SLUGGA_BOYZ             = 3005,
	ORKS_WAAAGH                  = 3006,
	ORKS_SEA_OF_GREEN            = 3007,
	ORKS_MEGA_NOBZ               = 3008,
	ORKS_BIKER_NOBZ              = 3009,
	ORKS_WEIRDBOYZ               = 3010,
	ORKS_PARTY_WAGON             = 3011,
	ORKS_ROKKIT_WAGON            = 3012,
	ORKS_SNAPPER_GARGANT         = 3013,
	ORKS_SMASHER_GARGANT         = 3014,

	# --- ELDAR ---
	ELDAR_HIT_AND_RUN            = 4001,
	ELDAR_HOWLING_BANSHEES       = 4002,
	ELDAR_STRIKING_SCORPIONS     = 4003,
	ELDAR_RANGER_SUPPORT         = 4004,
	ELDAR_COMMAND_OF_THE_AUTARCH = 4005,
	ELDAR_FIRE_DRAGONS_VENGEANCE = 4006,
	ELDAR_SWOOPING_HAWKS         = 4007,
	ELDAR_WRAITHGUARD_ADVANCE    = 4008,
	ELDAR_WRAITHGUARD_SUPPORT    = 4009,
	ELDAR_FIRE_PRISM             = 4010,
	ELDAR_WAVE_SERPENT           = 4011,
	ELDAR_SPRITSEERS_GUIDANCE    = 4012,
	ELDAR_HOLOFIELD_EMITTER      = 4013,
	ELDAR_PSYCHIC_LANCE          = 4014,

	# --- IMPERIAL GUARD (IG) ---
	IG_FIRE_SUPPORT              = 5001,
	IG_FOR_THE_EMPEROR           = 5002,
	IG_INCOMING                  = 5003,
	IG_IRON_DISCIPLINE           = 5004,
	IG_RATLING_MARKSMEN          = 5005,
	IG_SENTINEL_RECONNAISSANCE   = 5006,
	IG_OGRYN_SHOCK_TROOPS        = 5007,
	IG_BULLGRYN_BULWARK          = 5008,
	IG_MECHANISED_COMBAT_GROUP   = 5009,
	IG_WYVERN_SUPPRESSION_FIRE   = 5010,
	IG_ARMOURED_SPEARHEAD        = 5011,
	IG_COMBINED_ARMS             = 5012,
	IG_HAMMER_OF_THE_EMPEROR     = 5013,
	IG_TITAN_SUPPORT             = 5014,

	# --- TYRANIDS ---
	TYRANID_HORMAGAUNT_BROOD      = 6001,
	TYRANID_GENESTEALER_HYBRIDS   = 6002,
	TYRANID_HIVE_TYRANT           = 6003,
	TYRANID_BURROWING_ORGANISMS   = 6004,
	TYRANID_RAIN_OF_SPORES        = 6005,
	TYRANID_WINGED_HORROR         = 6006,
	TYRANID_RIPPER_SWARMS         = 6007,
	TYRANID_TERMAGANT_BROOD       = 6008,
	TYRANID_WARRIOR_BROOD         = 6009,
	TYRANID_SCYTHING_TALONS       = 6010,
	TYRANID_CRUSHING_CLAWS        = 6011,
	TYRANID_SYNAPTIC_CONTROL      = 6012,
	TYRANID_GLORY_OF_THE_SWARM    = 6013,
	TYRANID_OVERWHELMING_PRESENCE = 6014,

	# --- NECRONS ---
	NECRON_ATTACK_SUBROUTINES       = 7001,
	NECRON_WARRIOR_PHALANX          = 7002,
	NECRON_FORETELLING_CRYPTEK      = 7003,
	NECRON_FLAYED_ONES              = 7004,
	NECRON_EVERLASTING_CONQUEST     = 7005,
	NECRON_CANOPTEK_SWARM           = 7006,
	NECRON_DESTROYERS               = 7007,
	NECRON_LYCHGUARD                = 7008,
	NECRON_OVERLORDS_WILL           = 7009,
	NECRON_MONOLITH_PHALANX         = 7010,
	NECRON_DOOMSDAY_PHALANX         = 7011,
	NECRON_TRIARCH_PRAETORIANS      = 7012,
	NECRON_SHARD_OF_THE_DECEIVER    = 7013,
	NECRON_SHARD_OF_THE_NIGHTBRINGER = 7014,

	# --- T'AU EMPIRE ---
	TAU_KROOT_HUNTING_PACKS      = 8001,
	TAU_STEALTH_TEAMS            = 8002,
	TAU_CROSSFIRE                = 8003,
	TAU_TACTICAL_RETREAT         = 8004,
	TAU_PATHFINDER_TEAMS         = 8005,
	TAU_MONT_KA                  = 8006,
	TAU_KAUYON                   = 8007,
	TAU_EVASION                  = 8008,
	TAU_FEIGNED_RETREAT          = 8009,
	TAU_FIREFIGHT                = 8010,
	TAU_REGROUP                  = 8011,
	TAU_FIRE_AND_MOVEMENT        = 8012,
	TAU_SUPREMACY                = 8013,
	TAU_FOR_THE_GREATER_GOOD     = 8014,

	# --- SHADOW OF WAR (9000-12000) ---

	# --- 9: SISTERS OF BATTLE ---
	SOB_DRIVEN_ONWARDS           = 9001,
	SOB_BEACON_OF_FAITH          = 9002,
	SOB_GUIDED_RETRIBUTION       = 9003,
	SOB_HOLY_TRINITY             = 9004,
	SOB_SANCTIFIED_CHARGE        = 9005,
	SOB_ZEALOTS_PASSION          = 9006,
	SOB_MARTYRDOM                = 9007,
	SOB_SPIRITUAL_FORTITUDE      = 9008,
	SOB_ANGELIC_DESCENT          = 9009,
	SOB_MARTYRS_IMMOLATION       = 9010,
	SOB_ARMOURED_IN_FAITH        = 9011,
	SOB_DEVASTATING_REFRAIN      = 9012,
	SOB_DIVINE_BLESSING          = 9013,
	SOB_DIVINE_SMITING           = 9014,

	# --- 10: ADEPTUS MECHANICUS ---
	ADMECH_SKITARII_RANGERS      = 10001,
	ADMECH_TECH_PRIEST_ENGINEER  = 10002,
	ADMECH_SKITARII_VANGUARD     = 10003,
	ADMECH_SICARIAN_INFILTRATORS = 10004,
	ADMECH_SICARIAN_RUSTSTALKERS = 10005,
	ADMECH_TRANSCENDENT_COGITATION = 10006,
	ADMECH_ENHANCED_BIONICS      = 10007,
	ADMECH_AGGRESSION_OVERRIDE   = 10008,
	ADMECH_SIPHONED_VIGOUR       = 10009,
	ADMECH_MACHINE_SUPERIORITY   = 10010,
	ADMECH_MANOEUVRABLE_CRAFT    = 10011,
	ADMECH_ELIMINATION_VOLLEY    = 10012,
	ADMECH_MACHINE_SPIRITS_REVENGE = 10013,
	ADMECH_RAGE_OF_THE_MACHINE   = 10014,

	# --- 11: DARK ELDAR ---
	DE_PREY_ON_THE_WEAK          = 11001,
	DE_AGENTS_OF_VECT            = 11002,
	DE_HUNT_FROM_THE_SHADOWS     = 11003,
	DE_FUELLED_BY_HATRED         = 11004,
	DE_WINGED_STRIKE             = 11005,
	DE_ECSTATIC_CARNAGE          = 11006,
	DE_RAIDER_TACTICS            = 11007,
	DE_FIRE_AND_FADE             = 11008,
	DE_NEVER_STATIONARY          = 11009,
	DE_CRUCIBLE_OF_MALEDICTION   = 11010,
	DE_HARROWING_EMBRACE         = 11011,
	DE_PICK_THEM_APART           = 11012,
	DE_RAIN_OF_CRUELTY           = 11013,
	DE_MALICIOUS_FRENZY          = 11014,

	# --- 12: INQUISITION ---
	INQ_BLINDING_SALVO           = 12001,
	INQ_SHADOW_ASSIGNMENT        = 12002,
	INQ_PSYKER_SHIELD            = 12003,
	INQ_UNQUESTIONABLE_WISDOM    = 12004,
	INQ_FRENZON_IMPLANTS         = 12005,
	INQ_SANCTIONED_PSYKER        = 12006,
	INQ_UNFLINCHING_CRUSADERS    = 12007,
	INQ_RELENTLESS_ASSAULT       = 12008,
	INQ_FAITH_GUIDANCE           = 12009,
	INQ_LIDLESS_STARE            = 12010,
	INQ_STORM_ENVOY              = 12011,
	INQ_HELLSTRIKE_MISSILES      = 12012,
	INQ_TRUESILVER_ARMOUR        = 12013,
	INQ_DEEP_STRIKE              = 12014,

	# --- THE DYING LIGHT (13000-16000) ---

	# --- 13: ADEPTUS CUSTODES ---
	CUSTODES_DACATARAI_STANCE    = 13001,
	CUSTODES_RENDAX_STANCE       = 13002,
	CUSTODES_FIGHT_THROUGH_FIRE  = 13003,
	CUSTODES_STAND_YOUR_GROUND   = 13004,
	CUSTODES_UNDYING_CONVICTION  = 13005,
	CUSTODES_BRAVE_CHARGE        = 13006,
	CUSTODES_INSPIRING_LEADER    = 13007,
	CUSTODES_PURGE_THE_WEAK      = 13008,
	CUSTODES_DEFEND_OUR_HONOUR   = 13009,
	CUSTODES_THE_GOLDEN_DEATH    = 13010,
	CUSTODES_IMMOVABLE_SENTINEL  = 13011,
	CUSTODES_MOVED_BY_HONOUR     = 13012,
	CUSTODES_PRAISE_TO_THE_EMPEROR = 13013,
	CUSTODES_THE_EMPERORS_SPEAR  = 13014,

	# --- 14: GENESTEALER CULTS ---
	GSC_CULTISTS_ARISE           = 14001,
	GSC_ABERRANT_BEHAVIOUR       = 14002,
	GSC_CULT_AMBUSH              = 14003,
	GSC_LOCUS_BODYGUARD          = 14004,
	GSC_RISE_AS_MANY             = 14005,
	GSC_UNDIVIDED_DEVOTION       = 14006,
	GSC_RELENTLESS_ZEAL          = 14007,
	GSC_PUREBORN_UPRISING        = 14008,
	GSC_CULT_IS_HERE             = 14009,
	GSC_PURESTRAIN_STALKER       = 14010,
	GSC_WHISPERS_OF_THE_MAGUS    = 14011,
	GSC_PRIMUS_DIRECTIVE         = 14012,
	GSC_BEAUTY_OF_THE_PATRIARCH  = 14013,
	GSC_THE_PUREBROOD            = 14014,

	# --- 15: THOUSAND SONS ---
	TS_STAFF_OF_CHANGE           = 15001,
	TS_CHANGE_OF_PLANS           = 15002,
	TS_EMBRACE_THE_CHAOS         = 15003,
	TS_REPLACE_CASUALTIES        = 15004,
	TS_RIDDLED_BY_DUST           = 15005,
	TS_SWARM_OF_TZAANGOR         = 15006,
	TS_TERRIFYING_ILLUSION       = 15007,
	TS_ALL_IS_DUST               = 15008,
	TS_DARK_PORTAL               = 15009,
	TS_RENEWAL_OF_DEATH          = 15010,
	TS_RETURN_TO_DUST            = 15011,
	TS_DARK_INFLUENCE            = 15012,
	TS_DEADLY_DEMISE             = 15013,
	TS_CHAOTIC_FUTURE            = 15014,

	# --- 16: LEAGUES OF VOTANN ---
	VOTANN_WEAVEFIELD_PROTECTION = 16001,
	VOTANN_MEDIPACK_SUPPLIES     = 16002,
	VOTANN_CALL_FOR_BACKUP       = 16003,
	VOTANN_SUPPRESSIVE_FIRE      = 16004,
	VOTANN_SCAN_FOR_ENEMIES      = 16005,
	VOTANN_THE_HEARTH_BURNS      = 16006,
	VOTANN_SCANNED_SHOT          = 16007,
	VOTANN_ITS_KIN               = 16008,
	VOTANN_PRAGMATIC_WITHDRAWAL  = 16009,
	VOTANN_IRON_CONCUSSION       = 16010,
	VOTANN_ARMOUR_OF_THE_FORGE   = 16011,
	VOTANN_TELEPORT_CREST        = 16012,
	VOTANN_SWIFT_APPROACH        = 16013,
	VOTANN_VOID_IN_OUR_VEINS     = 16014,
	VOTANN_ANCESTORS_ARE_WATCHING = 16015,
	VOTANN_EYE_OF_THE_ANCESTORS  = 16016,
	VOTANN_RETURN_TO_ANCESTORS   = 16017,
}


# ==============================================================================
# CARD & EFFECT BUILDERS
# ==============================================================================

## Builds and registers a CardData entry into db.
## icons = [offence, defence, morale]
static func card(db: Dictionary, id: int, card_name: String, tier: int, icons: Array, req_units: Array = [], general: Array = [], unit: Array = []) -> CardData:
	assert(not db.has(id), "Duplicate CardID %d ('%s') in CardRegistry!" % [id, card_name])
	assert(icons.size() == 3, "Card '%s' (ID %d) icons must be [offence, defence, morale]!" % [card_name, id])

	var c := CardData.new()
	c.card_id = id
	c.card_name = card_name
	c.card_tier = tier as CardData.CardTier
	c.offence_icons = int(icons[0])
	c.defence_icons = int(icons[1])
	c.morale_icons = int(icons[2])

	for u in req_units:
		c.required_unit_types.append(u as CardData.UnitType)
	for g in general:
		c.general_ability.append(g)
	for u_fx in unit:
		c.unit_ability.append(u_fx)

	db[id] = c
	return c


## Generic CardEffect builder with optional extra fields dict.
## Valid extra keys: max_spend, condition_type, destruction_mode, gain_token_type,
## max_value, gain_per_unit_type, gain_dice_type, specific_unit_tier, choices, else_choices.
static func fx(effect_type: int, target: int = CardData.TargetType.SELF, value: int = 0, pool: int = 0, extra: Dictionary = {}) -> CardEffect:
	var e := CardEffect.new()
	e.effect_type = effect_type as CardData.EffectType
	e.target_type = target as CardData.TargetType
	e.value = value
	e.pool_type = pool

	for key in extra:
		match key:
			"max_spend": e.max_spend = int(extra[key])
			"condition_type": e.condition_type = int(extra[key]) as CardData.ConditionType
			"destruction_mode": e.destruction_mode = int(extra[key])
			"gain_token_type": e.gain_token_type = int(extra[key])
			"max_value": e.max_value = int(extra[key])
			"gain_per_unit_type": e.gain_per_unit_type = extra[key]
			"gain_dice_type": e.gain_dice_type = int(extra[key])
			"specific_unit_tier": e.specific_unit_tier = int(extra[key])
			"choices":
				for child in extra[key]:
					e.choices.append(child)
			"else_choices":
				for child in extra[key]:
					e.else_choices.append(child)
			_:
				push_error("CardBuilder.fx(): Unknown extra field '%s' on EffectType %d!" % [key, effect_type])
	return e


# ==============================================================================
# CONTROL FLOW & TIMING HELPERS
# ==============================================================================

static func pass_action() -> CardEffect:
	return fx(CardData.EffectType.NONE, CardData.TargetType.SELF)


static func choice(options: Array) -> CardEffect:
	return fx(CardData.EffectType.CHOICE, CardData.TargetType.SELF, 0, 0, {"choices": options})


## Optional action wrapper: lets Tier 3 AI choose between resolving `effects` or passing (EffectType.NONE).
static func optional(effects: Array) -> CardEffect:
	if effects.size() == 1:
		return choice([effects[0], pass_action()])
	return choice([when(CardData.ConditionType.ALWAYS, effects), pass_action()])


static func when(condition: int, then_fx: Array, else_fx: Array = [], target: int = CardData.TargetType.SELF) -> CardEffect:
	var extra := {"condition_type": condition, "choices": then_fx}
	if not else_fx.is_empty():
		extra["else_choices"] = else_fx
	return fx(CardData.EffectType.CONDITIONAL, target, 0, 0, extra)


static func delay_start(effects: Array) -> CardEffect:
	return fx(CardData.EffectType.DELAY_UNTIL_START_OF_DAMAGE_STEP, CardData.TargetType.SELF, 0, 0, {"choices": effects})


static func delay_end(effects: Array) -> CardEffect:
	return fx(CardData.EffectType.DELAY_UNTIL_END_OF_DAMAGE_STEP, CardData.TargetType.SELF, 0, 0, {"choices": effects})


static func delay_next_round(effects: Array) -> CardEffect:
	return fx(CardData.EffectType.DELAY_UNTIL_START_OF_NEXT_ROUND, CardData.TargetType.SELF, 0, 0, {"choices": effects})


# ==============================================================================
# SEMANTIC EFFECT HELPERS (Hide overloaded CardEffect slot conventions)
# ==============================================================================

static func tokens(target: int, amount: int, token_type: int) -> CardEffect:
	return fx(CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS, target, amount, token_type)


static func gain_dice(target: int, amount: int) -> CardEffect:
	return fx(CardData.EffectType.GAIN_DICE, target, amount)


static func gain_specific_dice(target: int, amount: int, pool: int) -> CardEffect:
	return fx(CardData.EffectType.GAIN_SPECIFIC_DICE, target, amount, pool)


static func lose_dice(target: int, amount: int) -> CardEffect:
	return fx(CardData.EffectType.LOSE_DICE, target, amount)


static func lose_specific_dice(target: int, amount: int, pool: int) -> CardEffect:
	return fx(CardData.EffectType.LOSE_SPECIFIC_DICE, target, amount, pool)


static func reroll(target: int, amount: int, pool: int = CardData.DicePoolType.RANDOM) -> CardEffect:
	return fx(CardData.EffectType.REROLL, target, amount, pool)


static func reroll_all(target: int, pool: int) -> CardEffect:
	return fx(CardData.EffectType.REROLL_ALL_SPECIFIC_DICE, target, 0, pool)


static func convert_dice(target: int, max_amount: int, from_pool: int, to_pool: int) -> CardEffect:
	return fx(CardData.EffectType.CONVERT_DICE_TO_SPECIFIC_DICE, target, max_amount, from_pool, {"gain_dice_type": to_pool})


static func convert_dice_random(target: int, max_amount: int, from_pool: int) -> CardEffect:
	return fx(CardData.EffectType.CONVERT_DICE_TO_RANDOM_DIFFERENT_DICE, target, max_amount, from_pool)


static func spend_dice_for_tokens(from_pool: int, to_token: int, per_die: int = 1, max_spend_limit: int = -1) -> CardEffect:
	var extra := {"gain_token_type": to_token}
	if max_spend_limit != -1:
		extra["max_spend"] = max_spend_limit
	return fx(CardData.EffectType.SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS, CardData.TargetType.SELF, per_die, from_pool, extra)


static func spend_token_for_dice(from_token: int, to_dice: int, amount: int = 1) -> CardEffect:
	return fx(CardData.EffectType.SPEND_TOKEN_TO_GAIN_SPECIFIC_DICE, CardData.TargetType.SELF, amount, from_token, {"gain_dice_type": to_dice})


static func rally(amount: int = 1) -> CardEffect:
	return fx(CardData.EffectType.RALLY, CardData.TargetType.SELF, amount)


static func rally_all() -> CardEffect:
	return fx(CardData.EffectType.RALLY_ALL_FRIENDLY_UNITS, CardData.TargetType.SELF)


static func rout_lowest(target: int = CardData.TargetType.OPPONENT) -> CardEffect:
	return fx(CardData.EffectType.ROUT_LOWEST_TIER, target)


static func rout_highest(target: int = CardData.TargetType.OPPONENT) -> CardEffect:
	return fx(CardData.EffectType.ROUT_HIGHEST_TIER, target)


static func destroy_lowest(target: int, amount: int = 1, mode: int = CardData.DestructionMode.ANY) -> CardEffect:
	return fx(CardData.EffectType.DESTROY_LOWEST_TIER, target, amount, 0, {"destruction_mode": mode})


static func destroy_highest(target: int, amount: int = 1, mode: int = CardData.DestructionMode.ANY) -> CardEffect:
	return fx(CardData.EffectType.DESTROY_HIGHEST_TIER, target, amount, 0, {"destruction_mode": mode})


static func spawn_unit(unit_type: int, amount: int = 1) -> CardEffect:
	return fx(CardData.EffectType.SPAWN_UNIT, CardData.TargetType.SELF, amount, unit_type)


static func spawn_reinforcement(amount: int = 0) -> CardEffect:
	return fx(CardData.EffectType.SPAWN_REINFORCEMENT_TOKEN, CardData.TargetType.SELF, amount)
