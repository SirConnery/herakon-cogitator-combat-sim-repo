extends Object
class_name CombatEffectsGeneric

const Side = CombatSchema.Side
const Stat = CombatSchema.Stat
const U = CombatSchema.U
const Fx = CombatSchema.Fx
const CardField = CombatSchema.CardField
const TokenSlot = CombatSchema.TokenSlot
const IconSlot = CombatSchema.IconSlot


# ==============================================================================
# SHARED DICE & ROUT POOL PIPELINES (Also used by CombatEffectsFaction)
# ==============================================================================

static func add_dice_to_pool(target_side: Dictionary, target_role: String, requested_val: int, pool_type: int, card_id: int, original_side: Dictionary, on_event: Callable) -> void:
	var current_total_dice: int = target_side[Stat.OFFENCE] + target_side[Stat.DEFENCE] + target_side[Stat.MORALE]
	var allowed_val: int = min(requested_val, 8 - current_total_dice)

	if allowed_val <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Gain skipped: %s is already at the maximum 8 dice cap." % target_role, "reroll_icon"])
		return

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, "Resolved GAIN_DICE (Allowed: %d out of %d for %s)" % [allowed_val, requested_val, target_role], "dice_icon"])

	var b_offence := 0
	var b_defence := 0
	var b_morale := 0

	if pool_type == 0:
		for d in range(allowed_val):
			match CombatSchema.roll_custom_die_index():
				0: b_offence += 1
				1: b_defence += 1
				2: b_morale += 1
	else:
		match pool_type:
			1: b_offence = allowed_val
			2: b_defence = allowed_val
			3: b_morale = allowed_val

	if on_event.is_valid():
		on_event.call("bonus_dice_rolled", [target_role, b_offence, b_defence, b_morale])

	target_side[Stat.OFFENCE] += b_offence
	target_side[Stat.DEFENCE] += b_defence
	target_side[Stat.MORALE] += b_morale

	if on_event.is_valid():
		on_event.call("dice_updated", [target_role, target_side[Stat.OFFENCE], target_side[Stat.DEFENCE], target_side[Stat.MORALE]])

		var parent_state: Dictionary = original_side.get("parent_state", {})
		if not parent_state.is_empty():
			var atk_side: Dictionary = parent_state.get(Side.ATTACKER, {})
			var def_side: Dictionary = parent_state.get(Side.DEFENDER, {})
			if not atk_side.is_empty() and not def_side.is_empty():
				CombatTelemetry.log_current_dice_pools(on_event, atk_side, def_side, "Dice Gain")


static func remove_dice_from_pool(target_side: Dictionary, target_role: String, requested_val: int, pool_type: int, card_id: int, original_side: Dictionary, on_event: Callable) -> void:
	var raw_loss_count: int = abs(requested_val)

	var b_offence := 0
	var b_defence := 0
	var b_morale := 0

	if pool_type == 0:
		var active_dice_lottery: Array[int] = []
		for i in range(target_side[Stat.OFFENCE]): active_dice_lottery.append(1)
		for i in range(target_side[Stat.DEFENCE]): active_dice_lottery.append(2)
		for i in range(target_side[Stat.MORALE]):  active_dice_lottery.append(3)

		if active_dice_lottery.is_empty():
			if on_event.is_valid():
				on_event.call("ability_triggered", [card_id, " Loss skipped: %s has no dice to lose." % target_role, "reroll_icon"])
			return

		var total_to_remove: int = min(raw_loss_count, active_dice_lottery.size())
		for d in range(total_to_remove):
			var random_idx := randi() % active_dice_lottery.size()
			match active_dice_lottery.pop_at(random_idx):
				1: b_offence += 1
				2: b_defence += 1
				3: b_morale += 1
	else:
		match pool_type:
			1: b_offence = min(raw_loss_count, target_side[Stat.OFFENCE])
			2: b_defence = min(raw_loss_count, target_side[Stat.DEFENCE])
			3: b_morale = min(raw_loss_count, target_side[Stat.MORALE])

	var total_dropped := b_offence + b_defence + b_morale
	if total_dropped <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Loss skipped: Specified pools on %s are already completely empty." % target_role, "reroll_icon"])
		return

	target_side[Stat.OFFENCE] -= b_offence
	target_side[Stat.DEFENCE] -= b_defence
	target_side[Stat.MORALE] -= b_morale

	if on_event.is_valid():
		on_event.call("dice_lost", [card_id, target_role, b_offence, b_defence, b_morale])
		on_event.call("dice_updated", [target_role, target_side[Stat.OFFENCE], target_side[Stat.DEFENCE], target_side[Stat.MORALE]])

		var parent_state: Dictionary = original_side.get("parent_state", {})
		if not parent_state.is_empty():
			var atk_side: Dictionary = parent_state.get(Side.ATTACKER, {})
			var def_side: Dictionary = parent_state.get(Side.DEFENDER, {})
			if not atk_side.is_empty() and not def_side.is_empty():
				CombatTelemetry.log_current_dice_pools(on_event, atk_side, def_side, "Dice Loss")


static func convert_dice_in_pool(target_side: Dictionary, target_role: String, max_to_convert: int, target_pool_type: int, card_id: int, original_side: Dictionary, on_event: Callable, source_pool_type: int = -1) -> void:
	var stat_map := {1: Stat.OFFENCE, 2: Stat.DEFENCE, 3: Stat.MORALE}
	if not target_pool_type in stat_map:
		return

	var target_stat: int = stat_map[target_pool_type]
	var converted_count := 0
	var stripped_counts := {Stat.OFFENCE: 0, Stat.DEFENCE: 0, Stat.MORALE: 0}

	for conversion in range(max_to_convert):
		var best_source_stat := -1

		if source_pool_type in stat_map:
			var constrained_stat: int = stat_map[source_pool_type]
			if target_side[constrained_stat] > 0 and constrained_stat != target_stat:
				best_source_stat = constrained_stat
		else:
			var max_available_dice := 0
			for src_stat in [Stat.OFFENCE, Stat.DEFENCE, Stat.MORALE]:
				if src_stat == target_stat:
					continue
				if target_side[src_stat] > max_available_dice:
					max_available_dice = target_side[src_stat]
					best_source_stat = src_stat

		if best_source_stat == -1 or target_side[best_source_stat] <= 0:
			break

		target_side[best_source_stat] -= 1
		target_side[target_stat] += 1
		stripped_counts[best_source_stat] += 1
		converted_count += 1

	if converted_count > 0 and on_event.is_valid():
		var labels := {Stat.OFFENCE: "Offense", Stat.DEFENCE: "Defense", Stat.MORALE: "Morale"}

		for stat_key in stripped_counts:
			var amount_converted: int = stripped_counts[stat_key]
			if amount_converted > 0:
				on_event.call("dice_converted", [
					card_id,
					target_role,
					amount_converted,
					labels[stat_key],
					amount_converted,
					labels[target_stat]
				])

		on_event.call("dice_updated", [target_role, target_side[Stat.OFFENCE], target_side[Stat.DEFENCE], target_side[Stat.MORALE]])

		var parent_state: Dictionary = original_side.get("parent_state", {})
		if not parent_state.is_empty():
			var atk_side: Dictionary = parent_state.get(Side.ATTACKER, {})
			var def_side: Dictionary = parent_state.get(Side.DEFENDER, {})
			if not atk_side.is_empty() and not def_side.is_empty():
				CombatTelemetry.log_current_dice_pools(on_event, atk_side, def_side, "Conversion")


static func convert_dice_to_random_different_dice(target_side: Dictionary, target_role: String, max_to_convert: int, source_pool_type: int, card_id: int, original_side: Dictionary, on_event: Callable) -> void:
	var stat_map := {1: Stat.OFFENCE, 2: Stat.DEFENCE, 3: Stat.MORALE}
	if not source_pool_type in stat_map:
		return

	var source_stat: int = stat_map[source_pool_type]
	var actual_convert_count: int = min(max_to_convert, target_side[source_stat])

	if actual_convert_count <= 0:
		if on_event.is_valid():
			var text_labels := {1: "Offense", 2: "Defense", 3: "Morale"}
			on_event.call("ability_triggered", [card_id, "Conversion skipped: 0 %s dice available on %s's side." % [text_labels[source_pool_type], target_role], "skip_icon"])
		return

	var alternative_stats: Array[int] = []
	for pool_key in stat_map.keys():
		if pool_key != source_pool_type:
			alternative_stats.append(stat_map[pool_key])

	var added_counts := {Stat.OFFENCE: 0, Stat.DEFENCE: 0, Stat.MORALE: 0}
	target_side[source_stat] -= actual_convert_count

	for iteration in range(actual_convert_count):
		var chosen_stat: int = alternative_stats[randi() % alternative_stats.size()]
		target_side[chosen_stat] += 1
		added_counts[chosen_stat] += 1

	if on_event.is_valid():
		var labels := {Stat.OFFENCE: "Offense", Stat.DEFENCE: "Defense", Stat.MORALE: "Morale"}

		for stat_key in added_counts:
			var gained_count: int = added_counts[stat_key]
			if gained_count > 0:
				on_event.call("dice_converted", [
					card_id,
					target_role,
					gained_count,
					labels[source_stat],
					gained_count,
					labels[stat_key]
				])

		on_event.call("dice_updated", [target_role, target_side[Stat.OFFENCE], target_side[Stat.DEFENCE], target_side[Stat.MORALE]])

		var parent_state: Dictionary = original_side.get("parent_state", {})
		if not parent_state.is_empty():
			var atk_side: Dictionary = parent_state.get(Side.ATTACKER, {})
			var def_side: Dictionary = parent_state.get(Side.DEFENDER, {})
			if not atk_side.is_empty() and not def_side.is_empty():
				CombatTelemetry.log_current_dice_pools(on_event, atk_side, def_side, "Conversion")


static func reroll_dice_in_pool(target_side: Dictionary, target_role: String, val: int, pool_type: int, card_id: int, on_event: Callable) -> void:
	var current_o: int = target_side[Stat.OFFENCE]
	var current_d: int = target_side[Stat.DEFENCE]
	var current_m: int = target_side[Stat.MORALE]

	var is_all_flush := (val == -1)
	var actual_reroll_count := 0
	var removed_o := 0
	var removed_d := 0
	var removed_m := 0
	var pool_label := "Random"

	if pool_type == 0:
		var total_dice := current_o + current_d + current_m
		actual_reroll_count = total_dice if is_all_flush else min(val, total_dice)
		if actual_reroll_count <= 0:
			return

		var flat_pool: Array[int] = []
		for i in range(current_o): flat_pool.append(0)
		for i in range(current_d): flat_pool.append(1)
		for i in range(current_m): flat_pool.append(2)

		for iteration in range(actual_reroll_count):
			var picked_idx := randi() % flat_pool.size()
			match flat_pool.pop_at(picked_idx):
				0: removed_o += 1
				1: removed_d += 1
				2: removed_m += 1
	else:
		match pool_type:
			1:
				actual_reroll_count = current_o if is_all_flush else min(val, current_o)
				removed_o = actual_reroll_count
				pool_label = "Offense"
			2:
				actual_reroll_count = current_d if is_all_flush else min(val, current_d)
				removed_d = actual_reroll_count
				pool_label = "Defense"
			3:
				actual_reroll_count = current_m if is_all_flush else min(val, current_m)
				removed_m = actual_reroll_count
				pool_label = "Morale"

		if actual_reroll_count <= 0:
			if is_all_flush and on_event.is_valid():
				on_event.call("ability_triggered", [
					card_id,
					"Reroll skipped: %s has 0 %s dice to clear." % [target_role, pool_label],
					"skip_icon"
				])
			return

	target_side[Stat.OFFENCE] -= removed_o
	target_side[Stat.DEFENCE] -= removed_d
	target_side[Stat.MORALE] -= removed_m

	var added_o := 0
	var added_d := 0
	var added_m := 0

	for iteration in range(actual_reroll_count):
		match CombatSchema.roll_custom_die_index():
			0: added_o += 1
			1: added_d += 1
			2: added_m += 1

	target_side[Stat.OFFENCE] += added_o
	target_side[Stat.DEFENCE] += added_d
	target_side[Stat.MORALE] += added_m

	if on_event.is_valid():
		on_event.call("batch_dice_roll", [
			card_id,
			target_role,
			is_all_flush,
			actual_reroll_count,
			pool_label,
			removed_o, removed_d, removed_m,
			added_o, added_d, added_m
		])
		on_event.call("dice_updated", [target_role, target_side[Stat.OFFENCE], target_side[Stat.DEFENCE], target_side[Stat.MORALE]])


static func perform_rout_or_spend_tax(opp_side: Dictionary, opp_role: String, target_stat: int, penalty_amount: int, card_id: int, parent_state: Dictionary, on_event: Callable) -> void:
	if opp_side.get(target_stat, 0) >= penalty_amount:
		opp_side[target_stat] -= penalty_amount

		if on_event.is_valid():
			var target_label := "Offence" if target_stat == Stat.OFFENCE else ("Defence" if target_stat == Stat.DEFENCE else "Morale")
			on_event.call("ability_triggered", [card_id, "Tax Paid: %s spent %d %s dice to prevent unit routing." % [opp_role, penalty_amount, target_label], "tax_icon"])
			on_event.call("dice_updated", [opp_role, opp_side[Stat.OFFENCE], opp_side[Stat.DEFENCE], opp_side[Stat.MORALE]])
	else:
		var target_unit := CombatUnitOps.find_lowest_tier_unrouted_unit(opp_side["units"])
		if not target_unit.is_empty():
			target_unit[U.ROUTED] = true

			if on_event.is_valid():
				on_event.call("ability_triggered", [card_id, " Insufficient dice pool! Forced routing resolved on %s." % target_unit[U.NAME], "axe_icon"])
				on_event.call("unit_routed", [opp_role, target_unit[U.NAME], 0])

			CombatTelemetry.log_current_army_statuses(parent_state, on_event, "damage_step")


static func queue_delayed_effect_until_start_of_damage_step(state: Dictionary, fx: Array, token_pools: Array, side: Dictionary, role_label: String, active_card_id: int, has_valid_units: bool, on_event: Callable) -> void:
	if not state.has("delayed_effects_start_of_damage_step"):
		state["delayed_effects_start_of_damage_step"] = []

	state["delayed_effects_start_of_damage_step"].append({
		"fx": fx,
		"token_pools": token_pools,
		"side": side,
		"role_label": role_label,
		"active_card_id": active_card_id,
		"has_valid_units": has_valid_units,
		"on_event": on_event
	})


static func queue_delayed_effect_until_end_of_damage_step(state: Dictionary, fx: Array, token_pools: Array, side: Dictionary, role_label: String, active_card_id: int, has_valid_units: bool, on_event: Callable) -> void:
	if not state.has("delayed_effects_end_of_damage_step"):
		state["delayed_effects_end_of_damage_step"] = []

	state["delayed_effects_end_of_damage_step"].append({
		"fx": fx,
		"token_pools": token_pools,
		"side": side,
		"role_label": role_label,
		"active_card_id": active_card_id,
		"has_valid_units": has_valid_units,
		"on_event": on_event
	})


# ==============================================================================
# GENERIC DICE EFFECTS
# ==============================================================================

static func execute_gain_dice(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var target_type: int = fx[Fx.TARGET]
	var requested_val: int = fx[Fx.VALUE]

	var target_side := side
	var target_role := role
	if target_type != 0:
		target_role = CombatSchema.get_opponent_role(role)
		target_side = CombatSchema.get_opponent_side(side, role)
	if target_side.is_empty(): return

	add_dice_to_pool(target_side, target_role, requested_val, 0, card_id, side, on_event)


static func execute_gain_specific_dice(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var target_type: int = fx[Fx.TARGET]
	var requested_val: int = fx[Fx.VALUE]
	var pool_type: int = fx[Fx.POOL]

	var target_side := side
	var target_role := role
	if target_type != 0:
		target_role = CombatSchema.get_opponent_role(role)
		target_side = CombatSchema.get_opponent_side(side, role)
	if target_side.is_empty(): return

	add_dice_to_pool(target_side, target_role, requested_val, pool_type, card_id, side, on_event)


static func execute_lose_dice(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var target_type: int = fx[Fx.TARGET]
	var requested_val: int = fx[Fx.VALUE]

	var target_side := side
	var target_role := role
	if target_type != 0:
		target_role = CombatSchema.get_opponent_role(role)
		target_side = CombatSchema.get_opponent_side(side, role)
	if target_side.is_empty(): return

	remove_dice_from_pool(target_side, target_role, requested_val, 0, card_id, side, on_event)


static func execute_lose_specific_dice(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var target_type: int = fx[Fx.TARGET]
	var requested_val: int = fx[Fx.VALUE]
	var pool_type: int = fx[Fx.POOL]

	var target_side := side
	var target_role := role
	if target_type != 0:
		target_role = CombatSchema.get_opponent_role(role)
		target_side = CombatSchema.get_opponent_side(side, role)
	if target_side.is_empty(): return

	remove_dice_from_pool(target_side, target_role, requested_val, pool_type, card_id, side, on_event)


static func execute_convert_dice_to_specific_dice(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var target_type: int = fx[Fx.TARGET]
	var max_to_convert: int = fx[Fx.VALUE]
	var source_pool_type: int = fx[Fx.POOL]
	var target_pool_type: int = fx[Fx.GAIN_DICE_TYPE] if fx.size() > Fx.GAIN_DICE_TYPE else -1

	var target_side := side
	var target_role := role
	if target_type != 0:
		target_role = CombatSchema.get_opponent_role(role)
		target_side = CombatSchema.get_opponent_side(side, role)
	if target_side.is_empty(): return

	convert_dice_in_pool(target_side, target_role, max_to_convert, target_pool_type, card_id, side, on_event, source_pool_type)


static func execute_convert_dice_to_random_different_dice(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var target_type: int = fx[Fx.TARGET]
	var max_to_convert: int = fx[Fx.VALUE]
	var source_pool_type: int = fx[Fx.POOL]

	var target_side := side
	var target_role := role
	if target_type != 0:
		target_role = CombatSchema.get_opponent_role(role)
		target_side = CombatSchema.get_opponent_side(side, role)
	if target_side.is_empty(): return

	convert_dice_to_random_different_dice(target_side, target_role, max_to_convert, source_pool_type, card_id, side, on_event)


static func execute_reroll(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var val: int = fx[Fx.VALUE]
	var target_type: int = fx[Fx.TARGET]
	var pool_type: int = fx[Fx.POOL] if fx.size() > Fx.POOL else 0

	var target_side := side
	var target_role := role
	if target_type != 0:
		target_role = CombatSchema.get_opponent_role(role)
		target_side = CombatSchema.get_opponent_side(side, role)
	if target_side.is_empty(): return

	reroll_dice_in_pool(target_side, target_role, val, pool_type, card_id, on_event)


static func execute_reroll_all_specific_dice(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var target_type: int = fx[Fx.TARGET]
	var pool_type: int = fx[Fx.POOL]

	var target_side := side
	var target_role := role
	if target_type != 0:
		target_role = CombatSchema.get_opponent_role(role)
		target_side = CombatSchema.get_opponent_side(side, role)
	if target_side.is_empty(): return

	reroll_dice_in_pool(target_side, target_role, -1, pool_type, card_id, on_event)


static func execute_reroll_any_dice_for_each_unit(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var target_type: int = fx[Fx.TARGET]

	var allowed_unit_types: Array = []
	if fx.size() > Fx.REQ_UNIT_TYPES and fx[Fx.REQ_UNIT_TYPES] is Array:
		allowed_unit_types = fx[Fx.REQ_UNIT_TYPES]
	elif fx.size() > Fx.MAX_VALUE and fx[Fx.MAX_VALUE] is Array:
		allowed_unit_types = fx[Fx.MAX_VALUE]

	var single_unit_type: int = int(fx[Fx.VALUE]) if fx.size() > Fx.VALUE else 0
	var targets_self := (target_type == 0)

	var opp_side := CombatSchema.get_opponent_side(side, role)
	if opp_side.is_empty():
		return

	var reroll_side := side if targets_self else opp_side
	var reroll_role := role if targets_self else CombatSchema.get_opponent_role(role)

	var unit_count := 0
	for unit in side.get("units", []):
		if unit[U.HP] <= 0 or unit[U.ROUTED]:
			continue
		var unit_type: int = unit[U.TYPE]
		var is_match: bool = allowed_unit_types.has(unit_type) if not allowed_unit_types.is_empty() else (unit_type == single_unit_type)
		if is_match:
			unit_count += 1

	if unit_count <= 0:
		if on_event.is_valid():
			var debug_msg := " Reroll Any failed: 0 scaling units found. (Allowed Array Size: %d, Fallback ID Check: %d)" % [allowed_unit_types.size(), single_unit_type]
			on_event.call("ability_triggered", [card_id, debug_msg, "x_icon"])
		return

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Reroll Any: Scanned %d active scaling unit(s)." % unit_count, "scan_icon"])

	reroll_dice_in_pool(reroll_side, reroll_role, unit_count, 0, card_id, on_event)


static func execute_reroll_specific_dice_for_each_unit(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var target_type: int = fx[Fx.TARGET]
	var pool_type: int = fx[Fx.POOL]

	var allowed_unit_types: Array = []
	if fx.size() > Fx.REQ_UNIT_TYPES and fx[Fx.REQ_UNIT_TYPES] is Array:
		allowed_unit_types = fx[Fx.REQ_UNIT_TYPES]
	elif fx.size() > Fx.MAX_VALUE and fx[Fx.MAX_VALUE] is Array:
		allowed_unit_types = fx[Fx.MAX_VALUE]

	var single_unit_type: int = int(fx[Fx.VALUE]) if fx.size() > Fx.VALUE else 0
	var targets_self := (target_type == 0)

	var opp_side := CombatSchema.get_opponent_side(side, role)
	if opp_side.is_empty():
		return

	var reroll_side := side if targets_self else opp_side
	var reroll_role := role if targets_self else CombatSchema.get_opponent_role(role)

	var unit_count := 0
	for unit in side.get("units", []):
		if unit[U.HP] <= 0 or unit[U.ROUTED]:
			continue
		var unit_type: int = unit[U.TYPE]
		var is_match: bool = allowed_unit_types.has(unit_type) if not allowed_unit_types.is_empty() else (unit_type == single_unit_type)
		if is_match:
			unit_count += 1

	if unit_count <= 0:
		if on_event.is_valid():
			var debug_msg := " 0 scaling units found. (Allowed Array Size: %d, Fallback ID Check: %d)" % [allowed_unit_types.size(), single_unit_type]
			on_event.call("ability_triggered", [card_id, debug_msg, "x_icon"])
		return

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Scanned %d active scaling unit(s)." % unit_count, "scan_icon"])

	reroll_dice_in_pool(reroll_side, reroll_role, unit_count, pool_type, card_id, on_event)


static func execute_gain_dice_per_different_tier_unit(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var target_type: int = fx[Fx.TARGET]
	var multiplier: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var max_cap: int = int(fx[Fx.MAX_VALUE]) if fx.size() > Fx.MAX_VALUE else -1

	var target_side := side
	var target_role := role
	if target_type != 0:
		target_role = CombatSchema.get_opponent_role(role)
		target_side = CombatSchema.get_opponent_side(side, role)
	if target_side.is_empty(): return

	var unique_tier_count := CombatUnitOps.count_unrouted_units_of_different_tier(side)
	if unique_tier_count <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Scaling failed: Zero unrouted tiers found.", "x_icon"])
		return

	var dice_to_gain := unique_tier_count * multiplier
	if max_cap > 0 and dice_to_gain > max_cap:
		dice_to_gain = max_cap

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Diversity Scaling: Found %d unique unrouted command levels. Gaining %d dice." % [unique_tier_count, dice_to_gain], "dice_icon"])

	add_dice_to_pool(target_side, target_role, dice_to_gain, 0, card_id, side, on_event)


static func execute_reroll_per_different_unrouted_tier_units(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var target_type: int = fx[Fx.TARGET]
	var multiplier: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var pool_type: int = fx[Fx.POOL] if fx.size() > Fx.POOL else 0
	var max_cap: int = int(fx[Fx.MAX_VALUE]) if fx.size() > Fx.MAX_VALUE else -1

	var target_side := side
	var target_role := role
	if target_type != 0:
		target_role = CombatSchema.get_opponent_role(role)
		target_side = CombatSchema.get_opponent_side(side, role)
	if target_side.is_empty(): return

	var unique_tier_count := CombatUnitOps.count_unrouted_units_of_different_tier(side)
	if unique_tier_count <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Reroll scaling failed: Zero unrouted tiers found.", "x_icon"])
		return

	var reroll_count := unique_tier_count * multiplier
	if max_cap > 0 and reroll_count > max_cap:
		reroll_count = max_cap

	if on_event.is_valid():
		var pool_label := "Offence"
		match pool_type:
			1: pool_label = "Defence"
			2: pool_label = "Morale"
		on_event.call("ability_triggered", [card_id, " Diversity Scaling: Found %d unique unrouted command levels. Forcing %d %s pool reroll(s) for %s." % [unique_tier_count, reroll_count, pool_label, target_role], "dice_icon"])

	reroll_dice_in_pool(target_side, target_role, reroll_count, pool_type, card_id, on_event)


static func execute_gain_dice_per_specific_dice(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var target_type: int = fx[Fx.TARGET]
	var multiplier: int = fx[Fx.VALUE] if fx[Fx.VALUE] > 0 else 1
	var source_pool_type: int = fx[Fx.POOL]
	var max_cap: int = fx[Fx.MAX_VALUE] if fx[Fx.MAX_VALUE] > 0 else -1
	var gain_pool_type: int = fx[Fx.GAIN_DICE_TYPE] if fx.size() > Fx.GAIN_DICE_TYPE else 0

	var target_side := side
	var target_role := role
	if target_type != 0:
		target_role = CombatSchema.get_opponent_role(role)
		target_side = CombatSchema.get_opponent_side(side, role)
	if target_side.is_empty(): return

	var stat_key: int = -1
	match source_pool_type:
		1: stat_key = Stat.OFFENCE
		2: stat_key = Stat.DEFENCE
		3: stat_key = Stat.MORALE
	if stat_key == -1: return

	var current_dice_count: int = side.get(stat_key, 0)
	if current_dice_count <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Scaling failed: Zero matching source dice found.", "x_icon"])
		return

	var dice_to_gain := current_dice_count * multiplier
	if max_cap > 0 and dice_to_gain > max_cap:
		dice_to_gain = max_cap

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Dice Scaling: Found %d source dice. Gaining %d dice." % [current_dice_count, dice_to_gain], "dice_icon"])

	add_dice_to_pool(target_side, target_role, dice_to_gain, gain_pool_type, card_id, side, on_event)


# ==============================================================================
# GENERIC TOKEN EFFECTS
# ==============================================================================

static func execute_gain_or_lose_combat_tokens(fx: Array, token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return

	var target_type: int = fx[Fx.TARGET]
	var val: int = fx[Fx.VALUE]
	var pool_type: int = fx[Fx.POOL]
	var is_opponent: bool = (target_type != 0)
	var target_role := CombatSchema.get_opponent_role(role) if is_opponent else role

	var effective_token := CombatUnitOps.validate_token_type(pool_type)
	var label := "Offence" if effective_token == CardData.CombatTokenType.OFFENSE else "Defence"

	if on_event.is_valid():
		if val >= 0:
			on_event.call("ability_triggered", [card_id, "Resolved GAIN_COMBAT_TOKEN: %s gained +%d %s Token(s)." % [target_role, val, label], "token_icon"])
		else:
			on_event.call("ability_triggered", [card_id, "Resolved LOSE_COMBAT_TOKEN: %s lost %d %s Token(s)." % [target_role, abs(val), label], "token_icon"])

	var parent_state: Dictionary = side.get("parent_state", {})
	CombatUnitOps.gain_or_lose_tokens(token_pools, role, effective_token, val, is_opponent, parent_state)

	if on_event.is_valid():
		var target_base_idx: int = TokenSlot.ATK_OFF if target_role == "Attacker" else TokenSlot.DEF_OFF
		on_event.call("tokens_updated", [target_role, token_pools[target_base_idx], token_pools[target_base_idx + 1]])


static func execute_gain_token_per_specific_dice(fx: Array, token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var target_type: int = fx[Fx.TARGET]
	var multiplier: int = int(fx[Fx.VALUE])
	var source_pool_type: int = int(fx[Fx.POOL])
	var target_token_type: int = int(fx[Fx.MAX_SPEND]) if fx.size() > Fx.MAX_SPEND else 0

	var is_opponent := (target_type != 0)
	var target_side := CombatSchema.get_opponent_side(side, role) if is_opponent else side
	var target_role := CombatSchema.get_opponent_role(role) if is_opponent else role
	if target_side.is_empty(): return

	var source_stat: int = Stat.OFFENCE
	var source_label := "Offense"
	match source_pool_type:
		CardData.DicePoolType.DEFENSE:
			source_stat = Stat.DEFENCE
			source_label = "Defense"
		CardData.DicePoolType.MORALE:
			source_stat = Stat.MORALE
			source_label = "Morale"

	var current_dice: int = target_side.get(source_stat, 0)
	if current_dice <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [
				card_id,
				" Scaling skipped: 0 %s dice in %s's pool." % [source_label, target_role],
				"skip_icon"
			])
		return

	var total_allocations := current_dice * multiplier
	if total_allocations <= 0:
		return

	var chosen_token_type := target_token_type
	if chosen_token_type == 0:
		chosen_token_type = CardData.CombatTokenType.OFFENSE if (randi() % 2 == 0) else CardData.CombatTokenType.DEFENSE

	var verified_token := CombatUnitOps.validate_token_type(chosen_token_type)
	var token_label := "Offense" if verified_token == CardData.CombatTokenType.OFFENSE else "Defense"

	var parent_state: Dictionary = side.get("parent_state", {})
	CombatUnitOps.gain_or_lose_tokens(token_pools, role, verified_token, total_allocations, is_opponent, parent_state)

	if on_event.is_valid():
		on_event.call("ability_triggered", [
			card_id,
			" Scanned %d %s dice on %s's side (x%d payout). Awarded +%d %s token(s)." % [current_dice, source_label, target_role, multiplier, total_allocations, token_label],
			"scan_icon"
		])
		var target_base_idx: int = TokenSlot.ATK_OFF if target_role == "Attacker" else TokenSlot.DEF_OFF
		on_event.call("tokens_updated", [target_role, token_pools[target_base_idx], token_pools[target_base_idx + 1]])


static func execute_spend_specific_dice_to_gain_tokens(fx: Array, token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	assert(fx.size() > Fx.GAIN_TOKEN_TYPE and fx[Fx.GAIN_TOKEN_TYPE] > 0, "CRITICAL ARCHITECTURE ERROR: Card ID %d executed 'SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS' but forgot to specify an explicit payout token type at Index 9 (gain_token_type)!" % card_id)

	var token_multiplier: int = fx[Fx.VALUE]
	var pool_type: int = fx[Fx.POOL]
	var max_spend: int = fx[Fx.MAX_SPEND] if fx.size() > Fx.MAX_SPEND else -1
	var gain_token_type: int = fx[Fx.GAIN_TOKEN_TYPE]

	if CombatUnitOps.is_damage_immunity_active(side):
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Conversion blocked: Bypassing resource trade.", "x_icon"])
		return

	if gain_token_type == 2 and CombatUnitOps.is_cannot_gain_defense_tokens_active(side):
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Conversion blocked: Suppression Active!", "x_icon"])
		return

	var source_stat: int = Stat.OFFENCE
	var stat_label := "Offense"
	match pool_type:
		CardData.DicePoolType.DEFENSE:
			source_stat = Stat.DEFENCE
			stat_label = "Defense"
		CardData.DicePoolType.MORALE:
			source_stat = Stat.MORALE
			stat_label = "Morale"

	var spend_amount: int = side[source_stat]
	if max_spend > 0:
		spend_amount = min(spend_amount, max_spend)

	if spend_amount <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Conversion skipped: 0 %s dice available to trade." % stat_label, "skip_icon"])
		return

	if not CombatUnitOps.spend_die_to_continue(side, source_stat, spend_amount, role, on_event):
		return

	var tokens_gained := spend_amount * token_multiplier
	var parent_state: Dictionary = side.get("parent_state", {})
	CombatUnitOps.gain_or_lose_tokens(token_pools, role, gain_token_type, tokens_gained, false, parent_state)

	if on_event.is_valid():
		var verified_token := CombatUnitOps.validate_token_type(gain_token_type)
		var token_label := "Defense" if verified_token == CardData.CombatTokenType.DEFENSE else "Offense"
		on_event.call("ability_triggered", [card_id, " Converted %d %s dice into +%d %s tokens!" % [spend_amount, stat_label, tokens_gained, token_label], "token_icon"])


static func execute_gain_token_per_unrouted_unit(fx: Array, token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var multiplier: int = int(fx[Fx.VALUE])
	var token_type: int = int(fx[Fx.POOL])
	var filter_mode: int = int(fx[Fx.ABILITY_BLOCK])
	var allowed_unit_types: Array = fx[Fx.REQ_UNIT_TYPES] if fx.size() > Fx.REQ_UNIT_TYPES and fx[Fx.REQ_UNIT_TYPES] is Array else []
	var max_cap: int = int(fx[Fx.MAX_VALUE]) if fx.size() > Fx.MAX_VALUE else -1

	var matching_unit_count := 0
	var counted_names: Array[String] = []

	for unit in side.get("units", []):
		if unit[U.HP] <= 0 or unit[U.ROUTED]:
			continue

		var unit_type: int = unit[U.TYPE]
		var unit_tier: int = unit[U.TIER]
		var is_match := false
		match filter_mode:
			CardData.UnitFilterMode.REQUIRED_TYPES:
				is_match = allowed_unit_types.has(unit_type)
			CardData.UnitFilterMode.ALL_UNITS:
				is_match = true
			CardData.UnitFilterMode.TIER_0:
				is_match = (unit_tier == 0)
			CardData.UnitFilterMode.TIER_1:
				is_match = (unit_tier == 1)
			CardData.UnitFilterMode.TIER_2:
				is_match = (unit_tier == 2)
			CardData.UnitFilterMode.TIER_3:
				is_match = (unit_tier == 3)

		if is_match:
			matching_unit_count += 1
			var u_name: String = unit[U.NAME]
			if not counted_names.has(u_name):
				counted_names.append(u_name)

	if matching_unit_count <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Scaling failed: Zero qualified unrouted units found on battlefield.", "x_icon"])
		return

	var tokens_to_gain := matching_unit_count * multiplier
	if max_cap > 0 and tokens_to_gain > max_cap:
		tokens_to_gain = max_cap

	var parent_state: Dictionary = side.get("parent_state", {})
	CombatUnitOps.gain_or_lose_tokens(token_pools, role, token_type, tokens_to_gain, false, parent_state)

	if on_event.is_valid():
		var base_idx: int = TokenSlot.ATK_OFF if role == "Attacker" else TokenSlot.DEF_OFF
		var verified_token := CombatUnitOps.validate_token_type(token_type)
		var pool_label := "Offence ⚔️" if verified_token == CardData.CombatTokenType.OFFENSE else "Defence 🛡️"
		var units_list_string := ", ".join(counted_names)
		on_event.call("ability_triggered", [card_id, " Scaling: Found %d unrouted units (%s). Gained +%d %s tokens." % [matching_unit_count, units_list_string, tokens_to_gain, pool_label], "token_icon"])
		on_event.call("tokens_updated", [role, token_pools[base_idx], token_pools[base_idx + 1]])


static func execute_gain_token_per_specific_unrouted_units(fx: Array, token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var target_type: int = int(fx[Fx.TARGET])
	var multiplier: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var token_type: int = int(fx[Fx.POOL])
	var max_cap: int = int(fx[Fx.MAX_VALUE]) if fx.size() > Fx.MAX_VALUE else -1
	var allowed_unit_types: Array = fx[Fx.GAIN_PER_UNIT_TYPE] if fx.size() > Fx.GAIN_PER_UNIT_TYPE and fx[Fx.GAIN_PER_UNIT_TYPE] is Array else []

	var is_opponent := (target_type != 0)
	var target_role := CombatSchema.get_opponent_role(role) if is_opponent else role
	var target_side := CombatSchema.get_opponent_side(side, role) if is_opponent else side
	if target_side.is_empty(): return

	var matching_unit_count := 0
	for ut in allowed_unit_types:
		matching_unit_count += CombatUnitOps.get_specific_unit_amount_in_this_combat(target_side, int(ut))

	if matching_unit_count <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Scaling failed: Zero matching units found.", "x_icon"])
		return

	var tokens_to_gain := matching_unit_count * multiplier
	if max_cap > 0 and tokens_to_gain > max_cap:
		tokens_to_gain = max_cap

	CombatUnitOps.gain_or_lose_tokens(token_pools, role, token_type, tokens_to_gain, is_opponent, side.get("parent_state", {}))

	if on_event.is_valid():
		var pool_label := "Offence" if CombatUnitOps.validate_token_type(token_type) == CardData.CombatTokenType.OFFENSE else "Defence"
		on_event.call("ability_triggered", [card_id, " Scaling: Found %d units. Gained +%d %s tokens for %s." % [matching_unit_count, tokens_to_gain, pool_label, target_role], "token_icon"])
		var target_base_idx: int = TokenSlot.ATK_OFF if target_role == "Attacker" else TokenSlot.DEF_OFF
		on_event.call("tokens_updated", [target_role, token_pools[target_base_idx], token_pools[target_base_idx + 1]])


static func execute_gain_token_per_different_unrouted_tier_units(fx: Array, token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var target_type: int = fx[Fx.TARGET]
	var multiplier: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var pool_type: int = int(fx[Fx.POOL])
	var max_cap: int = int(fx[Fx.MAX_VALUE]) if fx.size() > Fx.MAX_VALUE else -1

	var is_opponent := (target_type != 0)
	var target_side := CombatSchema.get_opponent_side(side, role) if is_opponent else side
	var target_role := CombatSchema.get_opponent_role(role) if is_opponent else role
	if target_side.is_empty(): return

	var unique_tier_count := CombatUnitOps.count_unrouted_units_of_different_tier(side)
	if unique_tier_count <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Scaling failed: Zero unrouted tiers found.", "x_icon"])
		return

	var tokens_to_gain := unique_tier_count * multiplier
	if max_cap > 0 and tokens_to_gain > max_cap:
		tokens_to_gain = max_cap

	var effective_token := CombatUnitOps.validate_token_type(pool_type)
	var label := "Offence" if effective_token == CardData.CombatTokenType.OFFENSE else "Defence"

	var parent_state: Dictionary = side.get("parent_state", {})
	CombatUnitOps.gain_or_lose_tokens(token_pools, role, effective_token, tokens_to_gain, is_opponent, parent_state)

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " %d unique unrouted command levels. Gained +%d %s Token(s) for %s." % [unique_tier_count, tokens_to_gain, label, target_role], "token_icon"])
		var target_base_idx: int = TokenSlot.ATK_OFF if target_role == "Attacker" else TokenSlot.DEF_OFF
		on_event.call("tokens_updated", [target_role, token_pools[target_base_idx], token_pools[target_base_idx + 1]])


static func execute_gain_tokens_for_unrouted_units_in_excess_to_opponent(fx: Array, token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state: Dictionary = side.get("parent_state", {})
	if state.is_empty(): return

	var opp_side: Dictionary = state.get(CombatSchema.get_opponent_side_key(role), {})
	if opp_side.is_empty(): return

	var excess_count: int = CombatUnitOps.count_excess_unrouted_units_compared_to_opponent(side, opp_side)
	if excess_count <= 0:
		return

	var target_type: int = fx[Fx.TARGET]
	var multiplier: int = fx[Fx.VALUE]
	var pool_type: int = fx[Fx.POOL]
	var is_opponent: bool = (target_type != 0)
	var total_tokens: int = excess_count * multiplier
	var target_role := CombatSchema.get_opponent_role(role) if is_opponent else role

	var effective_token := CombatUnitOps.validate_token_type(pool_type)
	var label := "Offence" if effective_token == CardData.CombatTokenType.OFFENSE else "Defence"

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Overwhelming Swarm: %s gained +%d %s Token(s) from %d excess unrouted unit(s)!" % [target_role, total_tokens, label, excess_count], "token_icon"])

	CombatUnitOps.gain_or_lose_tokens(token_pools, role, effective_token, total_tokens, is_opponent, state)


# ==============================================================================
# GENERIC EXTRA ICON EFFECTS
# ==============================================================================

static func execute_gain_extra_icons_for_this_round(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var target_type: int = fx[Fx.TARGET]
	var amount: int = fx[Fx.VALUE]
	var pool_type: int = fx[Fx.POOL]

	var target_side := side if target_type == 0 else CombatSchema.get_opponent_side(side, role)
	var target_role := role if target_type == 0 else CombatSchema.get_opponent_role(role)
	if target_side.is_empty(): return

	var b_offence := 0
	var b_defence := 0
	var b_morale := 0
	match pool_type:
		1: b_offence = amount
		2: b_defence = amount
		3: b_morale = amount
		_: return

	CombatUnitOps.add_extra_icons(target_side, b_offence, b_defence, b_morale)

	if on_event.is_valid():
		var labels := {1: "Offense ⚔️", 2: "Defense 🛡️", 3: "Morale 🎖️"}
		on_event.call("ability_triggered", [card_id, " Tactical Boost: %s gained +%d extra %s icon(s)!" % [target_role, amount, labels.get(pool_type, "Unknown")], "bonus_icon"])

		var parent_state: Dictionary = side.get("parent_state", {})
		if not parent_state.is_empty():
			var atk_side: Dictionary = parent_state.get(Side.ATTACKER, {})
			var def_side: Dictionary = parent_state.get(Side.DEFENDER, {})
			if not atk_side.is_empty() and not def_side.is_empty():
				CombatTelemetry.log_current_extra_icons(on_event, atk_side.get("extra_icons", [0, 0, 0]), def_side.get("extra_icons", [0, 0, 0]), "extra_icons_gain")


static func execute_gain_extra_icons_for_next_round(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var target_type: int = fx[Fx.TARGET]
	var amount: int = fx[Fx.VALUE]
	var pool_type: int = fx[Fx.POOL]

	var target_side := side if target_type == 0 else CombatSchema.get_opponent_side(side, role)
	var target_role := role if target_type == 0 else CombatSchema.get_opponent_role(role)
	if target_side.is_empty(): return

	var b_offence := 0
	var b_defence := 0
	var b_morale := 0
	match pool_type:
		1: b_offence = amount
		2: b_defence = amount
		3: b_morale = amount
		_: return

	CombatUnitOps.add_next_round_extra_icons(target_side, b_offence, b_defence, b_morale)

	if on_event.is_valid():
		var labels := {1: "Offense ⚔️", 2: "Defense 🛡️", 3: "Morale 🎖️"}
		on_event.call("ability_triggered", [card_id, " Tactical Foresight: %s gained +%d extra %s icon(s) for the NEXT round!" % [target_role, amount, labels.get(pool_type, "Unknown")], "bonus_icon"])


# ==============================================================================
# ADDITIONAL DAMAGE & TARGETING EFFECTS
# ==============================================================================

static func execute_add_additional_damage_increase_for_this_round(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var target_side: Dictionary = side if fx[Fx.TARGET] == 0 else CombatSchema.get_opponent_side(side, role)
	if target_side.is_empty(): return

	var amount: int = fx[Fx.VALUE]
	target_side["additional_damage_increase"] += amount

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Overwhelming Power: %s gained +%d Piercing Damage!" % [target_side.get("name", "Unknown"), amount], "crossed_swords"])


static func execute_add_additional_damage_reduction_for_this_round(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var target_side: Dictionary = side if fx[Fx.TARGET] == 0 else CombatSchema.get_opponent_side(side, role)
	if target_side.is_empty(): return

	var amount: int = fx[Fx.VALUE]
	target_side["additional_damage_reduction"] += amount

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Heavy Armor: %s gained +%d Damage Reduction!" % [target_side.get("name", "Unknown"), amount], "shield_icon"])


static func execute_add_additional_damage_increase_for_next_round(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var target_side: Dictionary = side if fx[Fx.TARGET] == 0 else CombatSchema.get_opponent_side(side, role)
	if target_side.is_empty(): return

	var amount: int = fx[Fx.VALUE]
	target_side["next_round_additional_damage_increase"] += amount

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Foresight: %s gained +%d Piercing Damage for the NEXT round!" % [target_side.get("name", "Unknown"), amount], "crossed_swords"])


static func execute_add_additional_damage_reduction_for_next_round(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var target_side: Dictionary = side if fx[Fx.TARGET] == 0 else CombatSchema.get_opponent_side(side, role)
	if target_side.is_empty(): return

	var amount: int = fx[Fx.VALUE]
	target_side["next_round_additional_damage_reduction"] += amount

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Foresight: %s gained +%d Damage Reduction for the NEXT round!" % [target_side.get("name", "Unknown"), amount], "shield_icon"])


static func execute_add_additional_damage_on_suffering_damage(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var target_side: Dictionary = side if fx[Fx.TARGET] == 0 else CombatSchema.get_opponent_side(side, role)
	if target_side.is_empty(): return

	var amount: int = fx[Fx.VALUE]
	target_side["additional_damage_on_suffering_damage"] += amount

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Spore Saturation: %s marked! Will suffer +%d additional damage upon taking hits." % [target_side.get("name", "Unknown"), amount], "crossed_swords"])


static func execute_activate_maximized_casualties_targeting(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var target_side: Dictionary = side if fx[Fx.TARGET] == 0 else CombatSchema.get_opponent_side(side, role)
	if target_side.is_empty(): return

	target_side["maximize_casualties_targeting_is_active"] = true

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, "Damage dealt to %s will now ruthlessly target to maximize total casualties!" % target_side.get("name", "Unknown"), "axe_icon"])


# ==============================================================================
# GENERIC RALLY EFFECTS
# ==============================================================================

static func execute_rally(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return

	if not CombatUnitOps.has_any_routed_units(side):
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Rally skipped: All units already standing.", "skip_icon"])
		return

	var val: int = fx[Fx.VALUE]
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, "Resolved RALLY effect (Max Targets: %d)" % val, "rally_icon"])

	for rally_count in range(val):
		if not CombatUnitOps.rally_highest_health_unit(side, role, card_id, on_event):
			break


static func execute_rally_all_friendly_units(_fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if not CombatUnitOps.has_any_routed_units(side):
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Rally skipped: All units are already steady.", "skip_icon"])
		return

	var total_units_rallied := 0
	for unit in side["units"]:
		if unit[U.ROUTED] and unit[U.HP] > 0:
			unit[U.ROUTED] = false
			total_units_rallied += 1
			if on_event.is_valid():
				on_event.call("unit_rallied", [role, unit[U.NAME], unit[U.HP], card_id])

	if on_event.is_valid() and total_units_rallied > 0:
		on_event.call("ability_triggered", [card_id, " Unconditional Restoration: Rallied %d units across the frontline!" % total_units_rallied, "rally_icon"])
		var parent_state: Dictionary = side.get("parent_state", {})
		if not parent_state.is_empty():
			CombatTelemetry.log_current_army_statuses(parent_state, on_event, "damage_step")


# ==============================================================================
# GENERIC ROUT EFFECTS
# ==============================================================================

static func execute_rout_lowest_tier(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty(): return

	var target_type: int = fx[Fx.TARGET] if fx.size() > Fx.TARGET else CardData.TargetType.OPPONENT
	var is_opponent := (target_type == CardData.TargetType.OPPONENT)
	var target_side := CombatSchema.get_opponent_side(side, role) if is_opponent else side
	var target_role := CombatSchema.get_opponent_role(role) if is_opponent else role

	var target_unit := CombatUnitOps.find_lowest_tier_unrouted_unit(target_side.get("units", []))
	if not target_unit.is_empty():
		target_unit[U.ROUTED] = true

		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Forced routing resolved on %s." % target_unit[U.NAME], "rout_icon"])
			on_event.call("unit_routed", [target_role, target_unit[U.NAME], 0])

		CombatTelemetry.log_current_army_statuses(parent_state, on_event, "damage_step")
	else:
		if on_event.is_valid():
			var side_label := "Opponent" if is_opponent else "Friendly side"
			on_event.call("ability_triggered", [card_id, " Routing failed: %s has no unrouted units on the field." % side_label, "skip_icon"])


static func execute_rout_highest_tier(_fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty(): return

	var opp_role := CombatSchema.get_opponent_role(role)
	var opp_side := CombatSchema.get_opponent_side(side, role)

	var target_unit := CombatUnitOps.find_highest_tier_unrouted_unit(opp_side.get("units", []))
	if not target_unit.is_empty():
		target_unit[U.ROUTED] = true

		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Forced routing resolved on highest-tier unit: %s." % target_unit[U.NAME], "rout_icon"])
			on_event.call("unit_routed", [opp_role, target_unit[U.NAME], 0])

		CombatTelemetry.log_current_army_statuses(parent_state, on_event, "damage_step")
	else:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Routing failed: Opponent has no unrouted units on the field.", "skip_icon"])


static func execute_rout_lowest_tier_or_spend_dice_unconditional(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty(): return

	var opp_role := CombatSchema.get_opponent_role(role)
	var opp_side := CombatSchema.get_opponent_side(side, role)

	var penalty_amount: int = int(fx[Fx.VALUE])
	var pool_type: int = int(fx[Fx.POOL])
	var stat_map := {1: Stat.OFFENCE, 2: Stat.DEFENCE, 3: Stat.MORALE}

	if not CombatUnitOps.has_any_dice(opp_side, pool_type, penalty_amount):
		if pool_type == 0:
			pool_type = 1
	else:
		if pool_type == 0:
			for p in stat_map:
				if opp_side.get(stat_map[p], 0) >= penalty_amount:
					pool_type = p
					break

	if not pool_type in stat_map:
		push_error("CRITICAL ENGINE ERROR: Card ID %d used ROUT_OR_SPEND_UNCONDITIONAL but has no matching pool!" % card_id)
		return

	perform_rout_or_spend_tax(opp_side, opp_role, stat_map[pool_type], penalty_amount, card_id, parent_state, on_event)


# ==============================================================================
# GENERIC CARD EFFECTS
# ==============================================================================

static func execute_discard_steal_icons(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty(): return

	var card_db: Dictionary = parent_state.get("card_db", {})
	if card_db.is_empty(): return

	var target_type: int = fx[Fx.TARGET] if fx.size() > Fx.TARGET else CardData.TargetType.OPPONENT
	var is_self := (target_type == CardData.TargetType.SELF)
	var target_side: Dictionary = side if is_self else CombatSchema.get_opponent_side(side, role)
	var target_role: String = role if is_self else CombatSchema.get_opponent_role(role)

	var deck: Array = target_side.get("combat_deck", [])
	if deck.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Harvest Failed: %s's combat deck is completely dry!" % target_role, "x_icon"])
		return

	var stolen_card_id: int = deck.pop_front()
	var flat_card_data = card_db.get(stolen_card_id)
	if flat_card_data == null or not flat_card_data is Array:
		deck.push_front(stolen_card_id)
		return

	var stolen_offence: int = int(flat_card_data[CardField.OFFENCE])
	var stolen_defence: int = int(flat_card_data[CardField.DEFENCE])
	var stolen_morale: int = int(flat_card_data[CardField.MORALE])

	CombatUnitOps.add_extra_icons(side, stolen_offence, stolen_defence, stolen_morale)

	if on_event.is_valid():
		var source_label := "their own" if is_self else "top enemy"
		on_event.call("ability_triggered", [card_id, " Salvage: Harvested %s card! Extra icons gained: +%d⚔️ | +%d🛡️ | +%d🎖️" % [source_label, stolen_offence, stolen_defence, stolen_morale], "discard_harvest_icon"])

	CombatUnitOps.add_specific_card_to_combat_deck(target_side, stolen_card_id)

	if on_event.is_valid():
		var atk_side: Dictionary = parent_state.get(Side.ATTACKER, {})
		var def_side: Dictionary = parent_state.get(Side.DEFENDER, {})
		if not atk_side.is_empty() and not def_side.is_empty():
			CombatTelemetry.log_current_extra_icons(on_event, atk_side.get("extra_icons", [0, 0, 0]), def_side.get("extra_icons", [0, 0, 0]), "damage_step")


static func execute_play_random_card_do_not_resolve_abilities(_fx: Array, _token_pools: Array, side: Dictionary, _role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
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
		on_event.call("ability_triggered", [chosen_card_id, " Played from hand via ability. No abilities resolved for this card.", "cards_played_icon"])


static func execute_play_top_card_of_deck_do_not_resolve_abilities(_fx: Array, _token_pools: Array, side: Dictionary, _role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty(): return

	var deck: Array = side.get("combat_deck", [])
	if deck.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Play failed: Combat deck is completely dry.", "x_icon"])
		return

	var chosen_card_id: int = deck.pop_front()
	CombatUnitOps.add_card_to_play_area(side, chosen_card_id, -1)

	if on_event.is_valid():
		on_event.call("ability_triggered", [chosen_card_id, " Played from top of combat deck via ability. No abilities resolved for this card.", "cards_played_icon"])


static func execute_discard_worst_faceup_card(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty(): return

	var current_round: int = parent_state.get("current_round_index", 0)
	var card_db: Dictionary = parent_state.get("card_db", {})

	var target_type: int = fx[Fx.TARGET] if fx.size() > Fx.TARGET else CardData.TargetType.OPPONENT
	var is_self := (target_type == CardData.TargetType.SELF)
	var target_side: Dictionary = side if is_self else CombatSchema.get_opponent_side(side, role)
	var target_role: String = role if is_self else CombatSchema.get_opponent_role(role)

	var ignored_idx := current_round if (is_self or role == "Attacker") else -1
	var target_idx: int = CombatUnitOps.find_faceup_card_with_least_icons(target_side, card_db, ignored_idx)

	if target_idx == -1:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Discard skipped: %s has no valid faceup combat cards to target." % target_role, "reroll_icon"])
		return

	var discarded_card_id := CombatUnitOps.discard_and_recycle_faceup_card(target_side, target_idx)
	if on_event.is_valid():
		on_event.call("opponent_card_discarded", [card_id, target_role, discarded_card_id, target_idx])


static func execute_discard_best_faceup_card(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty(): return

	var current_round: int = parent_state.get("current_round_index", 0)
	var card_db: Dictionary = parent_state.get("card_db", {})

	var target_type: int = fx[Fx.TARGET] if fx.size() > Fx.TARGET else CardData.TargetType.OPPONENT
	var is_self := (target_type == CardData.TargetType.SELF)
	var target_side: Dictionary = side if is_self else CombatSchema.get_opponent_side(side, role)
	var target_role: String = role if is_self else CombatSchema.get_opponent_role(role)

	var ignored_idx := current_round if (is_self or role == "Attacker") else -1
	var target_idx: int = CombatUnitOps.find_faceup_card_with_most_icons(target_side, card_db, ignored_idx)

	if target_idx == -1:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Discard skipped: %s has no valid faceup combat cards to target." % target_role, "skip_icon"])
		return

	var discarded_card_id := CombatUnitOps.discard_and_recycle_faceup_card(target_side, target_idx)
	if on_event.is_valid():
		on_event.call("opponent_card_discarded", [card_id, target_role, discarded_card_id, target_idx])


static func execute_draw_combat_cards(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty(): return

	var target_type: int = fx[Fx.TARGET] if fx.size() > Fx.TARGET else CardData.TargetType.SELF
	var is_self := (target_type == CardData.TargetType.SELF)
	var target_side: Dictionary = side if is_self else CombatSchema.get_opponent_side(side, role)
	var target_role: String = role if is_self else CombatSchema.get_opponent_role(role)

	var draw_count: int = fx[Fx.VALUE] if fx.size() > Fx.VALUE else 1
	var actual_drawn: int = CombatUnitOps.draw_cards_from_combat_deck(target_side, draw_count)

	if on_event.is_valid():
		if actual_drawn > 0:
			on_event.call("ability_triggered", [card_id, " %s draws %d card(s) into their hand." % [target_role, actual_drawn], "cards_played_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " Draw failed: %s's combat deck is empty." % target_role, "x_icon"])


static func execute_discard_random_card_from_hand(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty(): return

	var target_type: int = fx[Fx.TARGET] if fx.size() > Fx.TARGET else CardData.TargetType.OPPONENT
	var is_self := (target_type == CardData.TargetType.SELF)
	var target_side: Dictionary = side if is_self else CombatSchema.get_opponent_side(side, role)
	var target_role: String = role if is_self else CombatSchema.get_opponent_role(role)

	var discarded_id: int = CombatUnitOps.discard_random_card_from_hand(target_side)

	if on_event.is_valid():
		if discarded_id != -1:
			on_event.call("ability_triggered", [discarded_id, "was discarded by an effect.", "cards_played_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " Disruption failed: %s's hand is already empty." % target_role, "skip_icon"])


# ==============================================================================
# GENERIC DESTROY, RETREAT, SPAWN & DELAY EFFECTS
# ==============================================================================

static func execute_destroy_on_rout_or_spend(fx: Array, _token_pools: Array, side: Dictionary, _role: String, active_card_id: int, _units_valid: bool, on_event: Callable) -> void:
	side["rout_destruction_effect"] = fx

	if on_event.is_valid():
		var source_pool_type: int = fx[Fx.POOL]
		var pool_name := ""
		match source_pool_type:
			1: pool_name = "Offence"
			2: pool_name = "Defence"
			3: pool_name = "Morale"
		on_event.call("ability_triggered", [active_card_id, "Passive Threat: Any units routed this round face a %s die ransom or destruction!" % pool_name, "warning_icon"])


static func execute_prime_no_damage_taken_retreat(fx: Array, _token_pools: Array, side: Dictionary, _role: String, active_card_id: int, _units_valid: bool, on_event: Callable) -> void:
	side["no_damage_taken_retreat_effect"] = fx

	if on_event.is_valid():
		on_event.call("ability_triggered", [active_card_id, "Passive Threat: If this side takes 0 damage the opponent must retreat a unit!", "shield_icon"])


static func execute_destroy_lowest_tier(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var target_type: int = fx[Fx.TARGET]
	var count_to_destroy: int = fx[Fx.VALUE]
	var target_mode: int = fx[Fx.DESTRUCTION_MODE] if fx.size() > Fx.DESTRUCTION_MODE else CardData.DestructionMode.ANY

	var target_side := side if target_type == 0 else CombatSchema.get_opponent_side(side, role)
	var target_role := role if target_type == 0 else CombatSchema.get_opponent_role(role)
	if target_side.is_empty(): return

	var destroyed_count := 0
	var victim_names: Array[String] = []

	while destroyed_count < count_to_destroy:
		var target_unit: Array = []
		var lowest_tier: int = 999

		for unit in target_side["units"]:
			if unit[U.HP] <= 0:
				continue
			var is_routed: bool = unit[U.ROUTED]
			if target_mode == CardData.DestructionMode.ROUTED and not is_routed: continue
			if target_mode == CardData.DestructionMode.UNROUTED and is_routed: continue

			var unit_tier: int = unit[U.TIER]
			if unit_tier < lowest_tier:
				lowest_tier = unit_tier
				target_unit = unit
			elif unit_tier == lowest_tier and target_mode == CardData.DestructionMode.ANY:
				if is_routed and not target_unit[U.ROUTED]:
					target_unit = unit

		if not target_unit.is_empty():
			victim_names.append(target_unit[U.NAME])
			CombatUnitOps.destroy_unit(target_unit, target_role, on_event)
			destroyed_count += 1
		else:
			break

	if on_event.is_valid():
		if not victim_names.is_empty():
			on_event.call("ability_triggered", [card_id, " Destroyed %s lowest-tier unit(s): [%s]" % [target_role, ", ".join(victim_names)], "skull_icon"])
		elif target_mode == CardData.DestructionMode.ROUTED:
			on_event.call("ability_triggered", [card_id, " Effect skipped: No routed units found on %s's board." % target_role, "skip_icon"])


static func execute_destroy_highest_tier(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var target_type: int = fx[Fx.TARGET]
	var count_to_destroy: int = fx[Fx.VALUE]
	var target_mode: int = fx[Fx.DESTRUCTION_MODE] if fx.size() > Fx.DESTRUCTION_MODE else CardData.DestructionMode.ANY

	var target_side := side if target_type == 0 else CombatSchema.get_opponent_side(side, role)
	var target_role := role if target_type == 0 else CombatSchema.get_opponent_role(role)
	if target_side.is_empty(): return

	var destroyed_count := 0
	var victim_names: Array[String] = []

	while destroyed_count < count_to_destroy:
		var target_unit: Array = []
		var highest_tier: int = -1

		for unit in target_side["units"]:
			if unit[U.HP] <= 0:
				continue
			var is_routed: bool = unit[U.ROUTED]
			if target_mode == CardData.DestructionMode.ROUTED and not is_routed: continue
			if target_mode == CardData.DestructionMode.UNROUTED and is_routed: continue

			var unit_tier: int = unit[U.TIER]
			if unit_tier > highest_tier:
				highest_tier = unit_tier
				target_unit = unit
			elif unit_tier == highest_tier and target_mode == CardData.DestructionMode.ANY:
				if is_routed and not target_unit[U.ROUTED]:
					target_unit = unit

		if not target_unit.is_empty():
			victim_names.append(target_unit[U.NAME])
			CombatUnitOps.destroy_unit(target_unit, target_role, on_event)
			destroyed_count += 1
		else:
			break

	if on_event.is_valid():
		if not victim_names.is_empty():
			on_event.call("ability_triggered", [card_id, " Destroyed %s highest-tier unit(s): [%s]" % [target_role, ", ".join(victim_names)], "skull_icon"])
		elif target_mode == CardData.DestructionMode.ROUTED:
			on_event.call("ability_triggered", [card_id, " Effect skipped: No routed units found on %s's board." % target_role, "skip_icon"])


static func execute_destroy_specific_tier_prioritize_unrouted_first(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var target_type: int = fx[Fx.TARGET]
	var count_to_destroy: int = fx[Fx.VALUE]
	var target_mode: int = fx[Fx.DESTRUCTION_MODE] if fx.size() > Fx.DESTRUCTION_MODE else CardData.DestructionMode.ANY
	var target_tier_filter: int = fx[Fx.SPECIFIC_UNIT_TIER] if fx.size() > Fx.SPECIFIC_UNIT_TIER else -1

	var target_side := side if target_type == 0 else CombatSchema.get_opponent_side(side, role)
	var target_role := role if target_type == 0 else CombatSchema.get_opponent_role(role)
	if target_side.is_empty(): return

	var destroyed_count := 0
	var victim_names: Array[String] = []

	while destroyed_count < count_to_destroy:
		var target_unit: Array = []

		for unit in target_side["units"]:
			if unit[U.TIER] != target_tier_filter or unit[U.HP] <= 0:
				continue
			var is_routed: bool = unit[U.ROUTED]
			if target_mode == CardData.DestructionMode.ROUTED and not is_routed: continue
			if target_mode == CardData.DestructionMode.UNROUTED and is_routed: continue

			if target_unit.is_empty():
				target_unit = unit
				continue

			if target_mode == CardData.DestructionMode.ANY and not is_routed and target_unit[U.ROUTED]:
				target_unit = unit

		if not target_unit.is_empty():
			victim_names.append(target_unit[U.NAME])
			CombatUnitOps.destroy_unit(target_unit, target_role, on_event)
			destroyed_count += 1
		else:
			break

	if on_event.is_valid():
		if not victim_names.is_empty():
			on_event.call("ability_triggered", [card_id, " Destroyed %s tier %d unit(s) (Prioritizing Unrouted): [%s]" % [target_role, target_tier_filter, ", ".join(victim_names)], "skull_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " Effect skipped: No matching tier %d units found on %s's board." % [target_tier_filter, target_role], "skip_icon"])


static func execute_destroy_specific_tier_unit_to_gain_tokens(fx: Array, token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var target_type: int = fx[Fx.TARGET]
	var token_val: int = fx[Fx.VALUE]
	var target_tier_filter: int = fx[Fx.SPECIFIC_UNIT_TIER] if fx.size() > Fx.SPECIFIC_UNIT_TIER else -1
	var target_mode: int = fx[Fx.DESTRUCTION_MODE] if fx.size() > Fx.DESTRUCTION_MODE else 0
	var pool_type: int = fx[Fx.GAIN_TOKEN_TYPE] if fx.size() > Fx.GAIN_TOKEN_TYPE else 0
	var count_to_destroy := 1

	var target_side := side if target_type == 0 else CombatSchema.get_opponent_side(side, role)
	var target_role := role if target_type == 0 else CombatSchema.get_opponent_role(role)
	if target_side.is_empty(): return

	var destroyed_count := 0
	var victim_names: Array[String] = []

	while destroyed_count < count_to_destroy:
		var target_unit: Array = []

		for unit in target_side["units"]:
			if unit[U.TIER] != target_tier_filter or unit[U.HP] <= 0:
				continue
			var is_routed: bool = unit[U.ROUTED]
			if target_mode == CardData.DestructionMode.ROUTED and not is_routed: continue
			if target_mode == CardData.DestructionMode.UNROUTED and is_routed: continue

			if target_unit.is_empty():
				target_unit = unit
				continue

			if target_mode == CardData.DestructionMode.ANY and not is_routed and target_unit[U.ROUTED]:
				target_unit = unit

		if not target_unit.is_empty():
			victim_names.append(target_unit[U.NAME])
			CombatUnitOps.destroy_unit(target_unit, target_role, on_event)
			destroyed_count += 1
		else:
			break

	if destroyed_count > 0:
		if on_event.is_valid():
			var mode_label: String = CardData.DestructionMode.keys()[target_mode]
			on_event.call("ability_triggered", [card_id, " Destroyed %s tier %d unit(s) (%s Mode): [%s]" % [target_role, target_tier_filter, mode_label, ", ".join(victim_names)], "skull_icon"])

		var is_opponent: bool = (target_type != 0)
		var effective_token := CombatUnitOps.validate_token_type(pool_type)
		var label := "Offence" if effective_token == CardData.CombatTokenType.OFFENSE else "Defence"

		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, "Resolved GAIN_COMBAT_TOKEN: %s gained +%d %s Token(s) via Sacrifice." % [target_role, token_val, label], "token_icon"])

		CombatUnitOps.gain_or_lose_tokens(token_pools, role, effective_token, token_val, is_opponent, side.get("parent_state", {}))

		if on_event.is_valid():
			var target_base_idx: int = TokenSlot.ATK_OFF if target_role == "Attacker" else TokenSlot.DEF_OFF
			on_event.call("tokens_updated", [target_role, token_pools[target_base_idx], token_pools[target_base_idx + 1]])
	else:
		if on_event.is_valid():
			var mode_label: String = CardData.DestructionMode.keys()[target_mode]
			on_event.call("ability_triggered", [card_id, " Effect skipped: No matching tier %d units (%s Mode) found on %s's board." % [target_tier_filter, mode_label, target_role], "skip_icon"])


static func execute_retreat_lowest_tier(fx: Array, _token_pools: Array, side: Dictionary, role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var target_type: int = fx[Fx.TARGET]
	var count_to_retreat: int = fx[Fx.VALUE]
	var target_mode: int = fx[Fx.DESTRUCTION_MODE] if fx.size() > Fx.DESTRUCTION_MODE else CardData.DestructionMode.ANY

	var target_side := side if target_type == 0 else CombatSchema.get_opponent_side(side, role)
	var target_role := role if target_type == 0 else CombatSchema.get_opponent_role(role)
	if target_side.is_empty(): return

	var retreated_count := 0
	var victim_names: Array[String] = []

	while retreated_count < count_to_retreat:
		var target_unit: Array = []
		var lowest_tier: int = 999

		for unit in target_side["units"]:
			if unit[U.HP] <= 0:
				continue
			var is_routed: bool = unit[U.ROUTED]
			if target_mode == CardData.DestructionMode.ROUTED and not is_routed: continue
			if target_mode == CardData.DestructionMode.UNROUTED and is_routed: continue

			var unit_tier: int = unit[U.TIER]
			if unit_tier < lowest_tier:
				lowest_tier = unit_tier
				target_unit = unit
			elif unit_tier == lowest_tier and target_mode == CardData.DestructionMode.ANY:
				if is_routed and not target_unit[U.ROUTED]:
					target_unit = unit

		if not target_unit.is_empty():
			victim_names.append(target_unit[U.NAME])
			CombatUnitOps.retreat_unit(target_unit, target_role, on_event)
			retreated_count += 1
		else:
			break

	if on_event.is_valid():
		if not victim_names.is_empty():
			on_event.call("ability_triggered", [card_id, " Retreated %s lowest-tier unit(s): [%s]" % [target_role, ", ".join(victim_names)], "retreat_icon"])
		elif target_mode == CardData.DestructionMode.ROUTED:
			on_event.call("ability_triggered", [card_id, " Effect skipped: No routed units found on %s's board." % target_role, "skip_icon"])


static func execute_spawn_unit(fx: Array, _token_pools: Array, side: Dictionary, _role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty(): return

	var unit_type: int = fx[Fx.POOL]
	var spawn_count: int = fx[Fx.VALUE] if fx[Fx.VALUE] is int else 1
	var faction_id: int = side.get("faction_id", 0)

	var blueprint: Dictionary = FactionRegistry.get_unit_blueprint(faction_id, unit_type)
	if blueprint.is_empty():
		return

	if spawn_count > 0:
		for i in range(spawn_count):
			CombatUnitOps.spawn_unit_from_blueprint(side, blueprint)

		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Reinforcements Deployed: Added %d unrouted %s unit(s)." % [spawn_count, blueprint.get("unit_name", "")], "guard_icon"])
			CombatTelemetry.log_current_army_statuses(parent_state, on_event, "damage_step")


static func execute_spawn_reinforcement_token(_fx: Array, _token_pools: Array, side: Dictionary, _role: String, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty(): return

	var is_ground: bool = parent_state.get("is_ground_combat", true)
	var faction: int = side.get("faction_id", 0)

	var target_unit_cfg: Dictionary = FactionRegistry.get_tier_0_blueprint(faction, not is_ground)
	if not target_unit_cfg.is_empty():
		CombatUnitOps.spawn_unit_from_blueprint(side, target_unit_cfg)

		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Reinforcements Deployed: Added 1 unrouted %s unit." % target_unit_cfg["unit_name"], "guard_icon"])
			CombatTelemetry.log_current_army_statuses(parent_state, on_event, "damage_step")
	else:
		push_warning("Spawn skipped: No Tier 0 unit matching is_ship=%s found for Faction ID %d." % [str(not is_ground), faction])


static func execute_delay_until_damage_step(fx: Array, token_pools: Array, side: Dictionary, role: String, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var state: Dictionary = side.get("parent_state", {})
	if state.is_empty(): return

	var nested_effects: Array = fx[Fx.VALUE]
	for nested_fx in nested_effects:
		queue_delayed_effect_until_start_of_damage_step(state, nested_fx, token_pools, side, role, card_id, units_valid, on_event)


static func execute_delay_until_end_of_damage_step(fx: Array, token_pools: Array, side: Dictionary, role: String, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var state: Dictionary = side.get("parent_state", {})
	if state.is_empty(): return

	var nested_effects: Array = fx[Fx.VALUE]
	for nested_fx in nested_effects:
		queue_delayed_effect_until_end_of_damage_step(state, nested_fx, token_pools, side, role, card_id, units_valid, on_event)
