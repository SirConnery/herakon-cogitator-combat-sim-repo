extends Object
class_name CombatEffectsFaction

const Side = CombatSchema.Side
const Stat = CombatSchema.Stat
const U = CombatSchema.U
const S = CombatSchema.S
const M = CombatSchema.M
const Fx = CombatSchema.Fx
const CardField = CombatSchema.CardField
const TokenSlot = CombatSchema.TokenSlot
const IconSlot = CombatSchema.IconSlot


# ==============================================================================
# SPACE MARINES
# ==============================================================================

# SM Show No Fear general ability
static func execute_prevent_routing_this_round(fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var target_type: int = int(fx[Fx.TARGET])
	var max_tier: int = int(fx[Fx.VALUE]) if fx.size() > Fx.VALUE and int(fx[Fx.VALUE]) > 0 else 99
	var is_restricted: bool = (max_tier < 99)

	if target_type == CardData.TargetType.BOTH:
		var state = side[S.PARENT_STATE]
		if state != null:
			state[M.ATTACKER][S.CANNOT_ROUT_MAX_TIER] = max_tier
			state[M.DEFENDER][S.CANNOT_ROUT_MAX_TIER] = max_tier

		if on_event.is_valid():
			var msg: String = " Global Status: Iron discipline prevents units of Tier %d or lower from routing globally!" % max_tier if is_restricted else " Global Status: A battlefield-wide effect prevents ANY unit from routing this round!"
			on_event.call("ability_triggered", [card_id, msg, "global_effect_icon"])
	else:
		side[S.CANNOT_ROUT_MAX_TIER] = max_tier
		if on_event.is_valid():
			var msg: String = " Status Activated: Friendly units of Tier %d or lower cannot be routed this round." % max_tier if is_restricted else " Status Activated: Friendly units cannot be routed this round."
			on_event.call("ability_triggered", [card_id, msg, "shield_icon"])


# SM Armoured Advance unit ability
static func execute_additional_assess_damage_step_this_round(_fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	state[M.EXTRA_DAMAGE_STEPS] += 1

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Armoured Advance! An additional Assess Damage step has been scheduled for this round.", "sword_icon"])


# SM Emperor's Glory unit ability (Round 3 only)
static func execute_convert_safe_dice_to_morale(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return
	var card_db: Dictionary = state[M.CARD_DB]
	if card_db.is_empty(): return

	var round_idx: int = state[M.ROUND_INDEX]
	if round_idx != 2:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Conversion skipped: Strategic reallocation is restricted to Round 3.", "skip_icon"])
		return

	var is_attacker: bool = (side_id == Side.ATTACKER)
	var enemy_id: int = 1 - side_id
	var enemy_side: Array = state[enemy_id]

	var our_card_icons: Array = CombatUnitOps.get_live_card_icons(side, card_db, round_idx)
	var our_ex: Array = side[S.EXTRA_ICONS]
	var our_def_token_idx: int = CombatUnitOps.get_token_index(side_id, CardData.DicePoolType.DEFENSE, false)
	var total_defence: int = side[S.DEFENCE] + our_card_icons[IconSlot.DEFENCE] + token_pools[our_def_token_idx] + our_ex[IconSlot.DEFENCE]

	var enemy_card_icons: Array = [0, 0, 0]
	if is_attacker:
		if round_idx > 0:
			enemy_card_icons = CombatUnitOps.get_live_card_icons(enemy_side, card_db, round_idx - 1)
	else:
		enemy_card_icons = CombatUnitOps.get_live_card_icons(enemy_side, card_db, round_idx)

	var enemy_ex: Array = enemy_side[S.EXTRA_ICONS]
	var enemy_atk_token_idx: int = CombatUnitOps.get_token_index(enemy_id, CardData.DicePoolType.OFFENSE, false)
	var enemy_total_offence: int = enemy_side[S.OFFENCE] + enemy_card_icons[IconSlot.OFFENCE] + token_pools[enemy_atk_token_idx] + enemy_ex[IconSlot.OFFENCE]

	var safe_defence_to_spend: int = 0
	if total_defence > enemy_total_offence:
		safe_defence_to_spend = min(side[S.DEFENCE], total_defence - enemy_total_offence)

	var offence_to_spend: int = side[S.OFFENCE]
	var total_converted_yield: int = safe_defence_to_spend + offence_to_spend

	if total_converted_yield <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Conversion skipped: No surplus dice available to safely swap.", "skip_icon"])
		return

	side[S.OFFENCE] -= offence_to_spend
	side[S.DEFENCE] -= safe_defence_to_spend
	side[S.MORALE] += total_converted_yield

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Strategic Reallocation: Converted %d safe dice into +%d Morale dice!" % [total_converted_yield, total_converted_yield], "dice_icon"])


# ==============================================================================
# CHAOS SPACE MARINES
# ==============================================================================

# CSM Chaos United
@warning_ignore("unused_parameter")
static func execute_chaos_united_unit_ability(fx: Array, token_pools: Array, side: Array, side_id: int, active_card_id: int, has_valid_units: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var tier_0_count: int = CombatUnitOps.get_specific_unit_amount_in_this_combat(side, CardData.UnitType.CULTISTS)
	var spawned_tier: int = mini(tier_0_count, 3)
	var target_unit_type: int = CardData.UnitType.CULTISTS

	match spawned_tier:
		0: target_unit_type = CardData.UnitType.CULTISTS
		1: target_unit_type = CardData.UnitType.CHAOS_SPACE_MARINES
		2: target_unit_type = CardData.UnitType.HELBRUTES
		3: target_unit_type = CardData.UnitType.CHAOS_REAVER_TITANS

	var blueprint: Dictionary = FactionRegistry.get_unit_blueprint(side[S.FACTION_ID], target_unit_type)
	if blueprint.is_empty(): return

	CombatUnitOps.spawn_unit_from_blueprint(side, blueprint)

	if on_event.is_valid():
		on_event.call("ability_triggered", [
			active_card_id,
			" Chaos United: Spawned Tier %d unit (%s) based on %d Cultists." % [
				blueprint.get("tier", 0),
				blueprint.get("unit_name", ""),
				tier_0_count
			],
			"guard_icon"
		])
		CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")


# CSM Death and Despair
@warning_ignore("unused_parameter")
static func execute_death_and_despair_general_ability_2(fx: Array, token_pools: Array, side: Array, side_id: int, active_card_id: int, has_valid_units: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_side: Array = state[1 - side_id]
	var morale_dice_available: int = 0 if side[S.CANNOT_GAIN_OR_SPEND_MORALE] else side[S.MORALE]
	var opp_tier_0_count: int = CombatUnitOps.count_tier_0_units(opp_side)
	var dice_to_spend: int = mini(morale_dice_available, opp_tier_0_count)

	if dice_to_spend <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [active_card_id, " Death and Despair skipped: Prerequisites not met.", "x_icon"])
		return

	CombatEffectsGeneric.remove_dice_from_pool(side, side_id, dice_to_spend, 3, active_card_id, side, on_event)

	var destroyed_count: int = 0
	for unit in opp_side[S.UNITS]:
		if destroyed_count >= dice_to_spend:
			break
		if unit[U.TIER] == 0 and unit[U.HP] > 0:
			if CombatUnitOps.is_unit_ability_destroy_protected(opp_side, unit):
				continue
			unit[U.HP] = 0
			destroyed_count += 1
			CombatEffectsGeneric.check_on_unit_destroyed_triggers(opp_side, unit, state, on_event)

	if on_event.is_valid():
		on_event.call("ability_triggered", [active_card_id, " Death and Despair: Spent %d Morale dice to destroy %d opponent Tier 0 unit(s)." % [dice_to_spend, destroyed_count], "skull_icon"])
		CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")


# CSM Chaos Victorious
static func execute_rout_all_command_level_0_units(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var target_type: int = fx[Fx.TARGET] if fx.size() > Fx.TARGET else 1 # 0 = SELF, 1 = OPPONENT, 2 = BOTH
	var has_log: bool = on_event.is_valid()
	var total_routed_overall: int = 0

	var target_ids: Array[int] = []
	if target_type == 0 or target_type == 2:
		target_ids.append(side_id)
	if target_type == 1 or target_type == 2:
		target_ids.append(1 - side_id)

	for t_id in target_ids:
		var target_side: Array = state[t_id]
		var target_role: String = CombatSchema.ROLE_NAMES[t_id] if has_log else ""
		var side_routed_count: int = 0

		for unit in target_side[S.UNITS]:
			if unit[U.TIER] == 0 and unit[U.HP] > 0 and not unit[U.ROUTED]:
				if CombatUnitOps.is_unit_rout_protected(target_side, unit):
					continue
				unit[U.ROUTED] = true
				side_routed_count += 1
				total_routed_overall += 1
				if has_log:
					on_event.call("unit_routed", [target_role, unit[U.NAME], 0])
				CombatEffectsGeneric.check_spend_dice_to_destroy_routed(target_side, t_id, unit, state, on_event)

		if side_routed_count > 0 and has_log:
			on_event.call("ability_triggered", [card_id, " Forced routing resolved on %s's Command Level 0 units (Count: %d)." % [target_role, side_routed_count], "routed_icon"])

	if total_routed_overall > 0:
		if has_log:
			CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
	else:
		if has_log:
			on_event.call("ability_triggered", [card_id, " Routing skipped: No unrouted Command Level 0 units found on specified targets.", "skip_icon"])


# ==============================================================================
# ORKS
# ==============================================================================

## Weirdboyz passive aura: checked immediately after Attacker finishes instant ability.
static func check_weirdboyz_after_attacker_resolves(state: Array, round_index: int, token_pools: Array, pre_o: int, pre_d: int, on_event: Callable) -> void:
	var def: Array = state[M.DEFENDER]
	var def_play_area: Array = def[S.PLAY_AREA]
	var def_unlocked: Array = def[S.UNIT_ABILITIES_UNLOCKED]
	var def_leech_active_from_past: bool = false

	for i in range(round_index):
		if i < def_play_area.size() and def_play_area[i] == 3010:
			if def_unlocked[i]:
				def_leech_active_from_past = true
				break

	if def_leech_active_from_past:
		var atk_delta_offence: int = token_pools[TokenSlot.ATK_OFF] - pre_o
		var atk_delta_defence: int = token_pools[TokenSlot.ATK_DEF] - pre_d

		if atk_delta_offence > 0 or atk_delta_defence > 0:
			token_pools[TokenSlot.DEF_OFF] += atk_delta_offence
			token_pools[TokenSlot.DEF_DEF] += atk_delta_defence
			if on_event.is_valid():
				on_event.call("ability_triggered", [3010, " Psychic Leech (Aura): Mirrored Attacker instant tokens! Gained +%d ⚔️ and +%d 🛡️ tokens." % [atk_delta_offence, atk_delta_defence], "crystal_ball_icon"])
				on_event.call("tokens_updated", ["Defender", token_pools[TokenSlot.DEF_OFF], token_pools[TokenSlot.DEF_DEF]])


## Weirdboyz passive aura: checked immediately after Defender finishes instant ability.
static func check_weirdboyz_after_defender_resolves(state: Array, round_index: int, token_pools: Array, pre_o: int, pre_d: int, on_event: Callable) -> void:
	var atk: Array = state[M.ATTACKER]
	var atk_play_area: Array = atk[S.PLAY_AREA]
	var atk_unlocked: Array = atk[S.UNIT_ABILITIES_UNLOCKED]
	var atk_leech_active: bool = false

	for i in range(round_index + 1):
		if i < atk_play_area.size() and atk_play_area[i] == 3010:
			if atk_unlocked[i]:
				atk_leech_active = true
				break

	if atk_leech_active:
		var def_delta_offence: int = token_pools[TokenSlot.DEF_OFF] - pre_o
		var def_delta_defence: int = token_pools[TokenSlot.DEF_DEF] - pre_d

		if def_delta_offence > 0 or def_delta_defence > 0:
			token_pools[TokenSlot.ATK_OFF] += def_delta_offence
			token_pools[TokenSlot.ATK_DEF] += def_delta_defence
			if on_event.is_valid():
				on_event.call("ability_triggered", [3010, " Psychic Leech (Aura): Mirrored Defender instant tokens! Gained +%d ⚔️ and +%d 🛡️ tokens." % [def_delta_offence, def_delta_defence], "crystal_ball_icon"])
				on_event.call("tokens_updated", ["Attacker", token_pools[TokenSlot.ATK_OFF], token_pools[TokenSlot.ATK_DEF]])


# Orks Smasher Gargant unit ability
static func execute_destroy_or_spend_dice_based_on_tier(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]

	if opp_side[S.ALL_UNITS_NO_ABILITY_DESTROY]:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Smasher Gargant blocked: Opponent's units are immune to card-ability destruction this round!", "shield_icon"])
		return

	var no_destroy_unit = opp_side[S.NO_ABILITY_DESTROY_UNIT]
	var target_unit := CombatUnitOps.find_highest_tier_unrouted_unit(opp_side[S.UNITS], no_destroy_unit)
	if target_unit.is_empty():
		target_unit = CombatUnitOps.find_highest_tier_routed_unit(opp_side[S.UNITS], no_destroy_unit)

	if target_unit.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Smasher Gargant: Opponent has no eligible units left on the field.", "skip_icon"])
		return

	var tax_cost: int = max(1, target_unit[U.TIER])
	var total_available_dice: int = CombatEffectsGeneric.get_spendable_dice_count(opp_side)

	if total_available_dice >= tax_cost:
		var remaining: int = tax_cost
		var spend_order: Array = [Stat.DEFENCE, Stat.OFFENCE] if opp_side[S.CANNOT_GAIN_OR_SPEND_MORALE] else [Stat.MORALE, Stat.DEFENCE, Stat.OFFENCE]
		for stat in spend_order:
			if opp_side[stat] >= remaining:
				opp_side[stat] -= remaining
				break
			else:
				remaining -= opp_side[stat]
				opp_side[stat] = 0

		if on_event.is_valid():
			var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
			on_event.call("ability_triggered", [card_id, " %s spent %d dice to save '%s' from obliteration." % [opp_role, tax_cost, target_unit[U.NAME]], "saved_from_destruction_icon"])
			on_event.call("dice_updated", [opp_role, opp_side[S.OFFENCE], opp_side[S.DEFENCE], opp_side[S.MORALE]])
	else:
		target_unit[U.HP] = 0
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " %s could not pay %d dice! '%s' was destroyed." % [CombatSchema.ROLE_NAMES[opp_id], tax_cost, target_unit[U.NAME]], "skull_icon"])
			CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
		CombatEffectsGeneric.check_on_unit_destroyed_triggers(opp_side, target_unit, state, on_event)


# ==============================================================================
# ELDAR
# ==============================================================================

# Eldar Fire Dragon's Vengeance general ability
static func execute_prevent_opponent_gaining_defense_tokens_this_round(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var opp_side: Array = CombatSchema.get_opponent_side(side, side_id)
	if opp_side.is_empty(): return

	opp_side[S.CANNOT_GAIN_DEF_TOKENS] = true

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Suppression active: %s cannot gain Defence tokens this round." % CombatSchema.ROLE_NAMES[1 - side_id], "crystal_ball_icon"])


# Eldar Spiritseer Guidance
@warning_ignore("unused_parameter")
static func execute_all_units_gain_damage_immunity_this_round(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	state[M.ALL_DAMAGE_IMMUNE] = true

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " All units on both sides gain total damage immunity!", "shield_icon"])


# ==============================================================================
# IMPERIAL GUARD
# ==============================================================================

# IG Mechanised Combat Group
static func execute_opponent_loses_tokens_per_specific_unit_pair(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var multiplier: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 3
	var max_cap: int = int(fx[Fx.MAX_VALUE]) if fx.size() > Fx.MAX_VALUE else -1
	var allowed_unit_types: Array = fx[Fx.GAIN_PER_UNIT_TYPE] if fx.size() > Fx.GAIN_PER_UNIT_TYPE and fx[Fx.GAIN_PER_UNIT_TYPE] is Array else []

	var opp_id: int = 1 - side_id
	var pairs: int = 0
	if allowed_unit_types.size() >= 2:
		var count_a: int = CombatUnitOps.get_specific_unit_amount_in_this_combat(side, int(allowed_unit_types[0]))
		var count_b: int = CombatUnitOps.get_specific_unit_amount_in_this_combat(side, int(allowed_unit_types[1]))
		pairs = min(count_a, count_b)

	if pairs <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Scaling failed: No matching unit pairs found.", "x_icon"])
		return

	if not CombatUnitOps.has_tokens(token_pools, opp_id):
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " opponent has no tokens to remove", "x_icon"])
		return

	var opp_base_idx: int = opp_id * 2
	var chosen_token_type: int
	var pool_label: String
	if int(token_pools[opp_base_idx]) > 0:
		chosen_token_type = CardData.CombatTokenType.OFFENSE
		pool_label = "Offence"
	else:
		chosen_token_type = CardData.CombatTokenType.DEFENSE
		pool_label = "Defence"

	var tokens_to_lose: int = pairs * multiplier
	if max_cap > 0 and tokens_to_lose > max_cap:
		tokens_to_lose = max_cap

	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, chosen_token_type, -tokens_to_lose, true, state)

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Synergy: Found %d pairs. Opponent lost -%d %s tokens." % [pairs, tokens_to_lose, pool_label], "token_icon"])
		on_event.call("tokens_updated", [CombatSchema.ROLE_NAMES[opp_id], token_pools[opp_base_idx], token_pools[opp_base_idx + 1]])


# IG Armoured Spearhead general ability (Ground)
static func execute_armoured_spearhead_general_ability_ground(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if not CombatUnitOps.is_ground_combat(side): return

	if CombatUnitOps.count_living_units(side) <= 2:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, "ability skipped: Do not destroy units if less than 3 overall units.", "skip_icon"])
		return

	var opp_id: int = 1 - side_id
	var opp_side: Array = CombatSchema.get_opponent_side(side, side_id)
	var has_log: bool = on_event.is_valid()
	var role_str: String = CombatSchema.ROLE_NAMES[side_id] if has_log else ""

	var destroyed_count: int = 0
	while destroyed_count < 2:
		var target_unit: Array = []

		for pass_idx in range(2):
			if not target_unit.is_empty(): break
			for unit in side[S.UNITS]:
				if unit[U.TYPE] == CardData.UnitType.GUARDSMEN and unit[U.HP] > 0:
					var routed: bool = unit[U.ROUTED]
					if pass_idx == 0 and not routed: continue
					if pass_idx == 1 and routed: continue
					target_unit = unit
					break

		if not target_unit.is_empty():
			if has_log:
				on_event.call("ability_triggered", [card_id, "Sacrificed units", "axe_icon"])
			CombatUnitOps.destroy_unit(target_unit, role_str, on_event)
			if side[S.PARENT_STATE] != null:
				CombatEffectsGeneric.check_on_unit_destroyed_triggers(side, target_unit, side[S.PARENT_STATE], on_event)
			destroyed_count += 1
			if not opp_side.is_empty():
				CombatEffectsGeneric.remove_dice_from_pool(opp_side, opp_id, 2, 0, card_id, side, on_event)
		else:
			break


# IG Armoured Spearhead general ability (Void)
static func execute_armoured_spearhead_general_ability_void(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if CombatUnitOps.is_ground_combat(side): return

	if CombatUnitOps.count_living_units(side) <= 1:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, "ability skipped: Do not destroy units if less than 2 overall units.", "skip_icon"])
		return

	var opp_id: int = 1 - side_id
	var opp_side: Array = CombatSchema.get_opponent_side(side, side_id)
	var has_log: bool = on_event.is_valid()
	var role_str: String = CombatSchema.ROLE_NAMES[side_id] if has_log else ""

	var target_unit: Array = []
	for pass_idx in range(2):
		if not target_unit.is_empty(): break
		for unit in side[S.UNITS]:
			if unit[U.TYPE] == CardData.UnitType.LUNAR_CLASS_CRUISERS and unit[U.HP] > 0:
				var routed: bool = unit[U.ROUTED]
				if pass_idx == 0 and not routed: continue
				if pass_idx == 1 and routed: continue
				target_unit = unit
				break

	if not target_unit.is_empty():
		if has_log:
			on_event.call("ability_triggered", [card_id, "Sacrificed units", "axe_icon"])
		CombatUnitOps.destroy_unit(target_unit, role_str, on_event)
		if side[S.PARENT_STATE] != null:
			CombatEffectsGeneric.check_on_unit_destroyed_triggers(side, target_unit, side[S.PARENT_STATE], on_event)
		if not opp_side.is_empty():
			CombatEffectsGeneric.remove_dice_from_pool(opp_side, opp_id, 3, 0, card_id, side, on_event)


# ==============================================================================
# TYRANIDS
# ==============================================================================

# Tyranid Genestealer Hybrids
@warning_ignore("unused_parameter")
static func execute_steal_highest_dice_type(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var opp_id: int = 1 - side_id
	var opp_side: Array = CombatSchema.get_opponent_side(side, side_id)
	if opp_side.is_empty() or side.is_empty(): return

	var determined_pool: int = CombatUnitOps.get_highest_amount_of_dice_type(opp_side, CombatSchema.get_rng(side))
	if determined_pool == 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Steal skipped: %s has no dice to steal." % CombatSchema.ROLE_NAMES[opp_id], "skip_icon"])
		return

	CombatEffectsGeneric.remove_dice_from_pool(opp_side, opp_id, 1, determined_pool, card_id, side, on_event)
	CombatEffectsGeneric.add_dice_to_pool(side, side_id, 1, determined_pool, card_id, side, on_event)


# Tyranid Termagant Brood ability 2 (Snapshot)
static func execute_take_termagant_brood_ability_2_snapshot(_fx: Array, _token_pools: Array, side: Array, _side_id: int, _card_id: int, _units_valid: bool, _on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var snapshot: Dictionary = {}
	for side_key in range(2):
		var units: Array = state[side_key][S.UNITS]
		for unit_idx in range(units.size()):
			var unit: Array = units[unit_idx]
			var unit_type: int = unit[U.TYPE]
			if unit_type == CardData.UnitType.GAUNTS or unit_type == CardData.UnitType.DEVOURER_BIO_SHIPS:
				var key: int = (side_key << 16) | unit_idx
				snapshot[key] = [unit[U.HP], unit[U.ROUTED]]

	CombatSchema.get_snapshots(side)["gaunt_devourer"] = snapshot


# Tyranid Termagant Brood ability 2 (Resolve)
static func execute_resolve_termagant_brood_ability_2(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var snaps = side[S.SNAPSHOTS]
	if snaps == null or not snaps.has("gaunt_devourer"): return

	var old_snapshot: Dictionary = snaps["gaunt_devourer"]
	snaps.erase("gaunt_devourer")

	var state = side[S.PARENT_STATE]
	if state == null: return

	var target_side: Array = side if fx[Fx.TARGET] == 0 else state[1 - side_id]
	var total_casualties: int = 0

	for side_key in range(2):
		var units: Array = state[side_key][S.UNITS]
		for unit_idx in range(units.size()):
			var key: int = (side_key << 16) | unit_idx
			if not old_snapshot.has(key):
				continue

			var old_data: Array = old_snapshot[key]
			var unit: Array = units[unit_idx]
			var old_hp: int = old_data[0]
			var old_routed: bool = old_data[1]
			var cur_hp: int = unit[U.HP]
			var cur_routed: bool = unit[U.ROUTED]

			if old_hp > 0 and cur_hp <= 0:
				total_casualties += 1
			elif not old_routed and cur_routed and cur_hp > 0:
				total_casualties += 1

	if total_casualties == 0: return

	var multiplier: int = fx[Fx.VALUE] if fx.size() > Fx.VALUE and fx[Fx.VALUE] is int else 1
	var amount: int = total_casualties * multiplier
	target_side[S.NEXT_ROUND_ADD_DMG_RED] += amount

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " %s analyzed %d casualties to gain +%d Damage Reduction for the NEXT round!" % [target_side[S.NAME], total_casualties, amount], "shield_icon"])


# ==============================================================================
# T'AU EMPIRE
# ==============================================================================

# Tau Evasion (Snapshot)
static func execute_take_tau_evasion_snapshot(_fx: Array, _token_pools: Array, side: Array, _side_id: int, _card_id: int, _units_valid: bool, _on_event: Callable) -> void:
	var snapshot: Dictionary = {}
	var units: Array = side[S.UNITS]

	for unit_idx in range(units.size()):
		var unit: Array = units[unit_idx]
		var unit_type: int = unit[U.TYPE]
		if unit_type == CardData.UnitType.FIRE_WARRIORS or unit_type == CardData.UnitType.PROTECTOR_CRUISERS:
			snapshot[unit_idx] = [unit[U.HP], unit[U.ROUTED]]

	CombatSchema.get_snapshots(side)["tau_evasion"] = snapshot


# Tau Evasion (Resolve)
static func execute_resolve_tau_evasion(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var snaps = side[S.SNAPSHOTS]
	if snaps == null or not snaps.has("tau_evasion"): return

	var old_snapshot: Dictionary = snaps["tau_evasion"]
	snaps.erase("tau_evasion")

	var units: Array = side[S.UNITS]
	var faction_id: int = side[S.FACTION_ID]

	for unit_idx in old_snapshot.keys():
		if unit_idx >= units.size():
			continue

		var old_data: Array = old_snapshot[unit_idx]
		var old_hp: int = old_data[0]
		var old_routed: bool = old_data[1]
		if old_hp <= 0:
			continue

		var unit: Array = units[unit_idx]
		var cur_hp: int = unit[U.HP]
		var cur_routed: bool = unit[U.ROUTED]

		if cur_hp <= 0:
			var unit_type: int = unit[U.TYPE]
			var blueprint: Dictionary = FactionRegistry.get_unit_blueprint(faction_id, unit_type)
			if blueprint.is_empty():
				blueprint = FactionRegistry.get_unit_blueprint(FactionRegistry.FactionID.TAU_EMPIRE, unit_type)
			if not blueprint.is_empty():
				CombatUnitOps.spawn_unit_from_blueprint(side, blueprint)

			if on_event.is_valid():
				on_event.call("ability_triggered", [card_id, " %s deployed to replace lost casualties!" % unit[U.NAME], "guard_icon"])
		elif not old_routed and cur_routed:
			if side[S.CANNOT_RALLY_OR_REINFORCE]:
				if on_event.is_valid():
					on_event.call("ability_triggered", [card_id, " Evasion rally blocked for %s: Cannot rally units this round." % unit[U.NAME], "x_icon"])
			else:
				CombatUnitOps.rally_specific_unit(unit, side_id, card_id, on_event)


# Tau Supremacy unit ability (Apply)
static func execute_change_all_opponent_health_values_for_this_round(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var opp_side: Array = CombatSchema.get_opponent_side(side, side_id)
	if opp_side.is_empty(): return

	assert(fx.size() > Fx.VALUE, "Engine Error: Card %d failed to execute health mutation. The 'fx' payload array lacks an entry at index 2." % card_id)
	assert(fx[Fx.VALUE] is int, "Engine Error: Card %d failed to execute health mutation. The parameter at index 2 must be an integer value." % card_id)

	var target_hp: int = fx[Fx.VALUE]
	var snapshot: Dictionary = {}
	var units: Array = opp_side[S.UNITS]

	for unit_idx in range(units.size()):
		var unit: Array = units[unit_idx]
		var original_hp: int = unit[U.MAX_HP]
		snapshot[unit_idx] = original_hp

		var applied_hp: int = min(original_hp, target_hp)
		unit[U.MAX_HP] = applied_hp
		if unit[U.HP] > 0:
			unit[U.HP] = min(unit[U.HP], applied_hp)

	CombatSchema.get_snapshots(side)["opponent_health"] = snapshot

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " %s units' maximum health capped to a ceiling of %d for the round!" % [opp_side[S.NAME], target_hp], "skull_icon"])


# Tau Supremacy unit ability (Restore)
static func execute_restore_all_opponent_health_values_to_original(_fx: Array, _token_pools: Array, side: Array, side_id: int, _card_id: int, _units_valid: bool, _on_event: Callable) -> void:
	var snaps = side[S.SNAPSHOTS]
	if snaps == null or not snaps.has("opponent_health"): return

	var snapshot: Dictionary = snaps["opponent_health"]
	snaps.erase("opponent_health")

	var opp_side: Array = CombatSchema.get_opponent_side(side, side_id)
	if opp_side.is_empty(): return

	var units: Array = opp_side[S.UNITS]
	for unit_idx in snapshot.keys():
		if unit_idx >= units.size():
			continue
		units[unit_idx][U.MAX_HP] = snapshot[unit_idx]


# Tau Greater Good unit ability
static func execute_for_the_greater_good_unit_ability(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var requested_loss: int = fx[Fx.VALUE] if fx.size() > Fx.VALUE and fx[Fx.VALUE] is int else 3

	var shortfall: int = max(0, requested_loss - opp_side[S.MORALE])
	CombatEffectsGeneric.remove_dice_from_pool(opp_side, opp_id, requested_loss, 3, card_id, side, on_event)

	if shortfall > 0:
		var tokens_to_gain: int = shortfall * 2
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, tokens_to_gain, false, state)

		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Shortfall Conversion: Gained +%d Offence Token(s) from %d missing enemy Morale dice!" % [tokens_to_gain, shortfall], "token_icon"])
			var self_base_idx: int = side_id * 2
			on_event.call("tokens_updated", [CombatSchema.ROLE_NAMES[side_id], token_pools[self_base_idx], token_pools[self_base_idx + 1]])


# ==============================================================================
# ADEPTUS CUSTODES
# ==============================================================================

# Custodes Purge the Weak general ability
static func execute_purge_the_weak_general_ability(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_side: Array = state[1 - side_id]
	var max_cap: int = int(fx[Fx.MAX_VALUE]) if fx.size() > Fx.MAX_VALUE and int(fx[Fx.MAX_VALUE]) > 0 else 3
	var count: int = 0

	for unit in opp_side[S.UNITS]:
		if unit[U.HP] <= 0:
			continue
		if unit[U.ROUTED] or unit[U.TIER] == 0:
			count += 1

	var tokens_to_gain: int = mini(count, max_cap)
	if tokens_to_gain <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Purge the Weak skipped: Opponent has no CL0 or routed units.", "skip_icon"])
		return

	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, tokens_to_gain, false, state)

	if on_event.is_valid():
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		on_event.call("ability_triggered", [card_id, " Purge the Weak: %s gained +%d Offence Token(s)!" % [self_role, tokens_to_gain], "token_icon"])
		var self_base_idx: int = side_id * 2
		on_event.call("tokens_updated", [self_role, token_pools[self_base_idx], token_pools[self_base_idx + 1]])


# Custodes Purge the Weak unit ability (passive trigger on first enemy rout this round)
static func execute_prime_purge_the_weak_first_rout(_fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	side[S.PURGE_THE_WEAK_ACTIVE] = true
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Passive Threat: First enemy unit routed this round is destroyed unless opponent routs another unit!", "warning_icon"])


# ==============================================================================
# THOUSAND SONS
# ==============================================================================

# TS Staff of Change general ability (when attacking): swap opponent's facedown card & return it at end of round
static func execute_swap_opponent_facedown_card(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var round_index: int = state[M.ROUND_INDEX]
	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var old_card_id: int = opp_side[S.PLAY_AREA][round_index]
	if old_card_id == 0:
		return

	var opp_hand: Array = opp_side[S.HAND]
	var eligible_indices: Array[int] = []
	for i in range(opp_hand.size()):
		if opp_hand[i] != old_card_id:
			eligible_indices.append(i)

	var new_card_id: int = 0
	if not eligible_indices.is_empty():
		var pick_idx: int = eligible_indices[CombatSchema.rand_index(eligible_indices.size(), state[M.RNG])]
		new_card_id = int(opp_hand.pop_at(pick_idx))

	opp_side[S.PLAY_AREA][round_index] = new_card_id
	opp_side[S.UNIT_ABILITIES_UNLOCKED][round_index] = CombatUnitOps.check_card_unit_reqs_met(new_card_id, state[M.CARD_DB], opp_side) if new_card_id != 0 else false

	# Schedule opponent to draw their discarded combat card back at the end of this execution round
	var return_fx: Array = [
		CardData.EffectType.RETURN_CARD_TO_HAND,
		CardData.TargetType.OPPONENT,
		old_card_id,
		0,
	]
	CombatEffectsGeneric.queue_delayed_effect_until_end_of_damage_step(state, return_fx, token_pools, side, side_id, card_id, units_valid, on_event)

	if on_event.is_valid():
		var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
		if new_card_id != 0:
			on_event.call("ability_triggered", [card_id, " Staff of Change: %s discarded facedown card (#%d) and played #%d instead!" % [opp_role, old_card_id, new_card_id], "cards_played_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " Staff of Change: %s discarded facedown card (#%d) with no different card in hand!" % [opp_role, old_card_id], "cards_played_icon"])


# TS Embrace the Chaos unit ability: optional retreats included for future strategic layer, never chosen in combat-only sim
static func execute_embrace_the_chaos_unit_ability(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	const ALLOW_OPTIONAL_RETREATS: bool = false
	var state = side[S.PARENT_STATE]
	if state == null: return

	var has_log: bool = on_event.is_valid()
	var self_role: String = CombatSchema.ROLE_NAMES[side_id] if has_log else ""
	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var opp_role: String = CombatSchema.ROLE_NAMES[opp_id] if has_log else ""

	# 1. Self: Gain 1 die and retreat 1 of your units (optional strategic retreat, skipped in combat-only sim)
	if ALLOW_OPTIONAL_RETREATS:
		CombatEffectsGeneric.add_dice_to_pool(side, side_id, 1, 0, card_id, side, on_event)
		var self_retreat_target: Array = CombatUnitOps.find_lowest_tier_living_unit(side[S.UNITS], false)
		if not self_retreat_target.is_empty():
			CombatUnitOps.retreat_unit(self_retreat_target, self_role, on_event)

	# 2. Opponent: May retreat 1 unit to gain 1 die; if he does not, loses 1 die of his choice
	if ALLOW_OPTIONAL_RETREATS:
		var opp_retreat_target: Array = CombatUnitOps.find_lowest_tier_living_unit(opp_side[S.UNITS], false)
		if not opp_retreat_target.is_empty():
			CombatUnitOps.retreat_unit(opp_retreat_target, opp_role, on_event)
			CombatEffectsGeneric.add_dice_to_pool(opp_side, opp_id, 1, 0, card_id, side, on_event)
			return

	# Opponent declines retreat -> loses 1 die of his choice (prefers dropping Morale, then Defense, then Offense)
	var drop_pool: int = 0
	if opp_side[S.MORALE] > 0:
		drop_pool = CardData.DicePoolType.MORALE
	elif opp_side[S.DEFENCE] > 0:
		drop_pool = CardData.DicePoolType.DEFENSE
	elif opp_side[S.OFFENCE] > 0:
		drop_pool = CardData.DicePoolType.OFFENSE

	if drop_pool != 0:
		CombatEffectsGeneric.remove_dice_from_pool(opp_side, opp_id, 1, drop_pool, card_id, side, on_event)
	elif has_log:
		on_event.call("ability_triggered", [card_id, " Embrace the Chaos: %s declined retreat and has 0 dice to lose." % opp_role, "skip_icon"])


# TS Riddled By Dust general ability: opponent reveals a card from hand (random R1/R2, fewest icons R3),
# must play it next round, and TS gains its icons this round.
static func execute_riddled_by_dust_general_ability(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var opp_hand: Array = opp_side[S.HAND]
	if opp_hand.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Riddled By Dust skipped: Opponent has no cards in hand.", "skip_icon"])
		return

	var card_db: Dictionary = state[M.CARD_DB]
	var rng: RandomNumberGenerator = state[M.RNG]
	var round_index: int = state[M.ROUND_INDEX]
	var chosen_card_id: int = 0

	if round_index == 2:
		# Round 3: opponent picks the card in hand with the lowest total combat icons (random tiebreak)
		var min_icons: int = 9999
		var best_ids: Array[int] = []
		for cid in opp_hand:
			var cid_int: int = int(cid)
			var c_data = card_db.get(cid_int)
			var total_icons: int = (c_data[CardField.OFFENCE] + c_data[CardField.DEFENCE] + c_data[CardField.MORALE]) if c_data != null else 0
			if total_icons < min_icons:
				min_icons = total_icons
				best_ids.clear()
				best_ids.append(cid_int)
			elif total_icons == min_icons:
				best_ids.append(cid_int)
		chosen_card_id = best_ids[0] if best_ids.size() == 1 else best_ids[CombatSchema.rand_index(best_ids.size(), rng)]
	else:
		# Round 1 & Round 2: pick a random card from opponent's hand
		chosen_card_id = int(opp_hand[CombatSchema.rand_index(opp_hand.size(), rng)])
		opp_side[S.FORCED_NEXT_CARD_ID] = chosen_card_id

	var flat_card = card_db.get(chosen_card_id)
	if flat_card == null:
		return

	var c_off: int = flat_card[CardField.OFFENCE]
	var c_def: int = flat_card[CardField.DEFENCE]
	var c_mor: int = flat_card[CardField.MORALE]
	CombatUnitOps.add_extra_icons(side, c_off, c_def, c_mor)

	if on_event.is_valid():
		var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		on_event.call("ability_triggered", [card_id, " Riddled By Dust: %s revealed card #%d; %s gained +%d⚔️/+%d🛡️/+%d🎖️ icons this round!" % [opp_role, chosen_card_id, self_role, c_off, c_def, c_mor], "crystal_ball_icon"])
		CombatTelemetry.log_current_extra_icons(on_event, state[M.ATTACKER][S.EXTRA_ICONS], state[M.DEFENDER][S.EXTRA_ICONS], "riddled_by_dust")


# ==============================================================================
# SISTERS OF BATTLE
# ==============================================================================

# SoB Holy Trinity general ability: force opponent to reroll up to N Offense dice, recording rolled faces for Unit ability
static func execute_holy_trinity_general_ability(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var max_reroll: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 3
	var reroll_count: int = mini(max_reroll, opp_side[S.OFFENCE])

	var snaps: Dictionary = CombatSchema.get_snapshots(side)
	if reroll_count <= 0:
		snaps["card_rolled_dice"] = [0, 0, 0]
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Holy Trinity skipped: Opponent has 0 Offense dice to reroll.", "skip_icon"])
		return

	opp_side[S.OFFENCE] -= reroll_count
	var rng: RandomNumberGenerator = state[M.RNG]
	var added_o: int = 0
	var added_d: int = 0
	var added_m: int = 0

	for _i in range(reroll_count):
		match CombatSchema.roll_custom_die_index(rng):
			0: added_o += 1
			1: added_d += 1
			2: added_m += 1

	opp_side[S.OFFENCE] += added_o
	opp_side[S.DEFENCE] += added_d
	opp_side[S.MORALE] += added_m
	snaps["card_rolled_dice"] = [added_o, added_d, added_m]

	if on_event.is_valid():
		var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
		on_event.call("batch_dice_roll", [card_id, opp_role, false, reroll_count, "Offense", reroll_count, 0, 0, added_o, added_d, added_m])
		on_event.call("dice_updated", [opp_role, opp_side[S.OFFENCE], opp_side[S.DEFENCE], opp_side[S.MORALE]])


# SoB Holy Trinity unit ability: gain 1 Defense token for each Offense die opponent rolled during General ability
static func execute_holy_trinity_unit_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var snaps = side[S.SNAPSHOTS]
	if snaps == null or not snaps.has("card_rolled_dice"):
		return

	var rolled: Array = snaps["card_rolled_dice"]
	snaps.erase("card_rolled_dice")
	var rolled_offense: int = int(rolled[0])
	if rolled_offense <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Holy Trinity: Opponent rolled 0 Offense dice (0 Defense tokens gained).", "skip_icon"])
		return

	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, rolled_offense, false, side[S.PARENT_STATE])

	if on_event.is_valid():
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var base_idx: int = side_id * 2
		on_event.call("ability_triggered", [card_id, " Holy Trinity: Gained +%d Defense token(s) from opponent's rerolled Offense dice!" % rolled_offense, "token_icon"])
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


# SoB Sanctified Charge general ability: twice, gain 1 die if under cap, else reroll 1 random die; tracks rolled faces
static func execute_sanctified_charge_general_ability(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var iterations: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 2
	var rng: RandomNumberGenerator = state[M.RNG]
	var rolled_o: int = 0
	var rolled_d: int = 0
	var rolled_m: int = 0
	var gained_count: int = 0
	var rerolled_count: int = 0

	for _step in range(iterations):
		if CombatUnitOps.get_dice_headroom(side) > 0:
			gained_count += 1
			match CombatSchema.roll_custom_die_index(rng):
				0:
					side[S.OFFENCE] += 1
					rolled_o += 1
				1:
					side[S.DEFENCE] += 1
					rolled_d += 1
				2:
					side[S.MORALE] += 1
					rolled_m += 1
		else:
			var cur_o: int = side[S.OFFENCE]
			var cur_d: int = side[S.DEFENCE]
			var total_avail: int = cur_o + cur_d + side[S.MORALE]
			if total_avail <= 0:
				continue
			var pick: int = CombatSchema.rand_index(total_avail, rng)
			if pick < cur_o:
				side[S.OFFENCE] -= 1
			elif pick < cur_o + cur_d:
				side[S.DEFENCE] -= 1
			else:
				side[S.MORALE] -= 1
			rerolled_count += 1
			match CombatSchema.roll_custom_die_index(rng):
				0:
					side[S.OFFENCE] += 1
					rolled_o += 1
				1:
					side[S.DEFENCE] += 1
					rolled_d += 1
				2:
					side[S.MORALE] += 1
					rolled_m += 1

	var snaps: Dictionary = CombatSchema.get_snapshots(side)
	snaps["card_rolled_dice"] = [rolled_o, rolled_d, rolled_m]

	if on_event.is_valid():
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		on_event.call("ability_triggered", [card_id, " Sanctified Charge: Gained %d / Rerolled %d -> rolled %d⚔️ %d🛡️ %d🎖️!" % [gained_count, rerolled_count, rolled_o, rolled_d, rolled_m], "dice_icon"])
		on_event.call("dice_updated", [self_role, side[S.OFFENCE], side[S.DEFENCE], side[S.MORALE]])
		CombatTelemetry.log_current_dice_pools(on_event, state[M.ATTACKER], state[M.DEFENDER], "Sanctified Charge")


# SoB Sanctified Charge unit ability: +1 Offense token per Offense rolled, +1 Defense token per Defense rolled, +1 die per Morale rolled
static func execute_sanctified_charge_unit_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var snaps = side[S.SNAPSHOTS]
	if snaps == null or not snaps.has("card_rolled_dice"):
		return

	var rolled: Array = snaps["card_rolled_dice"]
	snaps.erase("card_rolled_dice")
	var rolled_o: int = int(rolled[0])
	var rolled_d: int = int(rolled[1])
	var rolled_m: int = int(rolled[2])

	var state = side[S.PARENT_STATE]
	if rolled_o > 0:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, rolled_o, false, state)
	if rolled_d > 0:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, rolled_d, false, state)

	if on_event.is_valid() and (rolled_o > 0 or rolled_d > 0):
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var base_idx: int = side_id * 2
		on_event.call("ability_triggered", [card_id, " Sanctified Charge Unit: Awarded +%d Offense / +%d Defense token(s)!" % [rolled_o, rolled_d], "token_icon"])
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])

	if rolled_m > 0:
		CombatEffectsGeneric.add_dice_to_pool(side, side_id, rolled_m, 0, card_id, side, on_event)


# SoB Martyr's Immolation general ability: opponent always spends 1 die (Morale first, else random) -> Sisters gains 1 [M]; else Sisters gains 3 (S)
static func execute_martyrs_immolation_general_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var opp_spendable_dice: int = CombatEffectsGeneric.get_spendable_dice_count(opp_side)

	if opp_spendable_dice >= 1:
		CombatEffectsGeneric.spend_any_dice(opp_side, opp_id, 1, card_id, side, on_event, true)
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Martyr's Immolation: %s spent 1 die to deny 3 Defense tokens! %s gains 1 Morale die." % [CombatSchema.ROLE_NAMES[opp_id], CombatSchema.ROLE_NAMES[side_id]], "dice_icon"])
		CombatEffectsGeneric.add_dice_to_pool(side, side_id, 1, CardData.DicePoolType.MORALE, card_id, side, on_event)
	else:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, 3, false, state)
		if on_event.is_valid():
			var self_role: String = CombatSchema.ROLE_NAMES[side_id]
			var base_idx: int = side_id * 2
			on_event.call("ability_triggered", [card_id, " Martyr's Immolation: %s had 0 dice to spend! %s gained +3 Defense tokens." % [CombatSchema.ROLE_NAMES[opp_id], self_role], "token_icon"])
			on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


# SoB Martyr's Immolation unit ability: pick higher tier (Exorcist/Battleship -> +2 O), else Battle Sister/Light Cruiser (spend 1 D -> +2 O); plus retain 1 O token per unit destroyed this round
static func execute_martyrs_immolation_unit_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var has_high_tier: bool = CombatUnitOps.has_active_unit_type(side, [CardData.UnitType.EXORCIST_TANKS, CardData.UnitType.APOCALYPSE_CLASS_BATTLESHIPS])
	var has_low_tier: bool = CombatUnitOps.has_active_unit_type(side, [CardData.UnitType.BATTLE_SISTERS, CardData.UnitType.SOB_ENDURANCE_LIGHT_CRUISERS])

	if has_high_tier:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, 2, false, state)
		if on_event.is_valid():
			var self_role: String = CombatSchema.ROLE_NAMES[side_id]
			var base_idx: int = side_id * 2
			on_event.call("ability_triggered", [card_id, " Martyr's Immolation (Exorcist/Battleship): %s gained +2 Offense tokens!" % self_role, "token_icon"])
			on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])
	elif has_low_tier:
		if side[S.DEFENCE] >= 1:
			CombatEffectsGeneric.remove_dice_from_pool(side, side_id, 1, CardData.DicePoolType.DEFENSE, card_id, side, on_event)
			CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, 2, false, state)
			if on_event.is_valid():
				var self_role: String = CombatSchema.ROLE_NAMES[side_id]
				var base_idx: int = side_id * 2
				on_event.call("ability_triggered", [card_id, " Martyr's Immolation (Battle Sister/Light Cruiser): Spent 1 Defense die to gain +2 Offense tokens!", "token_icon"])
				on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])
		elif on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Martyr's Immolation (Battle Sister/Light Cruiser): No Defense die to spend.", "skip_icon"])

	# Passive retention: carry over up to 1 Offense token per unit destroyed on either side this round
	side[S.KEEP_OFF_TOKENS_ON_DESTROY_CARD] = card_id


# SoB Armoured in Faith unit ability: pick higher tier (Exorcist/Battleship: if more [M] than opponent and opponent has unrouted routable unit -> opponent routs 1), else Battle Sister/Light Cruiser (rally 1)
static func execute_armoured_in_faith_unit_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var has_high_tier: bool = CombatUnitOps.has_active_unit_type(side, [CardData.UnitType.EXORCIST_TANKS, CardData.UnitType.APOCALYPSE_CLASS_BATTLESHIPS])
	var has_low_tier: bool = CombatUnitOps.has_active_unit_type(side, [CardData.UnitType.BATTLE_SISTERS, CardData.UnitType.SOB_ENDURANCE_LIGHT_CRUISERS])

	var opp_routable: Array = CombatUnitOps.find_lowest_tier_routable_unit(opp_side) if has_high_tier else []
	if has_high_tier and side[S.MORALE] > opp_side[S.MORALE] and not opp_routable.is_empty():
		opp_routable[U.ROUTED] = true
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Armoured in Faith (Exorcist/Battleship): Higher Morale! %s forced to rout %s." % [CombatSchema.ROLE_NAMES[opp_id], opp_routable[U.NAME]], "routed_icon"])
			on_event.call("unit_routed", [CombatSchema.ROLE_NAMES[opp_id], opp_routable[U.NAME], 0])
			CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
		CombatEffectsGeneric.check_spend_dice_to_destroy_routed(opp_side, opp_id, opp_routable, state, on_event)
	elif has_low_tier:
		CombatEffectsGeneric.execute_rally([CardData.EffectType.RALLY, 0, 1], token_pools, side, side_id, card_id, units_valid, on_event)
	elif on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Armoured in Faith skipped: Higher Morale or routable enemy unit condition not met.", "skip_icon"])


# ==============================================================================
# ADEPTUS MECHANICUS
# ==============================================================================

# AdMech Tech-Priest Engineer general ability: always rally 1 if possible, else gain 1 Offense + 1 Defense token
static func execute_tech_priest_engineer_general_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	if not side[S.CANNOT_RALLY_OR_REINFORCE] and CombatUnitOps.has_any_routed_units(side):
		CombatEffectsGeneric.execute_rally([CardData.EffectType.RALLY, 0, 1], token_pools, side, side_id, card_id, units_valid, on_event)
		return

	var state = side[S.PARENT_STATE]
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, 1, false, state)
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, 1, false, state)

	if on_event.is_valid():
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var base_idx: int = side_id * 2
		on_event.call("ability_triggered", [card_id, " Tech-Priest Engineer: %s gained +1 Offense and +1 Defense token!" % self_role, "token_icon"])
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


# AdMech Sicarian Ruststalkers unit ability: if any unrouted CL1+ unit exists, gain Offense tokens equal to highest unrouted CL; else gain 1 Morale die
static func execute_sicarian_ruststalkers_unit_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var max_tier: int = 0
	var best_unit_name: String = ""

	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and not unit[U.ROUTED] and unit[U.TIER] > max_tier:
			max_tier = unit[U.TIER]
			best_unit_name = unit[U.NAME]

	if max_tier >= 1:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, max_tier, false, side[S.PARENT_STATE])
		if on_event.is_valid():
			var self_role: String = CombatSchema.ROLE_NAMES[side_id]
			var base_idx: int = side_id * 2
			on_event.call("ability_triggered", [card_id, " Sicarian Ruststalkers: Chose unrouted %s (CL %d) -> gained +%d Offense token(s)!" % [best_unit_name, max_tier, max_tier], "token_icon"])
			on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])
	else:
		CombatEffectsGeneric.add_dice_to_pool(side, side_id, 1, CardData.DicePoolType.MORALE, card_id, side, on_event)


# AdMech Siphoned Vigour general ability 1: prioritize rally 1 (assuming forge token available), else convert 1 die to Morale
static func execute_siphoned_vigour_rally_or_convert_morale(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	if not side[S.CANNOT_RALLY_OR_REINFORCE] and CombatUnitOps.has_any_routed_units(side):
		CombatEffectsGeneric.execute_rally([CardData.EffectType.RALLY, 0, 1], token_pools, side, side_id, card_id, units_valid, on_event)
		return

	CombatEffectsGeneric.convert_dice_in_pool(side, side_id, 1, CardData.DicePoolType.MORALE, card_id, side, on_event, CardData.DicePoolType.RANDOM)


# ==============================================================================
# DARK ELDAR
# ==============================================================================

# DE Prey on the Weak general ability: spend 1 die (Morale first, else random) to rally 1 if routed units exist & rally allowed; else gain 1 Offense die
static func execute_prey_on_the_weak_general_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var spendable_dice: int = CombatEffectsGeneric.get_spendable_dice_count(side)
	if not side[S.CANNOT_RALLY_OR_REINFORCE] and CombatUnitOps.has_any_routed_units(side) and spendable_dice >= 1:
		CombatEffectsGeneric.spend_any_dice(side, side_id, 1, card_id, side, on_event, true)
		CombatEffectsGeneric.execute_rally([CardData.EffectType.RALLY, 0, 1], token_pools, side, side_id, card_id, units_valid, on_event)
		return

	CombatEffectsGeneric.add_dice_to_pool(side, side_id, 1, CardData.DicePoolType.OFFENSE, card_id, side, on_event)


# DE Winged Strike general ability: draw 1 combat card unless it's round 3 AND unit prereqs are not met (or deck is empty), else gain 1 Offense token
static func execute_winged_strike_general_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var round_index: int = state[M.ROUND_INDEX]
	var should_draw: bool = (round_index < 2 or units_valid) and not side[S.DECK].is_empty()

	if should_draw:
		CombatUnitOps.draw_cards_from_combat_deck(side, 1)
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Winged Strike: %s drew 1 combat card into hand." % CombatSchema.ROLE_NAMES[side_id], "cards_played_icon"])
	else:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, 1, false, state)
		if on_event.is_valid():
			var self_role: String = CombatSchema.ROLE_NAMES[side_id]
			var base_idx: int = side_id * 2
			on_event.call("ability_triggered", [card_id, " Winged Strike: %s gained +1 Offense token." % self_role, "token_icon"])
			on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


# DE Ecstatic Carnage unit ability: spend 1 die (Morale first, else random) -> 50/50 between (1 O die + 1 D token) or (1 D die + 1 O token)
static func execute_ecstatic_carnage_unit_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var spendable_dice: int = CombatEffectsGeneric.get_spendable_dice_count(side)
	if spendable_dice < 1:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Ecstatic Carnage skipped: No spendable dice.", "skip_icon"])
		return

	CombatEffectsGeneric.spend_any_dice(side, side_id, 1, card_id, side, on_event, true)

	var pick_off_die: bool = (CombatSchema.rand_index(2, state[M.RNG]) == 0)
	if pick_off_die:
		CombatEffectsGeneric.add_dice_to_pool(side, side_id, 1, CardData.DicePoolType.OFFENSE, card_id, side, on_event)
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, 1, false, state)
	else:
		CombatEffectsGeneric.add_dice_to_pool(side, side_id, 1, CardData.DicePoolType.DEFENSE, card_id, side, on_event)
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, 1, false, state)

	if on_event.is_valid():
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var base_idx: int = side_id * 2
		var desc: String = "1 Offense die + 1 Defense token" if pick_off_die else "1 Defense die + 1 Offense token"
		on_event.call("ability_triggered", [card_id, " Ecstatic Carnage: Spent 1 die -> gained %s!" % desc, "dice_icon"])
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


# DE Harrowing Embrace unit ability: if fewer [M] than opponent -> opponent loses 1 [M]; else gain 2 (B) and 1 (S)
static func execute_harrowing_embrace_unit_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]

	if side[S.MORALE] < opp_side[S.MORALE]:
		CombatEffectsGeneric.remove_dice_from_pool(opp_side, opp_id, 1, CardData.DicePoolType.MORALE, card_id, side, on_event)
	else:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, 2, false, state)
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, 1, false, state)
		if on_event.is_valid():
			var self_role: String = CombatSchema.ROLE_NAMES[side_id]
			var base_idx: int = side_id * 2
			on_event.call("ability_triggered", [card_id, " Harrowing Embrace: %s gained +2 Offense and +1 Defense tokens!" % self_role, "token_icon"])
			on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


# DE Malicious Frenzy general ability: always spend 1 die (Morale first) for +2 O and +2 D tokens; else 50/50 +2 O or +2 D
static func execute_malicious_frenzy_general_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var self_role: String = CombatSchema.ROLE_NAMES[side_id]
	var base_idx: int = side_id * 2

	if CombatEffectsGeneric.get_spendable_dice_count(side) >= 1:
		CombatEffectsGeneric.spend_any_dice(side, side_id, 1, card_id, side, on_event, true)
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, 2, false, state)
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, 2, false, state)
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Malicious Frenzy: %s spent 1 die -> gained +2 Offense and +2 Defense tokens!" % self_role, "token_icon"])
			on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])
		return

	var pick_off: bool
	if side[S.CANNOT_GAIN_DEF_TOKENS]:
		pick_off = true
	elif side[S.CANNOT_GAIN_OFF_TOKENS]:
		pick_off = false
	else:
		pick_off = (CombatSchema.rand_index(2, state[M.RNG]) == 0)

	var tok_type: int = CardData.CombatTokenType.OFFENSE if pick_off else CardData.CombatTokenType.DEFENSE
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, tok_type, 2, false, state)
	if on_event.is_valid():
		var label: String = "Offense" if pick_off else "Defense"
		on_event.call("ability_triggered", [card_id, " Malicious Frenzy: %s had 0 spendable dice -> gained +2 %s tokens." % [self_role, label], "token_icon"])
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


# ==============================================================================
# INQUISITION
# ==============================================================================

# Inquisition Sanctioned Psyker general ability: opponent always spends 1 [B] -> +1 (B) if they have [S] to protect; else loses 1 [S]
static func execute_sanctioned_psyker_general_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]

	if opp_side[S.DEFENCE] <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Sanctioned Psyker: %s has 0 Defense dice to lose; declined spending Offense die." % CombatSchema.ROLE_NAMES[opp_id], "skip_icon"])
		return

	if opp_side[S.OFFENCE] >= 1:
		CombatEffectsGeneric.remove_dice_from_pool(opp_side, opp_id, 1, CardData.DicePoolType.OFFENSE, card_id, side, on_event)
		CombatUnitOps.gain_or_lose_tokens(token_pools, opp_id, CardData.CombatTokenType.OFFENSE, 1, false, state)
		if on_event.is_valid():
			var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
			var opp_base: int = opp_id * 2
			on_event.call("ability_triggered", [card_id, " Sanctioned Psyker: %s spent 1 Offense die for +1 Offense token to protect Defense dice." % opp_role, "dice_icon"])
			on_event.call("tokens_updated", [opp_role, token_pools[opp_base], token_pools[opp_base + 1]])
	else:
		CombatEffectsGeneric.remove_dice_from_pool(opp_side, opp_id, 1, CardData.DicePoolType.DEFENSE, card_id, side, on_event)


# Inquisition Sanctioned Psyker unit ability: opponent rerolls 2 random dice; +1 (B) & +1 (S) per [B] rolled, +1 (S) per [S] rolled
static func execute_sanctioned_psyker_unit_ability(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var max_reroll: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 2
	var total_opp_dice: int = opp_side[S.OFFENCE] + opp_side[S.DEFENCE] + opp_side[S.MORALE]
	var reroll_count: int = mini(max_reroll, total_opp_dice)

	if reroll_count <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Sanctioned Psyker skipped: Opponent has 0 dice to reroll.", "skip_icon"])
		return

	var rng: RandomNumberGenerator = state[M.RNG]
	var rem_o: int = 0
	var rem_d: int = 0
	var rem_m: int = 0
	var added_o: int = 0
	var added_d: int = 0
	var added_m: int = 0

	for _i in range(reroll_count):
		var cur_o: int = opp_side[S.OFFENCE]
		var cur_d: int = opp_side[S.DEFENCE]
		var cur_m: int = opp_side[S.MORALE]
		var pick: int = CombatSchema.rand_index(cur_o + cur_d + cur_m, rng)
		if pick < cur_o:
			opp_side[S.OFFENCE] -= 1
			rem_o += 1
		elif pick < cur_o + cur_d:
			opp_side[S.DEFENCE] -= 1
			rem_d += 1
		else:
			opp_side[S.MORALE] -= 1
			rem_m += 1

	for _j in range(reroll_count):
		match CombatSchema.roll_custom_die_index(rng):
			0: added_o += 1
			1: added_d += 1
			2: added_m += 1

	opp_side[S.OFFENCE] += added_o
	opp_side[S.DEFENCE] += added_d
	opp_side[S.MORALE] += added_m

	if on_event.is_valid():
		var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
		on_event.call("batch_dice_roll", [card_id, opp_role, false, reroll_count, "Random", rem_o, rem_d, rem_m, added_o, added_d, added_m])
		on_event.call("dice_updated", [opp_role, opp_side[S.OFFENCE], opp_side[S.DEFENCE], opp_side[S.MORALE]])

	var off_gain: int = added_o
	var def_gain: int = added_o + added_d
	if off_gain > 0:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, off_gain, false, state)
	if def_gain > 0:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, def_gain, false, state)

	if on_event.is_valid() and (off_gain > 0 or def_gain > 0):
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var base_idx: int = side_id * 2
		on_event.call("ability_triggered", [card_id, " Sanctioned Psyker: Opponent rolled %d⚔️/%d🛡️ -> %s gained +%d Offense / +%d Defense tokens!" % [added_o, added_d, self_role, off_gain, def_gain], "token_icon"])
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


# Inquisition Unflinching Crusaders unit ability: prioritize opponent losing 2 (B) tokens; if 0 (B) tokens, opponent loses 1 [S] die
static func execute_unflinching_crusaders_unit_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var opp_off_tokens: int = CombatUnitOps.get_token_amount(token_pools, opp_id, CardData.CombatTokenType.OFFENSE)

	if opp_off_tokens > 0:
		var removed: int = mini(2, opp_off_tokens)
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, -2, true, state)
		if on_event.is_valid():
			var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
			var opp_base: int = opp_id * 2
			on_event.call("ability_triggered", [card_id, " Unflinching Crusaders: %s lost %d Offense token(s)!" % [opp_role, removed], "token_icon"])
			on_event.call("tokens_updated", [opp_role, token_pools[opp_base], token_pools[opp_base + 1]])
	else:
		CombatEffectsGeneric.remove_dice_from_pool(opp_side, opp_id, 1, CardData.DicePoolType.DEFENSE, card_id, side, on_event)


# Inquisition Deep Strike general ability: convert up to 3 non-Offense dice into Offense (Morale first, then Defense); if all dice are Offense (or 0), gain 1 (B)
static func execute_deep_strike_general_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var non_off: int = side[S.DEFENCE] + side[S.MORALE]
	if non_off > 0:
		var conv_m: int = mini(3, side[S.MORALE])
		var conv_d: int = mini(3 - conv_m, side[S.DEFENCE])
		if conv_m > 0:
			CombatEffectsGeneric.convert_dice_in_pool(side, side_id, conv_m, CardData.DicePoolType.OFFENSE, card_id, side, on_event, CardData.DicePoolType.MORALE)
		if conv_d > 0:
			CombatEffectsGeneric.convert_dice_in_pool(side, side_id, conv_d, CardData.DicePoolType.OFFENSE, card_id, side, on_event, CardData.DicePoolType.DEFENSE)
	else:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, 1, false, side[S.PARENT_STATE])
		if on_event.is_valid():
			var self_role: String = CombatSchema.ROLE_NAMES[side_id]
			var base_idx: int = side_id * 2
			on_event.call("ability_triggered", [card_id, " Deep Strike: No non-Offense dice to convert -> %s gained +1 Offense token." % self_role, "token_icon"])
			on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])
