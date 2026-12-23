extends Object
class_name CombatEffectsFaction

const Side = CombatSchema.Side
const Stat = CombatSchema.Stat
const U = CombatSchema.U
const Fx = CombatSchema.Fx
const TokenSlot = CombatSchema.TokenSlot
const IconSlot = CombatSchema.IconSlot


# ==============================================================================
# SPACE MARINES
# ==============================================================================

# SM Show No Fear general ability
static func execute_prevent_routing_this_round(fx: Array, _token_pools: Array, side: Dictionary, _role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var target_type: int = int(fx[Fx.TARGET])
	var max_tier: int = int(fx[Fx.VALUE]) if fx.size() > Fx.VALUE and int(fx[Fx.VALUE]) > 0 else 99
	var is_restricted := (max_tier < 99)

	if target_type == CardData.TargetType.BOTH:
		var parent_state: Dictionary = side.get("parent_state", {})
		if not parent_state.is_empty():
			for side_key in parent_state.keys():
				if parent_state[side_key] is Dictionary:
					parent_state[side_key]["cannot_rout_max_tier"] = max_tier

		if on_event.is_valid():
			var msg := " Global Status: Iron discipline prevents units of Tier %d or lower from routing globally!" % max_tier if is_restricted else " Global Status: A battlefield-wide effect prevents ANY unit from routing this round!"
			on_event.call("ability_triggered", [card_id, msg, "global_effect_icon"])
	else:
		side["cannot_rout_max_tier"] = max_tier
		if on_event.is_valid():
			var msg := " Status Activated: Friendly units of Tier %d or lower cannot be routed this round." % max_tier if is_restricted else " Status Activated: Friendly units cannot be routed this round."
			on_event.call("ability_triggered", [card_id, msg, "shield_icon"])


# SM Armoured Advance unit ability
static func execute_additional_assess_damage_step_this_round(_fx: Array, _token_pools: Array, side: Dictionary, _role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty(): return

	var current_extras: int = parent_state.get("extra_damage_steps_this_round", 0)
	parent_state["extra_damage_steps_this_round"] = current_extras + 1

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Armoured Advance! An additional Assess Damage step has been scheduled for this round.", "sword_icon"])


# SM Emperor's Glory unit ability (Round 3 only)
static func execute_convert_safe_dice_to_morale(_fx: Array, token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state: Dictionary = side.get("parent_state", {})
	var card_db: Dictionary = parent_state.get("card_db", {})
	if parent_state.is_empty() or card_db.is_empty(): return

	var round_idx: int = parent_state.get("current_round_index", 0)
	if round_idx != 2:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Conversion skipped: Strategic reallocation is restricted to Round 3.", "skip_icon"])
		return

	var is_attacker := (role == "Attacker")
	var enemy_data: Dictionary = parent_state[Side.DEFENDER if is_attacker else Side.ATTACKER]
	var enemy_role := CombatSchema.get_opponent_role(role)

	var our_card_icons: Array = CombatUnitOps.get_live_card_icons(side, card_db, round_idx)
	var our_ex: Array = side.get("extra_icons", [0, 0, 0])
	var our_def_token_idx := CombatUnitOps.get_token_index(role, CardData.DicePoolType.DEFENSE, false)
	var total_defence: int = side[Stat.DEFENCE] + our_card_icons[IconSlot.DEFENCE] + token_pools[our_def_token_idx] + our_ex[IconSlot.DEFENCE]

	var enemy_card_icons := [0, 0, 0]
	if is_attacker:
		if round_idx > 0:
			enemy_card_icons = CombatUnitOps.get_live_card_icons(enemy_data, card_db, round_idx - 1)
	else:
		enemy_card_icons = CombatUnitOps.get_live_card_icons(enemy_data, card_db, round_idx)

	var enemy_ex: Array = enemy_data.get("extra_icons", [0, 0, 0])
	var enemy_atk_token_idx := CombatUnitOps.get_token_index(enemy_role, CardData.DicePoolType.OFFENSE, false)
	var enemy_total_offence: int = enemy_data[Stat.OFFENCE] + enemy_card_icons[IconSlot.OFFENCE] + token_pools[enemy_atk_token_idx] + enemy_ex[IconSlot.OFFENCE]

	var safe_defence_to_spend := 0
	if total_defence > enemy_total_offence:
		var defensive_surplus := total_defence - enemy_total_offence
		safe_defence_to_spend = min(side[Stat.DEFENCE], defensive_surplus)

	var offence_to_spend: int = side[Stat.OFFENCE]
	var total_converted_yield := safe_defence_to_spend + offence_to_spend

	if total_converted_yield <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Conversion skipped: No surplus dice available to safely swap.", "skip_icon"])
		return

	side[Stat.OFFENCE] -= offence_to_spend
	side[Stat.DEFENCE] -= safe_defence_to_spend
	side[Stat.MORALE] += total_converted_yield

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Strategic Reallocation: Converted %d safe dice into +%d Morale dice!" % [total_converted_yield, total_converted_yield], "dice_icon"])


# ==============================================================================
# CHAOS SPACE MARINES
# ==============================================================================

# CSM Chaos United
@warning_ignore("unused_parameter")
static func execute_chaos_united_unit_ability(fx: Array, token_pools: Array, side: Dictionary, role_label: String, active_card_id: int, has_valid_units: bool, on_event: Callable) -> void:
	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty(): return

	var tier_0_count := CombatUnitOps.get_specific_unit_amount_in_this_combat(side, CardData.UnitType.CULTISTS)
	var spawned_tier := mini(tier_0_count, 3)
	var target_unit_type: int = CardData.UnitType.CULTISTS

	match spawned_tier:
		0: target_unit_type = CardData.UnitType.CULTISTS
		1: target_unit_type = CardData.UnitType.CHAOS_SPACE_MARINES
		2: target_unit_type = CardData.UnitType.HELBRUTES
		3: target_unit_type = CardData.UnitType.CHAOS_REAVER_TITANS

	var faction_id: int = side.get("faction_id", 0)
	var blueprint: Dictionary = FactionRegistry.get_unit_blueprint(faction_id, target_unit_type)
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
		CombatTelemetry.log_current_army_statuses(parent_state, on_event, "damage_step")


# CSM Death and Despair
@warning_ignore("unused_parameter")
static func execute_death_and_despair_general_ability_2(fx: Array, token_pools: Array, side: Dictionary, role_label: String, active_card_id: int, has_valid_units: bool, on_event: Callable) -> void:
	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty(): return

	var opp_side_key: int = Side.DEFENDER if role_label.to_lower() == "attacker" else Side.ATTACKER
	var opp_side: Dictionary = parent_state.get(opp_side_key, {})
	if opp_side.is_empty(): return

	var morale_dice_available := CombatUnitOps.count_stat_dice_amount(side, Stat.MORALE)
	var opp_tier_0_count := CombatUnitOps.count_tier_0_units(opp_side)
	var dice_to_spend := mini(morale_dice_available, opp_tier_0_count)

	if dice_to_spend <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [active_card_id, " Death and Despair skipped: Prerequisites not met.", "x_icon"])
		return

	CombatEffectsGeneric.remove_dice_from_pool(side, role_label, dice_to_spend, 3, active_card_id, side, on_event)

	var destroyed_count := 0
	for unit in opp_side.get("units", []):
		if destroyed_count >= dice_to_spend:
			break
		if unit[U.TIER] == 0 and unit[U.HP] > 0:
			unit[U.HP] = 0
			destroyed_count += 1

	if on_event.is_valid():
		on_event.call("ability_triggered", [active_card_id, " Death and Despair: Spent %d Morale dice to destroy %d opponent Tier 0 unit(s)." % [dice_to_spend, destroyed_count], "skull_icon"])
		CombatTelemetry.log_current_army_statuses(parent_state, on_event, "damage_step")


# CSM Chaos Victorious
static func execute_rout_all_command_level_0_units(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty(): return

	var target_type: int = fx[Fx.TARGET] if fx.size() > Fx.TARGET else 1 # 0 = SELF, 1 = OPPONENT, 2 = BOTH
	var is_atk := (role.to_lower() == "attacker")
	var self_side_enum: int = Side.ATTACKER if is_atk else Side.DEFENDER
	var opp_side_enum: int = Side.DEFENDER if is_atk else Side.ATTACKER

	var execution_queue: Array[Dictionary] = []
	if target_type == 0 or target_type == 2:
		execution_queue.append({
			"side": parent_state.get(self_side_enum, side),
			"role_label": "Attacker" if is_atk else "Defender"
		})
	if target_type == 1 or target_type == 2:
		execution_queue.append({
			"side": parent_state.get(opp_side_enum, {}),
			"role_label": "Defender" if is_atk else "Attacker"
		})

	var total_routed_overall := 0
	for target in execution_queue:
		var target_side: Dictionary = target["side"]
		var target_role: String = target["role_label"]
		if target_side.is_empty(): continue

		var side_routed_count := 0
		for unit in target_side.get("units", []):
			if unit[U.TIER] == 0 and unit[U.HP] > 0 and not unit[U.ROUTED]:
				unit[U.ROUTED] = true
				side_routed_count += 1
				total_routed_overall += 1
				if on_event.is_valid():
					on_event.call("unit_routed", [target_role, unit[U.NAME], 0])

		if side_routed_count > 0 and on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Forced routing resolved on %s's Command Level 0 units (Count: %d)." % [target_role, side_routed_count], "rout_icon"])

	if total_routed_overall > 0:
		CombatTelemetry.log_current_army_statuses(parent_state, on_event, "damage_step")
	else:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Routing skipped: No unrouted Command Level 0 units found on specified targets.", "skip_icon"])


# ==============================================================================
# ORKS
# ==============================================================================

## Weirdboyz passive aura: checked immediately after Attacker finishes instant ability.
static func check_weirdboyz_after_attacker_resolves(state: Dictionary, round_index: int, token_pools: Array, pre_o: int, pre_d: int, on_event: Callable) -> void:
	var def_play_area: Array = state[Side.DEFENDER].get("play_area", [])
	var def_leech_active_from_past := false

	for i in range(round_index):
		if i < def_play_area.size() and def_play_area[i] == 3010:
			if state[Side.DEFENDER]["unit_abilities_unlocked"][i]:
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
static func check_weirdboyz_after_defender_resolves(state: Dictionary, round_index: int, token_pools: Array, pre_o: int, pre_d: int, on_event: Callable) -> void:
	var atk_play_area: Array = state[Side.ATTACKER].get("play_area", [])
	var atk_leech_active := false

	for i in range(round_index + 1):
		if i < atk_play_area.size() and atk_play_area[i] == 3010:
			if state[Side.ATTACKER]["unit_abilities_unlocked"][i]:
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
static func execute_destroy_or_spend_dice_based_on_tier(_fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty(): return

	var opp_role := CombatSchema.get_opponent_role(role)
	var opp_side := CombatSchema.get_opponent_side(side, role)

	var target_unit := CombatUnitOps.find_highest_tier_unrouted_unit(opp_side["units"])
	if target_unit.is_empty():
		target_unit = CombatUnitOps.find_highest_tier_routed_unit(opp_side["units"])

	if target_unit.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Smasher Gargant: Opponent has no eligible units left on the field.", "skip_icon"])
		return

	var tier_level: int = target_unit[U.TIER]
	var tax_cost: int = max(1, tier_level)
	var total_available_dice: int = opp_side[Stat.OFFENCE] + opp_side[Stat.DEFENCE] + opp_side[Stat.MORALE]

	if total_available_dice >= tax_cost:
		var remaining := tax_cost
		for stat in [Stat.MORALE, Stat.DEFENCE, Stat.OFFENCE]:
			if opp_side[stat] >= remaining:
				opp_side[stat] -= remaining
				remaining = 0
				break
			else:
				remaining -= opp_side[stat]
				opp_side[stat] = 0

		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " %s spent %d dice to save '%s' from obliteration." % [opp_role, tax_cost, target_unit[U.NAME]], "saved_from_destruction"])
			on_event.call("dice_updated", [opp_role, opp_side[Stat.OFFENCE], opp_side[Stat.DEFENCE], opp_side[Stat.MORALE]])
	else:
		target_unit[U.HP] = 0
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " %s could not pay %d dice! '%s' was destroyed." % [opp_role, tax_cost, target_unit[U.NAME]], "skull_icon"])
		CombatTelemetry.log_current_army_statuses(parent_state, on_event, "damage_step")


# ==============================================================================
# ELDAR
# ==============================================================================

# Eldar Fire Dragon's Vengeance general ability
static func execute_prevent_opponent_gaining_defense_tokens_this_round(_fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var opp_side := CombatSchema.get_opponent_side(side, role)
	if opp_side.is_empty(): return

	opp_side["cannot_gain_defense_tokens"] = true

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Suppression active: %s cannot gain Defence tokens this round." % CombatSchema.get_opponent_role(role), "crystal_ball_icon"])


# Eldar Spiritseer Guidance
@warning_ignore("unused_parameter")
static func execute_all_units_gain_damage_immunity_this_round(fx: Array, token_pools: Array, side: Dictionary, role: String, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty(): return

	parent_state["all_units_damage_immune"] = true

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " All units on both sides gain total damage immunity!", "shield_icon"])


# ==============================================================================
# IMPERIAL GUARD
# ==============================================================================

# IG Mechanised Combat Group
static func execute_opponent_loses_tokens_per_specific_unit_pair(fx: Array, token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var multiplier: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 3
	var max_cap: int = int(fx[Fx.MAX_VALUE]) if fx.size() > Fx.MAX_VALUE else -1
	var allowed_unit_types: Array = fx[Fx.GAIN_PER_UNIT_TYPE] if fx.size() > Fx.GAIN_PER_UNIT_TYPE and fx[Fx.GAIN_PER_UNIT_TYPE] is Array else []

	var opp_role := CombatSchema.get_opponent_role(role)
	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty(): return

	var pairs := 0
	if allowed_unit_types.size() >= 2:
		var count_a := CombatUnitOps.get_specific_unit_amount_in_this_combat(side, int(allowed_unit_types[0]))
		var count_b := CombatUnitOps.get_specific_unit_amount_in_this_combat(side, int(allowed_unit_types[1]))
		pairs = min(count_a, count_b)

	if pairs <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Scaling failed: No matching unit pairs found.", "x_icon"])
		return

	if not CombatUnitOps.has_tokens(token_pools, opp_role):
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " opponent has no tokens to remove", "x_icon"])
		return

	var opp_base_idx: int = TokenSlot.ATK_OFF if opp_role == "Attacker" else TokenSlot.DEF_OFF
	var current_opp_offense: int = int(token_pools[opp_base_idx])

	var chosen_token_type: int
	var pool_label: String
	if current_opp_offense > 0:
		chosen_token_type = CardData.CombatTokenType.OFFENSE
		pool_label = "Offence"
	else:
		chosen_token_type = CardData.CombatTokenType.DEFENSE
		pool_label = "Defence"

	var tokens_to_lose := pairs * multiplier
	if max_cap > 0 and tokens_to_lose > max_cap:
		tokens_to_lose = max_cap

	CombatUnitOps.gain_or_lose_tokens(token_pools, role, chosen_token_type, -tokens_to_lose, true, parent_state)

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Synergy: Found %d pairs. Opponent lost -%d %s tokens." % [pairs, tokens_to_lose, pool_label], "token_icon"])
		on_event.call("tokens_updated", [opp_role, token_pools[opp_base_idx], token_pools[opp_base_idx + 1]])


# IG Armoured Spearhead general ability (Ground)
static func execute_armoured_spearhead_general_ability_ground(_fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if not CombatUnitOps.is_ground_combat(side): return

	if CombatUnitOps.count_living_units(side) <= 2:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, "ability skipped: Do not destroy units if less than 3 overall units.", "skip_icon"])
		return

	var opp_role := CombatSchema.get_opponent_role(role)
	var opp_side := CombatSchema.get_opponent_side(side, role)

	var destroyed_count := 0
	var max_targets := 2

	while destroyed_count < max_targets:
		var target_unit: Array = []

		for pass_idx in range(2):
			if not target_unit.is_empty(): break
			for unit in side.get("units", []):
				if unit[U.TYPE] == CardData.UnitType.GUARDSMEN and unit[U.HP] > 0:
					var routed: bool = unit[U.ROUTED]
					if pass_idx == 0 and not routed: continue
					if pass_idx == 1 and routed: continue
					target_unit = unit
					break

		if not target_unit.is_empty():
			if on_event.is_valid():
				on_event.call("ability_triggered", [card_id, "Sacrificed units", "img_axe"])
			CombatUnitOps.destroy_unit(target_unit, role, on_event)
			destroyed_count += 1
			if not opp_side.is_empty():
				CombatEffectsGeneric.remove_dice_from_pool(opp_side, opp_role, 2, 0, card_id, side, on_event)
		else:
			break


# IG Armoured Spearhead general ability (Void)
static func execute_armoured_spearhead_general_ability_void(_fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if CombatUnitOps.is_ground_combat(side): return

	if CombatUnitOps.count_living_units(side) <= 1:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, "ability skipped: Do not destroy units if less than 2 overall units.", "skip_icon"])
		return

	var opp_role := CombatSchema.get_opponent_role(role)
	var opp_side := CombatSchema.get_opponent_side(side, role)

	var destroyed_count := 0
	var max_targets := 1

	while destroyed_count < max_targets:
		var target_unit: Array = []

		for pass_idx in range(2):
			if not target_unit.is_empty(): break
			for unit in side.get("units", []):
				if unit[U.TYPE] == CardData.UnitType.LUNAR_CLASS_CRUISERS and unit[U.HP] > 0:
					var routed: bool = unit[U.ROUTED]
					if pass_idx == 0 and not routed: continue
					if pass_idx == 1 and routed: continue
					target_unit = unit
					break

		if not target_unit.is_empty():
			if on_event.is_valid():
				on_event.call("ability_triggered", [card_id, "Sacrificed units", "img_axe"])
			CombatUnitOps.destroy_unit(target_unit, role, on_event)
			destroyed_count += 1
			if not opp_side.is_empty():
				CombatEffectsGeneric.remove_dice_from_pool(opp_side, opp_role, 3, 0, card_id, side, on_event)
		else:
			break


# ==============================================================================
# TYRANIDS
# ==============================================================================

# Tyranid Genestealer Hybrids
@warning_ignore("unused_parameter")
static func execute_steal_highest_dice_type(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var opp_role := CombatSchema.get_opponent_role(role)
	var opp_side := CombatSchema.get_opponent_side(side, role)
	if opp_side.is_empty() or side.is_empty(): return

	var determined_pool: int = CombatUnitOps.get_highest_amount_of_dice_type(opp_side)
	if determined_pool == 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Steal skipped: %s has no dice to steal." % opp_role, "skip_icon"])
		return

	CombatEffectsGeneric.remove_dice_from_pool(opp_side, opp_role, 1, determined_pool, card_id, side, on_event)
	CombatEffectsGeneric.add_dice_to_pool(side, role, 1, determined_pool, card_id, side, on_event)


# Tyranid Termagant Brood ability 2 (Snapshot)
static func execute_take_termagant_brood_ability_2_snapshot(_fx: Array, _token_pools: Array, side: Dictionary, _role: String, _card_id: int, _units_valid: bool, _on_event: Callable) -> void:
	var state: Dictionary = side.get("parent_state", {})
	if state.is_empty(): return

	var snapshot := {}
	for side_key in [Side.ATTACKER, Side.DEFENDER]:
		var side_node: Dictionary = state[side_key]
		var units: Array = side_node.get("units", [])
		for unit_idx in range(units.size()):
			var unit: Array = units[unit_idx]
			var unit_type: int = unit[U.TYPE]
			if unit_type == CardData.UnitType.GAUNTS or unit_type == CardData.UnitType.DEVOURER_BIO_SHIPS:
				var key: int = (side_key << 16) | unit_idx
				snapshot[key] = [unit[U.HP], unit[U.ROUTED]]

	side["gaunt_devourer_snapshot"] = snapshot


# Tyranid Termagant Brood ability 2 (Resolve)
static func execute_resolve_termagant_brood_ability_2(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if not side.has("gaunt_devourer_snapshot"): return

	var old_snapshot: Dictionary = side["gaunt_devourer_snapshot"]
	side.erase("gaunt_devourer_snapshot")

	var state: Dictionary = side.get("parent_state", {})
	if state.is_empty(): return

	var target_side: Dictionary = side if fx[Fx.TARGET] == 0 else state.get(CombatSchema.get_opponent_side_key(role), {})
	if target_side.is_empty(): return

	var total_casualties := 0
	for side_key in [Side.ATTACKER, Side.DEFENDER]:
		var units: Array = state[side_key].get("units", [])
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
	target_side["next_round_additional_damage_reduction"] += amount

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " %s analyzed %d casualties to gain +%d Damage Reduction for the NEXT round!" % [target_side.get("name", "Unknown"), total_casualties, amount], "shield_icon"])


# ==============================================================================
# T'AU EMPIRE
# ==============================================================================

# Tau Evasion (Snapshot)
static func execute_take_tau_evasion_snapshot(_fx: Array, _token_pools: Array, side: Dictionary, _role: String, _card_id: int, _units_valid: bool, _on_event: Callable) -> void:
	var snapshot := {}
	var units: Array = side.get("units", [])

	for unit_idx in range(units.size()):
		var unit: Array = units[unit_idx]
		var unit_type: int = unit[U.TYPE]
		if unit_type == CardData.UnitType.FIRE_WARRIORS or unit_type == CardData.UnitType.PROTECTOR_CRUISERS:
			snapshot[unit_idx] = [unit[U.HP], unit[U.ROUTED]]

	side["active_tau_restoration_snapshot"] = snapshot


# Tau Evasion (Resolve)
static func execute_resolve_tau_evasion(_fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if not side.has("active_tau_restoration_snapshot"): return

	var old_snapshot: Dictionary = side["active_tau_restoration_snapshot"]
	side.erase("active_tau_restoration_snapshot")

	var units: Array = side.get("units", [])
	var faction_id: int = side.get("faction_id", FactionRegistry.FactionID.TAU_EMPIRE)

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
			CombatUnitOps.rally_specific_unit(unit, role, card_id, on_event)


# Tau Supremacy unit ability (Apply)
static func execute_change_all_opponent_health_values_for_this_round(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var opp_side := CombatSchema.get_opponent_side(side, role)
	if opp_side.is_empty(): return

	assert(fx.size() > Fx.VALUE, "Engine Error: Card %d failed to execute health mutation. The 'fx' payload array lacks an entry at index 2." % card_id)
	assert(fx[Fx.VALUE] is int, "Engine Error: Card %d failed to execute health mutation. The parameter at index 2 must be an integer value." % card_id)

	var target_hp: int = fx[Fx.VALUE]
	var snapshot := {}
	var units: Array = opp_side.get("units", [])

	for unit_idx in range(units.size()):
		var unit: Array = units[unit_idx]
		var original_hp: int = unit[U.MAX_HP]
		snapshot[unit_idx] = original_hp

		var applied_hp: int = min(original_hp, target_hp)
		unit[U.MAX_HP] = applied_hp
		if unit[U.HP] > 0:
			unit[U.HP] = min(unit[U.HP], applied_hp)

	side["opponent_health_snapshot"] = snapshot

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " %s units' maximum health capped to a ceiling of %d for the round!" % [opp_side.get("name", "Opponent"), target_hp], "skull_icon"])


# Tau Supremacy unit ability (Restore)
static func execute_restore_all_opponent_health_values_to_original(_fx: Array, _token_pools: Array, side: Dictionary, role: String, _card_id: int, _units_valid: bool, _on_event: Callable) -> void:
	if not side.has("opponent_health_snapshot"): return

	var snapshot: Dictionary = side["opponent_health_snapshot"]
	side.erase("opponent_health_snapshot")

	var opp_side := CombatSchema.get_opponent_side(side, role)
	if opp_side.is_empty(): return

	var units: Array = opp_side.get("units", [])
	for unit_idx in snapshot.keys():
		if unit_idx >= units.size():
			continue
		units[unit_idx][U.MAX_HP] = snapshot[unit_idx]


# Tau Greater Good unit ability
static func execute_for_the_greater_good_unit_ability(fx: Array, token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state: Dictionary = side.get("parent_state", {})
	if state.is_empty(): return

	var opp_side := CombatSchema.get_opponent_side(side, role)
	if opp_side.is_empty(): return

	var opp_role := CombatSchema.get_opponent_role(role)
	var requested_loss: int = fx[Fx.VALUE] if fx.size() > Fx.VALUE and fx[Fx.VALUE] is int else 3

	var current_morale: int = opp_side.get(Stat.MORALE, 0)
	var shortfall: int = max(0, requested_loss - current_morale)

	CombatEffectsGeneric.remove_dice_from_pool(opp_side, opp_role, requested_loss, 3, card_id, side, on_event)

	if shortfall > 0:
		var tokens_to_gain: int = shortfall * 2
		CombatUnitOps.gain_or_lose_tokens(token_pools, role, CardData.CombatTokenType.OFFENSE, tokens_to_gain, false, state)

		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Shortfall Conversion: Gained +%d Offence Token(s) from %d missing enemy Morale dice!" % [tokens_to_gain, shortfall], "token_icon"])
			var self_base_idx: int = TokenSlot.ATK_OFF if role == "Attacker" else TokenSlot.DEF_OFF
			on_event.call("tokens_updated", [role, token_pools[self_base_idx], token_pools[self_base_idx + 1]])
