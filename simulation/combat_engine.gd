extends Object
class_name SimCombatEngine

# ==============================================================================
# PUBLIC SCHEMA ALIASES (Preserves SimCombatEngine.Side.* etc. compatibility)
# ==============================================================================
const Side = CombatSchema.Side
const Stat = CombatSchema.Stat
const PoolType = CombatSchema.PoolType
const AbilityBlock = CombatSchema.AbilityBlock
const U = CombatSchema.U
const Fx = CombatSchema.Fx
const CardField = CombatSchema.CardField
const TokenSlot = CombatSchema.TokenSlot
const DmgCtx = CombatSchema.DmgCtx
const IconSlot = CombatSchema.IconSlot


# ==============================================================================
# EFFECT RESOLVER DISPATCH TABLE
# ==============================================================================
static var EFFECT_RESOLVERS: Dictionary = {
	# Meta / Dispatch
	CardData.EffectType.CHOICE: _execute_choice_selection,
	CardData.EffectType.CONDITIONAL: _execute_generic_conditional,
	CardData.EffectType.PLAY_RANDOM_CARD_AND_RESOLVE_ABILITIES: _execute_play_random_card_and_resolve_abilities,

	# Generic Dice
	CardData.EffectType.GAIN_DICE: CombatEffectsGeneric.execute_gain_dice,
	CardData.EffectType.GAIN_SPECIFIC_DICE: CombatEffectsGeneric.execute_gain_specific_dice,
	CardData.EffectType.LOSE_DICE: CombatEffectsGeneric.execute_lose_dice,
	CardData.EffectType.LOSE_SPECIFIC_DICE: CombatEffectsGeneric.execute_lose_specific_dice,
	CardData.EffectType.CONVERT_DICE_TO_SPECIFIC_DICE: CombatEffectsGeneric.execute_convert_dice_to_specific_dice,
	CardData.EffectType.CONVERT_DICE_TO_RANDOM_DIFFERENT_DICE: CombatEffectsGeneric.execute_convert_dice_to_random_different_dice,
	CardData.EffectType.REROLL: CombatEffectsGeneric.execute_reroll,
	CardData.EffectType.REROLL_ALL_SPECIFIC_DICE: CombatEffectsGeneric.execute_reroll_all_specific_dice,
	CardData.EffectType.REROLL_ANY_DICE_FOR_EACH_UNIT: CombatEffectsGeneric.execute_reroll_any_dice_for_each_unit,
	CardData.EffectType.REROLL_SPECIFIC_DICE_FOR_EACH_UNIT: CombatEffectsGeneric.execute_reroll_specific_dice_for_each_unit,
	CardData.EffectType.SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS: CombatEffectsGeneric.execute_spend_specific_dice_to_gain_tokens,
	CardData.EffectType.GAIN_DICE_PER_SPECIFIC_DICE: CombatEffectsGeneric.execute_gain_dice_per_specific_dice,
	CardData.EffectType.GAIN_DICE_PER_DIFFERENT_TIER_UNIT: CombatEffectsGeneric.execute_gain_dice_per_different_tier_unit,
	CardData.EffectType.REROLL_PER_DIFFERENT_TIER_UNROUTED_UNITS: CombatEffectsGeneric.execute_reroll_per_different_unrouted_tier_units,

	# Generic Tokens
	CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS: CombatEffectsGeneric.execute_gain_or_lose_combat_tokens,
	CardData.EffectType.GAIN_TOKEN_PER_SPECIFIC_DICE: CombatEffectsGeneric.execute_gain_token_per_specific_dice,
	CardData.EffectType.GAIN_TOKEN_PER_UNROUTED_UNIT: CombatEffectsGeneric.execute_gain_token_per_unrouted_unit,
	CardData.EffectType.GAIN_TOKEN_PER_SPECIFIC_UNROUTED_UNITS: CombatEffectsGeneric.execute_gain_token_per_specific_unrouted_units,
	CardData.EffectType.GAIN_TOKEN_PER_DIFFERENT_TIER_UNROUTED_UNITS: CombatEffectsGeneric.execute_gain_token_per_different_unrouted_tier_units,
	CardData.EffectType.GAIN_TOKENS_FOR_UNROUTED_UNITS_IN_EXCESS_TO_OPPONENT: CombatEffectsGeneric.execute_gain_tokens_for_unrouted_units_in_excess_to_opponent,

	# Generic Extra Icons & Damage Modifiers
	CardData.EffectType.GAIN_EXTRA_ICONS_FOR_THIS_ROUND: CombatEffectsGeneric.execute_gain_extra_icons_for_this_round,
	CardData.EffectType.GAIN_EXTRA_ICONS_FOR_NEXT_ROUND: CombatEffectsGeneric.execute_gain_extra_icons_for_next_round,
	CardData.EffectType.ADD_ADDITIONAL_DAMAGE_INCREASE_FOR_THIS_ROUND: CombatEffectsGeneric.execute_add_additional_damage_increase_for_this_round,
	CardData.EffectType.ADD_ADDITIONAL_DAMAGE_REDUCTION_FOR_THIS_ROUND: CombatEffectsGeneric.execute_add_additional_damage_reduction_for_this_round,
	CardData.EffectType.ADD_ADDITIONAL_DAMAGE_INCREASE_FOR_NEXT_ROUND: CombatEffectsGeneric.execute_add_additional_damage_increase_for_next_round,
	CardData.EffectType.ADD_ADDITIONAL_DAMAGE_REDUCTION_FOR_NEXT_ROUND: CombatEffectsGeneric.execute_add_additional_damage_reduction_for_next_round,
	CardData.EffectType.ADD_ADDITIONAL_DAMAGE_ON_SUFFERING_DAMAGE: CombatEffectsGeneric.execute_add_additional_damage_on_suffering_damage,
	CardData.EffectType.ACTIVATE_MAXIMIZED_CASUALTIES_TARGETING: CombatEffectsGeneric.execute_activate_maximized_casualties_targeting,

	# Generic Rally & Rout
	CardData.EffectType.RALLY: CombatEffectsGeneric.execute_rally,
	CardData.EffectType.RALLY_ALL_FRIENDLY_UNITS: CombatEffectsGeneric.execute_rally_all_friendly_units,
	CardData.EffectType.ROUT_LOWEST_TIER: CombatEffectsGeneric.execute_rout_lowest_tier,
	CardData.EffectType.ROUT_LOWEST_TIER_OR_SPEND_DICE: CombatEffectsGeneric.execute_rout_lowest_tier_or_spend_dice_unconditional,
	CardData.EffectType.ROUT_HIGHEST_TIER: CombatEffectsGeneric.execute_rout_highest_tier,

	# Generic Cards
	CardData.EffectType.DRAW_COMBAT_CARDS: CombatEffectsGeneric.execute_draw_combat_cards,
	CardData.EffectType.DISCARD_RANDOM_CARD_FROM_HAND: CombatEffectsGeneric.execute_discard_random_card_from_hand,
	CardData.EffectType.DISCARD_WORST_FACEUP_CARD: CombatEffectsGeneric.execute_discard_worst_faceup_card,
	CardData.EffectType.DISCARD_BEST_FACEUP_CARD: CombatEffectsGeneric.execute_discard_best_faceup_card,
	CardData.EffectType.DISCARD_STEAL_ICONS: CombatEffectsGeneric.execute_discard_steal_icons,
	CardData.EffectType.PLAY_RANDOM_CARD_DO_NOT_RESOLVE_ABILITIES: CombatEffectsGeneric.execute_play_random_card_do_not_resolve_abilities,
	CardData.EffectType.PLAY_TOP_CARD_OF_COMBAT_DECK_DO_NOT_RESOLVE_ABILITIES: CombatEffectsGeneric.execute_play_top_card_of_deck_do_not_resolve_abilities,

	# Generic Spawn, Destroy, Retreat, Delay
	CardData.EffectType.SPAWN_UNIT: CombatEffectsGeneric.execute_spawn_unit,
	CardData.EffectType.SPAWN_REINFORCEMENT_TOKEN: CombatEffectsGeneric.execute_spawn_reinforcement_token,
	CardData.EffectType.DESTROY_ON_ROUT_OR_SPEND: CombatEffectsGeneric.execute_destroy_on_rout_or_spend,
	CardData.EffectType.DESTROY_LOWEST_TIER: CombatEffectsGeneric.execute_destroy_lowest_tier,
	CardData.EffectType.DESTROY_HIGHEST_TIER: CombatEffectsGeneric.execute_destroy_highest_tier,
	CardData.EffectType.DESTROY_SPECIFIC_TIER_PRIORITIZE_UNROUTED_FIRST: CombatEffectsGeneric.execute_destroy_specific_tier_prioritize_unrouted_first,
	CardData.EffectType.DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS: CombatEffectsGeneric.execute_destroy_specific_tier_unit_to_gain_tokens,
	CardData.EffectType.RETREAT_LOWEST_TIER: CombatEffectsGeneric.execute_retreat_lowest_tier,
	CardData.EffectType.DELAY_UNTIL_START_OF_DAMAGE_STEP: CombatEffectsGeneric.execute_delay_until_damage_step,
	CardData.EffectType.DELAY_UNTIL_END_OF_DAMAGE_STEP: CombatEffectsGeneric.execute_delay_until_end_of_damage_step,
	CardData.EffectType.PRIME_NO_DAMAGE_TAKEN_RETREAT_UNIT: CombatEffectsGeneric.execute_prime_no_damage_taken_retreat,

	# Space Marines
	CardData.EffectType.PREVENT_ROUTING_THIS_ROUND: CombatEffectsFaction.execute_prevent_routing_this_round,
	CardData.EffectType.ADDITIONAL_ASSESS_DAMAGE_STEP_THIS_ROUND: CombatEffectsFaction.execute_additional_assess_damage_step_this_round,
	CardData.EffectType.CONVERT_SAFE_DICE_TO_MORALE: CombatEffectsFaction.execute_convert_safe_dice_to_morale,

	# Chaos Space Marines
	CardData.EffectType.CHAOS_UNITED_UNIT_ABILITY: CombatEffectsFaction.execute_chaos_united_unit_ability,
	CardData.EffectType.DEATH_AND_DESPAIR_GENERAL_ABILITY_2: CombatEffectsFaction.execute_death_and_despair_general_ability_2,
	CardData.EffectType.ROUT_ALL_COMMAND_LEVEL_0_UNITS: CombatEffectsFaction.execute_rout_all_command_level_0_units,

	# Orks
	CardData.EffectType.DESTROY_OR_SPEND_DICE_BASED_ON_TIER: CombatEffectsFaction.execute_destroy_or_spend_dice_based_on_tier,

	# Eldar
	CardData.EffectType.PREVENT_OPPONENT_GAINING_DEFENSE_TOKENS_THIS_ROUND: CombatEffectsFaction.execute_prevent_opponent_gaining_defense_tokens_this_round,
	CardData.EffectType.ALL_UNITS_GAIN_DAMAGE_IMMUNITY_THIS_ROUND: CombatEffectsFaction.execute_all_units_gain_damage_immunity_this_round,

	# Imperial Guard
	CardData.EffectType.OPPONENT_LOSES_TOKENS_PER_SPECIFIC_UNIT_PAIR: CombatEffectsFaction.execute_opponent_loses_tokens_per_specific_unit_pair,
	CardData.EffectType.ARMOURED_SPEARHEAD_GENERAL_ABILITY_GROUND: CombatEffectsFaction.execute_armoured_spearhead_general_ability_ground,
	CardData.EffectType.ARMOURED_SPEARHEAD_GENERAL_ABILITY_VOID: CombatEffectsFaction.execute_armoured_spearhead_general_ability_void,

	# Tyranids
	CardData.EffectType.STEAL_HIGHEST_DICE_TYPE: CombatEffectsFaction.execute_steal_highest_dice_type,
	CardData.EffectType.TAKE_TERMAGANT_BROOD_ABILITY_2_SNAPSHOT: CombatEffectsFaction.execute_take_termagant_brood_ability_2_snapshot,
	CardData.EffectType.RESOLVE_TERMAGANT_BROOD_ABILITY_2: CombatEffectsFaction.execute_resolve_termagant_brood_ability_2,

	# T'au Empire
	CardData.EffectType.TAKE_TAU_EVASION_SNAPSHOT: CombatEffectsFaction.execute_take_tau_evasion_snapshot,
	CardData.EffectType.RESOLVE_TAU_EVASION: CombatEffectsFaction.execute_resolve_tau_evasion,
	CardData.EffectType.CHANGE_ALL_OPPONENTS_HEALTH_VALUE_FOR_THIS_ROUND: CombatEffectsFaction.execute_change_all_opponent_health_values_for_this_round,
	CardData.EffectType.RESTORE_ALL_OPPONENTS_HEALTH_VALUES_TO_ORIGINAL: CombatEffectsFaction.execute_restore_all_opponent_health_values_to_original,
	CardData.EffectType.FOR_THE_GREATER_GOOD_UNIT_ABILITY: CombatEffectsFaction.execute_for_the_greater_good_unit_ability,
}


# ==============================================================================
# MAIN MATCH LOOP
# ==============================================================================

static func run_full_match(state: Dictionary, card_db: Dictionary, on_event: Callable = Callable()) -> bool:
	var atk: Dictionary = state[Side.ATTACKER]
	var def: Dictionary = state[Side.DEFENDER]

	atk["unit_abilities_unlocked"] = [false, false, false]
	def["unit_abilities_unlocked"] = [false, false, false]

	atk["next_round_additional_damage_reduction"] = 0
	def["next_round_additional_damage_reduction"] = 0
	atk["next_round_additional_damage_increase"] = 0
	def["next_round_additional_damage_increase"] = 0

	var atk_dice_offence := 0
	var atk_dice_defence := 0
	var atk_dice_morale := 0
	var def_dice_offence := 0
	var def_dice_defence := 0
	var def_dice_morale := 0
	var atk_dice_to_roll := 0
	var def_dice_to_roll := 0

	var atk_idx := 0
	var def_idx := 0
	var atk_card_id := 0
	var def_card_id := 0
	var token_pools := [0, 0, 0, 0]

	if on_event.is_valid():
		on_event.call("combat_start", [atk, def])

	# --- PHASE 1: ROLL DICE PHASE ---
	for unit in atk["units"]:
		atk_dice_to_roll += unit[U.COMBAT]
	for unit in def["units"]:
		def_dice_to_roll += unit[U.COMBAT]

	atk_dice_to_roll = min(8, atk_dice_to_roll)
	def_dice_to_roll = min(8, def_dice_to_roll)

	for i in range(atk_dice_to_roll):
		match CombatSchema.roll_custom_die_index():
			0: atk_dice_offence += 1
			1: atk_dice_defence += 1
			2: atk_dice_morale += 1

	for i in range(def_dice_to_roll):
		match CombatSchema.roll_custom_die_index():
			0: def_dice_offence += 1
			1: def_dice_defence += 1
			2: def_dice_morale += 1

	atk[Stat.OFFENCE] = atk_dice_offence
	atk[Stat.DEFENCE] = atk_dice_defence
	atk[Stat.MORALE] = atk_dice_morale

	def[Stat.OFFENCE] = def_dice_offence
	def[Stat.DEFENCE] = def_dice_defence
	def[Stat.MORALE] = def_dice_morale

	if on_event.is_valid():
		on_event.call("roll_dice_phase", [])
		CombatTelemetry.log_current_dice_pools(on_event, atk, def, "round_start")
		CombatTelemetry.log_current_unit_morale(on_event, atk, def, "round_start")

	# --- PHASE 2: THREE-ROUND COMBAT LOOP ---
	for round_index in range(3):
		state["current_round_index"] = round_index
		state["extra_damage_steps_this_round"] = 0
		state["all_units_damage_immune"] = false

		atk["rout_destruction_effect"] = null
		def["rout_destruction_effect"] = null
		atk["no_damage_taken_retreat_effect"] = null
		def["no_damage_taken_retreat_effect"] = null

		atk["additional_damage_reduction"] = atk["next_round_additional_damage_reduction"]
		def["additional_damage_reduction"] = def["next_round_additional_damage_reduction"]
		atk["additional_damage_increase"] = atk["next_round_additional_damage_increase"]
		def["additional_damage_increase"] = def["next_round_additional_damage_increase"]

		atk["next_round_additional_damage_reduction"] = 0
		def["next_round_additional_damage_reduction"] = 0
		atk["next_round_additional_damage_increase"] = 0
		def["next_round_additional_damage_increase"] = 0

		atk["additional_damage_on_suffering_damage"] = 0
		def["additional_damage_on_suffering_damage"] = 0

		atk["maximize_casualties_targeting_is_active"] = false
		def["maximize_casualties_targeting_is_active"] = false

		if CombatUnitOps.count_living_units(atk) == 0 or CombatUnitOps.count_living_units(def) == 0:
			if on_event.is_valid():
				on_event.call("early_termination", [])
			break

		atk["extra_icons"] = [0, 0, 0]
		def["extra_icons"] = [0, 0, 0]

		if atk.has("next_round_extra_icons"):
			atk["extra_icons"] = atk["next_round_extra_icons"]
			atk.erase("next_round_extra_icons")
		if def.has("next_round_extra_icons"):
			def["extra_icons"] = def["next_round_extra_icons"]
			def.erase("next_round_extra_icons")

		atk["cannot_rout_max_tier"] = -1
		def["cannot_rout_max_tier"] = -1
		atk["cannot_gain_defense_tokens"] = false
		def["cannot_gain_defense_tokens"] = false

		for unit in atk["units"]:
			if unit[U.HP] > 0:
				unit[U.HP] = unit[U.MAX_HP]
		for unit in def["units"]:
			if unit[U.HP] > 0:
				unit[U.HP] = unit[U.MAX_HP]

		if on_event.is_valid():
			CombatTelemetry.log_phase_telemetry("round_start", state, card_db, round_index, on_event, token_pools)

		# --- PLAY COMBAT CARDS ---
		if not atk["cards_in_hand"].is_empty():
			atk_idx = randi() % atk["cards_in_hand"].size()
			atk_card_id = atk["cards_in_hand"].pop_at(atk_idx)
		else:
			atk_card_id = 0

		if not def["cards_in_hand"].is_empty():
			def_idx = randi() % def["cards_in_hand"].size()
			def_card_id = def["cards_in_hand"].pop_at(def_idx)
		else:
			def_card_id = 0

		atk["play_area"][round_index] = atk_card_id
		def["play_area"][round_index] = def_card_id

		atk["unit_abilities_unlocked"][round_index] = CombatUnitOps.check_card_unit_reqs_met(atk_card_id, card_db, atk) if atk_card_id != 0 else false
		def["unit_abilities_unlocked"][round_index] = CombatUnitOps.check_card_unit_reqs_met(def_card_id, card_db, def) if def_card_id != 0 else false

		token_pools[TokenSlot.ATK_OFF] = 0
		token_pools[TokenSlot.ATK_DEF] = 0
		token_pools[TokenSlot.DEF_OFF] = 0
		token_pools[TokenSlot.DEF_DEF] = 0

		state["card_db"] = card_db
		atk["parent_state"] = state
		def["parent_state"] = state

		# --- GATE 1: CARD PLAY PHASE ---
		var pre_atk_o: int = token_pools[TokenSlot.ATK_OFF]
		var pre_atk_d: int = token_pools[TokenSlot.ATK_DEF]
		_resolve_instant_ability(atk_card_id, card_db, token_pools, Side.ATTACKER, state, on_event)
		CombatEffectsFaction.check_weirdboyz_after_attacker_resolves(state, round_index, token_pools, pre_atk_o, pre_atk_d, on_event)

		var pre_def_o: int = token_pools[TokenSlot.DEF_OFF]
		var pre_def_d: int = token_pools[TokenSlot.DEF_DEF]
		_resolve_instant_ability(def_card_id, card_db, token_pools, Side.DEFENDER, state, on_event)
		CombatEffectsFaction.check_weirdboyz_after_defender_resolves(state, round_index, token_pools, pre_def_o, pre_def_d, on_event)

		# --- GATE 2: COMBAT DAMAGE LOOP PHASE ---
		var extra_steps: int = state.get("extra_damage_steps_this_round", 0)
		for pass_index in range(1 + extra_steps):
			if pass_index > 0 and (CombatUnitOps.count_living_units(atk) == 0 or CombatUnitOps.count_living_units(def) == 0):
				break
			_assess_damage_step(state, card_db, round_index, pass_index, token_pools, atk_card_id, def_card_id, on_event)

		atk.erase("parent_state")
		def.erase("parent_state")
		state.erase("card_db")

	# --- FINAL WIN CONDITION EVALUATION ---
	var atk_survivors: int = CombatUnitOps.count_living_units(atk)
	var def_survivors: int = CombatUnitOps.count_living_units(def)

	if atk_survivors == 0 and def_survivors == 0:
		if on_event.is_valid(): on_event.call("victory_mutual_annihilation", [])
		return false

	if def_survivors == 0:
		if on_event.is_valid(): on_event.call("victory_by_wipeout", ["Attacker"])
		return true

	if atk_survivors == 0:
		if on_event.is_valid(): on_event.call("victory_by_wipeout", ["Defender"])
		return false

	var final_round_idx: int = state.get("current_round_index", 2)
	var final_atk_card_icons := CombatUnitOps.get_live_card_icons(atk, card_db, final_round_idx)
	var final_def_card_icons := CombatUnitOps.get_live_card_icons(def, card_db, final_round_idx)

	var final_atk_morale: int = CombatUnitOps.calculate_current_morale_from_units(atk) + atk[Stat.MORALE] + final_atk_card_icons[IconSlot.MORALE]
	var final_def_morale: int = CombatUnitOps.calculate_current_morale_from_units(def) + def[Stat.MORALE] + final_def_card_icons[IconSlot.MORALE]

	if on_event.is_valid():
		on_event.call("tiebreaker_morale", [final_atk_morale, final_def_morale])

	return final_atk_morale >= final_def_morale


# ==============================================================================
# ASSESS DAMAGE STEP & DAMAGE ALLOCATION
# ==============================================================================

static func _assess_damage_step(state: Dictionary, card_db: Dictionary, round_index: int, pass_index: int, token_pools: Array, atk_card_id: int, def_card_id: int, on_event: Callable) -> void:
	var atk: Dictionary = state[Side.ATTACKER]
	var def: Dictionary = state[Side.DEFENDER]

	var atk_card_icons := CombatUnitOps.get_live_card_icons(atk, card_db, round_index)
	var def_card_icons := CombatUnitOps.get_live_card_icons(def, card_db, round_index)

	if on_event.is_valid():
		if pass_index > 0:
			on_event.call("ability_triggered", [atk_card_id, "--- BONUS DAMAGE STEP (Pass %d) ---" % pass_index, "zap_icon"])
		CombatTelemetry.log_phase_telemetry("damage_step", state, card_db, round_index, on_event, token_pools, atk_card_icons, def_card_icons)

	if pass_index == 0:
		_process_delayed_effects_start_of_damage_step(state)

	var atk_ex: Array = atk.get("extra_icons", [0, 0, 0])
	var def_ex: Array = def.get("extra_icons", [0, 0, 0])

	var context := [0, 0, 0, 0, 0, 0]
	context[DmgCtx.ATK_OFF] = atk[Stat.OFFENCE] + atk_card_icons[IconSlot.OFFENCE] + token_pools[TokenSlot.ATK_OFF] + atk_ex[IconSlot.OFFENCE]
	context[DmgCtx.ATK_DEF] = atk[Stat.DEFENCE] + atk_card_icons[IconSlot.DEFENCE] + token_pools[TokenSlot.ATK_DEF] + atk_ex[IconSlot.DEFENCE]
	context[DmgCtx.DEF_OFF] = def[Stat.OFFENCE] + def_card_icons[IconSlot.OFFENCE] + token_pools[TokenSlot.DEF_OFF] + def_ex[IconSlot.OFFENCE]
	context[DmgCtx.DEF_DEF] = def[Stat.DEFENCE] + def_card_icons[IconSlot.DEFENCE] + token_pools[TokenSlot.DEF_DEF] + def_ex[IconSlot.DEFENCE]

	_execute_timing_hook(CardData.TimingWindow.BEFORE_DAMAGE, state, context, round_index, card_db, on_event)

	if on_event.is_valid():
		on_event.call("damage_pre_calculated", ["Attacker", context[DmgCtx.ATK_OFF], context[DmgCtx.ATK_DEF]])
		on_event.call("damage_pre_calculated", ["Defender", context[DmgCtx.DEF_OFF], context[DmgCtx.DEF_DEF]])

	context[DmgCtx.DMG_TO_DEF] = max(0, context[DmgCtx.ATK_OFF] - context[DmgCtx.DEF_DEF])
	context[DmgCtx.DMG_TO_ATK] = max(0, context[DmgCtx.DEF_OFF] - context[DmgCtx.ATK_DEF])

	_execute_timing_hook(CardData.TimingWindow.DURING_DAMAGE, state, context, round_index, card_db, on_event)

	var atk_di: int = atk.get("additional_damage_increase", 0)
	var atk_dr: int = atk.get("additional_damage_reduction", 0)
	var def_di: int = def.get("additional_damage_increase", 0)
	var def_dr: int = def.get("additional_damage_reduction", 0)

	# 1. Attacker hitting Defender
	if atk_di > 0 or def_dr > 0:
		var unblockable_damage: int = max(0, atk_di - def_dr)
		var remaining_reduction: int = max(0, def_dr - atk_di)
		var base_damage: int = context[DmgCtx.DMG_TO_DEF]
		var reduced_base_damage: int = max(0, base_damage - remaining_reduction)
		context[DmgCtx.DMG_TO_DEF] = reduced_base_damage + unblockable_damage

		if on_event.is_valid():
			if unblockable_damage > 0:
				on_event.call("ability_triggered", [atk_card_id, " Piercing: Dealt +%d unblockable damage!" % unblockable_damage, "crossed_swords"])
			var absorbed := base_damage - reduced_base_damage
			if absorbed > 0:
				on_event.call("ability_triggered", [def_card_id, " Armor: Blocked %d normal damage!" % absorbed, "shield_icon"])

	# 2. Defender hitting Attacker
	if def_di > 0 or atk_dr > 0:
		var unblockable_damage: int = max(0, def_di - atk_dr)
		var remaining_reduction: int = max(0, atk_dr - def_di)
		var base_damage: int = context[DmgCtx.DMG_TO_ATK]
		var reduced_base_damage: int = max(0, base_damage - remaining_reduction)
		context[DmgCtx.DMG_TO_ATK] = reduced_base_damage + unblockable_damage

		if on_event.is_valid():
			if unblockable_damage > 0:
				on_event.call("ability_triggered", [def_card_id, " Piercing: Dealt +%d unblockable damage!" % unblockable_damage, "crossed_swords"])
			var absorbed := base_damage - reduced_base_damage
			if absorbed > 0:
				on_event.call("ability_triggered", [atk_card_id, " Armor: Blocked %d normal damage!" % absorbed, "shield_icon"])

	if on_event.is_valid():
		on_event.call("damage_resolved", ["Attacker", context[DmgCtx.DMG_TO_ATK]])
		on_event.call("damage_resolved", ["Defender", context[DmgCtx.DMG_TO_DEF]])

	var def_routing_lethal := CombatUnitOps.is_routing_lethal(def, atk)
	var atk_routing_lethal := CombatUnitOps.is_routing_lethal(atk, def)

	state["defender_newly_routed"] = apply_damage(def, context[DmgCtx.DMG_TO_DEF], round_index, def_routing_lethal, atk_card_id, on_event)
	state["attacker_newly_routed"] = apply_damage(atk, context[DmgCtx.DMG_TO_ATK], round_index, atk_routing_lethal, def_card_id, on_event)

	_execute_timing_hook(CardData.TimingWindow.AFTER_DAMAGE, state, context, round_index, card_db, on_event)
	_process_delayed_effects_end_of_damage_step(state)


static func apply_damage(side: Dictionary, total_damage: int, round_index: int, is_routing_lethal: bool, hostile_card_id: int, on_event: Callable) -> Array[Array]:
	var units: Array = side["units"]
	var side_name: String = side["name"]
	var newly_routed_units: Array[Array] = []

	if CombatUnitOps.is_damage_immunity_active(side):
		if on_event.is_valid():
			on_event.call("ability_triggered", [
				hostile_card_id,
				" Damage Immunity Active! All units on both sides are immune to damage this round.",
				"shield_icon"
			])
		return newly_routed_units

	if total_damage > 0 and side.get("additional_damage_on_suffering_damage", 0) > 0:
		var extra_dmg: int = side["additional_damage_on_suffering_damage"]
		total_damage += extra_dmg
		if on_event.is_valid():
			on_event.call("ability_triggered", [hostile_card_id, " Vulnerability: %s suffers +%d additional damage!" % [side_name, extra_dmg], "crossed_swords"])

	var max_protected_tier: int = side.get("cannot_rout_max_tier", -1)

	if side.get("maximize_casualties_targeting_is_active", false):
		return _apply_maximized_casualties_targeting(side, total_damage, max_protected_tier, hostile_card_id, on_event)

	while total_damage > 0:
		var has_unrouted_units := false
		var has_any_living_units := false

		for unit in units:
			if unit[U.HP] > 0:
				has_any_living_units = true
				if not unit[U.ROUTED]:
					has_unrouted_units = true

		if not has_any_living_units:
			break

		# STEP 1: PERFECT ABSORPTION (0 DEATHS STRATEGY)
		var perfect_target := CombatUnitOps.find_perfect_absorption_target(units, total_damage, has_unrouted_units, is_routing_lethal)
		if not perfect_target.is_empty():
			if perfect_target[U.ROUTED]:
				if on_event.is_valid():
					on_event.call("damage_absorbed", [side_name, perfect_target[U.NAME], total_damage, true])
			else:
				var target_routing_prevented: bool = max_protected_tier != -1 and perfect_target[U.TIER] <= max_protected_tier
				if target_routing_prevented:
					if on_event.is_valid():
						on_event.call("ability_triggered", [hostile_card_id, " Show No Fear active! %s absorbs %d damage without routing." % [perfect_target[U.NAME], total_damage], "shield_icon"])
				else:
					CombatUnitOps.rout_unit(perfect_target, side_name, total_damage, newly_routed_units, on_event)

			perfect_target[U.HP] -= total_damage
			break

		# STEP 2: LETHAL DAMAGE FALLBACKS
		var sacrifice_target := CombatUnitOps.find_lethal_sacrifice_target(units, total_damage, round_index, has_unrouted_units, is_routing_lethal)
		if sacrifice_target.is_empty():
			break

		var final_was_routed: bool = sacrifice_target[U.ROUTED]
		var hp_to_kill: int = sacrifice_target[U.HP]
		var final_routing_prevented: bool = max_protected_tier != -1 and sacrifice_target[U.TIER] <= max_protected_tier

		if not final_was_routed and not final_routing_prevented:
			newly_routed_units.append(sacrifice_target)

		if hp_to_kill > total_damage and is_routing_lethal and not final_was_routed:
			if on_event.is_valid():
				on_event.call("ability_triggered", [hostile_card_id, "    AI executes healthy %s: Forced overkill because Routing is Lethal!" % sacrifice_target[U.NAME], "axe_icon"])

		total_damage -= hp_to_kill
		CombatUnitOps.destroy_unit(sacrifice_target, side_name, on_event)

	return newly_routed_units


@warning_ignore("unused_parameter")
static func _apply_maximized_casualties_targeting(side: Dictionary, total_damage: int, max_protected_tier: int, hostile_card_id: int, on_event: Callable) -> Array[Array]:
	var units: Array = side["units"]
	var side_name: String = side["name"]
	var newly_routed_units: Array[Array] = []

	while total_damage > 0:
		var has_any_living_units := false
		for unit in units:
			if unit[U.HP] > 0:
				has_any_living_units = true
				break
		if not has_any_living_units:
			break

		# Priority 1: Destroy the lowest-health target within kill threshold
		var best_kill_target: Array = []
		var min_hp_to_kill := 999999

		for unit in units:
			var hp: int = unit[U.HP]
			if hp > 0 and hp <= total_damage and hp < min_hp_to_kill:
				min_hp_to_kill = hp
				best_kill_target = unit

		if not best_kill_target.is_empty():
			var hp_to_kill: int = best_kill_target[U.HP]
			var target_routing_prevented: bool = max_protected_tier != -1 and best_kill_target[U.TIER] <= max_protected_tier
			if not best_kill_target[U.ROUTED] and not target_routing_prevented:
				newly_routed_units.append(best_kill_target)

			total_damage -= hp_to_kill
			CombatUnitOps.destroy_unit(best_kill_target, side_name, on_event)
			continue

		# Priority 2: Dump leftover non-lethal damage into highest-tier living unit
		var highest_tier_target: Array = []
		var max_tier := -1
		for unit in units:
			if unit[U.HP] > 0 and unit[U.TIER] > max_tier:
				max_tier = unit[U.TIER]
				highest_tier_target = unit

		if not highest_tier_target.is_empty():
			var target_routing_prevented: bool = max_protected_tier != -1 and highest_tier_target[U.TIER] <= max_protected_tier
			if not highest_tier_target[U.ROUTED] and not target_routing_prevented:
				CombatUnitOps.rout_unit(highest_tier_target, side_name, total_damage, newly_routed_units, on_event)
			highest_tier_target[U.HP] -= total_damage
		break

	return newly_routed_units


# ==============================================================================
# TIMING HOOKS & DELAYED QUEUES
# ==============================================================================

@warning_ignore("unused_parameter")
static func _execute_timing_hook(window: int, state: Dictionary, context: Array, round_index: int, card_db: Dictionary, on_event: Callable) -> void:
	match window:
		CardData.TimingWindow.AFTER_DAMAGE:
			var atk: Dictionary = state[Side.ATTACKER]
			var def: Dictionary = state[Side.DEFENDER]

			var sides_to_check := [
				{
					"player": atk,
					"opponent": def,
					"routed_list": state.get("defender_newly_routed", []),
					"role": "Attacker",
					"opp_role": "Defender",
					"damage_taken": context[DmgCtx.DMG_TO_ATK]
				},
				{
					"player": def,
					"opponent": atk,
					"routed_list": state.get("attacker_newly_routed", []),
					"role": "Defender",
					"opp_role": "Attacker",
					"damage_taken": context[DmgCtx.DMG_TO_DEF]
				}
			]

			for entry in sides_to_check:
				var player_side: Dictionary = entry["player"]
				var active_card_id: int = player_side["play_area"][round_index]

				# 1. Passive: No Damage Taken Retaliation
				if entry["damage_taken"] == 0:
					var no_dmg_fx = player_side.get("no_damage_taken_retreat_effect", null)
					if no_dmg_fx != null:
						player_side.erase("no_damage_taken_retreat_effect")

						if on_event.is_valid():
							on_event.call("ability_triggered", [active_card_id, " %s took 0 damage and opponent must retreat a unit." % entry["role"], "zap_icon"])

						var strike_cmd: Array = no_dmg_fx.duplicate(true)
						strike_cmd[Fx.TYPE] = CardData.EffectType.RETREAT_LOWEST_TIER
						strike_cmd[Fx.TARGET] = 1

						var eff_type: int = strike_cmd[Fx.TYPE]
						if EFFECT_RESOLVERS.has(eff_type):
							EFFECT_RESOLVERS[eff_type].call(strike_cmd, [], player_side, entry["role"], active_card_id, true, on_event)

				# 2. Passive: Rout / Ransom Destruction
				var fx = player_side.get("rout_destruction_effect", null)
				if fx == null:
					continue

				var newly_routed: Array = entry["routed_list"]
				if newly_routed.is_empty():
					continue

				var ransom_cost: int = int(fx[Fx.VALUE])
				var source_pool_type: int = fx[Fx.POOL]

				var target_stat_key: int = -1
				var pool_name := ""
				match source_pool_type:
					1:
						target_stat_key = Stat.OFFENCE
						pool_name = "Offence"
					2:
						target_stat_key = Stat.DEFENCE
						pool_name = "Defence"
					3:
						target_stat_key = Stat.MORALE
						pool_name = "Morale"

				if target_stat_key == -1:
					continue

				var master_header_logged := false
				var opp_side: Dictionary = entry["opponent"]

				for unit in newly_routed:
					if unit[U.HP] <= 0:
						continue

					if not master_header_logged and on_event.is_valid():
						on_event.call("ability_triggered", [active_card_id, "Passive Threat Snapped: Ambush conditions met! Demanding survival ransoms.", "boom_icon"])
						master_header_logged = true

					if opp_side.get(target_stat_key, 0) >= ransom_cost:
						opp_side[target_stat_key] -= ransom_cost
						if on_event.is_valid():
							on_event.call("ability_triggered", [active_card_id, " Opponent spends %d %s die ransom! %s unit survives." % [ransom_cost, pool_name, unit[U.NAME]], "rally_icon"])
					else:
						if on_event.is_valid():
							on_event.call("ability_triggered", [active_card_id, " Ransom unpaid! Instant execution resolved on %s." % unit[U.NAME], "axe_icon"])
						CombatUnitOps.destroy_unit(unit, entry["opp_role"], on_event)


static func _process_delayed_effects_start_of_damage_step(state: Dictionary) -> void:
	if not state.has("delayed_effects_start_of_damage_step") or state["delayed_effects_start_of_damage_step"].is_empty():
		return

	var execution_queue: Array = state["delayed_effects_start_of_damage_step"].duplicate()
	state["delayed_effects_start_of_damage_step"].clear()

	for item in execution_queue:
		var fx: Array = item["fx"]
		var effect_type: int = fx[Fx.TYPE]
		if EFFECT_RESOLVERS.has(effect_type):
			EFFECT_RESOLVERS[effect_type].call(
				fx,
				item["token_pools"],
				item["side"],
				item["role_label"],
				item["active_card_id"],
				item["has_valid_units"],
				item["on_event"]
			)


static func _process_delayed_effects_end_of_damage_step(state: Dictionary) -> void:
	if not state.has("delayed_effects_end_of_damage_step") or state["delayed_effects_end_of_damage_step"].is_empty():
		return

	var execution_queue: Array = state["delayed_effects_end_of_damage_step"].duplicate()
	state["delayed_effects_end_of_damage_step"].clear()

	for item in execution_queue:
		var fx: Array = item["fx"]
		var effect_type: int = fx[Fx.TYPE]
		if EFFECT_RESOLVERS.has(effect_type):
			EFFECT_RESOLVERS[effect_type].call(
				fx,
				item["token_pools"],
				item["side"],
				item["role_label"],
				item["active_card_id"],
				item["has_valid_units"],
				item["on_event"]
			)


# ==============================================================================
# ABILITY RESOLUTION & META-DISPATCHERS
# ==============================================================================

static func _resolve_instant_ability(active_card_id: int, card_db: Dictionary, token_pools: Array, side_id: int, state: Dictionary, on_event: Callable) -> void:
	if active_card_id == 0 or not card_db.has(active_card_id):
		return

	var card_data: Array = card_db[active_card_id]
	var effects_list: Array = card_data[CardField.EFFECTS]
	if effects_list.is_empty():
		return

	var role_label := "Attacker" if side_id == Side.ATTACKER else "Defender"
	var side: Dictionary = state[side_id]

	var has_valid_units := true
	for fx in effects_list:
		if fx[Fx.ABILITY_BLOCK] == AbilityBlock.UNIT:
			var req_types: Array = fx[Fx.REQ_UNIT_TYPES]
			if not req_types.is_empty() and not CombatUnitOps.has_active_unit_type(side, req_types):
				has_valid_units = false
				if on_event.is_valid():
					on_event.call("unit_ability_not_resolved", [role_label, active_card_id, req_types])
				break

	var general_phase_started := false
	var unit_phase_started := false

	for fx in effects_list:
		var is_unit_fx: bool = (fx[Fx.ABILITY_BLOCK] == AbilityBlock.UNIT)
		if is_unit_fx and not has_valid_units:
			continue

		var effect_type: int = fx[Fx.TYPE]

		if not is_unit_fx and not general_phase_started:
			general_phase_started = true
			if on_event.is_valid(): on_event.call("ability_block_started", [role_label, "General"])
		elif is_unit_fx and not unit_phase_started:
			unit_phase_started = true
			if on_event.is_valid(): on_event.call("ability_block_started", [role_label, "Unit"])

		if EFFECT_RESOLVERS.has(effect_type):
			EFFECT_RESOLVERS[effect_type].call(fx, token_pools, side, role_label, active_card_id, has_valid_units, on_event)
		else:
			if effect_type != CardData.EffectType.MIRROR_OPPONENT_TOKEN_GAINS:
				print("    -> ⚠️ Engine skipped non-instant or unresolved effect archetype: %d" % effect_type)


static func _execute_choice_selection(fx: Array, token_pools: Array, side: Dictionary, role: String, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var options = fx[Fx.VALUE]
	if not options is Array or options.is_empty():
		return

	var opp_side := CombatSchema.get_opponent_side(side, role)
	var valid_options: Array = []

	for sub_fx in options:
		if not sub_fx is Array:
			continue
		var effect_type: int = sub_fx[Fx.TYPE]
		var target_type: int = sub_fx[Fx.TARGET]

		match effect_type:
			CardData.EffectType.RALLY:
				if CombatUnitOps.has_any_routed_units(side):
					valid_options.append(sub_fx)
			CardData.EffectType.GAIN_DICE, CardData.EffectType.GAIN_SPECIFIC_DICE:
				var current_total: int = side[Stat.OFFENCE] + side[Stat.DEFENCE] + side[Stat.MORALE]
				if current_total < 8:
					valid_options.append(sub_fx)
			CardData.EffectType.REROLL:
				var target_ctx: Dictionary = opp_side if target_type == 1 else side
				var pool_to_check: int = sub_fx[Fx.POOL]
				if pool_to_check == 2 and not target_ctx.is_empty() and target_ctx[Stat.DEFENCE] > 0:
					valid_options.append(sub_fx)
				elif pool_to_check != 2 and not target_ctx.is_empty():
					valid_options.append(sub_fx)
			_:
				valid_options.append(sub_fx)

	var final_pool: Array = valid_options if not valid_options.is_empty() else options
	var chosen_sub_fx = final_pool[randi() % final_pool.size()].duplicate(true)

	if not chosen_sub_fx is Array or chosen_sub_fx.is_empty():
		return

	var sub_effect_type: int = chosen_sub_fx[Fx.TYPE]
	if sub_effect_type == CardData.EffectType.NONE:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Tactical Choice: %s elected to pass on their optional action." % role, "brain_icon"])
		return

	if EFFECT_RESOLVERS.has(sub_effect_type):
		EFFECT_RESOLVERS[sub_effect_type].call(chosen_sub_fx, token_pools, side, role, card_id, units_valid, on_event)


static func _execute_generic_conditional(fx: Array, token_pools: Array, side: Dictionary, role: String, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var sub_effects: Array = fx[Fx.VALUE]
	var condition_rule: int = fx[Fx.CONDITION] if fx.size() > Fx.CONDITION else 0
	var else_effects: Array = fx[Fx.ELSE_CHOICES] if fx.size() > Fx.ELSE_CHOICES else []

	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty(): return

	var is_attacker := (role == "Attacker")
	var opp_side: Dictionary = parent_state.get(Side.DEFENDER if is_attacker else Side.ATTACKER, {})
	var opp_role := "Defender" if is_attacker else "Attacker"

	var condition_passed := CombatConditions.evaluate(condition_rule, token_pools, side, opp_side, is_attacker, opp_role)

	if condition_passed:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Executing inner abilities.", "inner_ability_icon"])
		for sub_fx in sub_effects:
			var sub_effect_type: int = sub_fx[Fx.TYPE]
			if EFFECT_RESOLVERS.has(sub_effect_type):
				EFFECT_RESOLVERS[sub_effect_type].call(sub_fx, token_pools, side, role, card_id, units_valid, on_event)
	else:
		if not else_effects.is_empty():
			if on_event.is_valid():
				on_event.call("ability_triggered", [card_id, " Checking fallback conditions.", "fallback_condition_icon"])
			for else_fx in else_effects:
				var else_effect_type: int = else_fx[Fx.TYPE]
				if EFFECT_RESOLVERS.has(else_effect_type):
					EFFECT_RESOLVERS[else_effect_type].call(else_fx, token_pools, side, role, card_id, units_valid, on_event)
		else:
			if on_event.is_valid():
				on_event.call("ability_triggered", [card_id, " Conditions not fulfilled. Ability skipped.", "x_icon"])


static func _execute_play_random_card_and_resolve_abilities(_fx: Array, token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty(): return

	var hand: Array = side.get("cards_in_hand", [])
	if hand.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Play failed: No cards remaining in hand.", "x_icon"])
		return

	var rand_idx := randi() % hand.size()
	var chosen_card_id: int = hand.pop_at(rand_idx)
	CombatUnitOps.add_card_to_play_area(side, chosen_card_id, -1)

	if on_event.is_valid():
		on_event.call("ability_triggered", [chosen_card_id, " Played from hand via ability! Triggering card actions...", "cards_played_icon"])

	var card_db: Dictionary = parent_state.get("card_db", {})
	var side_id: int = Side.ATTACKER if role == "Attacker" else Side.DEFENDER
	_resolve_instant_ability(chosen_card_id, card_db, token_pools, side_id, parent_state, on_event)
