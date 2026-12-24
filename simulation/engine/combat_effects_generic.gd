extends Object
class_name CombatEffectsGeneric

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
# SHARED DICE & ROUT POOL PIPELINES (Also used by CombatEffectsFaction)
# ==============================================================================

static func add_dice_to_pool(target_side: Array, target_side_id: int, requested_val: int, pool_type: int, card_id: int, original_side: Array, on_event: Callable) -> void:
	var dice_cap: int = target_side[S.MAX_DICE_CAP]
	var allowed_val: int = min(requested_val, CombatUnitOps.get_dice_headroom(target_side))
	var has_log: bool = on_event.is_valid()

	if allowed_val <= 0:
		if has_log:
			on_event.call("ability_triggered", [card_id, " Gain skipped: %s is already at the maximum %d dice cap." % [CombatSchema.ROLE_NAMES[target_side_id], dice_cap], "reroll_icon"])
		return

	if has_log:
		on_event.call("ability_triggered", [card_id, "Resolved GAIN_DICE (Allowed: %d out of %d for %s)" % [allowed_val, requested_val, CombatSchema.ROLE_NAMES[target_side_id]], "dice_icon"])

	var b_offence: int = 0
	var b_defence: int = 0
	var b_morale: int = 0

	if pool_type == 0:
		var rng: RandomNumberGenerator = CombatSchema.get_rng(original_side)
		for d in range(allowed_val):
			match CombatSchema.roll_custom_die_index(rng):
				0: b_offence += 1
				1: b_defence += 1
				2: b_morale += 1
	else:
		match pool_type:
			1: b_offence = allowed_val
			2: b_defence = allowed_val
			3: b_morale = allowed_val

	target_side[S.OFFENCE] += b_offence
	target_side[S.DEFENCE] += b_defence
	target_side[S.MORALE] += b_morale

	if has_log:
		var target_role: String = CombatSchema.ROLE_NAMES[target_side_id]
		on_event.call("bonus_dice_rolled", [target_role, b_offence, b_defence, b_morale])
		on_event.call("dice_updated", [target_role, target_side[S.OFFENCE], target_side[S.DEFENCE], target_side[S.MORALE]])

		var state = original_side[S.PARENT_STATE]
		if state != null:
			CombatTelemetry.log_current_dice_pools(on_event, state[M.ATTACKER], state[M.DEFENDER], "Dice Gain")


static func remove_dice_from_pool(target_side: Array, target_side_id: int, requested_val: int, pool_type: int, card_id: int, original_side: Array, on_event: Callable) -> void:
	var raw_loss_count: int = abs(requested_val)
	var has_log: bool = on_event.is_valid()

	var b_offence: int = 0
	var b_defence: int = 0
	var b_morale: int = 0

	if pool_type == 0:
		var cur_o: int = target_side[S.OFFENCE]
		var cur_d: int = target_side[S.DEFENCE]
		var cur_m: int = target_side[S.MORALE]
		var total_avail: int = cur_o + cur_d + cur_m
		if total_avail <= 0:
			if has_log:
				on_event.call("ability_triggered", [card_id, " Loss skipped: %s has no dice to lose." % CombatSchema.ROLE_NAMES[target_side_id], "reroll_icon"])
			return

		var rng: RandomNumberGenerator = CombatSchema.get_rng(original_side)
		var total_to_remove: int = min(raw_loss_count, total_avail)
		for d in range(total_to_remove):
			var pick: int = CombatSchema.rand_index(total_avail, rng)
			total_avail -= 1
			if pick < cur_o:
				cur_o -= 1
				b_offence += 1
			elif pick < cur_o + cur_d:
				cur_d -= 1
				b_defence += 1
			else:
				cur_m -= 1
				b_morale += 1
	else:
		match pool_type:
			1: b_offence = min(raw_loss_count, target_side[S.OFFENCE])
			2: b_defence = min(raw_loss_count, target_side[S.DEFENCE])
			3: b_morale = min(raw_loss_count, target_side[S.MORALE])

	if b_offence + b_defence + b_morale <= 0:
		if has_log:
			on_event.call("ability_triggered", [card_id, " Loss skipped: Specified pools on %s are already completely empty." % CombatSchema.ROLE_NAMES[target_side_id], "reroll_icon"])
		return

	target_side[S.OFFENCE] -= b_offence
	target_side[S.DEFENCE] -= b_defence
	target_side[S.MORALE] -= b_morale

	if has_log:
		var target_role: String = CombatSchema.ROLE_NAMES[target_side_id]
		on_event.call("dice_lost", [card_id, target_role, b_offence, b_defence, b_morale])
		on_event.call("dice_updated", [target_role, target_side[S.OFFENCE], target_side[S.DEFENCE], target_side[S.MORALE]])

		var state = original_side[S.PARENT_STATE]
		if state != null:
			CombatTelemetry.log_current_dice_pools(on_event, state[M.ATTACKER], state[M.DEFENDER], "Dice Loss")


static func convert_dice_in_pool(target_side: Array, target_side_id: int, max_to_convert: int, target_pool_type: int, card_id: int, original_side: Array, on_event: Callable, source_pool_type: int = -1) -> void:
	var target_stat: int = CombatSchema.STAT_BY_POOL.get(target_pool_type, -1)
	if target_stat == -1:
		return

	var constrained_stat: int = CombatSchema.STAT_BY_POOL.get(source_pool_type, -1)
	var stripped_o: int = 0
	var stripped_d: int = 0
	var stripped_m: int = 0
	var converted_count: int = 0

	for conversion in range(max_to_convert):
		var best_source_stat: int = -1

		if constrained_stat != -1:
			if target_side[constrained_stat] > 0 and constrained_stat != target_stat:
				best_source_stat = constrained_stat
		else:
			var max_available: int = 0
			for src_stat in range(3):
				if src_stat == target_stat:
					continue
				if target_side[src_stat] > max_available:
					max_available = target_side[src_stat]
					best_source_stat = src_stat

		if best_source_stat == -1 or target_side[best_source_stat] <= 0:
			break

		target_side[best_source_stat] -= 1
		target_side[target_stat] += 1
		match best_source_stat:
			0: stripped_o += 1
			1: stripped_d += 1
			2: stripped_m += 1
		converted_count += 1

	if converted_count > 0 and on_event.is_valid():
		var target_role: String = CombatSchema.ROLE_NAMES[target_side_id]
		var target_label: String = CombatSchema.STAT_LABELS[target_stat]

		if stripped_o > 0:
			on_event.call("dice_converted", [card_id, target_role, stripped_o, CombatSchema.STAT_LABELS[0], stripped_o, target_label])
		if stripped_d > 0:
			on_event.call("dice_converted", [card_id, target_role, stripped_d, CombatSchema.STAT_LABELS[1], stripped_d, target_label])
		if stripped_m > 0:
			on_event.call("dice_converted", [card_id, target_role, stripped_m, CombatSchema.STAT_LABELS[2], stripped_m, target_label])

		on_event.call("dice_updated", [target_role, target_side[S.OFFENCE], target_side[S.DEFENCE], target_side[S.MORALE]])

		var state = original_side[S.PARENT_STATE]
		if state != null:
			CombatTelemetry.log_current_dice_pools(on_event, state[M.ATTACKER], state[M.DEFENDER], "Conversion")


static func convert_dice_to_random_different_dice(target_side: Array, target_side_id: int, max_to_convert: int, source_pool_type: int, card_id: int, original_side: Array, on_event: Callable) -> void:
	var source_stat: int = CombatSchema.STAT_BY_POOL.get(source_pool_type, -1)
	if source_stat == -1:
		return

	var actual_convert_count: int = min(max_to_convert, target_side[source_stat])
	if actual_convert_count <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, "Conversion skipped: 0 %s dice available on %s's side." % [CombatSchema.POOL_LABELS[source_pool_type], CombatSchema.ROLE_NAMES[target_side_id]], "skip_icon"])
		return

	var alt_a: int = (source_stat + 1) % 3
	var alt_b: int = (source_stat + 2) % 3
	var rng: RandomNumberGenerator = CombatSchema.get_rng(original_side)

	var added_o: int = 0
	var added_d: int = 0
	var added_m: int = 0
	target_side[source_stat] -= actual_convert_count

	for iteration in range(actual_convert_count):
		var chosen_stat: int = alt_a if CombatSchema.rand_index(2, rng) == 0 else alt_b
		target_side[chosen_stat] += 1
		match chosen_stat:
			0: added_o += 1
			1: added_d += 1
			2: added_m += 1

	if on_event.is_valid():
		var target_role: String = CombatSchema.ROLE_NAMES[target_side_id]
		var source_label: String = CombatSchema.STAT_LABELS[source_stat]

		if added_o > 0:
			on_event.call("dice_converted", [card_id, target_role, added_o, source_label, added_o, CombatSchema.STAT_LABELS[0]])
		if added_d > 0:
			on_event.call("dice_converted", [card_id, target_role, added_d, source_label, added_d, CombatSchema.STAT_LABELS[1]])
		if added_m > 0:
			on_event.call("dice_converted", [card_id, target_role, added_m, source_label, added_m, CombatSchema.STAT_LABELS[2]])

		on_event.call("dice_updated", [target_role, target_side[S.OFFENCE], target_side[S.DEFENCE], target_side[S.MORALE]])

		var state = original_side[S.PARENT_STATE]
		if state != null:
			CombatTelemetry.log_current_dice_pools(on_event, state[M.ATTACKER], state[M.DEFENDER], "Conversion")


static func reroll_dice_in_pool(target_side: Array, target_side_id: int, val: int, pool_type: int, card_id: int, on_event: Callable) -> void:
	var current_o: int = target_side[S.OFFENCE]
	var current_d: int = target_side[S.DEFENCE]
	var current_m: int = target_side[S.MORALE]
	var rng: RandomNumberGenerator = CombatSchema.get_rng(target_side)

	var is_all_flush: bool = (val == -1)
	var actual_reroll_count: int = 0
	var removed_o: int = 0
	var removed_d: int = 0
	var removed_m: int = 0
	var pool_label: String = "Random"

	if pool_type == 0:
		var total_dice: int = current_o + current_d + current_m
		actual_reroll_count = total_dice if is_all_flush else min(val, total_dice)
		if actual_reroll_count <= 0:
			return

		var rem_o: int = current_o
		var rem_d: int = current_d
		var avail: int = total_dice
		for iteration in range(actual_reroll_count):
			var pick: int = CombatSchema.rand_index(avail, rng)
			avail -= 1
			if pick < rem_o:
				rem_o -= 1
				removed_o += 1
			elif pick < rem_o + rem_d:
				rem_d -= 1
				removed_d += 1
			else:
				removed_m += 1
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
					"Reroll skipped: %s has 0 %s dice to clear." % [CombatSchema.ROLE_NAMES[target_side_id], pool_label],
					"skip_icon"
				])
			return

	target_side[S.OFFENCE] -= removed_o
	target_side[S.DEFENCE] -= removed_d
	target_side[S.MORALE] -= removed_m

	var added_o: int = 0
	var added_d: int = 0
	var added_m: int = 0

	for iteration in range(actual_reroll_count):
		match CombatSchema.roll_custom_die_index(rng):
			0: added_o += 1
			1: added_d += 1
			2: added_m += 1

	target_side[S.OFFENCE] += added_o
	target_side[S.DEFENCE] += added_d
	target_side[S.MORALE] += added_m

	if on_event.is_valid():
		var target_role: String = CombatSchema.ROLE_NAMES[target_side_id]
		on_event.call("batch_dice_roll", [
			card_id,
			target_role,
			is_all_flush,
			actual_reroll_count,
			pool_label,
			removed_o, removed_d, removed_m,
			added_o, added_d, added_m
		])
		on_event.call("dice_updated", [target_role, target_side[S.OFFENCE], target_side[S.DEFENCE], target_side[S.MORALE]])


static func perform_rout_or_spend_tax(opp_side: Array, opp_id: int, target_stat: int, penalty_amount: int, card_id: int, state: Array, on_event: Callable) -> void:
	if opp_side[target_stat] >= penalty_amount:
		opp_side[target_stat] -= penalty_amount

		if on_event.is_valid():
			var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
			var target_label: String = "Offence" if target_stat == Stat.OFFENCE else ("Defence" if target_stat == Stat.DEFENCE else "Morale")
			on_event.call("ability_triggered", [card_id, "Tax Paid: %s spent %d %s dice to prevent unit routing." % [opp_role, penalty_amount, target_label], "tax_icon"])
			on_event.call("dice_updated", [opp_role, opp_side[S.OFFENCE], opp_side[S.DEFENCE], opp_side[S.MORALE]])
	else:
		var target_unit := CombatUnitOps.find_lowest_tier_routable_unit(opp_side)
		if not target_unit.is_empty():
			target_unit[U.ROUTED] = true

			if on_event.is_valid():
				var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
				on_event.call("ability_triggered", [card_id, " Insufficient dice pool! Forced routing resolved on %s." % target_unit[U.NAME], "axe_icon"])
				on_event.call("unit_routed", [opp_role, target_unit[U.NAME], 0])

			CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
			check_spend_dice_to_destroy_routed(opp_side, opp_id, target_unit, state, on_event)


static func check_spend_dice_to_destroy_routed(routed_side: Array, routed_side_id: int, routed_unit: Array, state: Array, on_event: Callable) -> void:
	var killer_id: int = 1 - routed_side_id
	var killer_side: Array = state[killer_id]
	var trigger = killer_side[S.SPEND_DICE_TO_DESTROY_ROUTED_FX]
	if trigger == null:
		return
	if routed_unit[U.HP] <= 0:
		return

	var has_log: bool = on_event.is_valid()
	var killer_card_id: int = int(trigger[2])

	if CombatUnitOps.is_unit_ability_destroy_protected(routed_side, routed_unit):
		if has_log:
			on_event.call("ability_triggered", [killer_card_id, " %s is immune to card-ability destruction this round!" % routed_unit[U.NAME], "shield_icon"])
		return

	var cost: int = int(trigger[0])
	var stat_idx: int = int(trigger[1])
	if stat_idx < 0 or killer_side[stat_idx] < cost:
		return

	killer_side[stat_idx] -= cost
	var routed_role: String = CombatSchema.ROLE_NAMES[routed_side_id]
	if has_log:
		var killer_role: String = CombatSchema.ROLE_NAMES[killer_id]
		on_event.call("ability_triggered", [killer_card_id, " %s spent %d %s die to destroy routed %s!" % [killer_role, cost, CombatSchema.STAT_LABELS[stat_idx], routed_unit[U.NAME]], "axe_icon"])
		on_event.call("dice_updated", [killer_role, killer_side[S.OFFENCE], killer_side[S.DEFENCE], killer_side[S.MORALE]])

	CombatUnitOps.destroy_unit(routed_unit, routed_role, on_event)
	check_on_unit_destroyed_triggers(routed_side, routed_unit, state, on_event)

	if has_log:
		CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")


static func check_on_unit_destroyed_triggers(destroyed_side: Array, destroyed_unit: Array, state: Array, on_event: Callable) -> void:
	# 1. Track Replace Casualties (spawns 1 CL0 unit at end of assess damage step if ANY unit died this round)
	var replace_fx = destroyed_side[S.REPLACE_CASUALTIES_FX]
	if replace_fx != null:
		replace_fx[2] = true

	# 2. Revive matching destroyed unit routed in place for free (e.g. TS All Is Dust)
	var revive_fx = destroyed_side[S.REVIVE_UNIT_ROUTED_FX]
	if revive_fx != null and destroyed_unit[U.HP] <= 0:
		var allowed_types: Array = revive_fx[0]
		var remaining: int = int(revive_fx[1])
		if (remaining > 0 or remaining == -1) and allowed_types.has(destroyed_unit[U.TYPE]):
			destroyed_unit[U.HP] = destroyed_unit[U.MAX_HP]
			destroyed_unit[U.ROUTED] = true
			if remaining > 0:
				remaining -= 1
				if remaining <= 0:
					destroyed_side[S.REVIVE_UNIT_ROUTED_FX] = null
				else:
					revive_fx[1] = remaining
			if on_event.is_valid():
				on_event.call("ability_triggered", [int(revive_fx[2]), " All Is Dust: %s returned to the battlefield routed!" % destroyed_unit[U.NAME], "saved_from_destruction_icon"])
				CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")

	# 3. Spend die to revive destroyed unit routed in place (e.g. TS Return to Dust; Morale first, then random)
	var spend_revive_fx = destroyed_side[S.SPEND_DIE_REVIVE_ROUTED_FX]
	if spend_revive_fx != null and destroyed_unit[U.HP] <= 0:
		var cost: int = int(spend_revive_fx[0])
		var rem_revives: int = int(spend_revive_fx[1])
		var total_dice: int = destroyed_side[S.OFFENCE] + destroyed_side[S.DEFENCE] + destroyed_side[S.MORALE]
		if (rem_revives > 0 or rem_revives == -1) and total_dice >= cost:
			var destroyed_side_id: int = Side.ATTACKER if is_same(destroyed_side, state[M.ATTACKER]) else Side.DEFENDER
			var sr_card_id: int = int(spend_revive_fx[2])
			for _d in range(cost):
				var spend_pool: int = CardData.DicePoolType.MORALE if destroyed_side[S.MORALE] > 0 else CardData.DicePoolType.RANDOM
				remove_dice_from_pool(destroyed_side, destroyed_side_id, 1, spend_pool, sr_card_id, destroyed_side, on_event)
			destroyed_unit[U.HP] = destroyed_unit[U.MAX_HP]
			destroyed_unit[U.ROUTED] = true
			if rem_revives > 0:
				rem_revives -= 1
				if rem_revives <= 0:
					destroyed_side[S.SPEND_DIE_REVIVE_ROUTED_FX] = null
				else:
					spend_revive_fx[1] = rem_revives
			if on_event.is_valid():
				on_event.call("ability_triggered", [sr_card_id, " Return to Dust: Spent %d die to return %s to the battlefield routed!" % [cost, destroyed_unit[U.NAME]], "saved_from_destruction_icon"])
				CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")

	# 4. Deadly Demise retaliation: when a matching friendly unit is destroyed, destroy 1 enemy unit
	var dd_fx = destroyed_side[S.DESTROY_ENEMY_ON_UNIT_DESTROYED_FX]
	if dd_fx != null:
		var dd_types: Array = dd_fx[0]
		var dd_rem: int = int(dd_fx[1])
		if (dd_rem > 0 or dd_rem == -1) and dd_types.has(destroyed_unit[U.TYPE]):
			var dd_card_id: int = int(dd_fx[2])
			if dd_rem > 0:
				dd_rem -= 1
				if dd_rem <= 0:
					destroyed_side[S.DESTROY_ENEMY_ON_UNIT_DESTROYED_FX] = null
				else:
					dd_fx[1] = dd_rem
			var opp_id: int = Side.DEFENDER if is_same(destroyed_side, state[M.ATTACKER]) else Side.ATTACKER
			var opp_side: Array = state[opp_id]
			var target_unit: Array = []
			var best_tier: int = -1
			for unit in opp_side[S.UNITS]:
				if unit[U.HP] <= 0:
					continue
				if CombatUnitOps.is_unit_ability_destroy_protected(opp_side, unit):
					continue
				var utier: int = unit[U.TIER]
				if utier > best_tier:
					best_tier = utier
					target_unit = unit
				elif utier == best_tier and not unit[U.ROUTED] and target_unit[U.ROUTED]:
					target_unit = unit
			if not target_unit.is_empty():
				var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
				CombatUnitOps.destroy_unit(target_unit, opp_role, on_event)
				if on_event.is_valid():
					on_event.call("ability_triggered", [dd_card_id, " Deadly Demise: %s destroyed! Retaliated by destroying enemy %s!" % [destroyed_unit[U.NAME], target_unit[U.NAME]], "boom_icon"])
					CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
				check_on_unit_destroyed_triggers(opp_side, target_unit, state, on_event)

	# 5. Immediate per-destruction ground reinforcement (e.g. GSC The Purebrood)
	var trigger = destroyed_side[S.REINFORCE_ON_GROUND_DESTROY_FX]
	if trigger == null:
		return
	if destroyed_unit[U.IS_SHIP]:
		return

	var min_destroyed_tier: int = int(trigger[0])
	if destroyed_unit[U.TIER] < min_destroyed_tier:
		return

	var spawn_count: int = int(trigger[1])
	var spawn_tier: int = int(trigger[2])
	var trigger_card_id: int = int(trigger[3])

	var blueprint: Dictionary = FactionRegistry.get_unit_by_tier_blueprint(destroyed_side[S.FACTION_ID], spawn_tier, false)
	if blueprint.is_empty():
		return

	for _i in range(spawn_count):
		CombatUnitOps.spawn_unit_from_blueprint(destroyed_side, blueprint)

	if on_event.is_valid():
		on_event.call("ability_triggered", [
			trigger_card_id,
			" %s destroyed (CL %d >= %d): Spawned %d unrouted %s unit(s)!" % [destroyed_unit[U.NAME], destroyed_unit[U.TIER], min_destroyed_tier, spawn_count, blueprint.get("unit_name", "")],
			"guard_icon"
		])
		CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")


static func queue_delayed_effect_until_start_of_damage_step(state: Array, fx: Array, token_pools: Array, side: Array, side_id: int, active_card_id: int, has_valid_units: bool, on_event: Callable) -> void:
	state[M.DELAYED_START].append([fx, token_pools, side, side_id, active_card_id, has_valid_units, on_event])


static func queue_delayed_effect_until_end_of_damage_step(state: Array, fx: Array, token_pools: Array, side: Array, side_id: int, active_card_id: int, has_valid_units: bool, on_event: Callable) -> void:
	state[M.DELAYED_END].append([fx, token_pools, side, side_id, active_card_id, has_valid_units, on_event])


static func queue_delayed_effect_until_start_of_next_round(state: Array, fx: Array, token_pools: Array, side: Array, side_id: int, active_card_id: int, has_valid_units: bool, on_event: Callable) -> void:
	state[M.DELAYED_NEXT_ROUND].append([fx, token_pools, side, side_id, active_card_id, has_valid_units, on_event])


# ==============================================================================
# GENERIC DICE EFFECTS
# ==============================================================================

static func execute_gain_dice(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id

	add_dice_to_pool(target_side, target_id, fx[Fx.VALUE], 0, card_id, side, on_event)


static func execute_gain_specific_dice(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id

	add_dice_to_pool(target_side, target_id, fx[Fx.VALUE], fx[Fx.POOL], card_id, side, on_event)


static func execute_lose_dice(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id

	remove_dice_from_pool(target_side, target_id, fx[Fx.VALUE], 0, card_id, side, on_event)


static func execute_lose_specific_dice(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id

	remove_dice_from_pool(target_side, target_id, fx[Fx.VALUE], fx[Fx.POOL], card_id, side, on_event)


static func execute_convert_dice_to_specific_dice(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id
	var target_pool_type: int = fx[Fx.GAIN_DICE_TYPE] if fx.size() > Fx.GAIN_DICE_TYPE else -1

	convert_dice_in_pool(target_side, target_id, fx[Fx.VALUE], target_pool_type, card_id, side, on_event, fx[Fx.POOL])


static func execute_convert_dice_to_random_different_dice(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id

	convert_dice_to_random_different_dice(target_side, target_id, fx[Fx.VALUE], fx[Fx.POOL], card_id, side, on_event)


static func execute_reroll(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id
	var pool_type: int = fx[Fx.POOL] if fx.size() > Fx.POOL else 0

	reroll_dice_in_pool(target_side, target_id, fx[Fx.VALUE], pool_type, card_id, on_event)


static func execute_reroll_all_specific_dice(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id

	reroll_dice_in_pool(target_side, target_id, -1, fx[Fx.POOL], card_id, on_event)


static func execute_reroll_any_dice_for_each_unit(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var allowed_unit_types: Array = []
	if fx.size() > Fx.REQ_UNIT_TYPES and fx[Fx.REQ_UNIT_TYPES] is Array:
		allowed_unit_types = fx[Fx.REQ_UNIT_TYPES]
	elif fx.size() > Fx.MAX_VALUE and fx[Fx.MAX_VALUE] is Array:
		allowed_unit_types = fx[Fx.MAX_VALUE]

	var single_unit_type: int = int(fx[Fx.VALUE]) if fx.size() > Fx.VALUE else 0
	var targets_self: bool = (fx[Fx.TARGET] == 0)

	var opp_side: Array = CombatSchema.get_opponent_side(side, side_id)
	if opp_side.is_empty():
		return

	var reroll_side: Array = side if targets_self else opp_side
	var reroll_id: int = side_id if targets_self else (1 - side_id)

	var unit_count: int = 0
	var use_list: bool = not allowed_unit_types.is_empty()
	for unit in side[S.UNITS]:
		if unit[U.HP] <= 0 or unit[U.ROUTED]:
			continue
		var is_match: bool = allowed_unit_types.has(unit[U.TYPE]) if use_list else (unit[U.TYPE] == single_unit_type)
		if is_match:
			unit_count += 1

	if unit_count <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Reroll Any failed: 0 scaling units found. (Allowed Array Size: %d, Fallback ID Check: %d)" % [allowed_unit_types.size(), single_unit_type], "x_icon"])
		return

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Reroll Any: Scanned %d active scaling unit(s)." % unit_count, "scan_icon"])

	reroll_dice_in_pool(reroll_side, reroll_id, unit_count, 0, card_id, on_event)


static func execute_reroll_specific_dice_for_each_unit(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var pool_type: int = fx[Fx.POOL]
	var allowed_unit_types: Array = []
	if fx.size() > Fx.REQ_UNIT_TYPES and fx[Fx.REQ_UNIT_TYPES] is Array:
		allowed_unit_types = fx[Fx.REQ_UNIT_TYPES]
	elif fx.size() > Fx.MAX_VALUE and fx[Fx.MAX_VALUE] is Array:
		allowed_unit_types = fx[Fx.MAX_VALUE]

	var single_unit_type: int = int(fx[Fx.VALUE]) if fx.size() > Fx.VALUE else 0
	var targets_self: bool = (fx[Fx.TARGET] == 0)

	var opp_side: Array = CombatSchema.get_opponent_side(side, side_id)
	if opp_side.is_empty():
		return

	var reroll_side: Array = side if targets_self else opp_side
	var reroll_id: int = side_id if targets_self else (1 - side_id)

	var unit_count: int = 0
	var use_list: bool = not allowed_unit_types.is_empty()
	for unit in side[S.UNITS]:
		if unit[U.HP] <= 0 or unit[U.ROUTED]:
			continue
		var is_match: bool = allowed_unit_types.has(unit[U.TYPE]) if use_list else (unit[U.TYPE] == single_unit_type)
		if is_match:
			unit_count += 1

	if unit_count <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " 0 scaling units found. (Allowed Array Size: %d, Fallback ID Check: %d)" % [allowed_unit_types.size(), single_unit_type], "x_icon"])
		return

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Scanned %d active scaling unit(s)." % unit_count, "scan_icon"])

	reroll_dice_in_pool(reroll_side, reroll_id, unit_count, pool_type, card_id, on_event)


static func execute_gain_dice_per_different_tier_unit(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var multiplier: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var max_cap: int = int(fx[Fx.MAX_VALUE]) if fx.size() > Fx.MAX_VALUE else -1

	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id

	var unique_tier_count: int = CombatUnitOps.count_unrouted_units_of_different_tier(side)
	if unique_tier_count <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Scaling failed: Zero unrouted tiers found.", "x_icon"])
		return

	var dice_to_gain: int = unique_tier_count * multiplier
	if max_cap > 0 and dice_to_gain > max_cap:
		dice_to_gain = max_cap

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Diversity Scaling: Found %d unique unrouted command levels. Gaining %d dice." % [unique_tier_count, dice_to_gain], "dice_icon"])

	add_dice_to_pool(target_side, target_id, dice_to_gain, 0, card_id, side, on_event)


static func execute_reroll_per_different_unrouted_tier_units(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var multiplier: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var pool_type: int = fx[Fx.POOL] if fx.size() > Fx.POOL else 0
	var max_cap: int = int(fx[Fx.MAX_VALUE]) if fx.size() > Fx.MAX_VALUE else -1

	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id

	var unique_tier_count: int = CombatUnitOps.count_unrouted_units_of_different_tier(side)
	if unique_tier_count <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Reroll scaling failed: Zero unrouted tiers found.", "x_icon"])
		return

	var reroll_count: int = unique_tier_count * multiplier
	if max_cap > 0 and reroll_count > max_cap:
		reroll_count = max_cap

	if on_event.is_valid():
		var pool_label: String = "Defence" if pool_type == 1 else ("Morale" if pool_type == 2 else "Offence")
		on_event.call("ability_triggered", [card_id, " Diversity Scaling: Found %d unique unrouted command levels. Forcing %d %s pool reroll(s) for %s." % [unique_tier_count, reroll_count, pool_label, CombatSchema.ROLE_NAMES[target_id]], "dice_icon"])

	reroll_dice_in_pool(target_side, target_id, reroll_count, pool_type, card_id, on_event)


static func execute_gain_dice_per_specific_dice(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var multiplier: int = fx[Fx.VALUE] if fx[Fx.VALUE] > 0 else 1
	var source_pool_type: int = fx[Fx.POOL]
	var max_cap: int = fx[Fx.MAX_VALUE] if fx[Fx.MAX_VALUE] > 0 else -1
	var gain_pool_type: int = fx[Fx.GAIN_DICE_TYPE] if fx.size() > Fx.GAIN_DICE_TYPE else 0

	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id

	var stat_key: int = CombatSchema.STAT_BY_POOL.get(source_pool_type, -1)
	if stat_key == -1: return

	var current_dice_count: int = side[stat_key]
	if current_dice_count <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Scaling failed: Zero matching source dice found.", "x_icon"])
		return

	var dice_to_gain: int = current_dice_count * multiplier
	if max_cap > 0 and dice_to_gain > max_cap:
		dice_to_gain = max_cap

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Dice Scaling: Found %d source dice. Gaining %d dice." % [current_dice_count, dice_to_gain], "dice_icon"])

	add_dice_to_pool(target_side, target_id, dice_to_gain, gain_pool_type, card_id, side, on_event)


static func execute_gain_dice_per_specific_unrouted_units(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var multiplier: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var pool_type: int = int(fx[Fx.POOL])
	var max_cap: int = int(fx[Fx.MAX_VALUE]) if fx.size() > Fx.MAX_VALUE else -1
	var allowed_unit_types: Array = fx[Fx.GAIN_PER_UNIT_TYPE] if fx.size() > Fx.GAIN_PER_UNIT_TYPE and fx[Fx.GAIN_PER_UNIT_TYPE] is Array else []

	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id

	var matching_count: int = 0
	for ut in allowed_unit_types:
		matching_count += CombatUnitOps.get_specific_unrouted_unit_amount_in_this_combat(target_side, int(ut))

	if matching_count <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Scaling skipped: Zero matching unrouted units found.", "skip_icon"])
		return

	var dice_to_gain: int = matching_count * multiplier
	if max_cap > 0 and dice_to_gain > max_cap:
		dice_to_gain = max_cap

	add_dice_to_pool(target_side, target_id, dice_to_gain, pool_type, card_id, side, on_event)


# ==============================================================================
# GENERIC TOKEN EFFECTS
# ==============================================================================

static func execute_gain_or_lose_combat_tokens(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return

	var is_opponent: bool = (fx[Fx.TARGET] != 0)
	var val: int = fx[Fx.VALUE]
	var effective_token: int = CombatUnitOps.validate_token_type(fx[Fx.POOL])
	var target_id: int = (1 - side_id) if is_opponent else side_id

	if on_event.is_valid():
		var target_role: String = CombatSchema.ROLE_NAMES[target_id]
		var label: String = "Offence" if effective_token == CardData.CombatTokenType.OFFENSE else "Defence"
		if val >= 0:
			on_event.call("ability_triggered", [card_id, "Resolved GAIN_COMBAT_TOKEN: %s gained +%d %s Token(s)." % [target_role, val, label], "token_icon"])
		else:
			on_event.call("ability_triggered", [card_id, "Resolved LOSE_COMBAT_TOKEN: %s lost %d %s Token(s)." % [target_role, abs(val), label], "token_icon"])

	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, effective_token, val, is_opponent, side[S.PARENT_STATE])

	if on_event.is_valid():
		var target_base_idx: int = target_id * 2
		on_event.call("tokens_updated", [CombatSchema.ROLE_NAMES[target_id], token_pools[target_base_idx], token_pools[target_base_idx + 1]])


static func execute_gain_token_per_specific_dice(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var is_opponent: bool = (fx[Fx.TARGET] != 0)
	var multiplier: int = int(fx[Fx.VALUE])
	var source_pool_type: int = int(fx[Fx.POOL])
	var target_token_type: int = int(fx[Fx.MAX_SPEND]) if fx.size() > Fx.MAX_SPEND else 0
	var max_cap: int = int(fx[Fx.MAX_VALUE]) if fx.size() > Fx.MAX_VALUE else -1

	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opponent else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opponent else side_id

	var source_stat: int = Stat.DEFENCE if source_pool_type == CardData.DicePoolType.DEFENSE else (Stat.MORALE if source_pool_type == CardData.DicePoolType.MORALE else Stat.OFFENCE)
	var current_dice: int = target_side[source_stat]

	if current_dice <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [
				card_id,
				" Scaling skipped: 0 %s dice in %s's pool." % [CombatSchema.STAT_LABELS[source_stat], CombatSchema.ROLE_NAMES[target_id]],
				"skip_icon"
			])
		return

	var total_allocations: int = current_dice * multiplier
	if max_cap > 0 and total_allocations > max_cap:
		total_allocations = max_cap
	if total_allocations <= 0:
		return

	if target_token_type <= 0:
		var off_gain: int = 0
		var def_gain: int = 0
		if CombatUnitOps.is_cannot_gain_defense_tokens_active(target_side):
			off_gain = total_allocations
		else:
			var rng: RandomNumberGenerator = CombatSchema.get_rng(side)
			for _t in range(total_allocations):
				if CombatSchema.rand_index(2, rng) == 0:
					off_gain += 1
				else:
					def_gain += 1

		if off_gain > 0:
			CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, off_gain, is_opponent, side[S.PARENT_STATE])
		if def_gain > 0:
			CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, def_gain, is_opponent, side[S.PARENT_STATE])

		if on_event.is_valid():
			var target_role: String = CombatSchema.ROLE_NAMES[target_id]
			on_event.call("ability_triggered", [
				card_id,
				" Scanned %d %s dice on %s's side. Awarded +%d Offense / +%d Defense token(s)." % [current_dice, CombatSchema.STAT_LABELS[source_stat], target_role, off_gain, def_gain],
				"scan_icon"
			])
			var target_base_idx: int = target_id * 2
			on_event.call("tokens_updated", [target_role, token_pools[target_base_idx], token_pools[target_base_idx + 1]])
		return

	var verified_token: int = CombatUnitOps.validate_token_type(target_token_type)
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, verified_token, total_allocations, is_opponent, side[S.PARENT_STATE])

	if on_event.is_valid():
		var target_role: String = CombatSchema.ROLE_NAMES[target_id]
		var token_label: String = "Offense" if verified_token == CardData.CombatTokenType.OFFENSE else "Defense"
		on_event.call("ability_triggered", [
			card_id,
			" Scanned %d %s dice on %s's side (x%d payout). Awarded +%d %s token(s)." % [current_dice, CombatSchema.STAT_LABELS[source_stat], target_role, multiplier, total_allocations, token_label],
			"scan_icon"
		])
		var target_base_idx: int = target_id * 2
		on_event.call("tokens_updated", [target_role, token_pools[target_base_idx], token_pools[target_base_idx + 1]])


static func execute_spend_specific_dice_to_gain_tokens(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	assert(fx.size() > Fx.GAIN_TOKEN_TYPE and fx[Fx.GAIN_TOKEN_TYPE] > 0, "CRITICAL ARCHITECTURE ERROR: Card ID %d executed 'SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS' but forgot to specify an explicit payout token type at Index 9 (gain_token_type)!" % card_id)

	var token_multiplier: int = fx[Fx.VALUE]
	var pool_type: int = fx[Fx.POOL]
	var max_spend: int = fx[Fx.MAX_SPEND] if fx.size() > Fx.MAX_SPEND else -1
	var gain_token_type: int = fx[Fx.GAIN_TOKEN_TYPE]

	if CombatUnitOps.is_damage_immunity_active(side):
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Conversion blocked: Bypassing resource trade.", "x_icon"])
		return

	if gain_token_type == 2 and side[S.CANNOT_GAIN_DEF_TOKENS]:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Conversion blocked: Suppression Active!", "x_icon"])
		return

	var source_stat: int = Stat.DEFENCE if pool_type == CardData.DicePoolType.DEFENSE else (Stat.MORALE if pool_type == CardData.DicePoolType.MORALE else Stat.OFFENCE)
	var spend_amount: int = side[source_stat]
	if max_spend > 0:
		spend_amount = min(spend_amount, max_spend)

	if spend_amount <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Conversion skipped: 0 %s dice available to trade." % CombatSchema.STAT_LABELS[source_stat], "skip_icon"])
		return

	if not CombatUnitOps.spend_die_to_continue(side, source_stat, spend_amount, side_id, on_event):
		return

	var tokens_gained: int = spend_amount * token_multiplier
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, gain_token_type, tokens_gained, false, side[S.PARENT_STATE])

	if on_event.is_valid():
		var verified_token: int = CombatUnitOps.validate_token_type(gain_token_type)
		var token_label: String = "Defense" if verified_token == CardData.CombatTokenType.DEFENSE else "Offense"
		on_event.call("ability_triggered", [card_id, " Converted %d %s dice into +%d %s tokens!" % [spend_amount, CombatSchema.STAT_LABELS[source_stat], tokens_gained, token_label], "token_icon"])


static func execute_spend_token_to_gain_specific_dice(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var max_spend: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var token_type: int = CombatUnitOps.validate_token_type(int(fx[Fx.POOL]))
	var gain_dice_type: int = int(fx[Fx.GAIN_DICE_TYPE]) if fx.size() > Fx.GAIN_DICE_TYPE else 0

	var token_idx: int = CombatUnitOps.get_token_index(side_id, token_type, false)
	var available_tokens: int = token_pools[token_idx]
	var dice_headroom: int = CombatUnitOps.get_dice_headroom(side)

	var spend_amount: int = mini(max_spend, mini(available_tokens, dice_headroom))
	if spend_amount <= 0:
		if on_event.is_valid():
			var reason: String = "already at %d dice cap" % side[S.MAX_DICE_CAP] if dice_headroom <= 0 else "no matching combat tokens available"
			on_event.call("ability_triggered", [card_id, " Token conversion skipped (%s)." % reason, "skip_icon"])
		return

	token_pools[token_idx] -= spend_amount
	if on_event.is_valid():
		var token_label: String = "Defense" if token_type == CardData.CombatTokenType.DEFENSE else "Offense"
		var dice_label: String = CombatSchema.POOL_LABELS.get(gain_dice_type, "Random")
		var self_base_idx: int = side_id * 2
		on_event.call("ability_triggered", [card_id, " Spent %d %s token(s) to gain +%d %s dice!" % [spend_amount, token_label, spend_amount, dice_label], CombatSchema.POOL_ICON_KEYS.get(gain_dice_type, "dice_icon")])
		on_event.call("tokens_updated", [CombatSchema.ROLE_NAMES[side_id], token_pools[self_base_idx], token_pools[self_base_idx + 1]])

	add_dice_to_pool(side, side_id, spend_amount, gain_dice_type, card_id, side, on_event)


static func execute_gain_token_per_unrouted_unit(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var multiplier: int = int(fx[Fx.VALUE])
	var token_type: int = int(fx[Fx.POOL])
	var filter_mode: int = int(fx[Fx.ABILITY_BLOCK])
	var allowed_unit_types: Array = fx[Fx.REQ_UNIT_TYPES] if fx.size() > Fx.REQ_UNIT_TYPES and fx[Fx.REQ_UNIT_TYPES] is Array else []
	var max_cap: int = int(fx[Fx.MAX_VALUE]) if fx.size() > Fx.MAX_VALUE else -1

	var has_log: bool = on_event.is_valid()
	var matching_unit_count: int = 0
	var counted_names: Array[String] = []

	for unit in side[S.UNITS]:
		if unit[U.HP] <= 0 or unit[U.ROUTED]:
			continue

		var is_match: bool = false
		match filter_mode:
			CardData.UnitFilterMode.REQUIRED_TYPES:
				is_match = allowed_unit_types.has(unit[U.TYPE])
			CardData.UnitFilterMode.ALL_UNITS:
				is_match = true
			CardData.UnitFilterMode.TIER_0:
				is_match = (unit[U.TIER] == 0)
			CardData.UnitFilterMode.TIER_1:
				is_match = (unit[U.TIER] == 1)
			CardData.UnitFilterMode.TIER_2:
				is_match = (unit[U.TIER] == 2)
			CardData.UnitFilterMode.TIER_3:
				is_match = (unit[U.TIER] == 3)

		if is_match:
			matching_unit_count += 1
			if has_log:
				var u_name: String = unit[U.NAME]
				if not counted_names.has(u_name):
					counted_names.append(u_name)

	if matching_unit_count <= 0:
		if has_log:
			on_event.call("ability_triggered", [card_id, " Scaling failed: Zero qualified unrouted units found on battlefield.", "x_icon"])
		return

	var tokens_to_gain: int = matching_unit_count * multiplier
	if max_cap > 0 and tokens_to_gain > max_cap:
		tokens_to_gain = max_cap

	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, token_type, tokens_to_gain, false, side[S.PARENT_STATE])

	if has_log:
		var base_idx: int = side_id * 2
		var verified_token: int = CombatUnitOps.validate_token_type(token_type)
		var pool_label: String = "Offence ⚔️" if verified_token == CardData.CombatTokenType.OFFENSE else "Defence 🛡️"
		on_event.call("ability_triggered", [card_id, " Scaling: Found %d unrouted units (%s). Gained +%d %s tokens." % [matching_unit_count, ", ".join(counted_names), tokens_to_gain, pool_label], "token_icon"])
		on_event.call("tokens_updated", [CombatSchema.ROLE_NAMES[side_id], token_pools[base_idx], token_pools[base_idx + 1]])


static func execute_gain_token_per_specific_unrouted_units(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var is_opponent: bool = (int(fx[Fx.TARGET]) != 0)
	var multiplier: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var token_type: int = int(fx[Fx.POOL])
	var max_cap: int = int(fx[Fx.MAX_VALUE]) if fx.size() > Fx.MAX_VALUE else -1
	var allowed_unit_types: Array = fx[Fx.GAIN_PER_UNIT_TYPE] if fx.size() > Fx.GAIN_PER_UNIT_TYPE and fx[Fx.GAIN_PER_UNIT_TYPE] is Array else []

	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opponent else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opponent else side_id

	var matching_unit_count: int = 0
	for ut in allowed_unit_types:
		matching_unit_count += CombatUnitOps.get_specific_unrouted_unit_amount_in_this_combat(target_side, int(ut))

	if matching_unit_count <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Scaling failed: Zero matching units found.", "x_icon"])
		return

	var tokens_to_gain: int = matching_unit_count * multiplier
	if max_cap > 0 and tokens_to_gain > max_cap:
		tokens_to_gain = max_cap

	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, token_type, tokens_to_gain, is_opponent, side[S.PARENT_STATE])

	if on_event.is_valid():
		var target_role: String = CombatSchema.ROLE_NAMES[target_id]
		var pool_label: String = "Offence" if CombatUnitOps.validate_token_type(token_type) == CardData.CombatTokenType.OFFENSE else "Defence"
		on_event.call("ability_triggered", [card_id, " Scaling: Found %d units. Gained +%d %s tokens for %s." % [matching_unit_count, tokens_to_gain, pool_label, target_role], "token_icon"])
		var target_base_idx: int = target_id * 2
		on_event.call("tokens_updated", [target_role, token_pools[target_base_idx], token_pools[target_base_idx + 1]])


static func execute_gain_token_per_different_unrouted_tier_units(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var is_opponent: bool = (fx[Fx.TARGET] != 0)
	var multiplier: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var pool_type: int = int(fx[Fx.POOL])
	var max_cap: int = int(fx[Fx.MAX_VALUE]) if fx.size() > Fx.MAX_VALUE else -1

	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opponent else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opponent else side_id

	var unique_tier_count: int = CombatUnitOps.count_unrouted_units_of_different_tier(side)
	if unique_tier_count <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Scaling failed: Zero unrouted tiers found.", "x_icon"])
		return

	var tokens_to_gain: int = unique_tier_count * multiplier
	if max_cap > 0 and tokens_to_gain > max_cap:
		tokens_to_gain = max_cap

	var effective_token: int = CombatUnitOps.validate_token_type(pool_type)
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, effective_token, tokens_to_gain, is_opponent, side[S.PARENT_STATE])

	if on_event.is_valid():
		var target_role: String = CombatSchema.ROLE_NAMES[target_id]
		var label: String = "Offence" if effective_token == CardData.CombatTokenType.OFFENSE else "Defence"
		on_event.call("ability_triggered", [card_id, " %d unique unrouted command levels. Gained +%d %s Token(s) for %s." % [unique_tier_count, tokens_to_gain, label, target_role], "token_icon"])
		var target_base_idx: int = target_id * 2
		on_event.call("tokens_updated", [target_role, token_pools[target_base_idx], token_pools[target_base_idx + 1]])


static func execute_gain_tokens_for_unrouted_units_in_excess_to_opponent(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_side: Array = state[1 - side_id]
	var excess_count: int = CombatUnitOps.count_excess_unrouted_units_compared_to_opponent(side, opp_side)
	if excess_count <= 0:
		return

	var is_opponent: bool = (fx[Fx.TARGET] != 0)
	var total_tokens: int = excess_count * int(fx[Fx.VALUE])
	var effective_token: int = CombatUnitOps.validate_token_type(fx[Fx.POOL])

	if on_event.is_valid():
		var target_id: int = (1 - side_id) if is_opponent else side_id
		var label: String = "Offence" if effective_token == CardData.CombatTokenType.OFFENSE else "Defence"
		on_event.call("ability_triggered", [card_id, " Overwhelming Swarm: %s gained +%d %s Token(s) from %d excess unrouted unit(s)!" % [CombatSchema.ROLE_NAMES[target_id], total_tokens, label, excess_count], "token_icon"])

	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, effective_token, total_tokens, is_opponent, state)


static func execute_gain_tokens_for_opponent_unrouted_units_in_excess(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_side: Array = state[1 - side_id]
	var excess_count: int = CombatUnitOps.count_excess_unrouted_units_compared_to_opponent(opp_side, side)
	if excess_count <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Scaling skipped: Opponent does not have more unrouted units.", "skip_icon"])
		return

	var multiplier: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var total_tokens: int = excess_count * multiplier
	var effective_token: int = CombatUnitOps.validate_token_type(fx[Fx.POOL])

	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, effective_token, total_tokens, false, state)

	if on_event.is_valid():
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var label: String = "Offence" if effective_token == CardData.CombatTokenType.OFFENSE else "Defence"
		on_event.call("ability_triggered", [card_id, " %s gained +%d %s Token(s) from %d excess enemy unrouted unit(s)!" % [self_role, total_tokens, label, excess_count], "token_icon"])
		var self_base_idx: int = side_id * 2
		on_event.call("tokens_updated", [self_role, token_pools[self_base_idx], token_pools[self_base_idx + 1]])


static func execute_gain_tokens_equal_to_highest_unit_morale(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var highest_morale: int = 0
	var chosen_name: String = ""
	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and unit[U.MORALE] > highest_morale:
			highest_morale = unit[U.MORALE]
			chosen_name = unit[U.NAME]

	if highest_morale <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Skipped: No living units with Morale > 0.", "skip_icon"])
		return

	var effective_token: int = CombatUnitOps.validate_token_type(fx[Fx.POOL])
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, effective_token, highest_morale, false, state)

	if on_event.is_valid():
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var label: String = "Offence" if effective_token == CardData.CombatTokenType.OFFENSE else "Defence"
		on_event.call("ability_triggered", [card_id, " %s gained +%d %s Token(s) from %s's Morale!" % [self_role, highest_morale, label, chosen_name], "token_icon"])
		var self_base_idx: int = side_id * 2
		on_event.call("tokens_updated", [self_role, token_pools[self_base_idx], token_pools[self_base_idx + 1]])


static func execute_gain_tokens_for_specific_dice_in_excess_to_opponent(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var source_pool_type: int = int(fx[Fx.POOL])
	var stat_idx: int = CombatSchema.STAT_BY_POOL.get(source_pool_type, -1)
	if stat_idx == -1: return

	var opp_side: Array = state[1 - side_id]
	var excess_dice: int = side[stat_idx] - opp_side[stat_idx]
	if excess_dice <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Scaling skipped: No excess %s dice over opponent." % CombatSchema.STAT_LABELS[stat_idx], "skip_icon"])
		return

	var multiplier: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var is_opponent: bool = (fx[Fx.TARGET] != 0)
	var token_type: int = CombatUnitOps.validate_token_type(int(fx[Fx.GAIN_TOKEN_TYPE]))
	var total_tokens: int = excess_dice * multiplier

	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, token_type, total_tokens, is_opponent, state)

	if on_event.is_valid():
		var target_id: int = (1 - side_id) if is_opponent else side_id
		var target_role: String = CombatSchema.ROLE_NAMES[target_id]
		var label: String = "Offence" if token_type == CardData.CombatTokenType.OFFENSE else "Defence"
		on_event.call("ability_triggered", [card_id, " %s gained +%d %s Token(s) from %d excess %s dice!" % [target_role, total_tokens, label, excess_dice, CombatSchema.STAT_LABELS[stat_idx]], "token_icon"])
		var target_base_idx: int = target_id * 2
		on_event.call("tokens_updated", [target_role, token_pools[target_base_idx], token_pools[target_base_idx + 1]])


# ==============================================================================
# GENERIC EXTRA ICON EFFECTS
# ==============================================================================

static func execute_gain_extra_icons_for_this_round(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var amount: int = fx[Fx.VALUE]
	var pool_type: int = fx[Fx.POOL]

	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return

	match pool_type:
		1: CombatUnitOps.add_extra_icons(target_side, amount, 0, 0)
		2: CombatUnitOps.add_extra_icons(target_side, 0, amount, 0)
		3: CombatUnitOps.add_extra_icons(target_side, 0, 0, amount)
		_: return

	if on_event.is_valid():
		var target_id: int = (1 - side_id) if is_opp else side_id
		on_event.call("ability_triggered", [card_id, " Tactical Boost: %s gained +%d extra %s icon(s)!" % [CombatSchema.ROLE_NAMES[target_id], amount, CombatSchema.EXTRA_ICON_LABELS.get(pool_type, "Unknown")], CombatSchema.POOL_ICON_KEYS.get(pool_type, "zap_icon")])

		var state = side[S.PARENT_STATE]
		if state != null:
			CombatTelemetry.log_current_extra_icons(on_event, state[M.ATTACKER][S.EXTRA_ICONS], state[M.DEFENDER][S.EXTRA_ICONS], "extra_icons_gain")


static func execute_gain_extra_icons_for_next_round(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var amount: int = fx[Fx.VALUE]
	var pool_type: int = fx[Fx.POOL]

	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return

	match pool_type:
		1: CombatUnitOps.add_next_round_extra_icons(target_side, amount, 0, 0)
		2: CombatUnitOps.add_next_round_extra_icons(target_side, 0, amount, 0)
		3: CombatUnitOps.add_next_round_extra_icons(target_side, 0, 0, amount)
		_: return

	if on_event.is_valid():
		var target_id: int = (1 - side_id) if is_opp else side_id
		on_event.call("ability_triggered", [card_id, " Tactical Foresight: %s gained +%d extra %s icon(s) for the NEXT round!" % [CombatSchema.ROLE_NAMES[target_id], amount, CombatSchema.EXTRA_ICON_LABELS.get(pool_type, "Unknown")], CombatSchema.POOL_ICON_KEYS.get(pool_type, "zap_icon")])


# ==============================================================================
# ADDITIONAL DAMAGE & TARGETING EFFECTS
# ==============================================================================

static func execute_add_additional_damage_increase_for_this_round(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var target_side: Array = side if fx[Fx.TARGET] == 0 else CombatSchema.get_opponent_side(side, side_id)
	if target_side.is_empty(): return

	var amount: int = fx[Fx.VALUE]
	target_side[S.ADD_DMG_INC] += amount

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Overwhelming Power: %s gained +%d Piercing Damage!" % [target_side[S.NAME], amount], "sword_icon"])


static func execute_add_additional_damage_reduction_for_this_round(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var target_side: Array = side if fx[Fx.TARGET] == 0 else CombatSchema.get_opponent_side(side, side_id)
	if target_side.is_empty(): return

	var amount: int = fx[Fx.VALUE]
	target_side[S.ADD_DMG_RED] += amount

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Heavy Armor: %s gained +%d Damage Reduction!" % [target_side[S.NAME], amount], "shield_icon"])


static func execute_add_additional_damage_increase_for_next_round(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var target_side: Array = side if fx[Fx.TARGET] == 0 else CombatSchema.get_opponent_side(side, side_id)
	if target_side.is_empty(): return

	var amount: int = fx[Fx.VALUE]
	target_side[S.NEXT_ROUND_ADD_DMG_INC] += amount

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Foresight: %s gained +%d Piercing Damage for the NEXT round!" % [target_side[S.NAME], amount], "sword_icon"])


static func execute_add_additional_damage_reduction_for_next_round(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var target_side: Array = side if fx[Fx.TARGET] == 0 else CombatSchema.get_opponent_side(side, side_id)
	if target_side.is_empty(): return

	var amount: int = fx[Fx.VALUE]
	target_side[S.NEXT_ROUND_ADD_DMG_RED] += amount

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Foresight: %s gained +%d Damage Reduction for the NEXT round!" % [target_side[S.NAME], amount], "shield_icon"])


static func execute_add_additional_damage_on_suffering_damage(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return
	var target_side: Array = side if fx[Fx.TARGET] == 0 else CombatSchema.get_opponent_side(side, side_id)
	if target_side.is_empty(): return

	var amount: int = fx[Fx.VALUE]
	target_side[S.ADD_DMG_ON_SUFFERING] += amount

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Spore Saturation: %s marked! Will suffer +%d additional damage upon taking hits." % [target_side[S.NAME], amount], "sword_icon"])


static func execute_activate_maximized_casualties_targeting(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var target_side: Array = side if fx[Fx.TARGET] == 0 else CombatSchema.get_opponent_side(side, side_id)
	if target_side.is_empty(): return

	target_side[S.MAXIMIZE_CASUALTIES] = true

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, "Damage dealt to %s will now ruthlessly target to maximize total casualties!" % target_side[S.NAME], "axe_icon"])


# ==============================================================================
# GENERIC RALLY EFFECTS
# ==============================================================================

static func execute_rally(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return

	if not CombatUnitOps.has_any_routed_units(side):
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Rally skipped: All units already standing.", "skip_icon"])
		return

	var val: int = fx[Fx.VALUE]
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, "Resolved RALLY effect (Max Targets: %d)" % val, "rally_icon"])

	for rally_count in range(val):
		if not CombatUnitOps.rally_highest_health_unit(side, side_id, card_id, on_event):
			break


static func execute_rally_specific_unit_type(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if fx[Fx.VALUE] is Array: return

	var val: int = int(fx[Fx.VALUE])
	var allowed_unit_types: Array = fx[Fx.GAIN_PER_UNIT_TYPE] if fx.size() > Fx.GAIN_PER_UNIT_TYPE and fx[Fx.GAIN_PER_UNIT_TYPE] is Array else []
	if val <= 0 or allowed_unit_types.is_empty():
		return

	var rallied_count: int = 0
	for _i in range(val):
		if CombatUnitOps.rally_highest_health_specific_unit_type(side, allowed_unit_types, side_id, card_id, on_event):
			rallied_count += 1
		else:
			break

	if on_event.is_valid():
		if rallied_count > 0:
			on_event.call("ability_triggered", [card_id, " Rallied %d matching unit(s)." % rallied_count, "rally_icon"])
			var state = side[S.PARENT_STATE]
			if state != null:
				CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
		else:
			on_event.call("ability_triggered", [card_id, " Rally skipped: No matching routed units.", "skip_icon"])


static func execute_rally_all_friendly_units(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if not CombatUnitOps.has_any_routed_units(side):
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Rally skipped: All units are already steady.", "skip_icon"])
		return

	var has_log: bool = on_event.is_valid()
	var role_str: String = CombatSchema.ROLE_NAMES[side_id] if has_log else ""
	var total_units_rallied: int = 0

	for unit in side[S.UNITS]:
		if unit[U.ROUTED] and unit[U.HP] > 0:
			unit[U.ROUTED] = false
			total_units_rallied += 1
			if has_log:
				on_event.call("unit_rallied", [role_str, unit[U.NAME], unit[U.HP], card_id])

	if has_log and total_units_rallied > 0:
		on_event.call("ability_triggered", [card_id, " Unconditional Restoration: Rallied %d units across the frontline!" % total_units_rallied, "rally_icon"])
		var state = side[S.PARENT_STATE]
		if state != null:
			CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")


# ==============================================================================
# GENERIC ROUT EFFECTS
# ==============================================================================

static func execute_rout_lowest_tier(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var target_type: int = fx[Fx.TARGET] if fx.size() > Fx.TARGET else CardData.TargetType.OPPONENT
	var is_opponent: bool = (target_type == CardData.TargetType.OPPONENT)
	var target_id: int = (1 - side_id) if is_opponent else side_id
	var target_side: Array = state[target_id]

	var target_unit := CombatUnitOps.find_lowest_tier_routable_unit(target_side)
	if not target_unit.is_empty():
		target_unit[U.ROUTED] = true

		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Forced routing resolved on %s." % target_unit[U.NAME], "routed_icon"])
			on_event.call("unit_routed", [CombatSchema.ROLE_NAMES[target_id], target_unit[U.NAME], 0])
			CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
		check_spend_dice_to_destroy_routed(target_side, target_id, target_unit, state, on_event)
	else:
		if on_event.is_valid():
			var side_label: String = "Opponent" if is_opponent else "Friendly side"
			on_event.call("ability_triggered", [card_id, " Routing failed: %s has no unrouted units on the field." % side_label, "skip_icon"])


static func execute_rout_highest_tier(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]

	var target_unit := CombatUnitOps.find_highest_tier_routable_unit(opp_side)
	if not target_unit.is_empty():
		target_unit[U.ROUTED] = true

		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Forced routing resolved on highest-tier unit: %s." % target_unit[U.NAME], "routed_icon"])
			on_event.call("unit_routed", [CombatSchema.ROLE_NAMES[opp_id], target_unit[U.NAME], 0])
			CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
		check_spend_dice_to_destroy_routed(opp_side, opp_id, target_unit, state, on_event)
	else:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Routing failed: Opponent has no unrouted units on the field.", "skip_icon"])


static func execute_rout_lowest_tier_or_spend_dice_unconditional(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var penalty_amount: int = int(fx[Fx.VALUE])
	var pool_type: int = int(fx[Fx.POOL])

	if not CombatUnitOps.has_any_dice(opp_side, pool_type, penalty_amount):
		if pool_type == 0:
			pool_type = 1
	else:
		if pool_type == 0:
			for p in [1, 2, 3]:
				if opp_side[CombatSchema.STAT_BY_POOL[p]] >= penalty_amount:
					pool_type = p
					break

	var target_stat: int = CombatSchema.STAT_BY_POOL.get(pool_type, -1)
	if target_stat == -1:
		push_error("CRITICAL ENGINE ERROR: Card ID %d used ROUT_OR_SPEND_UNCONDITIONAL but has no matching pool!" % card_id)
		return

	perform_rout_or_spend_tax(opp_side, opp_id, target_stat, penalty_amount, card_id, state, on_event)


static func execute_rout_unit_to_rally_higher_tier(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_side: Array = state[1 - side_id]
	if CombatUnitOps.is_rout_destruction_active(opp_side):
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Rout-to-rally skipped: Lethal routing is active.", "skip_icon"])
		return

	var rout_target: Array = CombatUnitOps.find_lowest_tier_routable_unit(side)
	var rally_target: Array = CombatUnitOps.find_highest_tier_routed_unit(side[S.UNITS])

	if rout_target.is_empty() or rally_target.is_empty() or rally_target[U.TIER] <= rout_target[U.TIER]:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Rout-to-rally skipped: No higher-tier routed unit to swap with.", "skip_icon"])
		return

	rout_target[U.ROUTED] = true
	if on_event.is_valid():
		on_event.call("unit_routed", [CombatSchema.ROLE_NAMES[side_id], rout_target[U.NAME], 0])

	CombatUnitOps.rally_specific_unit(rally_target, side_id, card_id, on_event)

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Routed %s to rally %s!" % [rout_target[U.NAME], rally_target[U.NAME]], "rally_icon"])
		CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
	check_spend_dice_to_destroy_routed(side, side_id, rout_target, state, on_event)


# ==============================================================================
# GENERIC CARD EFFECTS
# ==============================================================================

static func execute_discard_steal_icons(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var card_db: Dictionary = state[M.CARD_DB]
	if card_db.is_empty(): return

	var target_type: int = fx[Fx.TARGET] if fx.size() > Fx.TARGET else CardData.TargetType.OPPONENT
	var is_self: bool = (target_type == CardData.TargetType.SELF)
	var target_id: int = side_id if is_self else (1 - side_id)
	var target_side: Array = state[target_id]

	var deck: Array = target_side[S.DECK]
	if deck.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Harvest Failed: %s's combat deck is completely dry!" % CombatSchema.ROLE_NAMES[target_id], "x_icon"])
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
	CombatUnitOps.add_specific_card_to_combat_deck(target_side, stolen_card_id, state[M.RNG])

	if on_event.is_valid():
		var source_label: String = "their own" if is_self else "top enemy"
		on_event.call("ability_triggered", [card_id, " Salvage: Harvested %s card! Extra icons gained: +%d⚔️ | +%d🛡️ | +%d🎖️" % [source_label, stolen_offence, stolen_defence, stolen_morale], "discard_harvest_icon"])
		CombatTelemetry.log_current_extra_icons(on_event, state[M.ATTACKER][S.EXTRA_ICONS], state[M.DEFENDER][S.EXTRA_ICONS], "damage_step")


static func execute_play_random_card_do_not_resolve_abilities(_fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var hand: Array = side[S.HAND]
	if hand.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Play failed: No cards remaining in hand.", "x_icon"])
		return

	var rand_idx: int = CombatSchema.rand_index(hand.size(), state[M.RNG])
	var chosen_card_id: int = hand.pop_at(rand_idx)
	CombatUnitOps.add_card_to_play_area(side, chosen_card_id, -1)

	if on_event.is_valid():
		on_event.call("ability_triggered", [chosen_card_id, " Played from hand via ability. No abilities resolved for this card.", "cards_played_icon"])


static func execute_play_top_card_of_deck_do_not_resolve_abilities(_fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	if side[S.PARENT_STATE] == null: return

	var deck: Array = side[S.DECK]
	if deck.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Play failed: Combat deck is completely dry.", "x_icon"])
		return

	var chosen_card_id: int = deck.pop_front()
	CombatUnitOps.add_card_to_play_area(side, chosen_card_id, -1)

	if on_event.is_valid():
		on_event.call("ability_triggered", [chosen_card_id, " Played from top of combat deck via ability. No abilities resolved for this card.", "cards_played_icon"])


static func execute_swap_worst_faceup_card_with_hand_card(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var hand: Array = side[S.HAND]
	if hand.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Swap skipped: No cards remaining in hand.", "skip_icon"])
		return

	var current_round: int = state[M.ROUND_INDEX]
	var card_db: Dictionary = state[M.CARD_DB]
	var rng: RandomNumberGenerator = state[M.RNG]

	var slot_idx: int = CombatUnitOps.find_faceup_card_with_least_icons(side, card_db, current_round, rng)
	if slot_idx == -1:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Swap skipped: No previous faceup combat cards available to draw.", "skip_icon"])
		return

	var best_hand_indices: Array[int] = []
	var max_hand_icons: int = -1
	for i in range(hand.size()):
		var cid: int = hand[i]
		var card_entry = card_db.get(cid, [0, 0, 0])
		var total_icons: int = card_entry[CardField.OFFENCE] + card_entry[CardField.DEFENCE] + card_entry[CardField.MORALE]
		if total_icons > max_hand_icons:
			max_hand_icons = total_icons
			best_hand_indices = [i]
		elif total_icons == max_hand_icons:
			best_hand_indices.append(i)

	var hand_pick_idx: int = best_hand_indices[0] if best_hand_indices.size() == 1 else best_hand_indices[CombatSchema.rand_index(best_hand_indices.size(), rng)]
	var played_card_id: int = hand.pop_at(hand_pick_idx)

	var play_area: Array = side[S.PLAY_AREA]
	var drawn_card_id: int = play_area[slot_idx]
	play_area[slot_idx] = played_card_id
	hand.append(drawn_card_id)

	if on_event.is_valid():
		on_event.call("ability_triggered", [played_card_id, " %s drew a previous faceup card to hand and played this card faceup (icons only)." % CombatSchema.ROLE_NAMES[side_id], "cards_played_icon"])


static func execute_discard_worst_faceup_card(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var current_round: int = state[M.ROUND_INDEX]
	var card_db: Dictionary = state[M.CARD_DB]
	var rng: RandomNumberGenerator = state[M.RNG]

	var target_type: int = fx[Fx.TARGET] if fx.size() > Fx.TARGET else CardData.TargetType.OPPONENT
	var is_self: bool = (target_type == CardData.TargetType.SELF)
	var target_id: int = side_id if is_self else (1 - side_id)
	var target_side: Array = state[target_id]

	var ignored_idx: int = current_round if (is_self or side_id == Side.ATTACKER) else -1
	var target_idx: int = CombatUnitOps.find_faceup_card_with_least_icons(target_side, card_db, ignored_idx, rng)

	if target_idx == -1:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Discard skipped: %s has no valid faceup combat cards to target." % CombatSchema.ROLE_NAMES[target_id], "reroll_icon"])
		return

	var discarded_card_id: int = CombatUnitOps.discard_and_recycle_faceup_card(target_side, target_idx, rng)
	if on_event.is_valid():
		on_event.call("opponent_card_discarded", [card_id, CombatSchema.ROLE_NAMES[target_id], discarded_card_id, target_idx])


static func execute_discard_best_faceup_card(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var current_round: int = state[M.ROUND_INDEX]
	var card_db: Dictionary = state[M.CARD_DB]
	var rng: RandomNumberGenerator = state[M.RNG]

	var target_type: int = fx[Fx.TARGET] if fx.size() > Fx.TARGET else CardData.TargetType.OPPONENT
	var is_self: bool = (target_type == CardData.TargetType.SELF)
	var target_id: int = side_id if is_self else (1 - side_id)
	var target_side: Array = state[target_id]

	var ignored_idx: int = current_round if (is_self or side_id == Side.ATTACKER) else -1
	var target_idx: int = CombatUnitOps.find_faceup_card_with_most_icons(target_side, card_db, ignored_idx, rng)

	if target_idx == -1:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Discard skipped: %s has no valid faceup combat cards to target." % CombatSchema.ROLE_NAMES[target_id], "skip_icon"])
		return

	var discarded_card_id: int = CombatUnitOps.discard_and_recycle_faceup_card(target_side, target_idx, rng)
	if on_event.is_valid():
		on_event.call("opponent_card_discarded", [card_id, CombatSchema.ROLE_NAMES[target_id], discarded_card_id, target_idx])


static func execute_draw_combat_cards(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var target_type: int = fx[Fx.TARGET] if fx.size() > Fx.TARGET else CardData.TargetType.SELF
	var is_self: bool = (target_type == CardData.TargetType.SELF)
	var target_id: int = side_id if is_self else (1 - side_id)
	var target_side: Array = state[target_id]

	var draw_count: int = fx[Fx.VALUE] if fx.size() > Fx.VALUE else 1
	var actual_drawn: int = CombatUnitOps.draw_cards_from_combat_deck(target_side, draw_count)

	if on_event.is_valid():
		var target_role: String = CombatSchema.ROLE_NAMES[target_id]
		if actual_drawn > 0:
			on_event.call("ability_triggered", [card_id, " %s draws %d card(s) into their hand." % [target_role, actual_drawn], "cards_played_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " Draw failed: %s's combat deck is empty." % target_role, "x_icon"])


static func execute_discard_random_card_from_hand(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var target_type: int = fx[Fx.TARGET] if fx.size() > Fx.TARGET else CardData.TargetType.OPPONENT
	var is_self: bool = (target_type == CardData.TargetType.SELF)
	var target_id: int = side_id if is_self else (1 - side_id)
	var target_side: Array = state[target_id]

	var discarded_id: int = CombatUnitOps.discard_random_card_from_hand(target_side, state[M.RNG])

	if on_event.is_valid():
		if discarded_id != -1:
			on_event.call("ability_triggered", [discarded_id, "was discarded by an effect.", "cards_played_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " Disruption failed: %s's hand is already empty." % CombatSchema.ROLE_NAMES[target_id], "skip_icon"])


static func execute_discard_opponent_top_deck_card_and_gain_icon_as_dice(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var opp_deck: Array = opp_side[S.DECK]
	if opp_deck.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Scan skipped: Opponent's combat deck is empty.", "skip_icon"])
		return

	var discarded_id: int = opp_deck.pop_front()
	var card_db: Dictionary = state[M.CARD_DB]
	if not card_db.has(discarded_id):
		return

	var card_data: Array = card_db[discarded_id]
	var available_pools: Array[int] = []
	if card_data[CardField.OFFENCE] > 0:
		available_pools.append(1)
	if card_data[CardField.DEFENCE] > 0:
		available_pools.append(2)
	if card_data[CardField.MORALE] > 0:
		available_pools.append(3)

	if on_event.is_valid():
		on_event.call("ability_triggered", [discarded_id, " Discarded from top of %s's combat deck!" % CombatSchema.ROLE_NAMES[opp_id], "discard_icon"])

	if available_pools.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " No icons printed on discarded card; no bonus die gained.", "skip_icon"])
		return

	var chosen_pool: int = available_pools[CombatSchema.rand_index(available_pools.size(), state[M.RNG])]
	add_dice_to_pool(side, side_id, 1, chosen_pool, card_id, side, on_event)


static func execute_increase_units_health_for_this_round(fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var delta: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var allowed_types: Array = fx[Fx.GAIN_PER_UNIT_TYPE] if fx.size() > Fx.GAIN_PER_UNIT_TYPE and fx[Fx.GAIN_PER_UNIT_TYPE] is Array else []
	var has_filter: bool = not allowed_types.is_empty()
	var units: Array = side[S.UNITS]
	var applied_indices: Array[int] = []

	for unit_idx in range(units.size()):
		var unit: Array = units[unit_idx]
		if unit[U.HP] > 0:
			if has_filter and not allowed_types.has(unit[U.TYPE]):
				continue
			unit[U.MAX_HP] += delta
			unit[U.HP] += delta
			applied_indices.append(unit_idx)

	if applied_indices.is_empty():
		return

	var snaps: Dictionary = CombatSchema.get_snapshots(side)
	var bonuses: Array = snaps.get("health_bonuses", [])
	bonuses.append([delta, applied_indices])
	snaps["health_bonuses"] = bonuses

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " %s units' health value increased by +%d for this round!" % [side[S.NAME], delta], "shield_icon"])


static func execute_restore_units_health_modifier(_fx: Array, _token_pools: Array, side: Array, _side_id: int, _card_id: int, _units_valid: bool, _on_event: Callable) -> void:
	var snaps = side[S.SNAPSHOTS]
	if snaps == null or not snaps.has("health_bonuses"):
		return

	var bonuses: Array = snaps["health_bonuses"]
	snaps.erase("health_bonuses")

	var units: Array = side[S.UNITS]
	for entry in bonuses:
		var delta: int = entry[0]
		var applied_indices: Array = entry[1]
		for unit_idx in applied_indices:
			if unit_idx >= units.size():
				continue
			var unit: Array = units[unit_idx]
			var restored_max: int = maxi(1, unit[U.MAX_HP] - delta)
			unit[U.MAX_HP] = restored_max
			if unit[U.HP] > restored_max:
				unit[U.HP] = restored_max


# ==============================================================================
# GENERIC DESTROY, RETREAT, SPAWN & DELAY EFFECTS
# ==============================================================================

static func execute_destroy_on_rout_or_spend(fx: Array, _token_pools: Array, side: Array, _side_id: int, active_card_id: int, _units_valid: bool, on_event: Callable) -> void:
	side[S.ROUT_DESTRUCTION_FX] = fx

	if on_event.is_valid():
		var pool_name: String = CombatSchema.POOL_LABELS_UK.get(fx[Fx.POOL], "")
		on_event.call("ability_triggered", [active_card_id, "Passive Threat: Any units routed this round face a %s die ransom or destruction!" % pool_name, "warning_icon"])


static func execute_prime_no_damage_taken_retreat(fx: Array, _token_pools: Array, side: Array, _side_id: int, active_card_id: int, _units_valid: bool, on_event: Callable) -> void:
	side[S.NO_DMG_RETREAT_FX] = fx

	if on_event.is_valid():
		on_event.call("ability_triggered", [active_card_id, "Passive Threat: If this side takes 0 damage the opponent must retreat a unit!", "shield_icon"])


static func execute_destroy_lowest_tier(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var count_to_destroy: int = fx[Fx.VALUE]
	var target_mode: int = fx[Fx.DESTRUCTION_MODE] if fx.size() > Fx.DESTRUCTION_MODE else CardData.DestructionMode.ANY

	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id

	var has_log: bool = on_event.is_valid()
	var target_role: String = CombatSchema.ROLE_NAMES[target_id] if has_log else ""
	var destroyed_count: int = 0
	var victim_names: Array[String] = []

	while destroyed_count < count_to_destroy:
		var target_unit: Array = []
		var lowest_tier: int = 999

		for unit in target_side[S.UNITS]:
			if unit[U.HP] <= 0:
				continue
			if CombatUnitOps.is_unit_ability_destroy_protected(target_side, unit):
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
			if has_log:
				victim_names.append(target_unit[U.NAME])
			CombatUnitOps.destroy_unit(target_unit, target_role, on_event)
			if side[S.PARENT_STATE] != null:
				check_on_unit_destroyed_triggers(target_side, target_unit, side[S.PARENT_STATE], on_event)
			destroyed_count += 1
		else:
			break

	if has_log:
		if not victim_names.is_empty():
			on_event.call("ability_triggered", [card_id, " Destroyed %s lowest-tier unit(s): [%s]" % [target_role, ", ".join(victim_names)], "skull_icon"])
		elif target_mode == CardData.DestructionMode.ROUTED:
			on_event.call("ability_triggered", [card_id, " Effect skipped: No routed units found on %s's board." % target_role, "skip_icon"])


static func execute_destroy_highest_tier(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var count_to_destroy: int = fx[Fx.VALUE]
	var target_mode: int = fx[Fx.DESTRUCTION_MODE] if fx.size() > Fx.DESTRUCTION_MODE else CardData.DestructionMode.ANY

	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id

	var has_log: bool = on_event.is_valid()
	var target_role: String = CombatSchema.ROLE_NAMES[target_id] if has_log else ""
	var destroyed_count: int = 0
	var victim_names: Array[String] = []

	while destroyed_count < count_to_destroy:
		var target_unit: Array = []
		var highest_tier: int = -1

		for unit in target_side[S.UNITS]:
			if unit[U.HP] <= 0:
				continue
			if CombatUnitOps.is_unit_ability_destroy_protected(target_side, unit):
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
			if has_log:
				victim_names.append(target_unit[U.NAME])
			CombatUnitOps.destroy_unit(target_unit, target_role, on_event)
			if side[S.PARENT_STATE] != null:
				check_on_unit_destroyed_triggers(target_side, target_unit, side[S.PARENT_STATE], on_event)
			destroyed_count += 1
		else:
			break

	if has_log:
		if not victim_names.is_empty():
			on_event.call("ability_triggered", [card_id, " Destroyed %s highest-tier unit(s): [%s]" % [target_role, ", ".join(victim_names)], "skull_icon"])
		elif target_mode == CardData.DestructionMode.ROUTED:
			on_event.call("ability_triggered", [card_id, " Effect skipped: No routed units found on %s's board." % target_role, "skip_icon"])


static func execute_destroy_specific_tier_prioritize_unrouted_first(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var count_to_destroy: int = fx[Fx.VALUE]
	var target_mode: int = fx[Fx.DESTRUCTION_MODE] if fx.size() > Fx.DESTRUCTION_MODE else CardData.DestructionMode.ANY
	var target_tier_filter: int = fx[Fx.SPECIFIC_UNIT_TIER] if fx.size() > Fx.SPECIFIC_UNIT_TIER else -1

	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id

	var has_log: bool = on_event.is_valid()
	var target_role: String = CombatSchema.ROLE_NAMES[target_id] if has_log else ""
	var destroyed_count: int = 0
	var victim_names: Array[String] = []

	while destroyed_count < count_to_destroy:
		var target_unit: Array = []

		for unit in target_side[S.UNITS]:
			if unit[U.TIER] != target_tier_filter or unit[U.HP] <= 0:
				continue
			if CombatUnitOps.is_unit_ability_destroy_protected(target_side, unit):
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
			if has_log:
				victim_names.append(target_unit[U.NAME])
			CombatUnitOps.destroy_unit(target_unit, target_role, on_event)
			if side[S.PARENT_STATE] != null:
				check_on_unit_destroyed_triggers(target_side, target_unit, side[S.PARENT_STATE], on_event)
			destroyed_count += 1
		else:
			break

	if has_log:
		if not victim_names.is_empty():
			on_event.call("ability_triggered", [card_id, " Destroyed %s tier %d unit(s) (Prioritizing Unrouted): [%s]" % [target_role, target_tier_filter, ", ".join(victim_names)], "skull_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " Effect skipped: No matching tier %d units found on %s's board." % [target_tier_filter, target_role], "skip_icon"])


static func execute_destroy_specific_tier_unit_to_gain_tokens(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var token_val: int = fx[Fx.VALUE]
	var target_tier_filter: int = fx[Fx.SPECIFIC_UNIT_TIER] if fx.size() > Fx.SPECIFIC_UNIT_TIER else -1
	var target_mode: int = fx[Fx.DESTRUCTION_MODE] if fx.size() > Fx.DESTRUCTION_MODE else 0
	var pool_type: int = fx[Fx.GAIN_TOKEN_TYPE] if fx.size() > Fx.GAIN_TOKEN_TYPE else 0

	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id

	var has_log: bool = on_event.is_valid()
	var target_role: String = CombatSchema.ROLE_NAMES[target_id] if has_log else ""
	var target_unit: Array = []

	for unit in target_side[S.UNITS]:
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
		var victim_name: String = target_unit[U.NAME] if has_log else ""
		CombatUnitOps.destroy_unit(target_unit, target_role, on_event)
		if side[S.PARENT_STATE] != null:
			check_on_unit_destroyed_triggers(target_side, target_unit, side[S.PARENT_STATE], on_event)

		var effective_token: int = CombatUnitOps.validate_token_type(pool_type)
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, effective_token, token_val, is_opp, side[S.PARENT_STATE])

		if has_log:
			var mode_label: String = CardData.DestructionMode.keys()[target_mode]
			var label: String = "Offence" if effective_token == CardData.CombatTokenType.OFFENSE else "Defence"
			on_event.call("ability_triggered", [card_id, " Destroyed %s tier %d unit(s) (%s Mode): [%s]" % [target_role, target_tier_filter, mode_label, victim_name], "skull_icon"])
			on_event.call("ability_triggered", [card_id, "Resolved GAIN_COMBAT_TOKEN: %s gained +%d %s Token(s) via Sacrifice." % [target_role, token_val, label], "token_icon"])
			var target_base_idx: int = target_id * 2
			on_event.call("tokens_updated", [target_role, token_pools[target_base_idx], token_pools[target_base_idx + 1]])
	else:
		if has_log:
			var mode_label: String = CardData.DestructionMode.keys()[target_mode]
			on_event.call("ability_triggered", [card_id, " Effect skipped: No matching tier %d units (%s Mode) found on %s's board." % [target_tier_filter, mode_label, target_role], "skip_icon"])


static func execute_retreat_lowest_tier(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var count_to_retreat: int = fx[Fx.VALUE]
	var target_mode: int = fx[Fx.DESTRUCTION_MODE] if fx.size() > Fx.DESTRUCTION_MODE else CardData.DestructionMode.ANY

	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id

	var has_log: bool = on_event.is_valid()
	var target_role: String = CombatSchema.ROLE_NAMES[target_id] if has_log else ""
	var retreated_count: int = 0
	var victim_names: Array[String] = []

	var no_rout_unit = target_side[S.NO_ROUT_OR_RETREAT_UNIT]

	while retreated_count < count_to_retreat:
		var target_unit: Array = []
		var lowest_tier: int = 999

		for unit in target_side[S.UNITS]:
			if unit[U.HP] <= 0:
				continue
			if no_rout_unit != null and is_same(unit, no_rout_unit):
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
			if has_log:
				victim_names.append(target_unit[U.NAME])
			CombatUnitOps.retreat_unit(target_unit, target_role, on_event)
			retreated_count += 1
		else:
			break

	if has_log:
		if not victim_names.is_empty():
			on_event.call("ability_triggered", [card_id, " Retreated %s lowest-tier unit(s): [%s]" % [target_role, ", ".join(victim_names)], "retreat_icon"])
		elif target_mode == CardData.DestructionMode.ROUTED:
			on_event.call("ability_triggered", [card_id, " Effect skipped: No routed units found on %s's board." % target_role, "skip_icon"])


static func execute_spawn_unit(fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var unit_type: int = fx[Fx.POOL]
	var spawn_count: int = fx[Fx.VALUE] if fx[Fx.VALUE] is int else 1
	var faction_id: int = side[S.FACTION_ID]

	var blueprint: Dictionary = FactionRegistry.get_unit_blueprint(faction_id, unit_type)
	if blueprint.is_empty():
		return

	if spawn_count > 0:
		for i in range(spawn_count):
			CombatUnitOps.spawn_unit_from_blueprint(side, blueprint)

		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Reinforcements Deployed: Added %d unrouted %s unit(s)." % [spawn_count, blueprint.get("unit_name", "")], "guard_icon"])
			CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")


static func execute_spawn_reinforcement_token(fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var is_ground: bool = state[M.IS_GROUND]
	var faction: int = side[S.FACTION_ID]
	var spawn_count: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1

	var target_unit_cfg: Dictionary = FactionRegistry.get_tier_0_blueprint(faction, not is_ground)
	if not target_unit_cfg.is_empty():
		for _i in range(spawn_count):
			CombatUnitOps.spawn_unit_from_blueprint(side, target_unit_cfg)

		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Reinforcements Deployed: Added %d unrouted %s unit(s)." % [spawn_count, target_unit_cfg["unit_name"]], "guard_icon"])
			CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
	else:
		push_warning("Spawn skipped: No Tier 0 unit matching is_ship=%s found for Faction ID %d." % [str(not is_ground), faction])


static func execute_delay_until_damage_step(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	for nested_fx in fx[Fx.VALUE]:
		queue_delayed_effect_until_start_of_damage_step(state, nested_fx, token_pools, side, side_id, card_id, units_valid, on_event)


static func execute_delay_until_end_of_damage_step(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	for nested_fx in fx[Fx.VALUE]:
		queue_delayed_effect_until_end_of_damage_step(state, nested_fx, token_pools, side, side_id, card_id, units_valid, on_event)


static func execute_delay_until_start_of_next_round(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	for nested_fx in fx[Fx.VALUE]:
		queue_delayed_effect_until_start_of_next_round(state, nested_fx, token_pools, side, side_id, card_id, units_valid, on_event)


static func execute_protect_unit_from_rout_and_retreat(fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var allowed_types: Array = fx[Fx.GAIN_PER_UNIT_TYPE] if fx.size() > Fx.GAIN_PER_UNIT_TYPE and fx[Fx.GAIN_PER_UNIT_TYPE] is Array else []
	var chosen_unit: Array = []

	if allowed_types.is_empty():
		chosen_unit = CombatUnitOps.find_highest_tier_unrouted_unit(side[S.UNITS])
		if chosen_unit.is_empty():
			chosen_unit = CombatUnitOps.find_highest_tier_routed_unit(side[S.UNITS])
	else:
		var best_tier: int = -1
		for unit in side[S.UNITS]:
			if unit[U.HP] > 0 and not unit[U.ROUTED] and allowed_types.has(unit[U.TYPE]) and unit[U.TIER] > best_tier:
				best_tier = unit[U.TIER]
				chosen_unit = unit
		if chosen_unit.is_empty():
			for unit in side[S.UNITS]:
				if unit[U.HP] > 0 and allowed_types.has(unit[U.TYPE]) and unit[U.TIER] > best_tier:
					best_tier = unit[U.TIER]
					chosen_unit = unit

	if chosen_unit.is_empty():
		return

	side[S.NO_ROUT_OR_RETREAT_UNIT] = chosen_unit
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " %s cannot become routed or retreat this round!" % chosen_unit[U.NAME], "shield_icon"])


static func execute_protect_unit_from_ability_destruction(_fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var chosen_unit: Array = CombatUnitOps.find_highest_tier_unrouted_unit(side[S.UNITS])
	if chosen_unit.is_empty():
		chosen_unit = CombatUnitOps.find_highest_tier_routed_unit(side[S.UNITS])
	if chosen_unit.is_empty():
		return

	side[S.NO_ABILITY_DESTROY_UNIT] = chosen_unit
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " %s cannot be destroyed by card abilities this round!" % chosen_unit[U.NAME], "shield_icon"])


static func execute_prevent_routing_exact_tier_this_round(fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var exact_tier: int = int(fx[Fx.VALUE])
	side[S.NO_ROUT_EXACT_TIER] = exact_tier
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Command Level %d units cannot be routed this round!" % exact_tier, "shield_icon"])


static func execute_protect_all_units_from_ability_destruction(_fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	side[S.ALL_UNITS_NO_ABILITY_DESTROY] = true
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " All friendly units cannot be destroyed by card abilities this round!", "shield_icon"])


static func execute_set_dice_limit_for_combat(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id

	var new_limit: int = int(fx[Fx.VALUE])
	target_side[S.MAX_DICE_CAP] = new_limit

	# If a future effect ever lowers the cap below current dice, trim excess dice cleanly
	var current_total: int = target_side[S.OFFENCE] + target_side[S.DEFENCE] + target_side[S.MORALE]
	if current_total > new_limit:
		remove_dice_from_pool(target_side, target_id, current_total - new_limit, 0, card_id, side, on_event)

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " %s's dice limit is now %d for the rest of this combat!" % [CombatSchema.ROLE_NAMES[target_id], new_limit], "dice_icon"])


static func execute_rout_specific_tier_unit_to_gain_tokens(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var target_tier: int = int(fx[Fx.SPECIFIC_UNIT_TIER]) if fx.size() > Fx.SPECIFIC_UNIT_TIER else -1
	var token_val: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var token_type: int = CombatUnitOps.validate_token_type(int(fx[Fx.GAIN_TOKEN_TYPE]))

	var target_unit: Array = []
	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and not unit[U.ROUTED] and unit[U.TIER] == target_tier:
			if CombatUnitOps.is_unit_rout_protected(side, unit):
				continue
			target_unit = unit
			break

	if target_unit.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Effect skipped: No routable Command Level %d unit found." % target_tier, "skip_icon"])
		return

	target_unit[U.ROUTED] = true
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, token_type, token_val, false, state)

	if on_event.is_valid():
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var label: String = "Offence" if token_type == CardData.CombatTokenType.OFFENSE else "Defence"
		on_event.call("ability_triggered", [card_id, " Routed %s to gain +%d %s Token(s)!" % [target_unit[U.NAME], token_val, label], "token_icon"])
		on_event.call("unit_routed", [self_role, target_unit[U.NAME], 0])
		var self_base_idx: int = side_id * 2
		on_event.call("tokens_updated", [self_role, token_pools[self_base_idx], token_pools[self_base_idx + 1]])
		CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
	check_spend_dice_to_destroy_routed(side, side_id, target_unit, state, on_event)


static func execute_prime_spend_dice_to_destroy_routed(fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var cost: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var pool_type: int = int(fx[Fx.POOL])
	var stat_idx: int = CombatSchema.STAT_BY_POOL.get(pool_type, -1)
	if stat_idx == -1:
		return

	side[S.SPEND_DICE_TO_DESTROY_ROUTED_FX] = [cost, stat_idx, card_id]
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Armed: Whenever an enemy unit is routed this round, spend %d %s die to destroy it!" % [cost, CombatSchema.STAT_LABELS[stat_idx]], "warning_icon"])


static func execute_spend_dice_to_rout_enemy_max_tier(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var cost: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var pool_type: int = int(fx[Fx.POOL])
	var stat_idx: int = CombatSchema.STAT_BY_POOL.get(pool_type, -1)
	var max_tier: int = int(fx[Fx.SPECIFIC_UNIT_TIER]) if fx.size() > Fx.SPECIFIC_UNIT_TIER else 0
	if stat_idx == -1 or side[stat_idx] < cost:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Rout skipped: Insufficient %s dice to spend." % CombatSchema.POOL_LABELS.get(pool_type, ""), "skip_icon"])
		return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]

	# Prefer highest-tier routable enemy unit within max_tier (e.g. CL1 over CL0)
	var target_unit: Array = []
	var best_tier: int = -1
	for unit in opp_side[S.UNITS]:
		if unit[U.HP] > 0 and not unit[U.ROUTED] and unit[U.TIER] <= max_tier:
			if CombatUnitOps.is_unit_rout_protected(opp_side, unit):
				continue
			if unit[U.TIER] > best_tier:
				best_tier = unit[U.TIER]
				target_unit = unit

	if target_unit.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Rout skipped: Opponent has no routable unit of CL %d or lower." % max_tier, "skip_icon"])
		return

	side[stat_idx] -= cost
	target_unit[U.ROUTED] = true

	if on_event.is_valid():
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
		on_event.call("ability_triggered", [card_id, " %s spent %d %s die to rout enemy %s!" % [self_role, cost, CombatSchema.STAT_LABELS[stat_idx], target_unit[U.NAME]], "routed_icon"])
		on_event.call("dice_updated", [self_role, side[S.OFFENCE], side[S.DEFENCE], side[S.MORALE]])
		on_event.call("unit_routed", [opp_role, target_unit[U.NAME], 0])
		CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")

	check_spend_dice_to_destroy_routed(opp_side, opp_id, target_unit, state, on_event)


static func execute_spend_dice_to_retreat_enemy_specific_tier(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var cost: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var pool_type: int = int(fx[Fx.POOL])
	var stat_idx: int = CombatSchema.STAT_BY_POOL.get(pool_type, -1)
	var target_tier: int = int(fx[Fx.SPECIFIC_UNIT_TIER]) if fx.size() > Fx.SPECIFIC_UNIT_TIER else 0
	var target_mode: int = int(fx[Fx.DESTRUCTION_MODE]) if fx.size() > Fx.DESTRUCTION_MODE else CardData.DestructionMode.ANY
	if stat_idx == -1 or side[stat_idx] < cost:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Retreat skipped: Insufficient %s dice to spend." % CombatSchema.POOL_LABELS.get(pool_type, ""), "skip_icon"])
		return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var no_retreat_unit = opp_side[S.NO_ROUT_OR_RETREAT_UNIT]

	var target_unit: Array = []
	for unit in opp_side[S.UNITS]:
		if unit[U.HP] <= 0 or unit[U.TIER] != target_tier:
			continue
		if no_retreat_unit != null and is_same(unit, no_retreat_unit):
			continue
		var is_routed: bool = unit[U.ROUTED]
		if target_mode == CardData.DestructionMode.ROUTED and not is_routed: continue
		if target_mode == CardData.DestructionMode.UNROUTED and is_routed: continue
		target_unit = unit
		break

	if target_unit.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Retreat skipped: Opponent has no matching CL %d unit." % target_tier, "skip_icon"])
		return

	side[stat_idx] -= cost
	var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
	CombatUnitOps.retreat_unit(target_unit, opp_role, on_event)

	if on_event.is_valid():
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		on_event.call("ability_triggered", [card_id, " %s spent %d %s die to force %s to retreat %s!" % [self_role, cost, CombatSchema.STAT_LABELS[stat_idx], opp_role, target_unit[U.NAME]], "retreat_icon"])
		on_event.call("dice_updated", [self_role, side[S.OFFENCE], side[S.DEFENCE], side[S.MORALE]])
		CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")


static func execute_spend_any_dice_to_remove_opponent_dice(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var ratio: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var spend_pool: int = int(fx[Fx.POOL])
	var opp_pool: int = int(fx[Fx.GAIN_DICE_TYPE]) if fx.size() > Fx.GAIN_DICE_TYPE else 0
	var spend_stat: int = CombatSchema.STAT_BY_POOL.get(spend_pool, -1)
	var opp_stat: int = CombatSchema.STAT_BY_POOL.get(opp_pool, -1)
	if spend_stat == -1 or opp_stat == -1:
		return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var my_avail: int = side[spend_stat]
	var opp_avail: int = opp_side[opp_stat]
	if my_avail <= 0 or opp_avail <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Dice trade skipped: No matching dice to trade.", "skip_icon"])
		return

	var needed_to_strip_all: int = (opp_avail + ratio - 1) / ratio
	var spend_count: int = mini(my_avail, needed_to_strip_all)
	var remove_count: int = mini(opp_avail, spend_count * ratio)

	side[spend_stat] -= spend_count
	opp_side[opp_stat] -= remove_count

	if on_event.is_valid():
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
		on_event.call("ability_triggered", [card_id, " %s spent %d %s die(s); %s lost %d %s die(s)!" % [self_role, spend_count, CombatSchema.STAT_LABELS[spend_stat], opp_role, remove_count, CombatSchema.STAT_LABELS[opp_stat]], "dice_icon"])
		on_event.call("dice_updated", [self_role, side[S.OFFENCE], side[S.DEFENCE], side[S.MORALE]])
		on_event.call("dice_updated", [opp_role, opp_side[S.OFFENCE], opp_side[S.DEFENCE], opp_side[S.MORALE]])
		CombatTelemetry.log_current_dice_pools(on_event, state[M.ATTACKER], state[M.DEFENDER], "Dice Trade")


static func execute_prime_reinforcement_on_ground_unit_destroyed(fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var spawn_count: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var spawn_tier: int = int(fx[Fx.POOL]) if fx.size() > Fx.POOL and int(fx[Fx.POOL]) >= 0 else 0
	var min_destroyed_tier: int = int(fx[Fx.SPECIFIC_UNIT_TIER]) if fx.size() > Fx.SPECIFIC_UNIT_TIER and int(fx[Fx.SPECIFIC_UNIT_TIER]) >= 0 else 0

	side[S.REINFORCE_ON_GROUND_DESTROY_FX] = [min_destroyed_tier, spawn_count, spawn_tier, card_id]
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Armed: Each destroyed ground unit (CL >= %d) spawns %d Tier %d unit(s) this round!" % [min_destroyed_tier, spawn_count, spawn_tier], "guard_icon"])


static func execute_return_card_to_hand(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id

	var returned_card_id: int = int(fx[Fx.VALUE])
	if returned_card_id <= 0:
		return

	target_side[S.HAND].append(returned_card_id)
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " %s drew their discarded combat card (#%d) back into hand." % [CombatSchema.ROLE_NAMES[target_id], returned_card_id], "cards_played_icon"])


static func execute_prime_replace_casualties(fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var spawn_tier: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) >= 0 else 0
	side[S.REPLACE_CASUALTIES_FX] = [spawn_tier, card_id, false]
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Armed: If any friendly unit is destroyed this round, place 1 free Tier %d unit at end of Assess Damage Step." % spawn_tier, "guard_icon"])


static func execute_prime_revive_unit_type_routed_on_destroy(fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var allowed_types: Array = fx[Fx.GAIN_PER_UNIT_TYPE] if fx.size() > Fx.GAIN_PER_UNIT_TYPE and fx[Fx.GAIN_PER_UNIT_TYPE] is Array else []
	if allowed_types.is_empty():
		return
	var max_triggers: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) != 0 else 1
	side[S.REVIVE_UNIT_ROUTED_FX] = [allowed_types, max_triggers, card_id]
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Armed: First matching destroyed friendly unit this round returns routed!" if max_triggers == 1 else " Armed: Matching destroyed friendly units return routed this round!", "saved_from_destruction_icon"])


static func execute_prime_gain_tokens_next_round_per_damage_suffered(fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var multiplier: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var token_type: int = CombatUnitOps.validate_token_type(int(fx[Fx.POOL]))
	var max_cap: int = int(fx[Fx.MAX_VALUE]) if fx.size() > Fx.MAX_VALUE else -1
	side[S.NEXT_ROUND_TOKENS_ON_DMG_FX] = [multiplier, token_type, max_cap, card_id, 0]
	if on_event.is_valid():
		var label: String = "Offence" if token_type == CardData.CombatTokenType.OFFENSE else "Defence"
		on_event.call("ability_triggered", [card_id, " Armed: Gain %d %s token(s) next round per damage suffered this round (max %d)!" % [multiplier, label, max_cap], "token_icon"])


static func execute_prime_spend_die_to_revive_routed_on_destroy(fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var cost: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var max_triggers: int = int(fx[Fx.MAX_VALUE]) if fx.size() > Fx.MAX_VALUE and int(fx[Fx.MAX_VALUE]) != 0 else 1
	side[S.SPEND_DIE_REVIVE_ROUTED_FX] = [cost, max_triggers, card_id]
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Armed: When a friendly unit is destroyed this round, spend %d die to return it routed!" % cost, "saved_from_destruction_icon"])


static func execute_spend_opponent_dice_to_destroy_specific_tier(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var cost: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var pool_type: int = int(fx[Fx.POOL])
	var stat_idx: int = CombatSchema.STAT_BY_POOL.get(pool_type, -1)
	var target_tier: int = int(fx[Fx.SPECIFIC_UNIT_TIER]) if fx.size() > Fx.SPECIFIC_UNIT_TIER else 0
	if stat_idx == -1:
		return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	if opp_side[stat_idx] < cost:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Destroy skipped: Opponent has insufficient %s dice." % CombatSchema.POOL_LABELS.get(pool_type, ""), "skip_icon"])
		return

	# Opponent chooses which CL0 unit to destroy: prefer routed first, then unrouted
	var target_unit: Array = []
	for unit in opp_side[S.UNITS]:
		if unit[U.HP] <= 0 or unit[U.TIER] != target_tier:
			continue
		if CombatUnitOps.is_unit_ability_destroy_protected(opp_side, unit):
			continue
		if unit[U.ROUTED]:
			target_unit = unit
			break
		if target_unit.is_empty():
			target_unit = unit

	if target_unit.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Destroy skipped: Opponent has no destructible CL %d unit." % target_tier, "skip_icon"])
		return

	opp_side[stat_idx] -= cost
	var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
	CombatUnitOps.destroy_unit(target_unit, opp_role, on_event)
	check_on_unit_destroyed_triggers(opp_side, target_unit, state, on_event)

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Spent %d of %s's %s dice to destroy %s!" % [cost, opp_role, CombatSchema.STAT_LABELS[stat_idx], target_unit[U.NAME]], "skull_icon"])
		on_event.call("dice_updated", [opp_role, opp_side[S.OFFENCE], opp_side[S.DEFENCE], opp_side[S.MORALE]])
		CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")


static func execute_prime_destroy_enemy_on_unit_type_destroyed(fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var allowed_types: Array = fx[Fx.GAIN_PER_UNIT_TYPE] if fx.size() > Fx.GAIN_PER_UNIT_TYPE and fx[Fx.GAIN_PER_UNIT_TYPE] is Array else []
	if allowed_types.is_empty():
		return
	var max_triggers: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) != 0 else 1
	side[S.DESTROY_ENEMY_ON_UNIT_DESTROYED_FX] = [allowed_types, max_triggers, card_id]
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Armed: If a matching friendly unit is destroyed this round, destroy 1 enemy unit!", "boom_icon"])


static func execute_reroll_all_dice_and_gain_matching_tokens(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var total_dice: int = side[S.OFFENCE] + side[S.DEFENCE] + side[S.MORALE]
	if total_dice <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Reroll skipped: 0 dice in pool.", "skip_icon"])
		return

	var rng: RandomNumberGenerator = CombatSchema.get_rng(side)
	var new_o: int = 0
	var new_d: int = 0
	var new_m: int = 0
	for _i in range(total_dice):
		match CombatSchema.roll_custom_die_index(rng):
			0: new_o += 1
			1: new_d += 1
			2: new_m += 1

	side[S.OFFENCE] = new_o
	side[S.DEFENCE] = new_d
	side[S.MORALE] = new_m

	if new_o > 0:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, new_o, false, state)
	if new_d > 0:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, new_d, false, state)

	if on_event.is_valid():
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var base_idx: int = side_id * 2
		on_event.call("ability_triggered", [card_id, " Chaotic Future: Rerolled %d dice -> %d⚔️ %d🛡️ %d🎖️ (Gained +%d⚔️ / +%d🛡️ tokens)!" % [total_dice, new_o, new_d, new_m, new_o, new_d], "reroll_icon"])
		on_event.call("dice_updated", [self_role, new_o, new_d, new_m])
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])
		CombatTelemetry.log_current_dice_pools(on_event, state[M.ATTACKER], state[M.DEFENDER], "Reroll")
