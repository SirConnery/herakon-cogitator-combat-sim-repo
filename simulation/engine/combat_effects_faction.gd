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


# SM Emperor's Glory unit ability (any round; mode 0 = surplus Def + Off [R3 or immune], mode 1 = surplus Def only / 1 Off fuel in R1-2)
static func execute_convert_safe_dice_to_morale(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return
	var card_db: Dictionary = state[M.CARD_DB]
	if card_db.is_empty(): return

	var round_idx: int = int(state[M.ROUND_INDEX])
	var mode: int = int(fx[Fx.VALUE]) if fx.size() > Fx.VALUE else 0
	var is_attacker: bool = (side_id == Side.ATTACKER)
	var enemy_id: int = 1 - side_id
	var enemy_side: Array = state[enemy_id]

	var safe_defence_to_spend: int = 0
	if state[M.ALL_DAMAGE_IMMUNE]:
		safe_defence_to_spend = side[S.DEFENCE]
	else:
		var our_card_icons: Array = CombatUnitOps.get_live_card_icons(side, card_db, round_idx)
		var our_ex: Array = side[S.EXTRA_ICONS]
		var our_def_token_idx: int = CombatUnitOps.get_token_index(side_id, CardData.CombatTokenType.DEFENSE, false)
		var total_defence: int = side[S.DEFENCE] + our_card_icons[IconSlot.DEFENCE] + token_pools[our_def_token_idx] + our_ex[IconSlot.DEFENCE] + side[S.ADD_DMG_RED]

		# When Attacking, exclude Defender's facedown current-round card slot (no peeking!)
		var enemy_card_icons: Array = CombatUnitOps.get_live_card_icons(enemy_side, card_db, round_idx, round_idx if is_attacker else -1)
		var enemy_ex: Array = enemy_side[S.EXTRA_ICONS]
		var enemy_atk_token_idx: int = CombatUnitOps.get_token_index(enemy_id, CardData.CombatTokenType.OFFENSE, false)
		var enemy_off_dice: int = 0 if state[M.IGNORE_OFFENCE_DICE] else int(enemy_side[S.OFFENCE])
		var enemy_total_offence: int = enemy_off_dice + enemy_card_icons[IconSlot.OFFENCE] + token_pools[enemy_atk_token_idx] + enemy_ex[IconSlot.OFFENCE] + enemy_side[S.ADD_DMG_INC] + side[S.ADD_DMG_ON_SUFFERING]

		if total_defence > enemy_total_offence:
			safe_defence_to_spend = min(side[S.DEFENCE], total_defence - enemy_total_offence)

	var offence_to_spend: int = 0
	if mode == 0:
		if round_idx == 2 or state[M.ALL_DAMAGE_IMMUNE]:
			offence_to_spend = side[S.OFFENCE]
	elif mode == 1 and round_idx < 2 and safe_defence_to_spend == 0 and side[S.OFFENCE] > 0:
		# In Rounds 1-2, allow converting 1 Offense die into Morale fuel when no Defense surplus exists
		offence_to_spend = 1

	var total_converted_yield: int = safe_defence_to_spend + offence_to_spend

	if total_converted_yield <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Conversion skipped: No surplus dice available to safely swap.", "skip_icon"])
		return

	side[S.OFFENCE] -= offence_to_spend
	side[S.DEFENCE] -= safe_defence_to_spend
	side[S.MORALE] += total_converted_yield

	if on_event.is_valid():
		var role_lbl: String = CombatSchema.ROLE_NAMES[side_id]
		on_event.call("ability_triggered", [card_id, " Emperor's Glory: Converted %d dice (%d Off, %d Def) into +%d Morale dice!" % [total_converted_yield, offence_to_spend, safe_defence_to_spend, total_converted_yield], "dice_icon"])
		on_event.call("dice_updated", [role_lbl, side[S.OFFENCE], side[S.DEFENCE], side[S.MORALE]])


# ==============================================================================
# CHAOS SPACE MARINES
# ==============================================================================

# CSM Impure Zeal unit ability: +1 Offense per unrouted Cultist/Iconoclast unless opponent routs 1 unit
static func execute_impure_zeal_unit_ability(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var req_types: Array = fx[Fx.REQ_UNIT_TYPES] if fx.size() > Fx.REQ_UNIT_TYPES and fx[Fx.REQ_UNIT_TYPES] is Array else []
	var unrouted_count: int = 0
	for u in side[S.UNITS]:
		if u[U.HP] > 0 and not u[U.ROUTED] and (req_types.is_empty() or req_types.has(u[U.TYPE])):
			unrouted_count += 1

	if unrouted_count <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Impure Zeal skipped: 0 unrouted Cultists/Iconoclasts.", "skip_icon"])
		return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var opp_routs: bool = false
	var rout_target: Array = []

	# Opponent routs a cheap CL0 unit to deny >= 3 Offense tokens (only when Offense tokens aren't already suppressed/immune and routing isn't lethal)
	if unrouted_count >= 3 and not side[S.CANNOT_GAIN_OFF_TOKENS] and not CombatUnitOps.is_damage_immunity_active(side) and not CombatUnitOps.is_routing_lethal(opp_side, side):
		rout_target = CombatUnitOps.find_lowest_tier_routable_unit(opp_side)
		if not rout_target.is_empty() and rout_target[U.TIER] == 0:
			opp_routs = true

	if opp_routs:
		rout_target[U.ROUTED] = true
		if on_event.is_valid():
			var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
			on_event.call("ability_triggered", [card_id, " Impure Zeal: %s routed %s to deny +%d Offense tokens!" % [opp_role, rout_target[U.NAME], unrouted_count], "routed_icon"])
			on_event.call("unit_routed", [opp_role, rout_target[U.NAME], 0])
			CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
		CombatEffectsGeneric.check_spend_dice_to_destroy_routed(opp_side, opp_id, rout_target, state, on_event)
	else:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, unrouted_count, false, state, true, on_event)
		if on_event.is_valid():
			var base_idx: int = side_id * 2
			on_event.call("ability_triggered", [card_id, " Impure Zeal: %s gained +%d Offense token(s) from unrouted Cultists/Iconoclasts!" % [CombatSchema.ROLE_NAMES[side_id], unrouted_count], "token_icon"])
			on_event.call("tokens_updated", [CombatSchema.ROLE_NAMES[side_id], token_pools[base_idx], token_pools[base_idx + 1]])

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

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var morale_dice_available: int = 0 if side[S.CANNOT_GAIN_OR_SPEND_MORALE] else side[S.MORALE]
	if morale_dice_available <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [active_card_id, " Death and Despair skipped: No spendable Morale dice.", "x_icon"])
		return

	# Collect only destroyable CL0 enemy units before spending any Morale dice
	var eligible_targets: Array[Array] = []
	var opp_has_high_tier_routed: bool = false
	for unit in opp_side[S.UNITS]:
		if unit[U.HP] <= 0 or CombatUnitOps.is_unit_ability_destroy_protected(opp_side, unit):
			continue
		if unit[U.TIER] == 0:
			eligible_targets.append(unit)
		elif unit[U.ROUTED]:
			opp_has_high_tier_routed = true

	if eligible_targets.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [active_card_id, " Death and Despair skipped: No destroyable Tier 0 units.", "skip_icon"])
		return

	# Prioritize unrouted CL0 targets first, then higher materiel cost (avoids clearing routed targets before Unit ability)
	if eligible_targets.size() > 1:
		eligible_targets.sort_custom(func(a: Array, b: Array) -> bool:
			if a[U.ROUTED] != b[U.ROUTED]:
				return not a[U.ROUTED]
			return a[U.MATERIEL_COST] > b[U.MATERIEL_COST]
		)

	# Preserve Morale superiority when Unit ability is unlocked and opponent has a routed CL1+ unit to execute
	var spendable_morale: int = morale_dice_available
	if has_valid_units and not side[S.SKIP_UNIT_ABILITY] and opp_has_high_tier_routed:
		var reserve_needed: int = opp_side[S.MORALE] + 1
		if morale_dice_available >= reserve_needed:
			spendable_morale = morale_dice_available - reserve_needed

	var dice_to_spend: int = mini(spendable_morale, eligible_targets.size())
	if dice_to_spend <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [active_card_id, " Death and Despair: Preserving Morale superiority for Unit ability.", "brain_icon"])
		return

	CombatEffectsGeneric.remove_dice_from_pool(side, side_id, dice_to_spend, 3, active_card_id, side, on_event)

	var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
	for i in range(dice_to_spend):
		var target_u: Array = eligible_targets[i]
		CombatUnitOps.destroy_unit(target_u, opp_role, on_event)
		CombatEffectsGeneric.check_on_unit_destroyed_triggers(opp_side, target_u, state, on_event)

	if on_event.is_valid():
		on_event.call("ability_triggered", [active_card_id, " Death and Despair: Spent %d Morale dice to destroy %d opponent Tier 0 unit(s)." % [dice_to_spend, dice_to_spend], "skull_icon"])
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
# Note: Weirdboyz (3010) passive token-gain mirroring is handled directly inside
# CombatUnitOps.gain_or_lose_tokens() so every gain event (Gate 1, delayed, gain+spend,
# stacked copies) is mirrored cleanly while respecting suppression & excluding retention.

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

	# Choose highest-tier destroyable enemy unit overall (both unrouted and routed eligible)
	var target_unit := CombatUnitOps.find_highest_tier_destroyable_unit(opp_side)
	if target_unit.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Smasher Gargant: Opponent has no eligible units left on the field.", "skip_icon"])
		return

	var tax_cost: int = target_unit[U.TIER]
	var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
	if tax_cost <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Smasher Gargant: Only CL0 target '%s' available (0-dice cost)." % target_unit[U.NAME], "skip_icon"])
		return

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
			on_event.call("ability_triggered", [card_id, " %s spent %d dice to save '%s' from obliteration." % [opp_role, tax_cost, target_unit[U.NAME]], "saved_from_destruction_icon"])
			on_event.call("dice_updated", [opp_role, opp_side[S.OFFENCE], opp_side[S.DEFENCE], opp_side[S.MORALE]])
	else:
		CombatUnitOps.destroy_unit(target_unit, opp_role, on_event)
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " %s could not pay %d dice! '%s' was destroyed." % [opp_role, tax_cost, target_unit[U.NAME]], "skull_icon"])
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
		var count_a: int = CombatUnitOps.get_specific_unrouted_unit_amount_in_this_combat(side, int(allowed_unit_types[0]))
		var count_b: int = CombatUnitOps.get_specific_unrouted_unit_amount_in_this_combat(side, int(allowed_unit_types[1]))
		pairs = min(count_a, count_b)

	if pairs <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Scaling failed: No matching unrouted unit pairs found.", "x_icon"])
		return

	if not CombatUnitOps.has_tokens(token_pools, opp_id):
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " opponent has no tokens to remove", "x_icon"])
		return

	var opp_base_idx: int = opp_id * 2
	var remaining_budget: int = max_cap if max_cap > 0 else (pairs * multiplier)
	var total_off_lost: int = 0
	var total_def_lost: int = 0

	for _p in range(pairs):
		if remaining_budget <= 0:
			break
		var step_amt: int = mini(multiplier, remaining_budget)
		var cur_off: int = int(token_pools[opp_base_idx])
		var cur_def: int = int(token_pools[opp_base_idx + 1])
		var strip_off: int = mini(step_amt, cur_off)
		var strip_def: int = mini(step_amt, cur_def)
		if strip_off == 0 and strip_def == 0:
			break
		if strip_off >= strip_def:
			CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, -strip_off, true, state, true, on_event)
			total_off_lost += strip_off
			remaining_budget -= strip_off
		else:
			CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, -strip_def, true, state, true, on_event)
			total_def_lost += strip_def
			remaining_budget -= strip_def

	if on_event.is_valid() and (total_off_lost > 0 or total_def_lost > 0):
		on_event.call("ability_triggered", [card_id, " Synergy: Found %d unrouted pair(s). Opponent lost -%d Offence / -%d Defence tokens." % [pairs, total_off_lost, total_def_lost], "token_icon"])
		on_event.call("tokens_updated", [CombatSchema.ROLE_NAMES[opp_id], token_pools[opp_base_idx], token_pools[opp_base_idx + 1]])


# IG Armoured Spearhead general ability (Ground): sacrifice up to fx[Fx.VALUE] (1 or 2) unrouted Guardsmen to strip 2 dice each
static func execute_armoured_spearhead_general_ability_ground(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if not CombatUnitOps.is_ground_combat(side): return

	var opp_id: int = 1 - side_id
	var opp_side: Array = CombatSchema.get_opponent_side(side, side_id)
	if opp_side.is_empty(): return

	var want_sacrifices: int = maxi(1, int(fx[Fx.VALUE])) if fx.size() > Fx.VALUE and int(fx[Fx.VALUE]) > 0 else 2
	var has_log: bool = on_event.is_valid()
	var role_str: String = CombatSchema.ROLE_NAMES[side_id] if has_log else ""

	var destroyed_count: int = 0
	while destroyed_count < want_sacrifices:
		if CombatUnitOps.count_living_units(side) <= 1:
			break
		var opp_dice: int = opp_side[S.OFFENCE] + opp_side[S.DEFENCE] + opp_side[S.MORALE]
		if opp_dice < 2:
			break

		var target_unit: Array = []
		for unit in side[S.UNITS]:
			if unit[U.TYPE] == CardData.UnitType.GUARDSMEN and unit[U.HP] > 0 and not unit[U.ROUTED]:
				if target_unit.is_empty() or unit[U.MATERIEL_COST] < target_unit[U.MATERIEL_COST]:
					target_unit = unit

		if not target_unit.is_empty():
			if has_log:
				on_event.call("ability_triggered", [card_id, " Armoured Spearhead: Sacrificed unrouted %s to strip 2 opponent dice." % target_unit[U.NAME], "axe_icon"])
			CombatUnitOps.destroy_unit(target_unit, role_str, on_event)
			if side[S.PARENT_STATE] != null:
				CombatEffectsGeneric.check_on_unit_destroyed_triggers(side, target_unit, side[S.PARENT_STATE], on_event)
			destroyed_count += 1
			CombatEffectsGeneric.remove_dice_from_pool(opp_side, opp_id, 2, 0, card_id, side, on_event)
		else:
			break

	if destroyed_count == 0 and has_log:
		on_event.call("ability_triggered", [card_id, " Armoured Spearhead skipped: Need unrouted Guardsmen, >1 living unit, and opponent with >= 2 dice.", "skip_icon"])


# IG Armoured Spearhead general ability (Void): sacrifice 1 unrouted Cruiser to strip 3 dice
static func execute_armoured_spearhead_general_ability_void(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if CombatUnitOps.is_ground_combat(side): return

	var opp_id: int = 1 - side_id
	var opp_side: Array = CombatSchema.get_opponent_side(side, side_id)
	if opp_side.is_empty(): return

	var opp_dice: int = opp_side[S.OFFENCE] + opp_side[S.DEFENCE] + opp_side[S.MORALE]
	if CombatUnitOps.count_living_units(side) <= 1 or opp_dice < 2:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Armoured Spearhead skipped: Need >1 living unit and opponent with >= 2 dice.", "skip_icon"])
		return

	var has_log: bool = on_event.is_valid()
	var role_str: String = CombatSchema.ROLE_NAMES[side_id] if has_log else ""

	var target_unit: Array = []
	for unit in side[S.UNITS]:
		if unit[U.TYPE] == CardData.UnitType.LUNAR_CLASS_CRUISERS and unit[U.HP] > 0 and not unit[U.ROUTED]:
			if target_unit.is_empty() or unit[U.MATERIEL_COST] < target_unit[U.MATERIEL_COST]:
				target_unit = unit

	if not target_unit.is_empty():
		if has_log:
			on_event.call("ability_triggered", [card_id, " Armoured Spearhead: Sacrificed unrouted %s to strip 3 opponent dice." % target_unit[U.NAME], "axe_icon"])
		CombatUnitOps.destroy_unit(target_unit, role_str, on_event)
		if side[S.PARENT_STATE] != null:
			CombatEffectsGeneric.check_on_unit_destroyed_triggers(side, target_unit, side[S.PARENT_STATE], on_event)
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

	var rng: RandomNumberGenerator = CombatSchema.get_rng(side)
	var off_c: int = opp_side[S.OFFENCE]
	var def_c: int = opp_side[S.DEFENCE]
	var mor_c: int = opp_side[S.MORALE]
	var max_val: int = maxi(off_c, maxi(def_c, mor_c))
	if max_val <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Steal skipped: %s has no dice to steal." % CombatSchema.ROLE_NAMES[opp_id], "skip_icon"])
		return

	var tied_pools: Array[int] = []
	if off_c == max_val: tied_pools.append(1)
	if def_c == max_val: tied_pools.append(2)
	if mor_c == max_val and (tied_pools.is_empty() or not side[S.CANNOT_GAIN_OR_SPEND_MORALE]):
		tied_pools.append(3)

	var determined_pool: int = tied_pools[0] if tied_pools.size() == 1 else tied_pools[CombatSchema.rand_index(tied_pools.size(), rng)]
	CombatEffectsGeneric.remove_dice_from_pool(opp_side, opp_id, 1, determined_pool, card_id, side, on_event)
	CombatEffectsGeneric.add_dice_to_pool(side, side_id, 1, determined_pool, card_id, side, on_event)


# Tyranid Termagant Brood round-start snapshot helper (called before Gate 1 in _execute_round_body)
static func take_termagant_brood_round_start_snapshot(state: Array, side: Array) -> void:
	var snaps: Dictionary = CombatSchema.get_snapshots(side)
	if snaps.has("gaunt_devourer"):
		return
	var snapshot: Dictionary = {}
	for side_key in range(2):
		var units: Array = state[side_key][S.UNITS]
		for unit_idx in range(units.size()):
			var unit: Array = units[unit_idx]
			var unit_type: int = unit[U.TYPE]
			if unit_type == CardData.UnitType.GAUNTS or unit_type == CardData.UnitType.DEVOURER_BIO_SHIPS:
				var key: int = (side_key << 16) | unit_idx
				snapshot[key] = [unit[U.HP], unit[U.ROUTED]]
	snaps["gaunt_devourer"] = snapshot


# Tyranid Termagant Brood ability 2 (Snapshot fallback if played mid-round)
static func execute_take_termagant_brood_ability_2_snapshot(_fx: Array, _token_pools: Array, side: Array, _side_id: int, _card_id: int, _units_valid: bool, _on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return
	take_termagant_brood_round_start_snapshot(state, side)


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
			var unit: Array = units[unit_idx]
			var unit_type: int = unit[U.TYPE]
			if unit_type != CardData.UnitType.GAUNTS and unit_type != CardData.UnitType.DEVOURER_BIO_SHIPS:
				continue

			var key: int = (side_key << 16) | unit_idx
			var cur_hp: int = unit[U.HP]
			var cur_routed: bool = unit[U.ROUTED]

			if old_snapshot.has(key):
				var old_data: Array = old_snapshot[key]
				var old_hp: int = old_data[0]
				var old_routed: bool = old_data[1]
				if old_hp > 0 and cur_hp <= 0:
					total_casualties += 1
				elif not old_routed and cur_routed and cur_hp > 0:
					total_casualties += 1
			else:
				# Newly spawned Gaunt/Devourer this execution round that was subsequently routed or destroyed
				if cur_hp <= 0 or cur_routed:
					total_casualties += 1

	if total_casualties == 0: return

	var multiplier: int = fx[Fx.VALUE] if fx.size() > Fx.VALUE and fx[Fx.VALUE] is int else 1
	var amount: int = total_casualties * multiplier
	target_side[S.NEXT_ROUND_ADD_DMG_RED] += amount

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " %s analyzed %d casualties to gain +%d Damage Reduction for the NEXT round!" % [target_side[S.NAME], total_casualties, amount], "shield_icon"])


# Tyranid Warrior Brood general ability: atomically destroy 1 unrouted unit -> +2 (Defense) and +2 DR next round
static func execute_destroy_unrouted_unit_for_warrior_brood(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return
	if CombatUnitOps.count_living_units(side) < 2:
		return

	var target_unit: Array = []
	var best_tier: int = 999
	for unit in side[S.UNITS]:
		if unit[U.HP] <= 0 or unit[U.ROUTED]:
			continue
		var utier: int = unit[U.TIER]
		if target_unit.is_empty() or utier < best_tier or (utier == best_tier and unit[U.MATERIEL_COST] < target_unit[U.MATERIEL_COST]):
			best_tier = utier
			target_unit = unit

	if target_unit.is_empty():
		return

	var has_log: bool = on_event.is_valid()
	var self_role: String = CombatSchema.ROLE_NAMES[side_id] if has_log else ""
	var victim_name: String = target_unit[U.NAME] if has_log else ""
	CombatUnitOps.destroy_unit(target_unit, self_role, on_event)
	CombatEffectsGeneric.check_on_unit_destroyed_triggers(side, target_unit, state, on_event)

	var def_val: int = int(fx[Fx.VALUE]) if fx.size() > Fx.VALUE and int(fx[Fx.VALUE]) > 0 else 2
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, def_val, false, state, true, on_event)
	if int(state[M.ROUND_INDEX]) < 2:
		side[S.NEXT_ROUND_ADD_DMG_RED] += def_val

	if has_log:
		var base_idx: int = side_id * 2
		on_event.call("ability_triggered", [card_id, " Warrior Brood: Sacrificed unrouted %s -> +%d Defence token(s) and +%d Damage Reduction next round!" % [victim_name, def_val, def_val], "shield_icon"])
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


# Tyranid Winged Horror unit ability: opponent may allow +2 (Defense) this round; otherwise +2 Offense next round
static func execute_winged_horror_unit_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var round_index: int = int(state[M.ROUND_INDEX])
	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var opp_allows_def: bool = false

	if round_index < 2:
		if state[M.ALL_DAMAGE_IMMUNE] or side[S.CANNOT_GAIN_DEF_TOKENS]:
			opp_allows_def = true
		else:
			var card_db: Dictionary = state[M.CARD_DB]
			var my_icons: Array = CombatUnitOps.get_live_card_icons(side, card_db, round_index)
			var opp_exclude: int = round_index if side_id == Side.ATTACKER else -1
			var opp_icons: Array = CombatUnitOps.get_live_card_icons(opp_side, card_db, round_index, opp_exclude)
			var my_def: int = side[S.DEFENCE] + my_icons[IconSlot.DEFENCE] + int(token_pools[side_id * 2 + 1]) + side[S.EXTRA_ICONS][IconSlot.DEFENCE]
			var opp_off_dice: int = 0 if state[M.IGNORE_OFFENCE_DICE] else int(opp_side[S.OFFENCE])
			var opp_off: int = opp_off_dice + opp_icons[IconSlot.OFFENCE] + int(token_pools[opp_id * 2]) + opp_side[S.EXTRA_ICONS][IconSlot.OFFENCE]
			if maxi(0, opp_off - my_def) <= 1:
				opp_allows_def = true

	if opp_allows_def:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, 2, false, state, true, on_event)
		if on_event.is_valid():
			var self_role: String = CombatSchema.ROLE_NAMES[side_id]
			var base_idx: int = side_id * 2
			on_event.call("ability_triggered", [card_id, " Winged Horror: Opponent allowed +2 Defence tokens this round (denying +2 Offence next round).", "shield_icon"])
			on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])
	else:
		if round_index < 2:
			CombatUnitOps.add_next_round_extra_icons(side, 2, 0, 0)
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Winged Horror: Opponent declined -> %s gains +2 Offence icons next round!" % CombatSchema.ROLE_NAMES[side_id], "sword_icon"])


# Tyranid Overwhelming Presence unit ability: opponent chooses 3 times to either rout 1 unit or lose 1 die of choice
static func execute_overwhelming_presence_unit_ability(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
	var times: int = maxi(1, int(fx[Fx.VALUE])) if fx.size() > Fx.VALUE and int(fx[Fx.VALUE]) > 0 else 3
	var round_index: int = int(state[M.ROUND_INDEX])
	var has_log: bool = on_event.is_valid()

	for _t in range(times):
		var opp_dice: int = opp_side[S.OFFENCE] + opp_side[S.DEFENCE] + opp_side[S.MORALE]
		var routable: Array = CombatUnitOps.find_lowest_tier_routable_unit(opp_side)
		if opp_dice <= 0 and routable.is_empty():
			break

		var choose_rout: bool = false
		if opp_dice <= 0:
			choose_rout = true
		elif not routable.is_empty():
			var routing_lethal: bool = CombatUnitOps.is_routing_lethal(opp_side, side)
			if not routing_lethal and (routable[U.MORALE] == 0 or (opp_dice <= 2 and routable[U.TIER] == 0)):
				choose_rout = true

		if choose_rout:
			routable[U.ROUTED] = true
			if has_log:
				on_event.call("ability_triggered", [card_id, " Overwhelming Presence: %s chose to rout %s!" % [opp_role, routable[U.NAME]], "routed_icon"])
				on_event.call("unit_routed", [opp_role, routable[U.NAME], 0])
			CombatEffectsGeneric.check_spend_dice_to_destroy_routed(opp_side, opp_id, routable, state, on_event)
		else:
			var drop_pool: int = 0
			if round_index < 2 and opp_side[S.MORALE] > 0:
				drop_pool = CardData.DicePoolType.MORALE
			CombatEffectsGeneric.remove_dice_from_pool(opp_side, opp_id, 1, drop_pool, card_id, side, on_event)


# ==============================================================================
# NECRONS
# ==============================================================================

# Necron Triarch Praetorians unit ability: for each unrouted Warrior/Harvest Ship, spend up to 1 die to gain 1 [Off]/[Def]/[Mor]
static func execute_triarch_praetorians_unit_ability(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var gain_pool: int = int(fx[Fx.GAIN_DICE_TYPE]) if fx.size() > Fx.GAIN_DICE_TYPE else 0
	var target_stat: int = CombatSchema.STAT_BY_POOL.get(gain_pool, -1)
	if target_stat == -1:
		return

	var morale_blocked: bool = side[S.CANNOT_GAIN_OR_SPEND_MORALE]
	if target_stat == Stat.MORALE and morale_blocked:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Triarch Praetorians blocked: Cannot gain Morale dice during this combat.", "x_icon"])
		return

	var allowed_types: Array = fx[Fx.GAIN_PER_UNIT_TYPE] if fx.size() > Fx.GAIN_PER_UNIT_TYPE and fx[Fx.GAIN_PER_UNIT_TYPE] is Array else []
	var max_converts: int = 0
	for ut in allowed_types:
		max_converts += CombatUnitOps.get_specific_unrouted_unit_amount_in_this_combat(side, int(ut))

	if max_converts <= 0:
		return

	var stripped_o: int = 0
	var stripped_d: int = 0
	var stripped_m: int = 0
	var converted: int = 0

	for _i in range(max_converts):
		var best_src: int = -1
		var best_avail: int = 0
		for st in range(3):
			if st == target_stat:
				continue
			if st == Stat.MORALE and morale_blocked:
				continue
			if side[st] > best_avail:
				best_avail = side[st]
				best_src = st
		if best_src == -1:
			break
		side[best_src] -= 1
		side[target_stat] += 1
		match best_src:
			0: stripped_o += 1
			1: stripped_d += 1
			2: stripped_m += 1
		converted += 1

	if converted > 0 and on_event.is_valid():
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var target_label: String = CombatSchema.STAT_LABELS[target_stat]
		if stripped_o > 0:
			on_event.call("dice_converted", [card_id, self_role, stripped_o, CombatSchema.STAT_LABELS[0], stripped_o, target_label])
		if stripped_d > 0:
			on_event.call("dice_converted", [card_id, self_role, stripped_d, CombatSchema.STAT_LABELS[1], stripped_d, target_label])
		if stripped_m > 0:
			on_event.call("dice_converted", [card_id, self_role, stripped_m, CombatSchema.STAT_LABELS[2], stripped_m, target_label])
		on_event.call("dice_updated", [self_role, side[S.OFFENCE], side[S.DEFENCE], side[S.MORALE]])
		var state = side[S.PARENT_STATE]
		if state != null:
			CombatTelemetry.log_current_dice_pools(on_event, state[M.ATTACKER], state[M.DEFENDER], "Conversion")


# ==============================================================================
# T'AU EMPIRE
# ==============================================================================

# Tau Kauyon general ability (end of execution round, defending): 50% chance to move in stage-scaled unit + gain its combat value in dice
static func execute_kauyon_end_of_round_reinforce(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return
	if CombatUnitOps.count_living_units(side) == 0:
		return

	var rng: RandomNumberGenerator = state[M.RNG]
	if CombatSchema.rand_index(2, rng) != 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Kauyon: No adjacent friendly unit available to reinforce (50% check).", "skip_icon"])
		return

	var is_ground: bool = state[M.IS_GROUND]
	var stage: int = clampi(int(state[M.GAME_STAGE]), 0, 2)
	var bp: Dictionary = FactionRegistry.get_unit_by_tier_blueprint(side[S.FACTION_ID], stage, not is_ground)
	if bp.is_empty():
		bp = FactionRegistry.get_tier_0_blueprint(side[S.FACTION_ID], not is_ground)
	if bp.is_empty():
		return

	CombatUnitOps.spawn_unit_from_blueprint(side, bp, false)
	var combat_dice: int = int(bp.get("combat_value", 0))
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Kauyon Ambush! Adjacent %s moved in (+%d combat dice)!" % [bp.get("unit_name", ""), combat_dice], "guard_icon"])
		CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")

	if combat_dice > 0:
		CombatEffectsGeneric.add_dice_to_pool(side, side_id, combat_dice, 0, card_id, side, on_event)


# Tau Regroup general ability: spend 2 spendable dice per rally (up to fx[Fx.VALUE] rallies)
static func execute_tau_regroup_spend_to_rally(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return
	if side[S.CANNOT_RALLY_OR_REINFORCE]:
		return

	var max_rallies: int = maxi(1, int(fx[Fx.VALUE])) if fx.size() > Fx.VALUE and int(fx[Fx.VALUE]) > 0 else 1
	var round_index: int = int(state[M.ROUND_INDEX])
	var rallied: int = 0

	while rallied < max_rallies:
		if not CombatUnitOps.has_any_routed_units(side):
			break
		if CombatEffectsGeneric.get_spendable_dice_count(side) < 2:
			break
		CombatEffectsGeneric.spend_any_dice(side, side_id, 2, card_id, side, on_event, round_index < 2)
		if CombatUnitOps.rally_highest_health_unit(side, side_id, card_id, on_event):
			rallied += 1
		else:
			break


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


# Tau Evasion (Resolve): only unrouted CL0 units that became routed or were destroyed this round are placed back unrouted
static func execute_resolve_tau_evasion(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var snaps = side[S.SNAPSHOTS]
	if snaps == null or not snaps.has("tau_evasion"): return

	var old_snapshot: Dictionary = snaps["tau_evasion"]
	snaps.erase("tau_evasion")

	var units: Array = side[S.UNITS]

	for unit_idx in old_snapshot.keys():
		if unit_idx >= units.size():
			continue

		var old_data: Array = old_snapshot[unit_idx]
		var old_hp: int = old_data[0]
		var old_routed: bool = old_data[1]
		if old_hp <= 0 or old_routed:
			continue

		var unit: Array = units[unit_idx]
		var cur_hp: int = unit[U.HP]
		var cur_routed: bool = unit[U.ROUTED]

		if cur_hp <= 0 and not unit[U.RETREATED] and not unit[U.RETURNED]:
			CombatUnitOps.spawn_returned_copy(side, unit, false)

			if on_event.is_valid():
				on_event.call("ability_triggered", [card_id, " %s placed back in area via Evasion!" % unit[U.NAME], "guard_icon"])
		elif cur_hp > 0 and cur_routed:
			# Placed back directly (not a rally action, so not blocked by CANNOT_RALLY_OR_REINFORCE)
			CombatUnitOps.rally_specific_unit(unit, side_id, card_id, on_event)


# Tau Supremacy unit ability (Apply): non-destructive round HP cap so MAX_HP is never corrupted across rounds
static func execute_change_all_opponent_health_values_for_this_round(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var opp_side: Array = CombatSchema.get_opponent_side(side, side_id)
	if opp_side.is_empty(): return

	assert(fx.size() > Fx.VALUE, "Engine Error: Card %d failed to execute health mutation. The 'fx' payload array lacks an entry at index 2." % card_id)
	assert(fx[Fx.VALUE] is int, "Engine Error: Card %d failed to execute health mutation. The parameter at index 2 must be an integer value." % card_id)

	var target_hp: int = fx[Fx.VALUE]
	var cur_cap: int = opp_side[S.ROUND_HP_CAP]
	opp_side[S.ROUND_HP_CAP] = mini(cur_cap, target_hp) if cur_cap > 0 else target_hp

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " %s units' health capped at %d for this execution round!" % [opp_side[S.NAME], opp_side[S.ROUND_HP_CAP]], "skull_icon"])


# Tau Supremacy unit ability (Restore — now handled automatically via round-scoped S.ROUND_HP_CAP reset)
static func execute_restore_all_opponent_health_values_to_original(_fx: Array, _token_pools: Array, _side: Array, _side_id: int, _card_id: int, _units_valid: bool, _on_event: Callable) -> void:
	pass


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
		var self_base_idx: int = side_id * 2
		var before_val: int = token_pools[self_base_idx]
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, tokens_to_gain, false, state, true, on_event)

		if on_event.is_valid():
			var gained: int = token_pools[self_base_idx] - before_val
			if gained > 0:
				on_event.call("ability_triggered", [card_id, " Shortfall Conversion: Gained +%d Offence Token(s) from %d missing enemy Morale dice!" % [gained, shortfall], "token_icon"])
			else:
				on_event.call("ability_triggered", [card_id, " Shortfall Conversion suppressed: Cannot gain Offence Token(s) this round.", "x_icon"])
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

	var tok_idx: int = side_id * 2
	var before_o: int = int(token_pools[tok_idx])
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, tokens_to_gain, false, state, true, on_event)

	if on_event.is_valid():
		var gained_o: int = int(token_pools[tok_idx]) - before_o
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		if gained_o > 0:
			on_event.call("ability_triggered", [card_id, " Purge the Weak: %s gained +%d Offence Token(s)!" % [self_role, gained_o], "token_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " Purge the Weak: Offence Token gain suppressed this round.", "x_icon"])
		on_event.call("tokens_updated", [self_role, token_pools[tok_idx], token_pools[tok_idx + 1]])


# Custodes Fight Through Fire next-round optional convert: 1 [Offense] -> [Defense] to gain 2 (Offense)
static func execute_fight_through_fire_next_round_convert(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return
	if side[S.OFFENCE] < 1 or side[S.CANNOT_GAIN_OFF_TOKENS] or CombatUnitOps.is_damage_immunity_active(side):
		return

	# Avoid gifting Ork Weirdboyz (3010) +2 Offense tokens if already faceup and unlocked on opponent's board
	var opp_side: Array = state[1 - side_id]
	var opp_play: Array = opp_side[S.PLAY_AREA]
	var opp_unlock: Array = opp_side[S.UNIT_ABILITIES_UNLOCKED]
	for p_i in range(opp_play.size()):
		if int(opp_play[p_i]) == CardBuilder.CardID.ORKS_WEIRDBOYZ and p_i < opp_unlock.size() and bool(opp_unlock[p_i]):
			if on_event.is_valid():
				on_event.call("ability_triggered", [card_id, " Fight Through Fire declined: Opponent has active Weirdboyz!", "brain_icon"])
			return

	side[S.OFFENCE] -= 1
	side[S.DEFENCE] += 1
	var tok_idx: int = side_id * 2
	var before_o: int = int(token_pools[tok_idx])
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, 2, false, state, true, on_event)

	if on_event.is_valid():
		var gained_o: int = int(token_pools[tok_idx]) - before_o
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		on_event.call("ability_triggered", [card_id, " Fight Through Fire: Converted 1 Offense die -> Defense die and gained +%d Offense token(s)!" % gained_o, "token_icon"])
		on_event.call("dice_updated", [self_role, side[S.OFFENCE], side[S.DEFENCE], side[S.MORALE]])
		on_event.call("tokens_updated", [self_role, token_pools[tok_idx], token_pools[tok_idx + 1]])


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
	opp_side[S.UNIT_ABILITIES_UNLOCKED][round_index] = false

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


# TS Embrace the Chaos unit ability #1 (optional): Gain 1 die and retreat 1 routed friendly unit (requires >= 2 units)
static func execute_embrace_the_chaos_self_retreat(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return
	if CombatUnitOps.count_living_units(side) < 2:
		return

	# Pick lowest-tier retreatable routed unit (preferring higher materiel to save, or lowest tier)
	var retreat_target: Array = []
	var best_tier: int = 999
	for u in side[S.UNITS]:
		if u[U.HP] <= 0 or not u[U.ROUTED] or CombatUnitOps.is_unit_retreat_protected(side, u):
			continue
		if int(u[U.TIER]) < best_tier:
			best_tier = int(u[U.TIER])
			retreat_target = u
		elif int(u[U.TIER]) == best_tier and not retreat_target.is_empty() and int(u[U.MATERIEL_COST]) > int(retreat_target[U.MATERIEL_COST]):
			retreat_target = u

	if retreat_target.is_empty():
		return

	var has_log: bool = on_event.is_valid()
	var self_role: String = CombatSchema.ROLE_NAMES[side_id] if has_log else ""
	CombatEffectsGeneric.add_dice_to_pool(side, side_id, 1, 0, card_id, side, on_event)
	CombatUnitOps.retreat_unit(retreat_target, self_role, on_event, side)
	if has_log:
		on_event.call("ability_triggered", [card_id, " Embrace the Chaos: %s retreated routed %s to gain +1 die!" % [self_role, retreat_target[U.NAME]], "retreat_icon"])
		CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")


# TS Embrace the Chaos unit ability #2: Used when opponent has no routed units -> opponent declines retreat and loses 1 die
static func execute_embrace_the_chaos_opp_penalty(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var has_log: bool = on_event.is_valid()
	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var opp_role: String = CombatSchema.ROLE_NAMES[opp_id] if has_log else ""
	var round_index: int = int(state[M.ROUND_INDEX])

	# Opponent loses 1 die of his choice (preserve Morale on Round 3 tiebreak!)
	var drop_pool: int = 0
	if round_index < 2:
		if opp_side[S.MORALE] > 0:
			drop_pool = CardData.DicePoolType.MORALE
		elif opp_side[S.DEFENCE] > 0:
			drop_pool = CardData.DicePoolType.DEFENSE
		elif opp_side[S.OFFENCE] > 0:
			drop_pool = CardData.DicePoolType.OFFENSE
	else:
		if opp_side[S.DEFENCE] > 0:
			drop_pool = CardData.DicePoolType.DEFENSE
		elif opp_side[S.OFFENCE] > 0:
			drop_pool = CardData.DicePoolType.OFFENSE
		elif opp_side[S.MORALE] > 0:
			drop_pool = CardData.DicePoolType.MORALE

	if drop_pool != 0:
		CombatEffectsGeneric.remove_dice_from_pool(opp_side, opp_id, 1, drop_pool, card_id, side, on_event)
	elif has_log:
		on_event.call("ability_triggered", [card_id, " Embrace the Chaos: %s declined retreat and has 0 dice to lose." % opp_role, "skip_icon"])


# Legacy alias kept for compatibility
static func execute_embrace_the_chaos_unit_ability(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	execute_embrace_the_chaos_opp_penalty(fx, token_pools, side, side_id, card_id, units_valid, on_event)


# TS Riddled by Dust general ability: opponent reveals a card from hand (random R1/R2, fewest Off+Def icons R3),
# must play it next round, and TS gains its icons this round.
static func execute_riddled_by_dust_general_ability(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var opp_hand: Array = opp_side[S.HAND]
	if opp_hand.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Riddled by Dust skipped: Opponent has no cards in hand.", "skip_icon"])
		return

	var card_db: Dictionary = state[M.CARD_DB]
	var rng: RandomNumberGenerator = state[M.RNG]
	var round_index: int = state[M.ROUND_INDEX]
	var chosen_card_id: int = 0

	if round_index == 2:
		# Round 3: extra icons expire before final tiebreaker, so opponent minimizes Offense + Defense icons only!
		var min_icons: int = 9999
		var best_ids: Array[int] = []
		for cid in opp_hand:
			var cid_int: int = int(cid)
			var c_data = card_db.get(cid_int)
			var total_icons: int = (int(c_data[CardField.OFFENCE]) + int(c_data[CardField.DEFENCE])) if c_data != null else 0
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

	var base_idx: int = side_id * 2
	var before_d: int = token_pools[base_idx + 1]
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, rolled_offense, false, side[S.PARENT_STATE], true, on_event)

	if on_event.is_valid():
		var gained_d: int = token_pools[base_idx + 1] - before_d
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		if gained_d > 0:
			on_event.call("ability_triggered", [card_id, " Holy Trinity: Gained +%d Defense token(s) from opponent's rerolled Offense dice!" % gained_d, "token_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " Holy Trinity: Defense token gain suppressed this round.", "x_icon"])
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


# SoB Sanctified Charge single step (used twice inside C.choice): pool <= 0 gains 1 die; pool 1/2/3 rerolls 1 die of that pool.
# fx[Fx.VALUE] == 1 resets card_rolled_dice snapshot; == 2 accumulates into it for Unit ability.
static func execute_sanctified_charge_step(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var step_num: int = int(fx[Fx.VALUE])
	var pool_type: int = int(fx[Fx.POOL])
	var rng: RandomNumberGenerator = state[M.RNG]
	var snaps: Dictionary = CombatSchema.get_snapshots(side)
	var rolled: Array
	if step_num <= 1 or not snaps.has("card_rolled_dice"):
		rolled = [0, 0, 0]
		snaps["card_rolled_dice"] = rolled
	else:
		rolled = snaps["card_rolled_dice"]

	var did_roll: bool = false
	var action_desc: String = ""
	if pool_type <= 0:
		if CombatUnitOps.get_dice_headroom(side) > 0:
			did_roll = true
			action_desc = "Gained 1 die"
	else:
		var stat_idx: int = CombatSchema.STAT_BY_POOL.get(pool_type, -1)
		if stat_idx != -1 and side[stat_idx] > 0:
			side[stat_idx] -= 1
			did_roll = true
			action_desc = "Rerolled 1 %s die" % CombatSchema.STAT_LABELS[stat_idx]

	if not did_roll:
		return

	var face: int = CombatSchema.roll_custom_die_index(rng)
	side[face] += 1
	rolled[face] = int(rolled[face]) + 1

	if on_event.is_valid():
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var face_sym: String = "⚔️" if face == 0 else ("🛡️" if face == 1 else "🎖️")
		on_event.call("ability_triggered", [card_id, " Sanctified Charge: %s -> rolled %s!" % [action_desc, face_sym], "dice_icon"])
		on_event.call("dice_updated", [self_role, side[S.OFFENCE], side[S.DEFENCE], side[S.MORALE]])
		CombatTelemetry.log_current_dice_pools(on_event, state[M.ATTACKER], state[M.DEFENDER], "Sanctified Charge")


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
	var base_idx: int = side_id * 2
	var before_o: int = token_pools[base_idx]
	var before_d: int = token_pools[base_idx + 1]
	if rolled_o > 0:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, rolled_o, false, state, true, on_event)
	if rolled_d > 0:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, rolled_d, false, state, true, on_event)

	if on_event.is_valid() and (rolled_o > 0 or rolled_d > 0):
		var gain_o: int = token_pools[base_idx] - before_o
		var gain_d: int = token_pools[base_idx + 1] - before_d
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		if gain_o > 0 or gain_d > 0:
			on_event.call("ability_triggered", [card_id, " Sanctified Charge Unit: Awarded +%d Offense / +%d Defense token(s)!" % [gain_o, gain_d], "token_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " Sanctified Charge Unit: Token gains suppressed this round.", "x_icon"])
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])

	if rolled_m > 0:
		CombatEffectsGeneric.add_dice_to_pool(side, side_id, rolled_m, 0, card_id, side, on_event)


# SoB Martyr's Immolation general ability: gain 3 (Defense) unless opponent spends 1 die of choice (if he does, Sisters gains 1 [Morale])
static func execute_martyrs_immolation_general_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var opp_spendable_dice: int = CombatEffectsGeneric.get_spendable_dice_count(opp_side)
	var def_useless: bool = CombatUnitOps.is_damage_immunity_active(side) or side[S.CANNOT_GAIN_DEF_TOKENS]
	var should_spend: bool = false
	var round_index: int = int(state[M.ROUND_INDEX])

	if not def_useless and opp_spendable_dice >= 1:
		var card_db: Dictionary = state[M.CARD_DB]
		var my_icons: Array = CombatUnitOps.get_live_card_icons(side, card_db, round_index)
		var opp_icons: Array = CombatUnitOps.get_live_card_icons(opp_side, card_db, round_index)
		var ign_off: bool = state[M.IGNORE_OFFENCE_DICE]
		var my_def: int = side[S.DEFENCE] + my_icons[IconSlot.DEFENCE] + int(token_pools[side_id * 2 + 1]) + side[S.EXTRA_ICONS][IconSlot.DEFENCE]
		var opp_off: int = (0 if ign_off else int(opp_side[S.OFFENCE])) + opp_icons[IconSlot.OFFENCE] + int(token_pools[opp_id * 2]) + opp_side[S.EXTRA_ICONS][IconSlot.OFFENCE]
		var dmg_without: int = maxi(0, opp_off - my_def)
		var dmg_with: int = maxi(0, opp_off - (my_def + 3))
		var preserved: int = dmg_without - dmg_with
		if preserved > 0:
			var min_my_hp: int = 999
			var total_my_hp: int = 0
			for u in side[S.UNITS]:
				if u[U.HP] > 0:
					total_my_hp += int(u[U.HP])
					if u[U.HP] < min_my_hp:
						min_my_hp = int(u[U.HP])
			var non_morale_dice: int = opp_side[S.OFFENCE] + opp_side[S.DEFENCE]
			if round_index == 2:
				# On Round 3, gifting Sisters +1 [Morale] hurts tiebreaker; only spend if it wipes Sisters OR opponent can spend a non-Morale die to secure a kill
				if dmg_without >= total_my_hp or (non_morale_dice >= 1 and dmg_without >= min_my_hp and dmg_with < min_my_hp):
					should_spend = true
			else:
				if preserved >= 2 or (dmg_without >= min_my_hp and dmg_with < min_my_hp):
					should_spend = true

	if should_spend:
		CombatEffectsGeneric.spend_any_dice(opp_side, opp_id, 1, card_id, side, on_event, round_index < 2)
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Martyr's Immolation: %s spent 1 die to deny 3 Defense tokens! %s gains 1 Morale die." % [CombatSchema.ROLE_NAMES[opp_id], CombatSchema.ROLE_NAMES[side_id]], "dice_icon"])
		CombatEffectsGeneric.add_dice_to_pool(side, side_id, 1, CardData.DicePoolType.MORALE, card_id, side, on_event)
	else:
		var base_idx: int = side_id * 2
		var before_d: int = token_pools[base_idx + 1]
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, 3, false, state, true, on_event)
		if on_event.is_valid():
			var gain_d: int = token_pools[base_idx + 1] - before_d
			var self_role: String = CombatSchema.ROLE_NAMES[side_id]
			if gain_d > 0:
				on_event.call("ability_triggered", [card_id, " Martyr's Immolation: %s declined spending a die! %s gained +%d Defense tokens." % [CombatSchema.ROLE_NAMES[opp_id], self_role, gain_d], "token_icon"])
			else:
				on_event.call("ability_triggered", [card_id, " Martyr's Immolation: %s declined spending a die (Defense token gain suppressed)." % CombatSchema.ROLE_NAMES[opp_id], "x_icon"])
			on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


# SoB Martyr's Immolation unit ability (Exorcist / Apocalypse Battleship branch ONLY): +2 Offense tokens + retain 1 Offense token per unit destroyed this round
static func execute_martyrs_immolation_unit_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var base_idx: int = side_id * 2
	var before_o: int = token_pools[base_idx]
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, 2, false, state, true, on_event)
	# Passive retention belongs ONLY to Exorcist / Grand Cruiser
	side[S.KEEP_OFF_TOKENS_ON_DESTROY_CARD] = card_id

	if on_event.is_valid():
		var gain_o: int = token_pools[base_idx] - before_o
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		if gain_o > 0:
			on_event.call("ability_triggered", [card_id, " Martyr's Immolation (Exorcist/Battleship): %s gained +%d Offense tokens (plus retention on kills)!" % [self_role, gain_o], "token_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " Martyr's Immolation (Exorcist/Battleship): Offense token gain suppressed (retention on kills still primed).", "token_icon"])
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


# SoB Armoured in Faith unit ability (Exorcist / Apocalypse Battleship branch): if more [M] than opponent -> opponent routs 1
static func execute_armoured_in_faith_unit_ability(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var opp_routable: Array = CombatUnitOps.find_lowest_tier_routable_unit(opp_side)
	if side[S.MORALE] > opp_side[S.MORALE] and not opp_routable.is_empty():
		opp_routable[U.ROUTED] = true
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Armoured in Faith (Exorcist/Battleship): Higher Morale! %s forced to rout %s." % [CombatSchema.ROLE_NAMES[opp_id], opp_routable[U.NAME]], "routed_icon"])
			on_event.call("unit_routed", [CombatSchema.ROLE_NAMES[opp_id], opp_routable[U.NAME], 0])
			CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
		CombatEffectsGeneric.check_spend_dice_to_destroy_routed(opp_side, opp_id, opp_routable, state, on_event)
	elif on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Armoured in Faith skipped: Higher Morale or routable enemy unit condition not met.", "skip_icon"])


# ==============================================================================
# ADEPTUS MECHANICUS
# ==============================================================================

# AdMech Tech-Priest Engineer legacy resolver (kept for compatibility; card now uses C.choice with GAIN_OFF_AND_DEF_TOKENS)
static func execute_tech_priest_engineer_general_ability(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	if not side[S.CANNOT_RALLY_OR_REINFORCE] and CombatUnitOps.has_any_routed_units(side):
		CombatEffectsGeneric.execute_rally([CardData.EffectType.RALLY, 0, 1], token_pools, side, side_id, card_id, units_valid, on_event)
		return
	CombatEffectsGeneric.execute_gain_off_and_def_tokens(fx, token_pools, side, side_id, card_id, units_valid, on_event)


# AdMech Sicarian Ruststalkers unit branch: gain Offense tokens equal to highest unrouted friendly unit's command level
static func execute_gain_offense_equal_to_max_unrouted_tier(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var max_tier: int = 0
	var best_unit_name: String = ""

	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and not unit[U.ROUTED] and unit[U.TIER] > max_tier:
			max_tier = unit[U.TIER]
			best_unit_name = unit[U.NAME]

	if max_tier <= 0:
		return

	var base_idx: int = side_id * 2
	var before_o: int = token_pools[base_idx]
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, max_tier, false, side[S.PARENT_STATE], true, on_event)
	if on_event.is_valid():
		var gain_o: int = token_pools[base_idx] - before_o
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		if gain_o > 0:
			on_event.call("ability_triggered", [card_id, " Sicarian Ruststalkers: Chose unrouted %s (CL %d) -> gained +%d Offense token(s)!" % [best_unit_name, max_tier, gain_o], "token_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " Sicarian Ruststalkers: Offense token gain suppressed this round.", "x_icon"])
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


# AdMech Sicarian Ruststalkers legacy resolver
static func execute_sicarian_ruststalkers_unit_ability(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var max_tier: int = 0
	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and not unit[U.ROUTED] and unit[U.TIER] > max_tier:
			max_tier = unit[U.TIER]

	if max_tier >= 1 and not side[S.CANNOT_GAIN_OFF_TOKENS] and not CombatUnitOps.is_damage_immunity_active(side):
		execute_gain_offense_equal_to_max_unrouted_tier(fx, token_pools, side, side_id, card_id, units_valid, on_event)
	else:
		CombatEffectsGeneric.add_dice_to_pool(side, side_id, 1, CardData.DicePoolType.MORALE, card_id, side, on_event)


# AdMech Siphoned Vigour general ability 1 legacy resolver
static func execute_siphoned_vigour_rally_or_convert_morale(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	if not side[S.CANNOT_RALLY_OR_REINFORCE] and CombatUnitOps.has_any_routed_units(side):
		CombatEffectsGeneric.execute_rally([CardData.EffectType.RALLY, 0, 1], token_pools, side, side_id, card_id, units_valid, on_event)
		return

	CombatEffectsGeneric.convert_dice_in_pool(side, side_id, 1, CardData.DicePoolType.MORALE, card_id, side, on_event, CardData.DicePoolType.RANDOM)


# ==============================================================================
# DARK ELDAR
# ==============================================================================

# DE Prey on the Weak general ability legacy resolver
static func execute_prey_on_the_weak_general_ability(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var spendable_dice: int = CombatEffectsGeneric.get_spendable_dice_count(side)
	if not side[S.CANNOT_RALLY_OR_REINFORCE] and CombatUnitOps.has_any_routed_units(side) and spendable_dice >= 1:
		CombatEffectsGeneric.execute_spend_any_die_to_rally(fx, token_pools, side, side_id, card_id, units_valid, on_event)
		return

	CombatEffectsGeneric.add_dice_to_pool(side, side_id, 1, CardData.DicePoolType.OFFENSE, card_id, side, on_event)


# DE Winged Strike general ability legacy resolver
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
		var base_idx: int = side_id * 2
		var before_o: int = token_pools[base_idx]
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, 1, false, state, true, on_event)
		if on_event.is_valid():
			var gain_o: int = token_pools[base_idx] - before_o
			var self_role: String = CombatSchema.ROLE_NAMES[side_id]
			if gain_o > 0:
				on_event.call("ability_triggered", [card_id, " Winged Strike: %s gained +%d Offense token." % [self_role, gain_o], "token_icon"])
			else:
				on_event.call("ability_triggered", [card_id, " Winged Strike: Offense token gain suppressed.", "x_icon"])
			on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


# DE Ecstatic Carnage unit branch (used inside C.choice): spend 1 die -> gain 1 specific die + 1 specific token
static func execute_ecstatic_carnage_spend_for_die_and_token(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	if CombatEffectsGeneric.get_spendable_dice_count(side) < 1:
		return

	var gain_die: int = int(fx[Fx.GAIN_DICE_TYPE])
	var gain_tok: int = CombatUnitOps.validate_token_type(int(fx[Fx.GAIN_TOKEN_TYPE]))
	var round_index: int = int(state[M.ROUND_INDEX])
	CombatEffectsGeneric.spend_any_dice(side, side_id, 1, card_id, side, on_event, round_index < 2)
	CombatEffectsGeneric.add_dice_to_pool(side, side_id, 1, gain_die, card_id, side, on_event)

	var base_idx: int = side_id * 2
	var tok_idx: int = base_idx + (0 if gain_tok == CardData.CombatTokenType.OFFENSE else 1)
	var before_tok: int = token_pools[tok_idx]
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, gain_tok, 1, false, state, true, on_event)

	if on_event.is_valid():
		var gain_t: int = token_pools[tok_idx] - before_tok
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var die_lbl: String = CombatSchema.POOL_LABELS.get(gain_die, "")
		var tok_lbl: String = "Offense" if gain_tok == CardData.CombatTokenType.OFFENSE else "Defense"
		on_event.call("ability_triggered", [card_id, " Ecstatic Carnage: Spent 1 die -> gained 1 %s die + %d %s token!" % [die_lbl, gain_t, tok_lbl], "dice_icon"])
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


# DE Ecstatic Carnage legacy resolver
static func execute_ecstatic_carnage_unit_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return
	if CombatUnitOps.is_damage_immunity_active(side) or CombatEffectsGeneric.get_spendable_dice_count(side) < 1:
		return
	var pick_off_die: bool = false
	if side[S.CANNOT_GAIN_DEF_TOKENS]:
		pick_off_die = false
	elif side[S.CANNOT_GAIN_OFF_TOKENS]:
		pick_off_die = true
	else:
		pick_off_die = (CombatSchema.rand_index(2, state[M.RNG]) == 0)
	var tmp_fx: Array = [0, 0, 1, 0, 1, [], -1, 0, 0, CardData.CombatTokenType.DEFENSE if pick_off_die else CardData.CombatTokenType.OFFENSE, [], -1, [], CardData.DicePoolType.OFFENSE if pick_off_die else CardData.DicePoolType.DEFENSE, -1]
	execute_ecstatic_carnage_spend_for_die_and_token(tmp_fx, token_pools, side, side_id, card_id, units_valid, on_event)


# DE Harrowing Embrace unit ability: if fewer [M] than opponent -> opponent loses 1 [M]; else gain 2 (B) and 1 (S)
static func execute_harrowing_embrace_unit_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]

	if side[S.MORALE] < opp_side[S.MORALE]:
		CombatEffectsGeneric.remove_dice_from_pool(opp_side, opp_id, 1, CardData.DicePoolType.MORALE, card_id, side, on_event)
	else:
		var base_idx: int = side_id * 2
		var before_o: int = token_pools[base_idx]
		var before_d: int = token_pools[base_idx + 1]
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, 2, false, state, true, on_event)
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, 1, false, state, true, on_event)
		if on_event.is_valid():
			var gain_o: int = token_pools[base_idx] - before_o
			var gain_d: int = token_pools[base_idx + 1] - before_d
			var self_role: String = CombatSchema.ROLE_NAMES[side_id]
			if gain_o > 0 or gain_d > 0:
				on_event.call("ability_triggered", [card_id, " Harrowing Embrace: %s gained +%d Offense and +%d Defense tokens!" % [self_role, gain_o, gain_d], "token_icon"])
			else:
				on_event.call("ability_triggered", [card_id, " Harrowing Embrace: Token gains suppressed this round.", "x_icon"])
			on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


# DE Malicious Frenzy general ability: always spend 1 die (Morale first) for +2 O and +2 D when BOTH token types are unblocked & no damage immunity; otherwise take unblocked +2 tokens for free
static func execute_malicious_frenzy_general_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var self_role: String = CombatSchema.ROLE_NAMES[side_id]
	var base_idx: int = side_id * 2
	var can_spend_for_both: bool = CombatEffectsGeneric.get_spendable_dice_count(side) >= 1 \
		and not CombatUnitOps.is_damage_immunity_active(side) \
		and not side[S.CANNOT_GAIN_OFF_TOKENS] \
		and not side[S.CANNOT_GAIN_DEF_TOKENS]

	if can_spend_for_both:
		CombatEffectsGeneric.spend_any_dice(side, side_id, 1, card_id, side, on_event, true)
		var before_o: int = token_pools[base_idx]
		var before_d: int = token_pools[base_idx + 1]
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, 2, false, state, true, on_event)
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, 2, false, state, true, on_event)
		if on_event.is_valid():
			var gain_o: int = token_pools[base_idx] - before_o
			var gain_d: int = token_pools[base_idx + 1] - before_d
			on_event.call("ability_triggered", [card_id, " Malicious Frenzy: %s spent 1 die -> gained +%d Offense and +%d Defense tokens!" % [self_role, gain_o, gain_d], "token_icon"])
			on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])
		return

	if side[S.CANNOT_GAIN_OFF_TOKENS] and side[S.CANNOT_GAIN_DEF_TOKENS]:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Malicious Frenzy: All token gains suppressed this round.", "x_icon"])
		return

	var pick_off: bool
	if side[S.CANNOT_GAIN_DEF_TOKENS]:
		pick_off = true
	elif side[S.CANNOT_GAIN_OFF_TOKENS]:
		pick_off = false
	else:
		pick_off = (CombatSchema.rand_index(2, state[M.RNG]) == 0)

	var tok_type: int = CardData.CombatTokenType.OFFENSE if pick_off else CardData.CombatTokenType.DEFENSE
	var tok_idx: int = base_idx + (0 if pick_off else 1)
	var before_t: int = token_pools[tok_idx]
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, tok_type, 2, false, state, true, on_event)
	if on_event.is_valid():
		var gain_t: int = token_pools[tok_idx] - before_t
		var label: String = "Offense" if pick_off else "Defense"
		on_event.call("ability_triggered", [card_id, " Malicious Frenzy: %s took free +%d %s tokens." % [self_role, gain_t, label], "token_icon"])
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
		var opp_base: int = opp_id * 2
		var before_o: int = token_pools[opp_base]
		CombatUnitOps.gain_or_lose_tokens(token_pools, opp_id, CardData.CombatTokenType.OFFENSE, 1, false, state, true, on_event)
		if on_event.is_valid():
			var gain_o: int = token_pools[opp_base] - before_o
			var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
			on_event.call("ability_triggered", [card_id, " Sanctioned Psyker: %s spent 1 Offense die for +%d Offense token to protect Defense dice." % [opp_role, gain_o], "dice_icon"])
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
	var base_idx: int = side_id * 2
	var before_o: int = token_pools[base_idx]
	var before_d: int = token_pools[base_idx + 1]
	if off_gain > 0:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, off_gain, false, state, true, on_event)
	if def_gain > 0:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, def_gain, false, state, true, on_event)

	if on_event.is_valid() and (off_gain > 0 or def_gain > 0):
		var actual_o: int = token_pools[base_idx] - before_o
		var actual_d: int = token_pools[base_idx + 1] - before_d
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		on_event.call("ability_triggered", [card_id, " Sanctioned Psyker: Opponent rolled %d⚔️/%d🛡️ -> %s gained +%d Offense / +%d Defense tokens!" % [added_o, added_d, self_role, actual_o, actual_d], "token_icon"])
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
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, -2, true, state, true, on_event)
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
		var base_idx: int = side_id * 2
		var before_o: int = token_pools[base_idx]
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, 1, false, side[S.PARENT_STATE], true, on_event)
		if on_event.is_valid():
			var gain_o: int = token_pools[base_idx] - before_o
			var self_role: String = CombatSchema.ROLE_NAMES[side_id]
			if gain_o > 0:
				on_event.call("ability_triggered", [card_id, " Deep Strike: No non-Offense dice to convert -> %s gained +%d Offense token." % [self_role, gain_o], "token_icon"])
			else:
				on_event.call("ability_triggered", [card_id, " Deep Strike: Offense token gain suppressed.", "x_icon"])
			on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])
