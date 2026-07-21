extends RefCounted
class_name CardRegistry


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
	
	TYRANID_HORMAGAUNT_BROOD    = 6001,
	TYRANID_GENESTEALER_HYBRIDS = 6002,
	TYRANID_HIVE_TYRANT         = 6003,
	TYRANID_BURROWING_ORGANISMS = 6004,
	TYRANID_RAIN_OF_SPORES      = 6005,
	TYRANID_WINGED_HORROR       = 6006,
	TYRANID_RIPPER_SWARMS       = 6007,
	TYRANID_TERMAGANT_BROOD     = 6008,
	TYRANID_WARRIOR_BROOD       = 6009,
	TYRANID_SCYTHING_TALONS     = 6010,
	TYRANID_CRUSHING_CLAWS      = 6011,
	TYRANID_SYNAPTIC_CONTROL    = 6012,
	TYRANID_GLORY_OF_THE_SWARM  = 6013,
	TYRANID_OVERWHELMING_PRESENCE = 6014,
	
	NECRON_ATTACK_SUBROUTINES    = 7001,
	NECRON_WARRIOR_PHALANX       = 7002,
	NECRON_FORETELLING_CRYPTEK   = 7003,
	NECRON_FLAYED_ONES           = 7004,
	NECRON_EVERLASTING_CONQUEST  = 7005,
	NECRON_CANOPTEK_SWARM        = 7006,
	NECRON_DESTROYERS            = 7007,
	NECRON_LYCHGUARD             = 7008,
	NECRON_OVERLORDS_WILL        = 7009,
	NECRON_MONOLITH_PHALANX      = 7010,
	NECRON_DOOMSDAY_PHALANX      = 7011,
	NECRON_TRIARCH_PRAETORIANS   = 7012,
	NECRON_SHARD_OF_THE_DECEIVER = 7013,
	NECRON_SHARD_OF_THE_NIGHTBRINGER = 7014,
	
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
	
	
	
	
	
	# --- TESTING ---
}

@warning_ignore("unused_variable")
static func get_database() -> Dictionary:
	var db := {}
	
	# --- CORE OBJECTS ---
	var card: CardData
	var node: CardEffect # Reusable generic pointer for tree construction
	
	# --- STANDARD SEQUENTIAL EFFECTS (fx_) ---
	# Used for straightforward, back-to-back card actions
	var fx_1: CardEffect
	var fx_2: CardEffect
	var fx_3: CardEffect
	var fx_4: CardEffect
	
	# --- UPGRADED SEQUENTIAL EFFECTS (fx_u_) ---
	# Used for exclusive actions that only trigger on upgraded card variants
	var fx_u_1: CardEffect
	var fx_u_2: CardEffect
	var fx_u_3: CardEffect
	
	# --- STANDARD CHOICE OPTIONS (opt_) ---
	# Used for modal choices (e.g., "Choose: Gain X OR Do Y")
	var opt_1_a: CardEffect
	var opt_1_b: CardEffect
	var opt_2_a: CardEffect
	var opt_2_b: CardEffect
	
	# --- UPGRADED CHOICE OPTIONS (opt_u_) ---
	# Used for choices that change or unlock when the card is upgraded
	var opt_u_a: CardEffect
	var opt_u_b: CardEffect
	
	# --- CONDITIONAL GATES (gate_) ---
	# Replaced 'inner_gate' with structured conditional branch wrappers
	var gate_1: CardEffect
	
	# --- GATED BRANCH PATHS (branch_) ---
	var branch_true: CardEffect
	var branch_false: CardEffect
	var branch_else: CardEffect
	
	# --- UPGRADED GATED BRANCH PATHS (branch_u_) ---
	var branch_u_true: CardEffect
	var branch_u_false: CardEffect
	#var branch_u_else: CardEffect
	
	# --- FORKED TIMING EFFECTS (fork_) ---
	# Used for parallel execution paths or delayed triggers
	var fork_1: CardEffect
	var fork_2: CardEffect
	var branch_fork_true: CardEffect
	var branch_fork_else: CardEffect
	
	
	# ==========================================================================
	# --- CARD 0000: Dummy Card ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = 0
	card.card_name = "Discarded Slot"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 0
	card.defence_icons = 0
	card.morale_icons = 0
	db[0] = card
	
	# ==========================================================================
	# --- CARD 1001: Ambush ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.SM_AMBUSH
	card.card_name = "Ambush"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 1
	card.required_unit_types = [CardData.UnitType.SCOUTS, CardData.UnitType.STRIKE_CRUISERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 2
	fx_1.pool_type = CardData.CombatTokenType.OFFENSE
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.DESTROY_ON_ROUT_OR_SPEND
	fx_u_1.target_type = CardData.TargetType.OPPONENT
	fx_u_1.value = 1 
	fx_u_1.pool_type = CardData.DicePoolType.MORALE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 1002: Reconnaissance ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.SM_RECONNAISSANCE
	card.card_name = "Reconnaissance"
	card.card_tier = CardData.CardTier.STARTER
	card.defence_icons = 1
	card.required_unit_types = []
	
	# General Ability: Choice between 2 Offence Tokens or 2 Defence Tokens
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CHOICE
	fx_1.target_type = CardData.TargetType.SELF
	
	# Option A: Gain 2 Offence Tokens
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.value = 2
	opt_1_a.pool_type = CardData.CombatTokenType.OFFENSE
	
	# Option B: Gain 2 Defence Tokens
	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	opt_1_b.target_type = CardData.TargetType.SELF
	opt_1_b.value = 2
	opt_1_b.pool_type = CardData.CombatTokenType.DEFENSE
	
	fx_1.choices = [opt_1_a, opt_1_b]
	card.general_ability.append(fx_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 1003: Fury of the Ultramar ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.SM_FURY_OF_THE_ULTRAMAR
	card.card_name = "Fury of the Ultramar"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 1
	card.required_unit_types = [CardData.UnitType.SPACE_MARINES, CardData.UnitType.STRIKE_CRUISERS]

	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.REROLL
	fx_1.target_type = CardData.TargetType.OPPONENT
	fx_1.value = 1
	fx_1.pool_type = CardData.DicePoolType.DEFENSE
	card.general_ability.append(fx_1)

	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.CHOICE
	fx_2.target_type = CardData.TargetType.SELF

	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.REROLL
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.pool_type = CardData.DicePoolType.DEFENSE
	opt_1_a.value = 1

	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.NONE
	opt_1_b.target_type = CardData.TargetType.SELF

	fx_2.choices = [opt_1_a, opt_1_b]
	card.general_ability.append(fx_2)

	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.OPPONENT_HAS_TWO_OR_MORE_DEFENSE_TOKENS
	
	# IF TRUE: Standard Tax -> Strip 2 Shield/Defense tokens
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	branch_true.target_type = CardData.TargetType.OPPONENT
	branch_true.value = -2
	branch_true.pool_type = CardData.CombatTokenType.DEFENSE
	fx_u_1.choices.append(branch_true)

	# IF FALSE / ELSE: Fallback Penalty -> Destroy 1 Shield/Defense die
	branch_false = CardEffect.new()
	branch_false.effect_type = CardData.EffectType.LOSE_SPECIFIC_DICE
	branch_false.target_type = CardData.TargetType.OPPONENT
	branch_false.value = 1
	branch_false.pool_type = CardData.DicePoolType.DEFENSE
	fx_u_1.else_choices.append(branch_false)

	card.unit_ability.append(fx_u_1)

	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 1004: Blessed Power Armour ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.SM_BLESSED_POWER_ARMOUR
	card.card_name = "Blessed Power Armour"
	card.card_tier = CardData.CardTier.STARTER
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.SPACE_MARINES, CardData.UnitType.STRIKE_CRUISERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 2
	fx_1.pool_type = CardData.CombatTokenType.DEFENSE
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONVERT_DICE_TO_SPECIFIC_DICE
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 2
	fx_u_1.gain_dice_type = CardData.DicePoolType.DEFENSE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 1005: Faith In the Emperor ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.SM_COMBAT_FAITH_IN_EMPEROR
	card.card_name = "Faith In the Emperor"
	card.card_tier = CardData.CardTier.STARTER
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.SCOUTS]
	
	# General effect
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	# Unit Choice Effect
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CHOICE
	fx_u_1.target_type = CardData.TargetType.SELF
	
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.RALLY
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.value = 1
	
	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	opt_1_b.target_type = CardData.TargetType.SELF
	opt_1_b.value = 1
	opt_1_b.pool_type = CardData.DicePoolType.MORALE
	
	fx_u_1.choices = [opt_1_a, opt_1_b]
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 1006: Hold the Line ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.SM_HOLD_THE_LINE
	card.card_name = "Hold the Line"
	card.card_tier = CardData.CardTier.TIER_0
	card.defence_icons = 1
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.SPACE_MARINES, CardData.UnitType.STRIKE_CRUISERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 2
	fx_1.pool_type = CardData.CombatTokenType.DEFENSE
	card.general_ability.append(fx_1)
	
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.CONDITIONAL
	fx_2.condition_type = CardData.ConditionType.IS_DEFENDING
	
	node = CardEffect.new()
	node.effect_type = CardData.EffectType.RALLY
	node.target_type = CardData.TargetType.SELF
	node.value = 1
	
	fx_2.choices = [node]
	card.general_ability.append(fx_2)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CHOICE
	fx_u_1.target_type = CardData.TargetType.SELF
	
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.value = 1
	opt_1_a.pool_type = CardData.DicePoolType.DEFENSE
	
	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	opt_1_b.target_type = CardData.TargetType.SELF
	opt_1_b.value = 1
	opt_1_b.pool_type = CardData.DicePoolType.MORALE
	
	fx_u_1.choices = [opt_1_a, opt_1_b]
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 1007: Glory and Death ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.SM_GLORY_AND_DEATH
	card.card_name = "Glory and Death"
	card.card_tier = CardData.CardTier.TIER_0
	card.offence_icons = 1
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.SPACE_MARINES, CardData.UnitType.STRIKE_CRUISERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 2
	fx_1.pool_type = CardData.CombatTokenType.OFFENSE
	card.general_ability.append(fx_1)
	
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.CONDITIONAL
	fx_2.condition_type = CardData.ConditionType.IS_ATTACKING
	
	node = CardEffect.new()
	node.effect_type = CardData.EffectType.RALLY
	node.target_type = CardData.TargetType.SELF
	node.value = 1
	
	fx_2.choices = [node]
	card.general_ability.append(fx_2)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CHOICE
	fx_u_1.target_type = CardData.TargetType.OPPONENT
	
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.LOSE_SPECIFIC_DICE
	opt_1_a.target_type = CardData.TargetType.OPPONENT
	opt_1_a.value = 1
	opt_1_a.pool_type = CardData.DicePoolType.DEFENSE
	
	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.LOSE_SPECIFIC_DICE
	opt_1_b.target_type = CardData.TargetType.OPPONENT
	opt_1_b.value = 1
	opt_1_b.pool_type = CardData.DicePoolType.MORALE
	
	fx_u_1.choices = [opt_1_a, opt_1_b]
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 1008: Drop Pod Assault ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.SM_DROP_POD_ASSAULT
	card.card_name = "Drop Pod Assault"
	card.card_tier = CardData.CardTier.TIER_0
	card.offence_icons = 1
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.SPACE_MARINES]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.IS_GROUND_COMBAT_AND_HAS_MORALE_DICE
	
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.LOSE_SPECIFIC_DICE
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.value = 1
	opt_1_a.pool_type = CardData.DicePoolType.MORALE
	
	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.SPAWN_UNIT
	opt_1_b.target_type = CardData.TargetType.SELF
	opt_1_b.value = 1
	opt_1_b.pool_type = CardData.UnitType.SPACE_MARINES
	
	fx_u_1.choices = [opt_1_a, opt_1_b]
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 1009: Veteran Scouts ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.SM_VETERAN_SCOUTS
	card.card_name = "Veteran Scouts"
	card.card_tier = CardData.CardTier.TIER_0
	card.offence_icons = 1
	card.defence_icons = 1
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.SCOUTS, CardData.UnitType.STRIKE_CRUISERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_TOKEN_PER_SPECIFIC_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	fx_1.pool_type = CardData.DicePoolType.MORALE
	fx_1.max_spend = 0
	card.general_ability.append(fx_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 1010: Show No Fear ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.SM_SHOW_NO_FEAR
	card.card_name = "Show No Fear"
	card.card_tier = CardData.CardTier.TIER_2
	card.defence_icons = 2
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.SPACE_MARINES, CardData.UnitType.STRIKE_CRUISERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.PREVENT_ROUTING_THIS_ROUND
	fx_1.target_type = CardData.TargetType.SELF
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.HAS_MORALE_DICE
	
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.LOSE_SPECIFIC_DICE
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.value = 1
	opt_1_a.pool_type = CardData.DicePoolType.MORALE
	
	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.RALLY_ALL_FRIENDLY_UNITS
	opt_1_b.target_type = CardData.TargetType.SELF
	
	fx_u_1.choices = [opt_1_a, opt_1_b]
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 1011: Break the Line ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.SM_BREAK_THE_LINE
	card.card_name = "Break the Line"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 1
	card.defence_icons = 2
	card.required_unit_types = [CardData.UnitType.LAND_RAIDERS, CardData.UnitType.BATTLE_BARGES]

	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONVERT_DICE_TO_RANDOM_DIFFERENT_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 3
	fx_1.pool_type = CardData.DicePoolType.MORALE
	card.general_ability.append(fx_1)

	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.DISCARD_WORST_FACEUP_CARD
	fx_u_1.target_type = CardData.TargetType.OPPONENT
	fx_u_1.value = 1
	card.unit_ability.append(fx_u_1)

	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 1012: Armoured Advance ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.SM_ARMOURED_ADVANCE
	card.card_name = "Armoured Advance"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 2
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.LAND_RAIDERS, CardData.UnitType.BATTLE_BARGES]
	
	# General ability
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	# Unit ability
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.ADDITIONAL_ASSESS_DAMAGE_STEP_THIS_ROUND
	fx_u_1.target_type = CardData.TargetType.SELF
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 1013: Emperor's Might ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.SM_EMPERORS_MIGHT
	card.card_name = "Emperor's Might"
	card.card_tier = CardData.CardTier.TIER_3
	card.offence_icons = 3
	card.required_unit_types = [CardData.UnitType.WARLORD_TITANS, CardData.UnitType.BATTLE_BARGES]
	
	# General ability
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 2
	card.general_ability.append(fx_1)
	
	# Unit ability
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 2
	fx_u_1.pool_type = CardData.DicePoolType.OFFENSE
	fx_u_1.gain_token_type = CardData.CombatTokenType.OFFENSE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 1014: Emperor's Glory ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.SM_EMPERORS_GLORY
	card.card_name = "Emperor's Glory"
	card.card_tier = CardData.CardTier.TIER_3
	card.offence_icons = 2
	card.defence_icons = 2
	card.required_unit_types = [CardData.UnitType.WARLORD_TITANS, CardData.UnitType.BATTLE_BARGES]
	
	# General ability
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 2
	card.general_ability.append(fx_1)
	
	# Unit ability 1
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.RALLY_ALL_FRIENDLY_UNITS
	fx_u_1.target_type = CardData.TargetType.SELF
	card.unit_ability.append(fx_u_1)
	
	# Unit ability 2
	fx_u_2 = CardEffect.new()
	fx_u_2.effect_type = CardData.EffectType.CONVERT_SAFE_DICE_TO_MORALE
	fx_u_2.target_type = CardData.TargetType.SELF
	card.unit_ability.append(fx_u_2)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 2001: Khorne's Rage ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.CSM_KHORNES_RAGE
	card.card_name = "Khorne's Rage"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 1
	card.required_unit_types = [CardData.UnitType.CHAOS_SPACE_MARINES, CardData.UnitType.ICONOCLAST_DESTROYERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 3
	fx_1.max_spend = 1
	fx_1.pool_type = CardData.DicePoolType.OFFENSE
	fx_1.gain_token_type = CardData.CombatTokenType.OFFENSE 
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.ROUT_LOWEST_TIER_OR_SPEND_DICE
	fx_u_1.target_type = CardData.TargetType.OPPONENT
	fx_u_1.value = 1
	fx_u_1.pool_type = CardData.DicePoolType.DEFENSE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 2002: Foul Worship ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.CSM_FOUL_WORSHIP
	card.card_name = "Foul Worship"
	card.card_tier = CardData.CardTier.STARTER
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.CULTISTS, CardData.UnitType.ICONOCLAST_DESTROYERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.OPPONENT_HAS_ROUTED_UNITS
	
	node = CardEffect.new()
	node.effect_type = CardData.EffectType.GAIN_TOKEN_PER_UNROUTED_UNIT
	node.target_type = CardData.TargetType.SELF
	node.value = 1
	node.pool_type = CardData.CombatTokenType.DEFENSE
	node.max_spend = CardData.UnitFilterMode.REQUIRED_TYPES
	
	fx_u_1.choices = [node]
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 2003: Impure Zeal ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.CSM_IMPURE_ZEAL
	card.card_name = "Impure Zeal"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 1
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.CULTISTS, CardData.UnitType.ICONOCLAST_DESTROYERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.HAS_MORE_MORALE_THAN_OPPONENT
	
	node = CardEffect.new()
	node.effect_type = CardData.EffectType.RALLY
	node.target_type = CardData.TargetType.SELF
	node.value = 1
	
	fx_1.choices = [node]
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.GAIN_TOKEN_PER_UNROUTED_UNIT
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 1
	fx_u_1.pool_type = CardData.CombatTokenType.OFFENSE
	fx_u_1.max_spend = CardData.UnitFilterMode.REQUIRED_TYPES
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 2004: Dark Faith ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.CSM_DARK_FAITH
	card.card_name = "Dark Faith"
	card.card_tier = CardData.CardTier.STARTER
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.CULTISTS, CardData.UnitType.ICONOCLAST_DESTROYERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	fx_1.pool_type = CardData.DicePoolType.MORALE
	card.general_ability.append(fx_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 2005: Lure of Chaos ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.CSM_LURE_OF_CHAOS
	card.card_name = "Lure of Chaos"
	card.card_tier = CardData.CardTier.STARTER
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.CULTISTS, CardData.UnitType.ICONOCLAST_DESTROYERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.OPPONENT_HAS_UNROUTED_UNITS
	
	# IF TRUE: Rout enemy lowest tier and grant them 1 die
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.ROUT_LOWEST_TIER
	opt_1_a.target_type = CardData.TargetType.OPPONENT
	opt_1_a.value = 1
	
	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.GAIN_DICE
	opt_1_b.target_type = CardData.TargetType.OPPONENT
	opt_1_b.value = 1
	
	fx_1.choices.append(opt_1_a)
	fx_1.choices.append(opt_1_b)
	
	# IF FALSE / ELSE: Spawn reinforcement token on friendly side
	branch_else = CardEffect.new()
	branch_else.effect_type = CardData.EffectType.SPAWN_REINFORCEMENT_TOKEN
	branch_else.target_type = CardData.TargetType.SELF
	branch_else.value = 1
	fx_1.else_choices.append(branch_else)
	
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CHOICE
	
	opt_u_a = CardEffect.new()
	opt_u_a.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	opt_u_a.target_type = CardData.TargetType.SELF
	opt_u_a.value = 2
	opt_u_a.pool_type = CardData.CombatTokenType.OFFENSE
	
	opt_u_b = CardEffect.new()
	opt_u_b.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	opt_u_b.target_type = CardData.TargetType.SELF
	opt_u_b.value = 2
	opt_u_b.pool_type = CardData.CombatTokenType.DEFENSE
	
	fx_u_1.choices.append(opt_u_a)
	fx_u_1.choices.append(opt_u_b)
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 2006: Mark of Khorne ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.CSM_MARK_OF_KHORNE
	card.card_name = "Mark of Khorne"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 2
	card.required_unit_types = [CardData.UnitType.CHAOS_SPACE_MARINES, CardData.UnitType.ICONOCLAST_DESTROYERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.HAS_MORALE_DICE
	
	# IF TRUE: Convert 1 Morale Die to 3 Offence Tokens
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS
	branch_true.target_type = CardData.TargetType.SELF
	branch_true.pool_type = CardData.DicePoolType.MORALE
	branch_true.gain_token_type = CardData.CombatTokenType.OFFENSE
	branch_true.value = 3
	branch_true.max_spend = 1
	fx_1.choices.append(branch_true)
	
	# IF FALSE / ELSE: Convert 1 Offence Die to 3 Offence Tokens
	branch_else = CardEffect.new()
	branch_else.effect_type = CardData.EffectType.SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS
	branch_else.target_type = CardData.TargetType.SELF
	branch_else.pool_type = CardData.DicePoolType.OFFENSE
	branch_else.gain_token_type = CardData.CombatTokenType.OFFENSE
	branch_else.value = 3
	branch_else.max_spend = 1
	fx_1.else_choices.append(branch_else)
	
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.OPPONENT_HAS_ROUTED_UNITS
	
	# Inner Check: Evaluated only if target has routed assets
	fork_1 = CardEffect.new()
	fork_1.effect_type = CardData.EffectType.CONDITIONAL
	fork_1.condition_type = CardData.ConditionType.OPPONENT_HAS_DEFENCE_DICE
	
	# IF TRUE: Tax 1 Defence die
	branch_fork_true = CardEffect.new()
	branch_fork_true.effect_type = CardData.EffectType.LOSE_SPECIFIC_DICE
	branch_fork_true.target_type = CardData.TargetType.OPPONENT
	branch_fork_true.pool_type = CardData.DicePoolType.DEFENSE
	branch_fork_true.value = 1
	fork_1.choices.append(branch_fork_true)
	
	# IF FALSE / ELSE: Force destruction of lowest tier routed unit
	branch_fork_else = CardEffect.new()
	branch_fork_else.effect_type = CardData.EffectType.DESTROY_LOWEST_TIER
	branch_fork_else.target_type = CardData.TargetType.OPPONENT
	branch_fork_else.value = 1
	branch_fork_else.destruction_mode = CardData.DestructionMode.ROUTED 
	fork_1.else_choices.append(branch_fork_else)
	
	fx_u_1.choices.append(fork_1)
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 2007: Mark of Nurgle ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.CSM_MARK_OF_NURGLE
	card.card_name = "Mark of Nurgle"
	card.card_tier = CardData.CardTier.TIER_0
	card.defence_icons = 2
	card.required_unit_types = [CardData.UnitType.CHAOS_SPACE_MARINES, CardData.UnitType.ICONOCLAST_DESTROYERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.HAS_MORALE_DICE
	
	# IF TRUE: Convert 1 Morale Die to 3 Defence Tokens
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS
	branch_true.target_type = CardData.TargetType.SELF
	branch_true.pool_type = CardData.DicePoolType.MORALE
	branch_true.gain_token_type = CardData.CombatTokenType.DEFENSE
	branch_true.value = 3
	branch_true.max_spend = 1
	fx_1.choices.append(branch_true)
	
	# IF FALSE / ELSE: Convert 1 Defence Die to 3 Defence Tokens
	branch_else = CardEffect.new()
	branch_else.effect_type = CardData.EffectType.SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS
	branch_else.target_type = CardData.TargetType.SELF
	branch_else.pool_type = CardData.DicePoolType.DEFENSE
	branch_else.gain_token_type = CardData.CombatTokenType.DEFENSE
	branch_else.value = 3
	branch_else.max_spend = 1
	fx_1.else_choices.append(branch_else)
	
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.OPPONENT_HAS_ROUTED_UNITS
	
	opt_u_a = CardEffect.new()
	opt_u_a.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	opt_u_a.target_type = CardData.TargetType.SELF
	opt_u_a.value = 2
	opt_u_a.pool_type = CardData.CombatTokenType.DEFENSE
	
	fx_u_1.choices.append(opt_u_a)
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 2008: Mark of Slaanesh ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.CSM_MARK_OF_SLAANESH
	card.card_name = "Mark of Slaanesh"
	card.card_tier = CardData.CardTier.TIER_0
	card.offence_icons = 1
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.CHAOS_SPACE_MARINES]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.CONDITIONAL
	fx_2.condition_type = CardData.ConditionType.HAS_MORE_MORALE_THAN_OPPONENT
	
	node = CardEffect.new()
	node.effect_type = CardData.EffectType.ROUT_LOWEST_TIER
	node.target_type = CardData.TargetType.OPPONENT
	node.value = 1
	
	fx_2.choices = [node]
	card.general_ability.append(fx_2)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.OPPONENT_HAS_ROUTED_UNITS
	
	opt_u_a = CardEffect.new()
	opt_u_a.effect_type = CardData.EffectType.SPAWN_REINFORCEMENT_TOKEN
	opt_u_a.target_type = CardData.TargetType.SELF
	opt_u_a.value = 1
	
	fx_u_1.choices.append(opt_u_a)
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 2009: Mark of Tzeentch ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.CSM_MARK_OF_TZEENTCH
	card.card_name = "Mark of Tzeentch"
	card.card_tier = CardData.CardTier.TIER_0
	card.morale_icons = 2
	card.required_unit_types = [CardData.UnitType.CHAOS_SPACE_MARINES, CardData.UnitType.ICONOCLAST_DESTROYERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	fx_1.pool_type = CardData.DicePoolType.MORALE
	card.general_ability.append(fx_1)
	
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.CONDITIONAL
	fx_2.condition_type = CardData.ConditionType.HAS_MORE_MORALE_THAN_OPPONENT
	
	gate_1 = CardEffect.new()
	gate_1.effect_type = CardData.EffectType.CONDITIONAL
	gate_1.condition_type = CardData.ConditionType.HAS_CULTISTS
	
	fx_3 = CardEffect.new()
	fx_3.effect_type = CardData.EffectType.SPAWN_UNIT
	fx_3.target_type = CardData.TargetType.SELF
	fx_3.value = 1
	@warning_ignore("int_as_enum_without_match")
	fx_3.pool_type = CardData.UnitType.CHAOS_SPACE_MARINES as CardData.DicePoolType
	
	fx_4 = CardEffect.new()
	fx_4.effect_type = CardData.EffectType.DESTROY_LOWEST_TIER
	fx_4.target_type = CardData.TargetType.SELF
	fx_4.value = 1
	
	gate_1.choices.append(fx_3)
	gate_1.choices.append(fx_4)
	fx_2.choices.append(gate_1)
	card.general_ability.append(fx_2)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONVERT_DICE_TO_RANDOM_DIFFERENT_DICE
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 2
	fx_u_1.pool_type = CardData.DicePoolType.MORALE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 2010: Inhuman Strength ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.CSM_INHUMAN_STRENGTH
	card.card_name = "Inhuman Strength"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 2
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.HELBRUTES, CardData.UnitType.REPULSIVE_GRAND_CRUISERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CHOICE
	
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.value = 1
	opt_1_a.pool_type = CardData.DicePoolType.OFFENSE
	
	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	opt_1_b.target_type = CardData.TargetType.SELF
	opt_1_b.value = 1
	opt_1_b.pool_type = CardData.DicePoolType.MORALE
	
	fx_1.choices.append(opt_1_a)
	fx_1.choices.append(opt_1_b)
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.HAS_TIER_0_UNITS
	
	fx_u_2 = CardEffect.new()
	fx_u_2.effect_type = CardData.EffectType.DESTROY_LOWEST_TIER
	fx_u_2.target_type = CardData.TargetType.SELF
	fx_u_2.value = 1
	
	fx_u_3 = CardEffect.new()
	fx_u_3.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_u_3.target_type = CardData.TargetType.SELF
	fx_u_3.value = 4
	fx_u_3.pool_type = CardData.CombatTokenType.OFFENSE
	
	fx_u_1.choices.append(fx_u_2)
	fx_u_1.choices.append(fx_u_3)
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 2011: Daemonic Resilience ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.CSM_DAEMONIC_RESILIENCE
	card.card_name = "Daemonic Resilience"
	card.card_tier = CardData.CardTier.TIER_2
	card.defence_icons = 2
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.HELBRUTES, CardData.UnitType.REPULSIVE_GRAND_CRUISERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CHOICE
	
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.value = 1
	opt_1_a.pool_type = CardData.DicePoolType.DEFENSE
	
	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	opt_1_b.target_type = CardData.TargetType.SELF
	opt_1_b.value = 1
	opt_1_b.pool_type = CardData.DicePoolType.MORALE
	
	fx_1.choices.append(opt_1_a)
	fx_1.choices.append(opt_1_b)
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 4
	fx_u_1.pool_type = CardData.CombatTokenType.DEFENSE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 2012: Chaos United ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.CSM_CHAOS_UNITED
	card.card_name = "Chaos United"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 1
	card.defence_icons = 1
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.CULTISTS, CardData.UnitType.CHAOS_SPACE_MARINES, CardData.UnitType.HELBRUTES]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CHAOS_UNITED_UNIT_ABILITY
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 2013: Death And Despair ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.CSM_DEATH_AND_DESPAIR
	card.card_name = "Death And Despair"
	card.card_tier = CardData.CardTier.TIER_3
	card.offence_icons = 2
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.CHAOS_REAVER_TITANS, CardData.UnitType.REPULSIVE_GRAND_CRUISERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CHOICE
	
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.value = 2
	opt_1_a.pool_type = CardData.DicePoolType.OFFENSE
	
	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	opt_1_b.target_type = CardData.TargetType.SELF
	opt_1_b.value = 2
	opt_1_b.pool_type = CardData.DicePoolType.MORALE
	
	fx_1.choices.append(opt_1_a)
	fx_1.choices.append(opt_1_b)
	card.general_ability.append(fx_1)
	
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.DEATH_AND_DESPAIR_GENERAL_ABILITY_2
	card.general_ability.append(fx_2)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.HAS_MORE_MORALE_THAN_OPPONENT
	
	gate_1 = CardEffect.new()
	gate_1.effect_type = CardData.EffectType.CONDITIONAL
	gate_1.condition_type = CardData.ConditionType.OPPONENT_HAS_ROUTED_UNITS
	
	fx_u_2 = CardEffect.new()
	fx_u_2.effect_type = CardData.EffectType.DESTROY_HIGHEST_TIER
	fx_u_2.target_type = CardData.TargetType.OPPONENT
	fx_u_2.value = 1
	fx_u_2.destruction_mode = CardData.DestructionMode.ROUTED
	
	gate_1.choices.append(fx_u_2)
	fx_u_1.choices.append(gate_1)
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 2014: Chaos Victorious ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.CSM_CHAOS_VICTORIOUS
	card.card_name = "Chaos Victorious"
	card.card_tier = CardData.CardTier.TIER_3
	card.offence_icons = 1
	card.defence_icons = 1
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.CHAOS_REAVER_TITANS, CardData.UnitType.REPULSIVE_GRAND_CRUISERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 2
	card.general_ability.append(fx_1)
	
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.CONDITIONAL
	fx_2.condition_type = CardData.ConditionType.HAS_MORE_MORALE_THAN_OPPONENT
	
	fx_3 = CardEffect.new()
	fx_3.effect_type = CardData.EffectType.ROUT_ALL_COMMAND_LEVEL_0_UNITS
	fx_3.target_type = CardData.TargetType.OPPONENT
	
	fx_2.choices.append(fx_3)
	card.general_ability.append(fx_2)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.OPPONENT_HAS_UNROUTED_UNITS
	
	fx_u_2 = CardEffect.new()
	fx_u_2.effect_type = CardData.EffectType.ROUT_HIGHEST_TIER
	fx_u_2.target_type = CardData.TargetType.OPPONENT
	
	fx_u_1.choices.append(fx_u_2)
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 3001: Gretchin ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ORKS_GRETCHIN
	card.card_name = "Gretchin"
	card.card_tier = CardData.CardTier.STARTER
	card.required_unit_types = [CardData.UnitType.ONSLAUGHTS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	fx_1.pool_type = CardData.CombatTokenType.OFFENSE
	card.general_ability.append(fx_1)
	
	# --- GENERAL ABILITY 2 ---
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_2.target_type = CardData.TargetType.SELF
	fx_2.value = 1
	fx_2.pool_type = CardData.CombatTokenType.DEFENSE
	card.general_ability.append(fx_2)
	
	# --- GENERAL ABILITY 3 ---
	fx_3 = CardEffect.new()
	fx_3.effect_type = CardData.EffectType.REROLL
	fx_3.target_type = CardData.TargetType.OPPONENT
	fx_3.value = 1
	card.general_ability.append(fx_3)
	
	# --- UNIT ABILITY ---
	fork_1 = CardEffect.new()
	fork_1.effect_type = CardData.EffectType.CONDITIONAL
	fork_1.condition_type = CardData.ConditionType.HAS_ROUTED_UNITS
	
	branch_fork_true = CardEffect.new()
	branch_fork_true.effect_type = CardData.EffectType.DESTROY_LOWEST_TIER
	branch_fork_true.target_type = CardData.TargetType.SELF
	branch_fork_true.value = 1
	branch_fork_true.destruction_mode = CardData.DestructionMode.ROUTED
	fork_1.choices.append(branch_fork_true)
	
	branch_fork_else = CardEffect.new()
	branch_fork_else.effect_type = CardData.EffectType.DESTROY_LOWEST_TIER
	branch_fork_else.target_type = CardData.TargetType.SELF
	branch_fork_else.value = 1
	branch_fork_else.destruction_mode = CardData.DestructionMode.ANY
	fork_1.else_choices.append(branch_fork_else)
	
	card.unit_ability.append(fork_1)
	
	fork_2 = CardEffect.new()
	fork_2.effect_type = CardData.EffectType.CONDITIONAL
	fork_2.condition_type = CardData.ConditionType.OPPONENT_HAS_ROUTED_UNITS
	
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.DESTROY_LOWEST_TIER
	branch_true.target_type = CardData.TargetType.OPPONENT
	branch_true.value = 1
	branch_true.destruction_mode = CardData.DestructionMode.ROUTED
	fork_2.choices.append(branch_true)
	
	branch_else = CardEffect.new()
	branch_else.effect_type = CardData.EffectType.DESTROY_LOWEST_TIER
	branch_else.target_type = CardData.TargetType.OPPONENT
	branch_else.value = 1
	branch_else.destruction_mode = CardData.DestructionMode.ANY
	fork_2.else_choices.append(branch_else)
	
	card.unit_ability.append(fork_2)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 3002: Mek Boyz ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ORKS_MEK_BOYZ
	card.card_name = "Mek Boyz"
	card.card_tier = CardData.CardTier.STARTER
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.ORK_BOYZ, CardData.UnitType.ONSLAUGHTS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.DISCARD_STEAL_ICONS
	fx_u_1.target_type = CardData.TargetType.OPPONENT
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 3003: Ard Boyz ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ORKS_ARD_BOYZ
	card.card_name = "Ard Boyz"
	card.card_tier = CardData.CardTier.STARTER
	card.defence_icons = 2
	card.required_unit_types = [CardData.UnitType.ORK_BOYZ]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.REROLL_ALL_SPECIFIC_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.pool_type = CardData.DicePoolType.OFFENSE
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.REROLL_SPECIFIC_DICE_FOR_EACH_UNIT
	fx_u_1.target_type = CardData.TargetType.OPPONENT
	fx_u_1.value = CardData.UnitType.ORK_BOYZ
	fx_u_1.pool_type = CardData.DicePoolType.OFFENSE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 3004: Shoota Boyz ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ORKS_SHOOTA_BOYZ
	card.card_name = "Shoota Boyz"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 2
	card.required_unit_types = [CardData.UnitType.ORK_BOYZ]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.REROLL_ALL_SPECIFIC_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.pool_type = CardData.DicePoolType.DEFENSE
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.REROLL_SPECIFIC_DICE_FOR_EACH_UNIT
	fx_u_1.target_type = CardData.TargetType.OPPONENT
	fx_u_1.value = CardData.UnitType.ORK_BOYZ
	fx_u_1.pool_type = CardData.DicePoolType.DEFENSE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 3005: Slugga Boyz ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ORKS_SLUGGA_BOYZ
	card.card_name = "Slugga Boyz"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 1
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.ORK_BOYZ, CardData.UnitType.ONSLAUGHTS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.REROLL_ALL_SPECIFIC_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.pool_type = CardData.DicePoolType.MORALE
	card.general_ability.append(fx_1)
	
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.REROLL_ALL_SPECIFIC_DICE
	fx_2.target_type = CardData.TargetType.OPPONENT
	fx_2.pool_type = CardData.DicePoolType.MORALE
	card.general_ability.append(fx_2)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.RALLY
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 1
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 3006: Waaagh ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ORKS_WAAAGH
	card.card_name = "Waaagh"
	card.card_tier = CardData.CardTier.TIER_0
	card.morale_icons = 3
	card.required_unit_types = [CardData.UnitType.ORK_BOYZ, CardData.UnitType.ONSLAUGHTS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.RALLY
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.GAIN_TOKEN_PER_UNROUTED_UNIT
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 1
	fx_u_1.pool_type = CardData.CombatTokenType.OFFENSE
	fx_u_1.max_spend = CardData.UnitFilterMode.REQUIRED_TYPES
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 3007: Sea of Green ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ORKS_SEA_OF_GREEN
	card.card_name = "Sea of Green"
	card.card_tier = CardData.CardTier.TIER_0
	card.offence_icons = 1
	card.defence_icons = 1
	card.required_unit_types = []
	
	# --- GENERAL ABILITY 1 ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.SPAWN_REINFORCEMENT_TOKEN
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	# --- GENERAL ABILITY 2 ---
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.CONDITIONAL
	fx_2.condition_type = CardData.ConditionType.HAS_MORE_UNROUTED_UNITS_THAN_ENEMY
	
	node = CardEffect.new()
	node.effect_type = CardData.EffectType.ROUT_LOWEST_TIER_OR_SPEND_DICE
	node.target_type = CardData.TargetType.OPPONENT
	node.value = 1
	node.pool_type = CardData.DicePoolType.MORALE
	
	fx_2.choices = [node]
	card.general_ability.append(fx_2)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 3008: Mega Nobz ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ORKS_MEGA_NOBZ
	card.card_name = "Mega Nobz"
	card.card_tier = CardData.CardTier.TIER_0
	card.offence_icons = 1
	card.defence_icons = 2
	card.required_unit_types = [CardData.UnitType.NOBZ, CardData.UnitType.ONSLAUGHTS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.REROLL_ALL_SPECIFIC_DICE
	fx_1.target_type = CardData.TargetType.OPPONENT
	fx_1.pool_type = CardData.DicePoolType.DEFENSE
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 1
	fx_u_1.pool_type = CardData.CombatTokenType.DEFENSE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 3009: Biker Nobz ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ORKS_BIKER_NOBZ
	card.card_name = "Biker Nobz"
	card.card_tier = CardData.CardTier.TIER_0
	card.offence_icons = 2
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.NOBZ, CardData.UnitType.ONSLAUGHTS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.REROLL_ALL_SPECIFIC_DICE
	fx_1.target_type = CardData.TargetType.OPPONENT
	fx_1.pool_type = CardData.DicePoolType.OFFENSE
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 1
	fx_u_1.pool_type = CardData.CombatTokenType.OFFENSE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 3010: Weirdboyz ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ORKS_WEIRDBOYZ
	card.card_name = "Weirdboyz"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 1
	card.defence_icons = 1
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.ORK_BOYZ, CardData.UnitType.ONSLAUGHTS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.REROLL
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 8
	card.general_ability.append(fx_1)
	
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.REROLL
	fx_2.target_type = CardData.TargetType.OPPONENT
	fx_2.value = 8
	card.general_ability.append(fx_2)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.MIRROR_OPPONENT_TOKEN_GAINS
	fx_u_1.target_type = CardData.TargetType.SELF
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 3011: Party Wagon ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ORKS_PARTY_WAGON
	card.card_name = "Party Wagon"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 1
	card.defence_icons = 2
	card.required_unit_types = [CardData.UnitType.BATTLE_WAGONS, CardData.UnitType.KILL_KROOZERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.SPAWN_REINFORCEMENT_TOKEN
	fx_1.target_type = CardData.TargetType.SELF
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.HAS_MORE_UNROUTED_UNITS_THAN_ENEMY
	
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.value = 2
	opt_1_a.pool_type = CardData.CombatTokenType.OFFENSE
	
	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	opt_1_b.target_type = CardData.TargetType.SELF
	opt_1_b.value = 2
	opt_1_b.pool_type = CardData.CombatTokenType.DEFENSE
	
	fx_u_1.choices = [opt_1_a, opt_1_b]
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 3012: Rokkit Wagon ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ORKS_ROKKIT_WAGON
	card.card_name = "Rokkit Wagon"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 3
	card.required_unit_types = [CardData.UnitType.BATTLE_WAGONS, CardData.UnitType.KILL_KROOZERS]
	
	# --- GENERAL ABILITY ---
	# None
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 3
	fx_u_1.pool_type = CardData.CombatTokenType.OFFENSE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 3013: Snapper Gargant ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ORKS_SNAPPER_GARGANT
	card.card_name = "Snapper Gargant"
	card.card_tier = CardData.CardTier.TIER_3
	card.offence_icons = 4
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.GARGANTS, CardData.UnitType.KILL_KROOZERS]
	
	# --- GENERAL ABILITY ---
	# None
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.DISCARD_BEST_FACEUP_CARD
	fx_u_1.target_type = CardData.TargetType.OPPONENT
	fx_u_1.value = 1
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 3014: Smasher Gargant ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ORKS_SMASHER_GARGANT
	card.card_name = "Smasher Gargant"
	card.card_tier = CardData.CardTier.TIER_3
	card.offence_icons = 2
	card.defence_icons = 3
	card.required_unit_types = [CardData.UnitType.GARGANTS, CardData.UnitType.KILL_KROOZERS]
	
	# --- GENERAL ABILITY ---
	# None
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.DESTROY_OR_SPEND_DICE_BASED_ON_TIER
	fx_u_1.target_type = CardData.TargetType.OPPONENT
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 4001: Hit and Run ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ELDAR_HIT_AND_RUN
	card.card_name = "Hit and Run"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 1
	card.required_unit_types = [CardData.UnitType.ASPECT_WARRIORS, CardData.UnitType.HELLEBORE_FRIGATES]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 2
	fx_1.pool_type = CardData.CombatTokenType.OFFENSE
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	# Pending custom logic implementation
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 4002: Howling Banshees ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ELDAR_HOWLING_BANSHEES
	card.card_name = "Howling Banshees"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 1
	card.required_unit_types = [CardData.UnitType.ASPECT_WARRIORS, CardData.UnitType.HELLEBORE_FRIGATES]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.HAS_MORALE_DICE
	
	gate_1 = CardEffect.new()
	gate_1.effect_type = CardData.EffectType.CONDITIONAL
	gate_1.condition_type = CardData.ConditionType.OPPONENT_HAS_UNROUTED_UNITS
	
	fx_u_2 = CardEffect.new()
	fx_u_2.effect_type = CardData.EffectType.ROUT_LOWEST_TIER
	fx_u_2.target_type = CardData.TargetType.OPPONENT
	
	gate_1.choices.append(fx_u_2)
	fx_u_1.choices.append(gate_1)
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 4003: Striking Scorpions ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ELDAR_STRIKING_SCORPIONS
	card.card_name = "Striking Scorpions"
	card.card_tier = CardData.CardTier.STARTER
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.ASPECT_WARRIORS, CardData.UnitType.HELLEBORE_FRIGATES]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.LOSE_DICE
	fx_u_1.target_type = CardData.TargetType.OPPONENT
	fx_u_1.value = 1
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 4004: Ranger Support ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ELDAR_RANGER_SUPPORT
	card.card_name = "Ranger Support"
	card.card_tier = CardData.CardTier.STARTER
	card.defence_icons = 1
	card.morale_icons = 1
	card.required_unit_types = []
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.IS_ATTACKING
	
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.value = 1
	opt_1_a.pool_type = CardData.CombatTokenType.OFFENSE
	
	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	opt_1_b.target_type = CardData.TargetType.SELF
	opt_1_b.value = 1
	opt_1_b.pool_type = CardData.CombatTokenType.DEFENSE
	
	fx_1.choices.append(opt_1_a)
	fx_1.choices.append(opt_1_b)
	card.general_ability.append(fx_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 4005: Command of the Autarch ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = 4005
	card.card_name = "Command of the Autarch"
	card.card_tier = CardData.CardTier.STARTER
	card.required_unit_types = []
	
	# --- GENERAL ABILITY 1 ---
	gate_1 = CardEffect.new()
	gate_1.effect_type = CardData.EffectType.CONDITIONAL
	gate_1.condition_type = CardData.ConditionType.HAS_ROUTED_UNITS
	
	# IF TRUE: Execute Rally logic cascade
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.RALLY
	branch_true.target_type = CardData.TargetType.SELF
	branch_true.value = 1
	gate_1.choices.append(branch_true)
	
	# IF FALSE / ELSE: Gain 1 Morale Die
	branch_else = CardEffect.new()
	branch_else.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	branch_else.target_type = CardData.TargetType.SELF
	branch_else.value = 1
	branch_else.pool_type = CardData.DicePoolType.MORALE
	gate_1.else_choices.append(branch_else)
	
	card.general_ability.append(gate_1)
	
	# --- GENERAL ABILITY 2 ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.PLAY_RANDOM_CARD_DO_NOT_RESOLVE_ABILITIES
	fx_1.target_type = CardData.TargetType.SELF
	card.general_ability.append(fx_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 4006: Fire Dragon's Vengeance ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ELDAR_FIRE_DRAGONS_VENGEANCE
	card.card_name = "Fire Dragon's Vengeance"
	card.card_tier = CardData.CardTier.TIER_0
	card.offence_icons = 2
	card.required_unit_types = [CardData.UnitType.ASPECT_WARRIORS, CardData.UnitType.HELLEBORE_FRIGATES]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.IS_ATTACKING
	
	node = CardEffect.new()
	node.effect_type = CardData.EffectType.PREVENT_OPPONENT_GAINING_DEFENSE_TOKENS_THIS_ROUND
	node.target_type = CardData.TargetType.OPPONENT
	
	fx_1.choices.append(node)
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 2
	fx_u_1.pool_type = CardData.CombatTokenType.DEFENSE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 4007: Swooping Hawks ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ELDAR_SWOOPING_HAWKS
	card.card_name = "Swooping Hawks"
	card.card_tier = CardData.CardTier.TIER_0
	card.defence_icons = 2
	card.required_unit_types = [CardData.UnitType.ASPECT_WARRIORS, CardData.UnitType.HELLEBORE_FRIGATES]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.IS_DEFENDING
	
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	opt_1_a.target_type = CardData.TargetType.OPPONENT
	opt_1_a.pool_type = CardData.CombatTokenType.OFFENSE
	opt_1_a.value = -3
	
	fx_1.choices.append(opt_1_a)
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.pool_type = CardData.DicePoolType.MORALE
	fx_u_1.gain_token_type = CardData.CombatTokenType.OFFENSE
	fx_u_1.value = 2
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 4008: Wraithguard Advance ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ELDAR_WRAITHGUARD_ADVANCE
	card.card_name = "Wraithguard Advance"
	card.card_tier = CardData.CardTier.TIER_0
	card.offence_icons = 1
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.WRAITHGUARDS, CardData.UnitType.HELLEBORE_FRIGATES, CardData.UnitType.VOID_STALKERS]
	
	# --- GENERAL ABILITY 1 ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CHOICE
	fx_1.target_type = CardData.TargetType.SELF
	
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.GAIN_DICE
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.value = 1
	
	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	opt_1_b.target_type = CardData.TargetType.SELF
	opt_1_b.value = 1
	opt_1_b.pool_type = CardData.DicePoolType.MORALE
	
	fx_1.choices = [opt_1_a, opt_1_b]
	card.general_ability.append(fx_1)
	
	# --- GENERAL ABILITY 2 ---
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.CONVERT_DICE_TO_SPECIFIC_DICE
	fx_2.target_type = CardData.TargetType.SELF
	fx_2.value = 2
	fx_2.pool_type = CardData.DicePoolType.DEFENSE
	fx_2.gain_dice_type = CardData.DicePoolType.OFFENSE
	card.general_ability.append(fx_2)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.OPPONENT_HAS_UNROUTED_UNITS
	
	fork_1 = CardEffect.new()
	fork_1.effect_type = CardData.EffectType.CONDITIONAL
	fork_1.condition_type = CardData.ConditionType.OPPONENT_HAS_MORALE_DICE
	
	# IF TRUE: Strip 1 Morale die
	branch_fork_true = CardEffect.new()
	branch_fork_true.effect_type = CardData.EffectType.LOSE_SPECIFIC_DICE
	branch_fork_true.target_type = CardData.TargetType.OPPONENT
	branch_fork_true.value = 1
	branch_fork_true.pool_type = CardData.DicePoolType.MORALE
	fork_1.choices.append(branch_fork_true)
	
	# IF FALSE / ELSE: Rout lowest tier unit
	branch_fork_else = CardEffect.new()
	branch_fork_else.effect_type = CardData.EffectType.ROUT_LOWEST_TIER
	branch_fork_else.target_type = CardData.TargetType.OPPONENT
	branch_fork_else.value = 1
	fork_1.else_choices.append(branch_fork_else)
	
	fx_u_1.choices.append(fork_1)
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 4009: Wraithguard Support ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ELDAR_WRAITHGUARD_SUPPORT
	card.card_name = "Wraithguard Support"
	card.card_tier = CardData.CardTier.TIER_0
	card.defence_icons = 1
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.WRAITHGUARDS, CardData.UnitType.HELLEBORE_FRIGATES, CardData.UnitType.VOID_STALKERS]
	
	# --- GENERAL ABILITY 1 ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CHOICE
	fx_1.target_type = CardData.TargetType.SELF
	
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.GAIN_DICE
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.value = 1
	
	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	opt_1_b.target_type = CardData.TargetType.SELF
	opt_1_b.value = 1
	opt_1_b.pool_type = CardData.DicePoolType.MORALE
	
	fx_1.choices.append(opt_1_a)
	fx_1.choices.append(opt_1_b)
	card.general_ability.append(fx_1)
	
	# --- GENERAL ABILITY 2 ---
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.CONVERT_DICE_TO_SPECIFIC_DICE
	fx_2.target_type = CardData.TargetType.SELF
	fx_2.value = 2
	fx_2.pool_type = CardData.DicePoolType.OFFENSE
	fx_2.gain_dice_type = CardData.DicePoolType.DEFENSE
	card.general_ability.append(fx_2)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.HAS_MORALE_DICE
	
	# Step 1: Pay cost
	fx_u_2 = CardEffect.new()
	fx_u_2.effect_type = CardData.EffectType.LOSE_SPECIFIC_DICE
	fx_u_2.target_type = CardData.TargetType.SELF
	fx_u_2.value = 1
	fx_u_2.pool_type = CardData.DicePoolType.MORALE
	
	# Step 2: Rally effect
	fx_u_3 = CardEffect.new()
	fx_u_3.effect_type = CardData.EffectType.RALLY
	fx_u_3.target_type = CardData.TargetType.SELF
	fx_u_3.value = 1
	
	fx_u_1.choices.append(fx_u_2)
	fx_u_1.choices.append(fx_u_3)
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 4010: Fire Prism ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ELDAR_FIRE_PRISM
	card.card_name = "Fire Prism"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 2
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.FALCONS, CardData.UnitType.VOID_STALKERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONVERT_DICE_TO_SPECIFIC_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 99 
	fx_1.pool_type = CardData.DicePoolType.OFFENSE 
	fx_1.max_spend = CardData.DicePoolType.MORALE  
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.IS_ATTACKING
	
	# IF TRUE (Attacking): Gain 2 Offence Tokens
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	branch_true.target_type = CardData.TargetType.SELF
	branch_true.value = 2
	branch_true.pool_type = CardData.CombatTokenType.OFFENSE
	fx_u_1.choices.append(branch_true)
	
	# IF FALSE / ELSE (Defending): Opponent loses 5 Defence Tokens
	branch_else = CardEffect.new()
	branch_else.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	branch_else.target_type = CardData.TargetType.OPPONENT
	branch_else.value = -5
	branch_else.pool_type = CardData.CombatTokenType.DEFENSE
	fx_u_1.else_choices.append(branch_else)
	
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 4011: Wave Serpent ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ELDAR_WAVE_SERPENT
	card.card_name = "Wave Serpent"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 1
	card.defence_icons = 2
	card.required_unit_types = [CardData.UnitType.FALCONS, CardData.UnitType.VOID_STALKERS]
	
	# --- GENERAL ABILITY 1 ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	# --- GENERAL ABILITY 2 ---
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.CONDITIONAL
	fx_2.condition_type = CardData.ConditionType.OPPONENT_HAS_MORALE_DICE
	
	# IF TRUE: Opponent spends (loses) 1 Morale die to break your shield deployment
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.LOSE_SPECIFIC_DICE
	opt_1_a.target_type = CardData.TargetType.OPPONENT
	opt_1_a.value = 1
	opt_1_a.pool_type = CardData.DicePoolType.MORALE
	fx_2.choices.append(opt_1_a)
	
	# IF FALSE / ELSE: Your shield deploys successfully! Gain 3 Defense Tokens
	branch_else = CardEffect.new()
	branch_else.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	branch_else.target_type = CardData.TargetType.SELF
	branch_else.value = 3
	branch_else.pool_type = CardData.CombatTokenType.DEFENSE
	fx_2.else_choices.append(branch_else)
	
	card.general_ability.append(fx_2)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 4012: Spiritseer's Guidance ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ELDAR_SPRITSEERS_GUIDANCE
	card.card_name = "Spiritseer's Guidance"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 1
	card.defence_icons = 1
	card.morale_icons = 1
	card.required_unit_types = []
	
	# --- GENERAL ABILITY 1 ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	fx_1.pool_type = CardData.DicePoolType.MORALE
	card.general_ability.append(fx_1)
	
	# --- GENERAL ABILITY 2 ---
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.CONDITIONAL
	fx_2.condition_type = CardData.ConditionType.HAS_UNROUTED_UNITS_AND_ROUTING_DESTRUCTION_IS_NOT_ACTIVE
	
	# Payload Step A: Rout 1 lowest-tier friendly unit
	fx_3 = CardEffect.new()
	fx_3.effect_type = CardData.EffectType.ROUT_LOWEST_TIER
	fx_3.target_type = CardData.TargetType.SELF
	fx_3.value = 1
	fx_2.choices.append(fx_3)
	
	# Payload Step B: Trigger global damage immunity for the round
	fx_4 = CardEffect.new()
	fx_4.effect_type = CardData.EffectType.ALL_UNITS_GAIN_DAMAGE_IMMUNITY_THIS_ROUND
	fx_4.target_type = CardData.TargetType.SELF
	fx_4.value = 1
	fx_2.choices.append(fx_4)
	
	card.general_ability.append(fx_2)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 4013: Holofield Emitter ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ELDAR_HOLOFIELD_EMITTER
	card.card_name = "Holofield Emitter"
	card.card_tier = CardData.CardTier.TIER_3
	card.offence_icons = 1
	card.defence_icons = 2
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.WARLOCK_TITANS, CardData.UnitType.VOID_STALKERS]
	
	# --- GENERAL ABILITY 1 ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	# --- GENERAL ABILITY 2 ---
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.DRAW_COMBAT_CARDS
	fx_2.target_type = CardData.TargetType.SELF
	fx_2.value = 1
	card.general_ability.append(fx_2)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.PLAY_RANDOM_CARD_DO_NOT_RESOLVE_ABILITIES
	fx_u_1.target_type = CardData.TargetType.SELF
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 4014: Psychic Lance ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.ELDAR_PSYCHIC_LANCE
	card.card_name = "Psychic Lance"
	card.card_tier = CardData.CardTier.TIER_3
	card.offence_icons = 2
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.WARLOCK_TITANS, CardData.UnitType.VOID_STALKERS]
	
	# --- GENERAL ABILITY 1 ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	# --- GENERAL ABILITY 2 ---
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.DISCARD_RANDOM_CARD_FROM_HAND
	fx_2.target_type = CardData.TargetType.OPPONENT
	card.general_ability.append(fx_2)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.IS_FIRST_COMBAT_ROUND
	
	# --- TRACK A: IT IS ROUND 1 (True Branch) ---
	gate_1 = CardEffect.new()
	gate_1.effect_type = CardData.EffectType.CONDITIONAL
	gate_1.condition_type = CardData.ConditionType.IS_ATTACKING
	
	# IF DEFENDING (Else Branch of Round 1): Safely harvest the token payload
	fx_u_2 = CardEffect.new()
	fx_u_2.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_u_2.target_type = CardData.TargetType.SELF
	fx_u_2.value = 4
	fx_u_2.pool_type = CardData.CombatTokenType.OFFENSE
	gate_1.else_choices.append(fx_u_2)
	
	# Bind inner role checks to the top-level round 1 true track
	fx_u_1.choices.append(gate_1)
	
	# --- TRACK B: IT IS NOT ROUND 1 (False / Else Branch) ---
	branch_else = CardEffect.new()
	branch_else.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	branch_else.target_type = CardData.TargetType.SELF
	branch_else.value = 4
	branch_else.pool_type = CardData.CombatTokenType.OFFENSE
	fx_u_1.else_choices.append(branch_else)
	
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 5001: Fire Support ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.IG_FIRE_SUPPORT
	card.card_name = "Fire Support"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 1
	card.required_unit_types = [
		CardData.UnitType.GUARDSMEN,
		CardData.UnitType.LUNAR_CLASS_CRUISERS
	]
	
	# --- GENERAL ABILITY 1 ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.DELAY_UNTIL_START_OF_DAMAGE_STEP
	fx_1.target_type = CardData.TargetType.SELF
	
	gate_1 = CardEffect.new()
	gate_1.effect_type = CardData.EffectType.CONDITIONAL
	gate_1.condition_type = CardData.ConditionType.IS_ATTACKING
	
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	branch_true.target_type = CardData.TargetType.OPPONENT
	branch_true.value = -2
	branch_true.pool_type = CardData.CombatTokenType.DEFENSE
	
	gate_1.choices = [branch_true]
	fx_1.choices = [gate_1]
	card.general_ability.append(fx_1)
	
	# --- GENERAL ABILITY 2 ---
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.CONDITIONAL
	fx_2.condition_type = CardData.ConditionType.IS_DEFENDING
	
	node = CardEffect.new()
	node.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	node.target_type = CardData.TargetType.SELF
	node.value = 2
	node.pool_type = CardData.CombatTokenType.DEFENSE
	
	fx_2.choices = [node]
	card.general_ability.append(fx_2)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.REROLL
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 1
	fx_u_1.pool_type = CardData.DicePoolType.DEFENSE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 5002: For the Emperor! ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.IG_FOR_THE_EMPEROR
	card.card_name = "For the Emperor!"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 1
	card.required_unit_types = [CardData.UnitType.GUARDSMEN, CardData.UnitType.LUNAR_CLASS_CRUISERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.REROLL
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.GAIN_TOKEN_PER_SPECIFIC_UNROUTED_UNITS
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 1  # Multiplier payout per qualified figure
	fx_u_1.pool_type = CardData.CombatTokenType.OFFENSE  # Target pool (Offense)
	fx_u_1.max_value = 3  # Hard ceiling cap limit
	fx_u_1.gain_per_unit_type = [CardData.UnitType.GUARDSMEN, CardData.UnitType.LUNAR_CLASS_CRUISERS]
	
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 5003: Incoming! ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.IG_INCOMING
	card.card_name = "Incoming!"
	card.card_tier = CardData.CardTier.STARTER
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.GUARDSMEN, CardData.UnitType.LUNAR_CLASS_CRUISERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.GAIN_TOKEN_PER_SPECIFIC_UNROUTED_UNITS
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 1
	fx_u_1.pool_type = CardData.CombatTokenType.DEFENSE
	fx_u_1.max_value = 3
	fx_u_1.gain_per_unit_type = [CardData.UnitType.GUARDSMEN, CardData.UnitType.LUNAR_CLASS_CRUISERS]
	
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	
	# ==========================================================================
	# --- CARD 5004: Iron Discipline ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.IG_IRON_DISCIPLINE
	card.card_name = "Iron Discipline"
	card.card_tier = CardData.CardTier.STARTER
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.GUARDSMEN,CardData.UnitType.LUNAR_CLASS_CRUISERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_DICE_PER_DIFFERENT_TIER_UNIT
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.RALLY
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 1
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 5005: Ratling Marksmen ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.IG_RATLING_MARKSMEN
	card.card_name = "Ratling Marksmen"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 1
	card.required_unit_types = [CardData.UnitType.GUARDSMEN,CardData.UnitType.LUNAR_CLASS_CRUISERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.DELAY_UNTIL_START_OF_DAMAGE_STEP
	fx_1.target_type = CardData.TargetType.SELF
	
	node = CardEffect.new()
	node.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	node.target_type = CardData.TargetType.OPPONENT
	node.value = -2
	node.pool_type = CardData.CombatTokenType.OFFENSE
	
	fx_1.choices = [node]
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.OPPONENT_HAS_UNROUTED_UNITS
	
	node = CardEffect.new()
	node.effect_type = CardData.EffectType.ROUT_LOWEST_TIER_OR_SPEND_DICE
	node.target_type = CardData.TargetType.OPPONENT
	node.value = 1
	node.pool_type = CardData.DicePoolType.RANDOM
	
	fx_u_1.choices = [node]
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 5006: Sentinel Reconnaissance ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.IG_SENTINEL_RECONNAISSANCE
	card.card_name = "Sentinel Reconnaissance"
	card.card_tier = CardData.CardTier.TIER_0
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.OGRYNS,CardData.UnitType.LUNAR_CLASS_CRUISERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.HAS_MORE_UNROUTED_UNITS_THAN_OPPONENT
	
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.ROUT_LOWEST_TIER_OR_SPEND_DICE
	branch_true.target_type = CardData.TargetType.OPPONENT
	branch_true.value = 1
	branch_true.pool_type = 3
	
	fx_1.choices = [branch_true]
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CHOICE
	fx_u_1.target_type = CardData.TargetType.SELF
	
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.value = 2
	opt_1_a.pool_type = CardData.DicePoolType.OFFENSE
	
	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	opt_1_b.target_type = CardData.TargetType.SELF
	opt_1_b.value = 2
	opt_1_b.pool_type = CardData.DicePoolType.DEFENSE
	
	fx_u_1.choices = [opt_1_a, opt_1_b]
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 5007: Ogryn Shock Troops ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.IG_OGRYN_SHOCK_TROOPS
	card.card_name = "Ogryn Shock Troops"
	card.card_tier = CardData.CardTier.TIER_0
	card.offence_icons = 2
	card.required_unit_types = [CardData.UnitType.OGRYNS, CardData.UnitType.LUNAR_CLASS_CRUISERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.HAS_AT_LEAST_2_MORALE_DICE
	
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.REROLL
	branch_true.target_type = CardData.TargetType.SELF
	branch_true.value = 2
	branch_true.pool_type = CardData.DicePoolType.MORALE
	fx_1.choices = [branch_true]
	
	branch_else = CardEffect.new()
	branch_else.effect_type = CardData.EffectType.REROLL
	branch_else.target_type = CardData.TargetType.SELF
	branch_else.value = 2
	branch_else.pool_type = CardData.DicePoolType.DEFENSE
	fx_1.else_choices = [branch_else] 
	
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.GAIN_TOKEN_PER_SPECIFIC_UNROUTED_UNITS
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 1
	fx_u_1.pool_type = CardData.CombatTokenType.DEFENSE
	fx_u_1.max_value = 3
	
	# Pass raw enums straight into your new native property array
	fx_u_1.gain_per_unit_type = [CardData.UnitType.GUARDSMEN, CardData.UnitType.LUNAR_CLASS_CRUISERS]
	
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 5008: BULLGRYN BULWARK ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.IG_BULLGRYN_BULWARK
	card.card_name = "Bullgryn Bulwark"
	card.card_tier = CardData.CardTier.TIER_0
	card.defence_icons = 2
	card.required_unit_types = [CardData.UnitType.OGRYNS, CardData.UnitType.LUNAR_CLASS_CRUISERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.HAS_AT_LEAST_2_MORALE_DICE
	
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.REROLL
	branch_true.target_type = CardData.TargetType.SELF
	branch_true.value = 2
	branch_true.pool_type = CardData.DicePoolType.MORALE
	fx_1.choices = [branch_true]
	
	branch_else = CardEffect.new()
	branch_else.effect_type = CardData.EffectType.REROLL
	branch_else.target_type = CardData.TargetType.SELF
	branch_else.value = 2
	branch_else.pool_type = CardData.DicePoolType.OFFENSE
	fx_1.else_choices = [branch_else] 
	
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.GAIN_TOKEN_PER_SPECIFIC_UNROUTED_UNITS
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 1
	fx_u_1.pool_type = CardData.CombatTokenType.OFFENSE
	fx_u_1.max_value = 3
	
	# Pass raw enums straight into your new native property array
	fx_u_1.gain_per_unit_type = [CardData.UnitType.GUARDSMEN, CardData.UnitType.LUNAR_CLASS_CRUISERS]
	
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 5009: Mechanised Combat Group ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.IG_MECHANISED_COMBAT_GROUP
	card.card_name = "Mechanised Combat Group"
	card.card_tier = CardData.CardTier.TIER_0
	card.offence_icons = 1
	card.defence_icons = 1
	card.morale_icons = 1
	
	# --- GENERAL ABILITY WRAPPER ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.DELAY_UNTIL_START_OF_DAMAGE_STEP
	fx_1.target_type = CardData.TargetType.SELF
	
	# --- INNER CONDITIONAL ENVIRONMENT GATE ---
	gate_1 = CardEffect.new()
	gate_1.effect_type = CardData.EffectType.CONDITIONAL
	gate_1.condition_type = CardData.ConditionType.IS_GROUND_COMBAT
	
	# IF TRUE: Execute scaling with Guardsmen and Ogryns
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.OPPONENT_LOSES_TOKENS_PER_SPECIFIC_UNIT_PAIR
	branch_true.target_type = CardData.TargetType.OPPONENT
	branch_true.value = 3  
	branch_true.pool_type = CardData.CombatTokenType.OFFENSE
	branch_true.gain_per_unit_type = [CardData.UnitType.GUARDSMEN, CardData.UnitType.OGRYNS]
	gate_1.choices.append(branch_true)
	
	# IF FALSE / ELSE: Execute scaling with Cruisers and Battleships instead
	branch_else = CardEffect.new()
	branch_else.effect_type = CardData.EffectType.OPPONENT_LOSES_TOKENS_PER_SPECIFIC_UNIT_PAIR
	branch_else.target_type = CardData.TargetType.OPPONENT
	branch_else.value = 3  
	branch_else.pool_type = CardData.CombatTokenType.OFFENSE
	branch_else.gain_per_unit_type = [CardData.UnitType.LUNAR_CLASS_CRUISERS, CardData.UnitType.EMPEROR_CLASS_BATTLESHIPS]
	gate_1.else_choices.append(branch_else)
	
	# Nest the completed gate sequence inside the delay trigger track
	fx_1.choices.append(gate_1)
	card.general_ability.append(fx_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 5010: Wyvern Suppression Fire ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.IG_WYVERN_SUPPRESSION_FIRE
	card.card_name = "Wyvern Suppression Fire"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 1
	card.defence_icons = 2
	card.required_unit_types = [
		CardData.UnitType.LEMAN_RUSS_BATTLE_TANKS, 
		CardData.UnitType.EMPEROR_CLASS_BATTLESHIPS
	]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.HAS_MORE_TIER_0_UNITS_THAN_OPPONENT
	fx_1.target_type = CardData.TargetType.SELF
	
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.ROUT_LOWEST_TIER
	branch_true.target_type = CardData.TargetType.OPPONENT
	branch_true.value = 1  
	
	fx_1.choices = [branch_true]
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.OPPONENT_HAS_ROUTED_TIER_0_UNITS_OR_ROUTED_TIER_1_UNITS
	fx_u_1.target_type = CardData.TargetType.SELF
	
	node = CardEffect.new()
	node.effect_type = CardData.EffectType.DESTROY_LOWEST_TIER
	node.target_type = CardData.TargetType.OPPONENT
	node.value = 1
	node.destruction_mode = CardData.DestructionMode.ROUTED
	
	fx_u_1.choices = [node]
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 5011: Armoured Spearhead ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.IG_ARMOURED_SPEARHEAD
	card.card_name = "Armoured Spearhead"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 3
	card.required_unit_types = [
		CardData.UnitType.LEMAN_RUSS_BATTLE_TANKS, 
		CardData.UnitType.EMPEROR_CLASS_BATTLESHIPS
	]
	
	# --- GENERAL ABILITY ---
	# Ground Track: Internal func guard clause skips if not a ground theater
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.ARMOURED_SPEARHEAD_GENERAL_ABILITY_GROUND
	fx_1.target_type = CardData.TargetType.SELF
	card.general_ability.append(fx_1)
	
	# Void Track: Internal func guard clause skips if not a void theater
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.ARMOURED_SPEARHEAD_GENERAL_ABILITY_VOID
	fx_2.target_type = CardData.TargetType.SELF
	card.general_ability.append(fx_2)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 5012: Combined Arms ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.IG_COMBINED_ARMS
	card.card_name = "Combined Arms"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 1
	card.defence_icons = 1

	# --- GENERAL ABILITY: EFFECT 1 (Theater-conditional diversity scaling) ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.IS_GROUND_COMBAT

	# 🌍 IF TRUE (Ground Combat): Choose between 1 Offence or 1 Defence token per unique unrouted tier
	gate_1 = CardEffect.new()
	gate_1.effect_type = CardData.EffectType.CHOICE

	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.GAIN_TOKEN_PER_DIFFERENT_TIER_UNROUTED_UNITS
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.value = 1
	opt_1_a.pool_type = CardData.CombatTokenType.OFFENSE

	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.GAIN_TOKEN_PER_DIFFERENT_TIER_UNROUTED_UNITS
	opt_1_b.target_type = CardData.TargetType.SELF
	opt_1_b.value = 1
	opt_1_b.pool_type = CardData.CombatTokenType.DEFENSE

	gate_1.choices.append(opt_1_a)
	gate_1.choices.append(opt_1_b)
	fx_1.choices.append(gate_1)

	# 🌌 IF FALSE / ELSE (Void Combat): Choose between 2 Offence or 2 Defence tokens per unique unrouted tier
	fork_1 = CardEffect.new()
	fork_1.effect_type = CardData.EffectType.CHOICE

	opt_u_a = CardEffect.new()
	opt_u_a.effect_type = CardData.EffectType.GAIN_TOKEN_PER_DIFFERENT_TIER_UNROUTED_UNITS
	opt_u_a.target_type = CardData.TargetType.SELF
	opt_u_a.value = 2
	opt_u_a.pool_type = CardData.CombatTokenType.OFFENSE

	opt_u_b = CardEffect.new()
	opt_u_b.effect_type = CardData.EffectType.GAIN_TOKEN_PER_DIFFERENT_TIER_UNROUTED_UNITS
	opt_u_b.target_type = CardData.TargetType.SELF
	opt_u_b.value = 2
	opt_u_b.pool_type = CardData.CombatTokenType.DEFENSE

	fork_1.choices.append(opt_u_a)
	fork_1.choices.append(opt_u_b)
	fx_1.else_choices.append(fork_1)

	card.general_ability.append(fx_1)

	# --- GENERAL ABILITY: EFFECT 2 (Gain Dice) ---
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.GAIN_DICE
	fx_2.target_type = CardData.TargetType.SELF
	fx_2.value = 1
	card.general_ability.append(fx_2)

	# --- GENERAL ABILITY: EFFECT 3 (Rally) ---
	fx_3 = CardEffect.new()
	fx_3.effect_type = CardData.EffectType.RALLY
	fx_3.target_type = CardData.TargetType.SELF
	card.general_ability.append(fx_3)

	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 5013: Hammer of the Emperor ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.IG_HAMMER_OF_THE_EMPEROR
	card.card_name = "Hammer of the Emperor"
	card.card_tier = CardData.CardTier.TIER_3
	card.offence_icons = 3
	card.required_unit_types = [CardData.UnitType.WARHOUND_TITANS, CardData.UnitType.EMPEROR_CLASS_BATTLESHIPS]

	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.LOSE_SPECIFIC_DICE
	fx_1.target_type = CardData.TargetType.OPPONENT
	fx_1.pool_type = CardData.DicePoolType.DEFENSE
	fx_1.value = 1
	card.general_ability.append(fx_1)

	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.IS_GROUND_COMBAT

	# 🌍 IF TRUE (Ground Combat): Gain 2 Offence tokens per unique unrouted tier (capped at 6)
	opt_u_a = CardEffect.new()
	opt_u_a.effect_type = CardData.EffectType.GAIN_TOKEN_PER_DIFFERENT_TIER_UNROUTED_UNITS
	opt_u_a.target_type = CardData.TargetType.SELF
	opt_u_a.value = 2
	opt_u_a.pool_type = CardData.CombatTokenType.OFFENSE
	opt_u_a.max_value = 6

	# 🌌 IF FALSE / ELSE (Void Combat): Gain 3 Offence tokens per unique unrouted tier
	opt_u_b = CardEffect.new()
	opt_u_b.effect_type = CardData.EffectType.GAIN_TOKEN_PER_DIFFERENT_TIER_UNROUTED_UNITS
	opt_u_b.target_type = CardData.TargetType.SELF
	opt_u_b.value = 3
	opt_u_b.pool_type = CardData.CombatTokenType.OFFENSE

	fx_u_1.choices.append(opt_u_a)
	fx_u_1.else_choices.append(opt_u_b)
	card.unit_ability.append(fx_u_1)

	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 5014: Titan Support ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.IG_TITAN_SUPPORT
	card.card_name = "Titan Support"
	card.card_tier = CardData.CardTier.TIER_3
	card.offence_icons = 1
	card.defence_icons = 2
	card.morale_icons = 2
	card.required_unit_types = [CardData.UnitType.WARHOUND_TITANS, CardData.UnitType.EMPEROR_CLASS_BATTLESHIPS]

	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.REROLL_PER_DIFFERENT_TIER_UNROUTED_UNITS
	fx_1.target_type = CardData.TargetType.OPPONENT
	fx_1.value = 1
	fx_1.pool_type = CardData.DicePoolType.OFFENSE
	card.general_ability.append(fx_1)

	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.PREVENT_ROUTING_THIS_ROUND
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 2 # Sets the structural max_tier threshold to Tier 2 and below
	card.unit_ability.append(fx_u_1)

	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 6001: Hormagaunt Brood ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TYRANID_HORMAGAUNT_BROOD
	card.card_name = "Hormagaunt Brood"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 1
	card.required_unit_types = [CardData.UnitType.GAUNTS, CardData.UnitType.DEVOURER_BIO_SHIPS]
	
	# --- GENERAL ABILITY ---
	# Gain 1 Defence Token
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	fx_1.pool_type = CardData.CombatTokenType.DEFENSE
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY (NESTED CONDITIONAL BRANCHES) ---
	# Outer Gate: Check if Ground Combat conditions match
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.IS_GROUND_COMBAT_AND_HAS_AT_LEAST_2_UNITS
	
	# --- IF OUTER TRUE: Ground Combat Sacrifice (Tier 0) ---
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS
	branch_true.target_type = CardData.TargetType.SELF
	branch_true.value = 3
	branch_true.specific_unit_tier = 0
	branch_true.destruction_mode = CardData.DestructionMode.UNROUTED
	branch_true.gain_token_type = CardData.CombatTokenType.OFFENSE
	fx_u_1.choices.append(branch_true)
	
	# --- IF OUTER FALSE: Explicitly check Void Combat conditions ---
	fork_1 = CardEffect.new()
	fork_1.effect_type = CardData.EffectType.CONDITIONAL
	fork_1.condition_type = CardData.ConditionType.IS_VOID_COMBAT_AND_HAS_AT_LEAST_2_UNITS
	
	# --- IF INNER TRUE: Void Combat Sacrifice (Tier 0) ---
	branch_fork_true = CardEffect.new()
	branch_fork_true.effect_type = CardData.EffectType.DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS
	branch_fork_true.target_type = CardData.TargetType.SELF
	branch_fork_true.value = 3
	branch_fork_true.specific_unit_tier = 0
	branch_fork_true.destruction_mode = CardData.DestructionMode.UNROUTED
	branch_fork_true.gain_token_type = CardData.CombatTokenType.OFFENSE
	fork_1.choices.append(branch_fork_true)
	
	# Pipe the void branch check directly into the ground check's failure route
	fx_u_1.else_choices.append(fork_1)
	
	# Append the master conditional gate to the card execution stack
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 6002: Genestealer Hybrids ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TYRANID_GENESTEALER_HYBRIDS
	card.card_name = "Genestealer Hybrids"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 1
	card.required_unit_types = [CardData.UnitType.GAUNTS, CardData.UnitType.DEVOURER_BIO_SHIPS]
	
	# --- UNIT ABILITY ---
	# Steals 1 die of the type the opponent possesses the most of
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.STEAL_HIGHEST_DICE_TYPE
	fx_u_1.target_type = CardData.TargetType.OPPONENT
	fx_u_1.value = 1
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 6003: Hive Tyrant ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TYRANID_HIVE_TYRANT
	card.card_name = "Hive Tyrant"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 1
	card.required_unit_types = [CardData.UnitType.TYRANID_WARRIORS, CardData.UnitType.DEVOURER_BIO_SHIPS]
	
	# --- GENERAL ABILITY ---
	# Play the top/random card from the deck without resolving its abilities
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.PLAY_RANDOM_CARD_DO_NOT_RESOLVE_ABILITIES
	fx_1.target_type = CardData.TargetType.SELF
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY 1 ---
	# Rally 1 self unit
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.RALLY
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 1
	card.unit_ability.append(fx_u_1)
	
	# --- UNIT ABILITY 2 (CHOICE CONVERSION) ---
	# Convert 1 Morale Die into either 1 Offence Die OR 1 Defence Die
	fx_u_2 = CardEffect.new()
	fx_u_2.effect_type = CardData.EffectType.CHOICE
	
	# Option A: Convert 1 Morale (pool_type) to 1 Offence (gain_dice_type)
	opt_u_a = CardEffect.new()
	opt_u_a.effect_type = CardData.EffectType.CONVERT_DICE_TO_SPECIFIC_DICE
	opt_u_a.target_type = CardData.TargetType.SELF
	opt_u_a.value = 1
	opt_u_a.pool_type = CardData.DicePoolType.MORALE        # Index 3 = Convert FROM
	opt_u_a.gain_dice_type = CardData.DicePoolType.OFFENSE   # Index 13 = Convert TO
	fx_u_2.choices.append(opt_u_a)
	
	# Option B: Convert 1 Morale (pool_type) to 1 Defence (gain_dice_type)
	opt_u_b = CardEffect.new()
	opt_u_b.effect_type = CardData.EffectType.CONVERT_DICE_TO_SPECIFIC_DICE
	opt_u_b.target_type = CardData.TargetType.SELF
	opt_u_b.value = 1
	opt_u_b.pool_type = CardData.DicePoolType.MORALE        # Index 3 = Convert FROM
	opt_u_b.gain_dice_type = CardData.DicePoolType.DEFENSE   # Index 13 = Convert TO
	fx_u_2.choices.append(opt_u_b)
	
	card.unit_ability.append(fx_u_2)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 6004: Burrowing Organisms ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TYRANID_BURROWING_ORGANISMS
	card.card_name = "Burrowing Organisms"
	card.card_tier = CardData.CardTier.STARTER
	card.defence_icons = 1
	card.required_unit_types = []
	
	# --- GENERAL ABILITY ---
	# Branch logic based on attacker status
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.IS_ATTACKING
	
	# IF TRUE: Gaining ground on assault -> Gain 2 Defence Tokens
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	branch_true.target_type = CardData.TargetType.SELF
	branch_true.value = 2
	branch_true.pool_type = CardData.CombatTokenType.DEFENSE
	fx_1.choices.append(branch_true)
	
	# IF FALSE / ELSE:  Spawn 1 Reinforcement Token
	branch_else = CardEffect.new()
	branch_else.effect_type = CardData.EffectType.SPAWN_REINFORCEMENT_TOKEN
	branch_else.target_type = CardData.TargetType.SELF
	branch_else.value = 1
	fx_1.else_choices.append(branch_else)
	
	card.general_ability.append(fx_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 6005: Rain of Spores ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TYRANID_RAIN_OF_SPORES
	card.card_name = "Rain of Spores"
	card.card_tier = CardData.CardTier.STARTER
	card.defence_icons = 1
	card.required_unit_types = []
	
	# No General or Unit abilities
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 6006: Winged Horror ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TYRANID_WINGED_HORROR
	card.card_name = "Winged Horror"
	card.card_tier = CardData.CardTier.TIER_0
	card.offence_icons = 2
	card.required_unit_types = [CardData.UnitType.TYRANID_WARRIORS, CardData.UnitType.DEVOURER_BIO_SHIPS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.HAS_AT_LEAST_2_UNITS_AND_HAS_TIER_0_UNIT
	
	# --- IF TRUE: Destroy a Tier 0 unit to harvest 3 Offence Tokens ---
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS
	branch_true.target_type = CardData.TargetType.SELF
	branch_true.value = 3
	branch_true.specific_unit_tier = 0
	branch_true.destruction_mode = CardData.DestructionMode.UNROUTED
	branch_true.gain_token_type = CardData.CombatTokenType.OFFENSE
	fx_1.choices.append(branch_true)
	
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	# Gain 2 extra Offence icons for the NEXT round
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.GAIN_EXTRA_ICONS_FOR_NEXT_ROUND
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 2
	fx_u_1.pool_type = CardData.DicePoolType.OFFENSE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 6007: Ripper Swarms ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TYRANID_RIPPER_SWARMS
	card.card_name = "Ripper Swarms"
	card.card_tier = CardData.CardTier.TIER_0
	card.offence_icons = 2
	card.required_unit_types = [CardData.UnitType.GAUNTS, CardData.UnitType.DEVOURER_BIO_SHIPS]
	
	# --- GENERAL ABILITY ---
	# Gain 2 Offence Tokens
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 2
	fx_1.pool_type = CardData.CombatTokenType.OFFENSE
	card.general_ability.append(fx_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 6008: Termagant Brood ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TYRANID_TERMAGANT_BROOD
	card.card_name = "Termagant Brood"
	card.card_tier = CardData.CardTier.TIER_0
	card.offence_icons = 1
	card.defence_icons = 1
	card.required_unit_types = []
	
	# --- GENERAL ABILITY 1: CONDITIONAL TOKEN SCALING ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.HAS_AT_LEAST_3_TIER_0_UNITS
	
	# IF TRUE: Count specific unrouted units to scale token generation
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.GAIN_TOKEN_PER_SPECIFIC_UNROUTED_UNITS
	branch_true.target_type = CardData.TargetType.SELF
	branch_true.gain_per_unit_type = [CardData.UnitType.GAUNTS, CardData.UnitType.DEVOURER_BIO_SHIPS]
	branch_true.pool_type = CardData.CombatTokenType.OFFENSE 
	fx_1.choices.append(branch_true)
	
	# IF FALSE / ELSE: Spawn 1 Reinforcement Token
	branch_else = CardEffect.new()
	branch_else.effect_type = CardData.EffectType.SPAWN_REINFORCEMENT_TOKEN
	branch_else.target_type = CardData.TargetType.SELF
	branch_else.value = 1
	fx_1.else_choices.append(branch_else)
	
	card.general_ability.append(fx_1)
	
	# --- GENERAL ABILITY 2: IMMEDIATE SNAPSHOT PASS ---
	# Takes the snapshot state instantly when the card is played
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.TAKE_TERMAGANT_BROOD_ABILITY_2_SNAPSHOT
	fx_2.target_type = CardData.TargetType.SELF
	card.general_ability.append(fx_2)
	
	# --- GENERAL ABILITY 3: DELAYED CASUALTY EVALUATION ---
	# Gated execution that sleeps until the damage step completes assessment loops
	fx_3 = CardEffect.new()
	fx_3.effect_type = CardData.EffectType.DELAY_UNTIL_END_OF_DAMAGE_STEP
	fx_3.target_type = CardData.TargetType.SELF
	
	node = CardEffect.new()
	node.effect_type = CardData.EffectType.RESOLVE_TERMAGANT_BROOD_ABILITY_2
	node.target_type = CardData.TargetType.SELF
	node.value = 1 # Scaling multiplier coefficient
	
	fx_3.choices.append(node)
	card.general_ability.append(fx_3)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 6009: Warrior Brood ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TYRANID_WARRIOR_BROOD
	card.card_name = "Warrior Brood"
	card.card_tier = CardData.CardTier.TIER_0
	card.offence_icons = 1
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.TYRANID_WARRIORS, CardData.UnitType.LEVIATHAN_HIVE_SHIPS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.HAS_AT_LEAST_2_UNITS_AND_HAS_TIER_0_UNIT
	
	# First effect on true branch: Sacrifice a Tier 0 unit for 2 Defense Tokens
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS
	branch_true.target_type = CardData.TargetType.SELF
	branch_true.value = 2
	branch_true.specific_unit_tier = 0
	branch_true.destruction_mode = CardData.DestructionMode.UNROUTED
	branch_true.gain_token_type = CardData.CombatTokenType.DEFENSE
	fx_1.choices.append(branch_true)
	
	# Second effect on true branch: +2 Damage Reduction next round
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.ADD_ADDITIONAL_DAMAGE_REDUCTION_FOR_NEXT_ROUND
	branch_true.target_type = CardData.TargetType.SELF
	branch_true.value = 2
	fx_1.choices.append(branch_true)
	
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	# Modal Choice Container
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.CHOICE
	
	# Option A: Reroll Offense Dice
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.REROLL_ALL_SPECIFIC_DICE
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.pool_type = CardData.DicePoolType.OFFENSE
	fx_2.choices.append(opt_1_a)
	
	# Option B: Reroll Defense Dice
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.REROLL_ALL_SPECIFIC_DICE
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.pool_type = CardData.DicePoolType.DEFENSE
	fx_2.choices.append(opt_1_a)
	
	# Option C: Reroll Morale Dice
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.REROLL_ALL_SPECIFIC_DICE
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.pool_type = CardData.DicePoolType.MORALE
	fx_2.choices.append(opt_1_a)
	
	card.unit_ability.append(fx_2)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 6010: Scything Talons ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TYRANID_SCYTHING_TALONS
	card.card_name = "Scything Talons"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 2
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.CARNIFEXES, CardData.UnitType.LEVIATHAN_HIVE_SHIPS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.ADD_ADDITIONAL_DAMAGE_ON_SUFFERING_DAMAGE
	fx_1.target_type = CardData.TargetType.OPPONENT
	fx_1.value = 3
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.HAS_AT_LEAST_2_UNITS
	
	# First effect on true branch: Destroy a Tier 2 unit to harvest 3 Offence Tokens
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS
	branch_true.target_type = CardData.TargetType.SELF
	branch_true.value = 3
	branch_true.specific_unit_tier = 2
	branch_true.destruction_mode = CardData.DestructionMode.UNROUTED
	branch_true.gain_token_type = CardData.CombatTokenType.OFFENSE
	fx_u_1.choices.append(branch_true)
	
	# Second effect on true branch: Additional payload generation of 2 Defence Tokens
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	branch_true.target_type = CardData.TargetType.SELF
	branch_true.value = 2
	branch_true.pool_type = CardData.CombatTokenType.DEFENSE
	fx_u_1.choices.append(branch_true)
	
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 6011: Crushing Claws ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TYRANID_CRUSHING_CLAWS
	card.card_name = "Crushing Claws"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 1
	card.defence_icons = 2
	card.required_unit_types = [CardData.UnitType.CARNIFEXES, CardData.UnitType.LEVIATHAN_HIVE_SHIPS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.HAS_AT_LEAST_2_UNITS_AND_HAS_TIER_0_UNIT
	
	# IF TRUE: Melt a tier 0 unit to generate 3 Offence tokens
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS
	branch_true.target_type = CardData.TargetType.SELF
	branch_true.value = 3
	branch_true.specific_unit_tier = 0
	branch_true.destruction_mode = CardData.DestructionMode.UNROUTED
	branch_true.gain_token_type = CardData.CombatTokenType.OFFENSE
	fx_1.choices.append(branch_true)
	
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.HAS_MORALE_DICE
	
	# --- IF TRUE BRANCH: Pay Morale to strip enemy Defense ---
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.LOSE_SPECIFIC_DICE
	branch_true.target_type = CardData.TargetType.SELF
	branch_true.value = 1
	branch_true.pool_type = CardData.DicePoolType.MORALE
	fx_u_1.choices.append(branch_true)
	
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.LOSE_SPECIFIC_DICE
	branch_true.target_type = CardData.TargetType.OPPONENT
	branch_true.value = 2
	branch_true.pool_type = CardData.DicePoolType.DEFENSE
	fx_u_1.choices.append(branch_true)
	
	# --- ELSE BRANCH: Pay Offence to strip enemy Defense ---
	branch_else = CardEffect.new()
	branch_else.effect_type = CardData.EffectType.LOSE_SPECIFIC_DICE
	branch_else.target_type = CardData.TargetType.SELF
	branch_else.value = 1
	branch_else.pool_type = CardData.DicePoolType.OFFENSE
	fx_u_1.else_choices.append(branch_else)
	
	branch_else = CardEffect.new()
	branch_else.effect_type = CardData.EffectType.LOSE_SPECIFIC_DICE
	branch_else.target_type = CardData.TargetType.OPPONENT
	branch_else.value = 2
	branch_else.pool_type = CardData.DicePoolType.DEFENSE
	fx_u_1.else_choices.append(branch_else)
	
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 6012: Synaptic Control ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TYRANID_SYNAPTIC_CONTROL
	card.card_name = "Synaptic Control"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 1
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.TYRANID_WARRIORS, CardData.UnitType.LEVIATHAN_HIVE_SHIPS]
	
	# --- GENERAL ABILITY 1 ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	fx_1.pool_type = CardData.DicePoolType.OFFENSE
	card.general_ability.append(fx_1)
	
	# --- GENERAL ABILITY 2 ---
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.SPAWN_REINFORCEMENT_TOKEN
	fx_2.target_type = CardData.TargetType.SELF
	fx_2.value = 1
	card.general_ability.append(fx_2)
	
	# --- UNIT ABILITY 1 ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.RALLY
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 1
	card.unit_ability.append(fx_u_1)
	
	# --- UNIT ABILITY 2 ---
	fx_u_2 = CardEffect.new()
	fx_u_2.effect_type = CardData.EffectType.CHOICE
	
	# Option A: Gain Offense Tokens based on excess unrouted units
	opt_2_a = CardEffect.new()
	opt_2_a.effect_type = CardData.EffectType.GAIN_TOKENS_FOR_UNROUTED_UNITS_IN_EXCESS_TO_OPPONENT
	opt_2_a.target_type = CardData.TargetType.SELF
	opt_2_a.value = 1
	opt_2_a.pool_type = CardData.CombatTokenType.OFFENSE
	fx_u_2.choices.append(opt_2_a)
	
	# Option B: Gain Defense Tokens based on excess unrouted units
	opt_2_b = CardEffect.new()
	opt_2_b.effect_type = CardData.EffectType.GAIN_TOKENS_FOR_UNROUTED_UNITS_IN_EXCESS_TO_OPPONENT
	opt_2_b.target_type = CardData.TargetType.SELF
	opt_2_b.value = 1
	opt_2_b.pool_type = CardData.CombatTokenType.DEFENSE
	fx_u_2.choices.append(opt_2_b)
	
	card.unit_ability.append(fx_u_2)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 6013: Glory of the Swarm ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TYRANID_GLORY_OF_THE_SWARM
	card.card_name = "Glory of the Swarm"
	card.card_tier = CardData.CardTier.TIER_3
	card.offence_icons = 3
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.HIEROPHANT_BIO_TITANS, CardData.UnitType.LEVIATHAN_HIVE_SHIPS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CHOICE
	
	# Option A: Convert up to 8 Morale Dice directly into Offense Dice
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.CONVERT_DICE_TO_SPECIFIC_DICE
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.value = 8
	opt_1_a.pool_type = CardData.DicePoolType.MORALE
	opt_1_a.gain_dice_type = CardData.DicePoolType.OFFENSE
	fx_1.choices.append(opt_1_a)
	
	# Option B: Convert up to 8 Morale Dice directly into Defense Dice
	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.CONVERT_DICE_TO_SPECIFIC_DICE
	opt_1_b.target_type = CardData.TargetType.SELF
	opt_1_b.value = 8
	opt_1_b.pool_type = CardData.DicePoolType.MORALE
	opt_1_b.gain_dice_type = CardData.DicePoolType.DEFENSE
	fx_1.choices.append(opt_1_b)
	
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY 1 ---
	# Inspires a massive wave recovery, instantly unrouting the line
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.RALLY_ALL_FRIENDLY_UNITS
	fx_u_1.target_type = CardData.TargetType.SELF
	card.unit_ability.append(fx_u_1)
	
	# --- UNIT ABILITY 2 ---
	# Forces the damage allocation loop to execute the brutal casualty prioritization sweep
	fx_u_2 = CardEffect.new()
	fx_u_2.effect_type = CardData.EffectType.ACTIVATE_MAXIMIZED_CASUALTIES_TARGETING
	fx_u_2.target_type = CardData.TargetType.OPPONENT
	card.unit_ability.append(fx_u_2)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 6014: Overwhelming Presence ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TYRANID_OVERWHELMING_PRESENCE
	card.card_name = "Overwhelming Presence"
	card.card_tier = CardData.CardTier.TIER_3
	card.offence_icons = 1
	card.defence_icons = 2
	card.required_unit_types = [CardData.UnitType.HIEROPHANT_BIO_TITANS, CardData.UnitType.LEVIATHAN_HIVE_SHIPS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.HAS_AT_LEAST_2_UNITS_AND_HAS_TIER_0_UNIT
	
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.CHOICE
	
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.value = 3
	opt_1_a.specific_unit_tier = 0
	opt_1_a.destruction_mode = CardData.DestructionMode.UNROUTED
	opt_1_a.gain_token_type = CardData.CombatTokenType.OFFENSE
	fx_2.choices.append(opt_1_a)
	
	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS
	opt_1_b.target_type = CardData.TargetType.SELF
	opt_1_b.value = 3
	opt_1_b.specific_unit_tier = 0
	opt_1_b.destruction_mode = CardData.DestructionMode.UNROUTED
	opt_1_b.gain_token_type = CardData.CombatTokenType.DEFENSE
	fx_2.choices.append(opt_1_b)
	
	fx_1.choices.append(fx_2)
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY (3x Sequential LOSE_DICE Triggers) ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.LOSE_DICE
	fx_u_1.target_type = CardData.TargetType.OPPONENT
	fx_u_1.value = 1
	card.unit_ability.append(fx_u_1)
	
	fx_u_2 = CardEffect.new()
	fx_u_2.effect_type = CardData.EffectType.LOSE_DICE
	fx_u_2.target_type = CardData.TargetType.OPPONENT
	fx_u_2.value = 1
	card.unit_ability.append(fx_u_2)
	
	fx_u_3 = CardEffect.new()
	fx_u_3.effect_type = CardData.EffectType.LOSE_DICE
	fx_u_3.target_type = CardData.TargetType.OPPONENT
	fx_u_3.value = 1
	card.unit_ability.append(fx_u_3)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 7001: Attack Subroutines ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.NECRON_ATTACK_SUBROUTINES
	card.card_name = "Attack Subroutines"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 2
	card.required_unit_types = [CardData.UnitType.NECRON_WARRIORS, CardData.UnitType.HARVEST_SHIPS]
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 1
	fx_u_1.pool_type = CardData.DicePoolType.MORALE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 7002: Warrior Phalanx ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.NECRON_WARRIOR_PHALANX
	card.card_name = "Warrior Phalanx"
	card.card_tier = CardData.CardTier.STARTER
	card.defence_icons = 2
	card.required_unit_types = [CardData.UnitType.NECRON_WARRIORS, CardData.UnitType.HARVEST_SHIPS]
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 1
	fx_u_1.pool_type = CardData.DicePoolType.MORALE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 7003: Foretelling Cryptek ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.NECRON_FORETELLING_CRYPTEK
	card.card_name = "Foretelling Cryptek"
	card.card_tier = CardData.CardTier.STARTER
	card.morale_icons = 1
	card.required_unit_types = []
	
	# --- GENERAL ABILITY 1 ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.HAS_MORALE_DICE
	
	# IF TRUE: Choice between Offence, Defence, or Morale die
	gate_1 = CardEffect.new()
	gate_1.effect_type = CardData.EffectType.CHOICE
	
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.value = 1
	opt_1_a.pool_type = CardData.DicePoolType.OFFENSE
	
	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	opt_1_b.target_type = CardData.TargetType.SELF
	opt_1_b.value = 1
	opt_1_b.pool_type = CardData.DicePoolType.DEFENSE
	
	node = CardEffect.new()
	node.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	node.target_type = CardData.TargetType.SELF
	node.value = 1
	node.pool_type = CardData.DicePoolType.MORALE
	
	gate_1.choices.append(opt_1_a)
	gate_1.choices.append(opt_1_b)
	gate_1.choices.append(node)
	fx_1.choices.append(gate_1)
	
	# IF FALSE / ELSE: Gain 1 Morale die
	branch_else = CardEffect.new()
	branch_else.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	branch_else.target_type = CardData.TargetType.SELF
	branch_else.value = 1
	branch_else.pool_type = CardData.DicePoolType.MORALE
	fx_1.else_choices.append(branch_else)
	
	card.general_ability.append(fx_1)
	
	# --- GENERAL ABILITY 2 ---
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.CONDITIONAL
	fx_2.condition_type = CardData.ConditionType.IS_GROUND_COMBAT_AND_HAS_MORALE_DICE
	
	# IF TRUE: Lose 1 Morale Die AND Spawn 1 Reinforcement Token
	fx_3 = CardEffect.new()
	fx_3.effect_type = CardData.EffectType.LOSE_SPECIFIC_DICE
	fx_3.target_type = CardData.TargetType.SELF
	fx_3.value = 1
	fx_3.pool_type = CardData.DicePoolType.MORALE
	
	fx_4 = CardEffect.new()
	fx_4.effect_type = CardData.EffectType.SPAWN_UNIT
	fx_4.target_type = CardData.TargetType.SELF
	fx_4.value = 1
	fx_4.pool_type = CardData.UnitType.IMMORTALS
	
	fx_2.choices.append(fx_3)
	fx_2.choices.append(fx_4)
	card.general_ability.append(fx_2)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 7004: Flayed Ones ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.NECRON_FLAYED_ONES
	card.card_name = "Flayed Ones"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 1
	card.required_unit_types = [CardData.UnitType.NECRON_WARRIORS, CardData.UnitType.HARVEST_SHIPS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 2
	fx_1.pool_type = CardData.CombatTokenType.OFFENSE
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.OPPONENT_HAS_MORALE_DICE
	
	# IF TRUE: Gain 1 Morale die self AND Opponent loses 1 Morale die
	fx_u_2 = CardEffect.new()
	fx_u_2.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	fx_u_2.target_type = CardData.TargetType.SELF
	fx_u_2.value = 1
	fx_u_2.pool_type = CardData.DicePoolType.MORALE
	
	fx_u_3 = CardEffect.new()
	fx_u_3.effect_type = CardData.EffectType.LOSE_SPECIFIC_DICE
	fx_u_3.target_type = CardData.TargetType.OPPONENT
	fx_u_3.value = 1
	fx_u_3.pool_type = CardData.DicePoolType.MORALE
	
	fx_u_1.choices.append(fx_u_2)
	fx_u_1.choices.append(fx_u_3)
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 7005: Everlasting Conquest ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.NECRON_EVERLASTING_CONQUEST
	card.card_name = "Everlasting Conquest"
	card.card_tier = CardData.CardTier.STARTER
	card.required_unit_types = [CardData.UnitType.NECRON_WARRIORS, CardData.UnitType.HARVEST_SHIPS]
	
	# --- GENERAL ABILITY 1 ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_SPECIFIC_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	fx_1.pool_type = CardData.DicePoolType.MORALE
	card.general_ability.append(fx_1)
	
	# --- GENERAL ABILITY 2 ---
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.RALLY
	fx_2.target_type = CardData.TargetType.SELF
	fx_2.value = 1
	card.general_ability.append(fx_2)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CHOICE
	
	# Choice A: Gain 1 Offence die per Morale die owned
	opt_u_a = CardEffect.new()
	opt_u_a.effect_type = CardData.EffectType.GAIN_DICE_PER_SPECIFIC_DICE
	opt_u_a.target_type = CardData.TargetType.SELF
	opt_u_a.value = 1
	opt_u_a.pool_type = CardData.DicePoolType.MORALE
	opt_u_a.gain_dice_type = CardData.DicePoolType.OFFENSE
	
	# Choice B: Gain 1 Defence die per Morale die owned
	opt_u_b = CardEffect.new()
	opt_u_b.effect_type = CardData.EffectType.GAIN_DICE_PER_SPECIFIC_DICE
	opt_u_b.target_type = CardData.TargetType.SELF
	opt_u_b.value = 1
	opt_u_b.pool_type = CardData.DicePoolType.MORALE
	opt_u_b.gain_dice_type = CardData.DicePoolType.DEFENSE
	
	fx_u_1.choices.append(opt_u_a)
	fx_u_1.choices.append(opt_u_b)
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 7006: Canoptek Swarm ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.NECRON_CANOPTEK_SWARM
	card.card_name = "Canoptek Swarm"
	card.card_tier = CardData.CardTier.TIER_0
	card.offence_icons = 1
	card.morale_icons = 1
	card.required_unit_types = []
	
	# --- GENERAL ABILITY 1 ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	# --- GENERAL ABILITY 2 ---
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.SPAWN_REINFORCEMENT_TOKEN
	fx_2.target_type = CardData.TargetType.SELF
	fx_2.value = 1
	card.general_ability.append(fx_2)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 7007: Destroyers ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.NECRON_DESTROYERS
	card.card_name = "Destroyers"
	card.card_tier = CardData.CardTier.TIER_0
	card.offence_icons = 2
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.IMMORTALS, CardData.UnitType.HARVEST_SHIPS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.HAS_MORALE_DICE
	
	# IF TRUE: Spend 1 Morale Die to gain 2 Offence Tokens
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS
	branch_true.target_type = CardData.TargetType.SELF
	branch_true.pool_type = CardData.DicePoolType.MORALE
	branch_true.gain_token_type = CardData.CombatTokenType.OFFENSE
	branch_true.value = 2
	branch_true.max_spend = 1
	fx_1.choices.append(branch_true)
	
	# IF FALSE / ELSE: Spend 1 Defence Die to gain 2 Offence Tokens
	branch_else = CardEffect.new()
	branch_else.effect_type = CardData.EffectType.SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS
	branch_else.target_type = CardData.TargetType.SELF
	branch_else.pool_type = CardData.DicePoolType.DEFENSE
	branch_else.gain_token_type = CardData.CombatTokenType.OFFENSE
	branch_else.value = 2
	branch_else.max_spend = 1
	fx_1.else_choices.append(branch_else)
	
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.OPPONENT_HAS_ROUTED_UNITS
	
	opt_u_a = CardEffect.new()
	opt_u_a.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	opt_u_a.target_type = CardData.TargetType.SELF
	opt_u_a.value = 2
	opt_u_a.pool_type = CardData.CombatTokenType.OFFENSE
	fx_u_1.choices.append(opt_u_a)
	
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 7008: Lychguard ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.NECRON_LYCHGUARD
	card.card_name = "Lychguard"
	card.card_tier = CardData.CardTier.TIER_0
	card.defence_icons = 2
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.IMMORTALS, CardData.UnitType.HARVEST_SHIPS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.HAS_UNROUTED_UNITS_AND_OPPONENT_HAS_NO_ROUTED_UNITS
	
	# IF TRUE: Rout self lowest tier AND Rout opponent lowest tier
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.ROUT_LOWEST_TIER
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.value = 1
	
	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.ROUT_LOWEST_TIER
	opt_1_b.target_type = CardData.TargetType.OPPONENT
	opt_1_b.value = 1
	
	fx_1.choices.append(opt_1_a)
	fx_1.choices.append(opt_1_b)
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.OPPONENT_HAS_ROUTED_UNITS
	
	opt_u_a = CardEffect.new()
	opt_u_a.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	opt_u_a.target_type = CardData.TargetType.SELF
	opt_u_a.value = 2
	opt_u_a.pool_type = CardData.CombatTokenType.DEFENSE
	fx_u_1.choices.append(opt_u_a)
	
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 7009: Overlord's Will ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.NECRON_OVERLORDS_WILL
	card.card_name = "Overlord's Will"
	card.card_tier = CardData.CardTier.TIER_0
	card.morale_icons = 3
	card.required_unit_types = []
	
	# --- GENERAL ABILITY 1 ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.RALLY
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	# --- GENERAL ABILITY 2 ---
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.REROLL
	fx_2.target_type = CardData.TargetType.SELF
	fx_2.value = 2
	card.general_ability.append(fx_2)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 7010: Monolith Phalanx ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.NECRON_MONOLITH_PHALANX
	card.card_name = "Monolith Phalanx"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 2
	card.defence_icons = 1
	card.morale_icons = 0
	card.required_unit_types = [CardData.UnitType.MONOLITHS, CardData.UnitType.CAIRN_TOMB_SHIPS]
	
	# --- GENERAL ABILITY ---
	# If SELF takes 0 damage, the engine executes the values below on the opponent.
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.PRIME_NO_DAMAGE_TAKEN_RETREAT_UNIT
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 3
	fx_u_1.pool_type = CardData.CombatTokenType.DEFENSE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 7011: Doomsday Phalanx ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.NECRON_DOOMSDAY_PHALANX
	card.card_name = "Doomsday Phalanx"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 3
	card.required_unit_types = [CardData.UnitType.MONOLITHS, CardData.UnitType.CAIRN_TOMB_SHIPS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.LOSE_SPECIFIC_DICE
	fx_1.target_type = CardData.TargetType.OPPONENT
	fx_1.value = 1
	fx_1.pool_type = CardData.DicePoolType.DEFENSE
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY (DELAYED) ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.DELAY_UNTIL_START_OF_DAMAGE_STEP
	fx_u_1.target_type = CardData.TargetType.SELF
	
	var node_u = CardEffect.new()
	node_u.effect_type = CardData.EffectType.DESTROY_ON_ROUT_OR_SPEND
	node_u.target_type = CardData.TargetType.OPPONENT
	node_u.value = 1
	node_u.pool_type = CardData.DicePoolType.DEFENSE
	
	fx_u_1.choices = [node_u]
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 7012: Triarch Praetorians ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.NECRON_TRIARCH_PRAETORIANS
	card.card_name = "Triarch Praetorians"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 1
	card.defence_icons = 1
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.NECRON_WARRIORS, CardData.UnitType.HARVEST_SHIPS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.HAS_ROUTED_UNITS
	
	# True Branch: Rally 1 unit on your side
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.RALLY
	branch_true.target_type = CardData.TargetType.SELF
	branch_true.value = 1
	fx_1.choices.append(branch_true)
	
	# Else Branch: Spawn 1 reinforcement token on your side
	branch_else = CardEffect.new()
	branch_else.effect_type = CardData.EffectType.SPAWN_REINFORCEMENT_TOKEN
	branch_else.target_type = CardData.TargetType.SELF
	branch_else.value = 1
	fx_1.else_choices.append(branch_else)
	
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.REROLL_ANY_DICE_FOR_EACH_UNIT
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.gain_per_unit_type = [CardData.UnitType.NECRON_WARRIORS, CardData.UnitType.HARVEST_SHIPS]
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 7013: Shard of the Deceiver ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.NECRON_SHARD_OF_THE_DECEIVER
	card.card_name = "Shard of the Deceiver"
	card.card_tier = CardData.CardTier.TIER_3
	card.offence_icons = 1
	card.defence_icons = 1
	card.morale_icons = 2
	card.required_unit_types = [CardData.UnitType.CTAN_SHARDS]
	
	# --- GENERAL ABILITY ---
	# Play the top card of the combat deck instantly without triggering its internal mechanics
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.PLAY_TOP_CARD_OF_COMBAT_DECK_DO_NOT_RESOLVE_ABILITIES
	fx_1.target_type = CardData.TargetType.SELF
	card.general_ability.append(fx_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 7014: Shard of the Nightbringer ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.NECRON_SHARD_OF_THE_NIGHTBRINGER
	card.card_name = "Shard of the Nightbringer"
	card.card_tier = CardData.CardTier.TIER_3
	card.offence_icons = 2
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.CTAN_SHARDS, CardData.UnitType.CAIRN_TOMB_SHIPS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.OPPONENT_HAS_TIER_0_UNITS
	
	# IF TRUE: Destroy
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.DESTROY_SPECIFIC_TIER_PRIORITIZE_UNROUTED_FIRST
	branch_true.target_type = CardData.TargetType.OPPONENT
	branch_true.value = 1
	branch_true.specific_unit_tier = 0
	
	branch_false = CardEffect.new()
	branch_false.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	branch_false.target_type = CardData.TargetType.SELF
	branch_false.value = 3
	branch_false.pool_type = CardData.CombatTokenType.OFFENSE
	
	fx_1.choices = [branch_true]
	fx_1.else_choices = [branch_false]
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	# Primary Gate: Check for Tier 1 units using the first upgraded sequential effect pointer
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.OPPONENT_HAS_TIER_1_UNITS
	
	# IF PRIMARY TRUE: Rout into the upgraded true branch pointer
	branch_u_true = CardEffect.new()
	branch_u_true.effect_type = CardData.EffectType.DESTROY_SPECIFIC_TIER_PRIORITIZE_UNROUTED_FIRST
	branch_u_true.target_type = CardData.TargetType.OPPONENT
	branch_u_true.value = 1
	branch_u_true.specific_unit_tier = 1
	
	# IF PRIMARY FALSE: Rout to the second upgraded sequential effect pointer for the nested check
	fx_u_2 = CardEffect.new()
	fx_u_2.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_2.condition_type = CardData.ConditionType.OPPONENT_HAS_TIER_0_UNITS
	
	# IF SECONDARY TRUE: Rout into the upgraded false branch pointer to execute Tier 0 wipe
	branch_u_false = CardEffect.new()
	branch_u_false.effect_type = CardData.EffectType.DESTROY_SPECIFIC_TIER_PRIORITIZE_UNROUTED_FIRST
	branch_u_false.target_type = CardData.TargetType.OPPONENT
	branch_u_false.value = 1
	branch_u_false.specific_unit_tier = 0
	
	# Stitch structural branch architecture allocations together
	fx_u_2.choices = [branch_u_false]
	
	fx_u_1.choices = [branch_u_true]
	fx_u_1.else_choices = [fx_u_2]
	
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 8001: Kroot Hunting Packs ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TAU_KROOT_HUNTING_PACKS
	card.card_name = "Kroot Hunting Packs"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 1
	card.defence_icons = 0
	card.required_unit_types = [CardData.UnitType.FIRE_WARRIORS, CardData.UnitType.PROTECTOR_CRUISERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.HAS_LESS_LIVING_UNITS_THAN_ENEMY
	
	# True Branch Action 1: Self gains +1 Defense Token
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	branch_true.target_type = CardData.TargetType.SELF
	branch_true.value = 1
	branch_true.pool_type = CardData.CombatTokenType.DEFENSE
	fx_1.choices.append(branch_true)
	
	# True Branch Action 2: Opponent loses 1 Offense Die
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.LOSE_SPECIFIC_DICE
	fx_2.target_type = CardData.TargetType.OPPONENT
	fx_2.value = 1
	fx_2.pool_type = CardData.DicePoolType.OFFENSE
	fx_1.choices.append(fx_2)
	
	# Else Branch Action: Self gains +1 Offense Token
	branch_else = CardEffect.new()
	branch_else.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	branch_else.target_type = CardData.TargetType.SELF
	branch_else.value = 1
	branch_else.pool_type = CardData.CombatTokenType.OFFENSE
	fx_1.else_choices.append(branch_else)
	
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.GAIN_DICE
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 1
	fx_u_1.pool_type = CardData.DicePoolType.OFFENSE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 8002: Stealth Teams ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TAU_STEALTH_TEAMS
	card.card_name = "Stealth Teams"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 1
	card.defence_icons = 0
	card.required_unit_types = [CardData.UnitType.FIRE_WARRIORS, CardData.UnitType.PROTECTOR_CRUISERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	fx_1.pool_type = CardData.CombatTokenType.DEFENSE
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.LOSE_DICE
	fx_u_1.target_type = CardData.TargetType.OPPONENT
	fx_u_1.value = 1
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 8003: Crossfire ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TAU_CROSSFIRE
	card.card_name = "Crossfire"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 1
	card.defence_icons = 0
	card.required_unit_types = [
		CardData.UnitType.FIRE_WARRIORS, 
		CardData.UnitType.CRISIS_BATTLE_SUITS, 
		CardData.UnitType.PROTECTOR_CRUISERS
	]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.DELAY_UNTIL_START_OF_DAMAGE_STEP
	fx_1.target_type = CardData.TargetType.SELF
	
	# Payload delivered inside the delay timing branch
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	branch_true.target_type = CardData.TargetType.OPPONENT
	branch_true.value = -3
	branch_true.pool_type = CardData.CombatTokenType.OFFENSE
	fx_1.choices.append(branch_true)
	
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 2
	fx_u_1.pool_type = CardData.CombatTokenType.OFFENSE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 8004: Tactical Retreat ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TAU_TACTICAL_RETREAT
	card.card_name = "Tactical Retreat"
	card.card_tier = CardData.CardTier.STARTER
	card.offence_icons = 0
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.FIRE_WARRIORS, CardData.UnitType.PROTECTOR_CRUISERS]
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 2
	fx_u_1.pool_type = CardData.CombatTokenType.DEFENSE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 8005: Pathfinder Teams ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TAU_PATHFINDER_TEAMS
	card.card_name = "Pathfinder Teams"
	card.card_tier = CardData.CardTier.STARTER
	card.required_unit_types = [CardData.UnitType.FIRE_WARRIORS, CardData.UnitType.PROTECTOR_CRUISERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.PLAY_RANDOM_CARD_AND_RESOLVE_ABILITIES
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 8006: Mont'ka ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TAU_MONT_KA
	card.card_name = "Mont'ka"
	card.card_tier = CardData.CardTier.TIER_0
	card.offence_icons = 1
	card.defence_icons = 0
	card.required_unit_types = [CardData.UnitType.CRISIS_BATTLE_SUITS, CardData.UnitType.PROTECTOR_CRUISERS]
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_u_1.condition_type = CardData.ConditionType.HAS_AT_LEAST_2_MORALE_DICE
	
	# True Branch: Spend up to 2 Morale dice to gain 2 Offence tokens
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS
	branch_true.target_type = CardData.TargetType.SELF
	branch_true.value = 2
	branch_true.max_spend = 2
	branch_true.pool_type = CardData.DicePoolType.MORALE
	branch_true.gain_token_type = CardData.CombatTokenType.OFFENSE
	fx_u_1.choices.append(branch_true)
	
	# Else Branch: Spend up to 2 Defence dice to gain 2 Offence tokens
	branch_else = CardEffect.new()
	branch_else.effect_type = CardData.EffectType.SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS
	branch_else.target_type = CardData.TargetType.SELF
	branch_else.value = 2
	branch_else.max_spend = 2
	branch_else.pool_type = CardData.DicePoolType.DEFENSE
	branch_else.gain_token_type = CardData.CombatTokenType.OFFENSE
	fx_u_1.else_choices.append(branch_else)
	
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 8007: Kauyon ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TAU_KAUYON
	card.card_name = "Kauyon"
	card.card_tier = CardData.CardTier.TIER_0
	card.offence_icons = 0
	card.defence_icons = 2
	card.required_unit_types = []
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	fx_1.pool_type = CardData.CombatTokenType.DEFENSE
	card.general_ability.append(fx_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 8008: Evasion ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TAU_EVASION
	card.card_name = "Evasion"
	card.card_tier = CardData.CardTier.TIER_0
	card.offence_icons = 0
	card.defence_icons = 1
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.FIRE_WARRIORS, CardData.UnitType.PROTECTOR_CRUISERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_DICE
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 1
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY 1: IMMEDIATE SNAPSHOT PASS ---
	# Captures the baseline state of your Fire Warriors and Protector Cruisers right when the card fires
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.TAKE_TAU_EVASION_SNAPSHOT
	fx_u_1.target_type = CardData.TargetType.SELF
	card.unit_ability.append(fx_u_1)
	
	# --- UNIT ABILITY 2: DELAYED EVASION EVALUATION ---
	# Sleeps through the damage step calculations, then compares results and triggers the restoration loop
	fx_u_2 = CardEffect.new()
	fx_u_2.effect_type = CardData.EffectType.DELAY_UNTIL_END_OF_DAMAGE_STEP
	fx_u_2.target_type = CardData.TargetType.SELF
	
	node = CardEffect.new()
	node.effect_type = CardData.EffectType.RESOLVE_TAU_EVASION
	node.target_type = CardData.TargetType.SELF
	node.value = 1
	
	fx_u_2.choices.append(node)
	card.unit_ability.append(fx_u_2)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 8009: Feigned Retreat ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TAU_FEIGNED_RETREAT
	card.card_name = "Feigned Retreat"
	card.card_tier = CardData.CardTier.TIER_0
	card.offence_icons = 0
	card.defence_icons = 2
	card.required_unit_types = [CardData.UnitType.FIRE_WARRIORS, CardData.UnitType.PROTECTOR_CRUISERS]
	
	# --- GENERAL ABILITY 1 ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.REROLL_ALL_SPECIFIC_DICE
	fx_1.target_type = CardData.TargetType.OPPONENT
	fx_1.pool_type = CardData.DicePoolType.DEFENSE
	card.general_ability.append(fx_1)
	
	# --- GENERAL ABILITY 2 ---
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.REROLL
	fx_2.target_type = CardData.TargetType.SELF
	fx_2.value = 2
	fx_2.pool_type = CardData.DicePoolType.DEFENSE
	card.general_ability.append(fx_2)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 2
	fx_u_1.pool_type = CardData.CombatTokenType.OFFENSE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 8010: Firefight ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TAU_FIREFIGHT
	card.card_name = "Firefight"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 3
	card.required_unit_types = [CardData.UnitType.CRISIS_BATTLE_SUITS, CardData.UnitType.HAMMERHEAD_GUNSHIPS, CardData.UnitType.CUSTODIAN_CARRIERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.DELAY_UNTIL_START_OF_DAMAGE_STEP
	fx_1.target_type = CardData.TargetType.SELF
	
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	branch_true.target_type = CardData.TargetType.OPPONENT
	branch_true.value = -3
	branch_true.pool_type = CardData.CombatTokenType.OFFENSE
	fx_1.choices.append(branch_true)
	
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY 1: DEFENSE TOKEN GAIN ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 1
	fx_u_1.pool_type = CardData.CombatTokenType.DEFENSE
	card.unit_ability.append(fx_u_1)
	
	# --- UNIT ABILITY 2: MODAL CHOICE TARGETING ---
	fx_u_2 = CardEffect.new()
	fx_u_2.effect_type = CardData.EffectType.CHOICE
	fx_u_2.target_type = CardData.TargetType.SELF
	
	# Option A: Force opponent to lose 1 Offence Die
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.LOSE_SPECIFIC_DICE
	opt_1_a.target_type = CardData.TargetType.OPPONENT
	opt_1_a.value = 1
	opt_1_a.pool_type = CardData.DicePoolType.OFFENSE
	fx_u_2.choices.append(opt_1_a)
	
	# Option B: Force opponent to lose 1 Morale Die
	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.LOSE_SPECIFIC_DICE
	opt_1_b.target_type = CardData.TargetType.OPPONENT
	opt_1_b.value = 1
	opt_1_b.pool_type = CardData.DicePoolType.MORALE
	fx_u_2.choices.append(opt_1_b)
	
	card.unit_ability.append(fx_u_2)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 8011: Regroup ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TAU_REGROUP
	card.card_name = "Regroup"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 1
	card.defence_icons = 1
	card.morale_icons = 1
	card.required_unit_types = [CardData.UnitType.HAMMERHEAD_GUNSHIPS, CardData.UnitType.CUSTODIAN_CARRIERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CONDITIONAL
	fx_1.condition_type = CardData.ConditionType.HAS_8_DICE_AND_HAS_ROUTED_UNITS
	
	# IF TRUE Action 1: Self loses 2 Dice
	branch_true = CardEffect.new()
	branch_true.effect_type = CardData.EffectType.LOSE_DICE
	branch_true.target_type = CardData.TargetType.SELF
	branch_true.value = 2
	fx_1.choices.append(branch_true)
	
	# IF TRUE Action 2: Self Rallies 1 unit
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.RALLY
	fx_2.target_type = CardData.TargetType.SELF
	fx_2.value = 1
	fx_1.choices.append(fx_2)
	
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.GAIN_DICE
	fx_u_1.target_type = CardData.TargetType.SELF
	fx_u_1.value = 2
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 8012: Fire And Movement ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TAU_FIRE_AND_MOVEMENT
	card.card_name = "Fire And Movement"
	card.card_tier = CardData.CardTier.TIER_2
	card.offence_icons = 2
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.HAMMERHEAD_GUNSHIPS, CardData.UnitType.CUSTODIAN_CARRIERS]
	
	# --- GENERAL ABILITY: THREE-WAY REROLL CHOICE ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.CHOICE
	fx_1.target_type = CardData.TargetType.SELF
	
	# Option A: Reroll all Offence dice
	opt_1_a = CardEffect.new()
	opt_1_a.effect_type = CardData.EffectType.REROLL_ALL_SPECIFIC_DICE
	opt_1_a.target_type = CardData.TargetType.SELF
	opt_1_a.pool_type = CardData.DicePoolType.OFFENSE
	fx_1.choices.append(opt_1_a)
	
	# Option B: Reroll all Defence dice
	opt_1_b = CardEffect.new()
	opt_1_b.effect_type = CardData.EffectType.REROLL_ALL_SPECIFIC_DICE
	opt_1_b.target_type = CardData.TargetType.SELF
	opt_1_b.pool_type = CardData.DicePoolType.DEFENSE
	fx_1.choices.append(opt_1_b)
	
	# Option C: Reroll all Morale dice
	opt_2_a = CardEffect.new()
	opt_2_a.effect_type = CardData.EffectType.REROLL_ALL_SPECIFIC_DICE
	opt_2_a.target_type = CardData.TargetType.SELF
	opt_2_a.pool_type = CardData.DicePoolType.MORALE
	fx_1.choices.append(opt_2_a)
	
	card.general_ability.append(fx_1)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 8013: Supremacy ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TAU_SUPREMACY
	card.card_name = "Supremacy"
	card.card_tier = CardData.CardTier.TIER_3
	card.offence_icons = 3
	card.defence_icons = 1
	card.required_unit_types = [CardData.UnitType.SUPREMACY_ARMOURS, CardData.UnitType.CUSTODIAN_CARRIERS]
	
	# --- GENERAL ABILITY 1 ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS
	fx_1.target_type = CardData.TargetType.SELF
	fx_1.value = 2
	fx_1.pool_type = CardData.CombatTokenType.OFFENSE
	card.general_ability.append(fx_1)
	
	# --- GENERAL ABILITY 2 ---
	fx_2 = CardEffect.new()
	fx_2.effect_type = CardData.EffectType.CONVERT_DICE_TO_RANDOM_DIFFERENT_DICE
	fx_2.target_type = CardData.TargetType.SELF
	fx_2.pool_type = CardData.DicePoolType.MORALE
	fx_2.max_spend = 2
	card.general_ability.append(fx_2)
	
	# --- UNIT ABILITY 1: HEALTH MUTATION GATING ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.CHANGE_ALL_OPPONENTS_HEALTH_VALUE_FOR_THIS_ROUND
	fx_u_1.target_type = CardData.TargetType.OPPONENT
	fx_u_1.value = 3
	card.unit_ability.append(fx_u_1)
	
	# --- UNIT ABILITY 2: DELAYED RESTORATION PIPELINE ---
	fx_u_2 = CardEffect.new()
	fx_u_2.effect_type = CardData.EffectType.DELAY_UNTIL_END_OF_DAMAGE_STEP
	fx_u_2.target_type = CardData.TargetType.SELF
	
	node = CardEffect.new()
	node.effect_type = CardData.EffectType.RESTORE_ALL_OPPONENTS_HEALTH_VALUES_TO_ORIGINAL
	node.target_type = CardData.TargetType.SELF
	
	fx_u_2.choices.append(node)
	card.unit_ability.append(fx_u_2)
	
	db[card.card_id] = card
	
	# ==========================================================================
	# --- CARD 8014: For The Greater Good ---
	# ==========================================================================
	card = CardData.new()
	card.card_id = CardID.TAU_FOR_THE_GREATER_GOOD
	card.card_name = "For The Greater Good"
	card.card_tier = CardData.CardTier.TIER_3
	card.offence_icons = 2
	card.defence_icons = 0
	card.morale_icons = 3
	card.required_unit_types = [CardData.UnitType.SUPREMACY_ARMOURS, CardData.UnitType.CUSTODIAN_CARRIERS]
	
	# --- GENERAL ABILITY ---
	fx_1 = CardEffect.new()
	fx_1.effect_type = CardData.EffectType.REROLL_ALL_SPECIFIC_DICE
	fx_1.target_type = CardData.TargetType.OPPONENT
	fx_1.pool_type = CardData.DicePoolType.OFFENSE
	card.general_ability.append(fx_1)
	
	# --- UNIT ABILITY ---
	fx_u_1 = CardEffect.new()
	fx_u_1.effect_type = CardData.EffectType.FOR_THE_GREATER_GOOD_UNIT_ABILITY
	fx_u_1.target_type = CardData.TargetType.OPPONENT
	fx_u_1.value = 3
	fx_u_1.pool_type = CardData.DicePoolType.MORALE
	card.unit_ability.append(fx_u_1)
	
	db[card.card_id] = card
	
	return db
