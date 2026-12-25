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

static func get_spendable_dice_count(target_side: Array) -> int:
	if target_side[S.CANNOT_GAIN_OR_SPEND_MORALE]:
		return target_side[S.OFFENCE] + target_side[S.DEFENCE]
	return target_side[S.OFFENCE] + target_side[S.DEFENCE] + target_side[S.MORALE]


static func spend_any_dice(target_side: Array, target_side_id: int, amount: int, card_id: int, original_side: Array, on_event: Callable, prefer_morale: bool = true) -> void:
	var rng: RandomNumberGenerator = CombatSchema.get_rng(original_side)
	var morale_blocked: bool = target_side[S.CANNOT_GAIN_OR_SPEND_MORALE]
	for _i in range(amount):
		if prefer_morale and not morale_blocked and target_side[S.MORALE] > 0:
			remove_dice_from_pool(target_side, target_side_id, 1, CardData.DicePoolType.MORALE, card_id, original_side, on_event)
		elif morale_blocked:
			var o: int = target_side[S.OFFENCE]
			var d: int = target_side[S.DEFENCE]
			if o + d <= 0:
				break
			var pick_pool: int = CardData.DicePoolType.OFFENSE if CombatSchema.rand_index(o + d, rng) < o else CardData.DicePoolType.DEFENSE
			remove_dice_from_pool(target_side, target_side_id, 1, pick_pool, card_id, original_side, on_event)
		else:
			remove_dice_from_pool(target_side, target_side_id, 1, CardData.DicePoolType.RANDOM, card_id, original_side, on_event)


static func add_dice_to_pool(target_side: Array, target_side_id: int, requested_val: int, pool_type: int, card_id: int, original_side: Array, on_event: Callable) -> void:
	var has_log: bool = on_event.is_valid()
	if pool_type == CardData.DicePoolType.MORALE and target_side[S.CANNOT_GAIN_OR_SPEND_MORALE]:
		if has_log:
			on_event.call("ability_triggered", [card_id, " Morale gain blocked: %s cannot gain Morale dice during this combat!" % CombatSchema.ROLE_NAMES[target_side_id], "x_icon"])
		return

	var dice_cap: int = target_side[S.MAX_DICE_CAP]
	var allowed_val: int = min(requested_val, CombatUnitOps.get_dice_headroom(target_side))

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

	if source_stat == Stat.MORALE and target_side[S.CANNOT_GAIN_OR_SPEND_MORALE]:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, "Conversion blocked: Cannot spend Morale dice during this combat.", "x_icon"])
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
	var target_unit := CombatUnitOps.find_lowest_tier_routable_unit(opp_side)
	if target_unit.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Rout-or-spend skipped: %s has no routable units." % CombatSchema.ROLE_NAMES[opp_id], "skip_icon"])
		return

	var can_pay: bool = opp_side[target_stat] >= penalty_amount and not (target_stat == Stat.MORALE and opp_side[S.CANNOT_GAIN_OR_SPEND_MORALE])
	if can_pay:
		opp_side[target_stat] -= penalty_amount

		if on_event.is_valid():
			var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
			var target_label: String = "Offence" if target_stat == Stat.OFFENCE else ("Defence" if target_stat == Stat.DEFENCE else "Morale")
			on_event.call("ability_triggered", [card_id, "Tax Paid: %s spent %d %s dice to prevent unit routing." % [opp_role, penalty_amount, target_label], "tax_icon"])
			on_event.call("dice_updated", [opp_role, opp_side[S.OFFENCE], opp_side[S.DEFENCE], opp_side[S.MORALE]])
	else:
		target_unit[U.ROUTED] = true

		if on_event.is_valid():
			var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
			on_event.call("ability_triggered", [card_id, " Insufficient dice pool! Forced routing resolved on %s." % target_unit[U.NAME], "axe_icon"])
			on_event.call("unit_routed", [opp_role, target_unit[U.NAME], 0])

		CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
		check_spend_dice_to_destroy_routed(opp_side, opp_id, target_unit, state, on_event)


static func check_rout_destruction_ransom(routed_side: Array, routed_side_id: int, routed_unit: Array, state: Array, on_event: Callable) -> void:
	if routed_unit[U.HP] <= 0:
		return
	var killer_id: int = 1 - routed_side_id
	var killer_side: Array = state[killer_id]
	var fx = killer_side[S.ROUT_DESTRUCTION_FX]
	if fx == null:
		return

	var ransom_cost: int = int(fx[Fx.VALUE])
	var source_pool_type: int = fx[Fx.POOL]
	var target_stat_key: int = CombatSchema.STAT_BY_POOL.get(source_pool_type, -1)
	if target_stat_key == -1:
		return

	var has_log: bool = on_event.is_valid()
	var round_idx: int = int(state[M.ROUND_INDEX])
	var active_card_id: int = int(killer_side[S.PLAY_AREA][round_idx]) if (round_idx >= 0 and round_idx < killer_side[S.PLAY_AREA].size()) else 0

	if CombatUnitOps.is_unit_ability_destroy_protected(routed_side, routed_unit):
		if has_log:
			on_event.call("ability_triggered", [active_card_id, " %s is immune to card-ability destruction this round!" % routed_unit[U.NAME], "shield_icon"])
		return

	var routed_role: String = CombatSchema.ROLE_NAMES[routed_side_id]
	if routed_side[target_stat_key] >= ransom_cost and not (target_stat_key == Stat.MORALE and routed_side[S.CANNOT_GAIN_OR_SPEND_MORALE]):
		routed_side[target_stat_key] -= ransom_cost
		if has_log:
			var pool_name: String = CombatSchema.POOL_LABELS_UK.get(source_pool_type, "")
			on_event.call("ability_triggered", [active_card_id, " Ambush ransom: %s spends %d %s die to save routed %s!" % [routed_role, ransom_cost, pool_name, routed_unit[U.NAME]], "rally_icon"])
			on_event.call("dice_updated", [routed_role, routed_side[S.OFFENCE], routed_side[S.DEFENCE], routed_side[S.MORALE]])
	else:
		if has_log:
			on_event.call("ability_triggered", [active_card_id, " Ambush ransom unpaid! Instant execution resolved on routed %s." % routed_unit[U.NAME], "axe_icon"])
		CombatUnitOps.destroy_unit(routed_unit, routed_role, on_event)
		check_on_unit_destroyed_triggers(routed_side, routed_unit, state, on_event)
		if has_log:
			CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")


## Shared Custodes Purge the Weak first-rout handler (fires on BOTH non-damage-step routs and AFTER_DAMAGE).
## Returns true if the routed unit was destroyed (so AFTER_DAMAGE can fire Martyrdom).
static func check_purge_the_weak_on_rout(routed_side: Array, routed_side_id: int, routed_unit: Array, state: Array, on_event: Callable, is_damage_step: bool = false) -> bool:
	var killer_id: int = 1 - routed_side_id
	var killer_side: Array = state[killer_id]
	if not killer_side[S.PURGE_THE_WEAK_ACTIVE] or routed_unit[U.HP] <= 0:
		return false

	var round_index: int = int(state[M.ROUND_INDEX])
	var active_card_id: int = int(killer_side[S.PLAY_AREA][round_index])
	var has_log: bool = on_event.is_valid()
	var routed_role: String = CombatSchema.ROLE_NAMES[routed_side_id]

	# Consume the first-rout trigger immediately
	killer_side[S.PURGE_THE_WEAK_ACTIVE] = false

	# 1. Check ability-destruction immunity FIRST so opponent never routes a backup unit to "save" an immune unit!
	if CombatUnitOps.is_unit_ability_destroy_protected(routed_side, routed_unit):
		if has_log:
			on_event.call("ability_triggered", [active_card_id, " Purge the Weak: %s is immune to card-ability destruction this round!" % routed_unit[U.NAME], "shield_icon"])
		return false

	# 2. Check if opponent has a backup routable unit AND routing it makes tactical sense
	var backup_unit: Array = CombatUnitOps.find_lowest_tier_routable_unit(routed_side)
	var should_rout_backup: bool = false
	if not backup_unit.is_empty():
		var living_cnt: int = CombatUnitOps.count_living_units(routed_side)
		var backup_lethal: bool = CombatUnitOps.is_routing_lethal(routed_side, killer_side)
		if not backup_lethal:
			# Never rout a real unit to save a 0-materiel reinforcement token
			if int(routed_unit[U.MATERIEL_COST]) == 0 and int(backup_unit[U.MATERIEL_COST]) > 0:
				should_rout_backup = false
			# On Round 3 with >= 2 living units, don't rout a higher-tier Morale-bearing unit to save a lower-tier already-routed unit
			elif round_index == 2 and living_cnt >= 2 and int(backup_unit[U.TIER]) > int(routed_unit[U.TIER]) and int(backup_unit[U.MORALE]) > 0:
				should_rout_backup = false
			else:
				should_rout_backup = true

	if should_rout_backup:
		backup_unit[U.ROUTED] = true
		if has_log:
			on_event.call("ability_triggered", [active_card_id, " Purge the Weak: %s routed %s to save %s from destruction!" % [routed_role, backup_unit[U.NAME], routed_unit[U.NAME]], "routed_icon"])
			on_event.call("unit_routed", [routed_role, backup_unit[U.NAME], 0])
			CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
		check_spend_dice_to_destroy_routed(routed_side, routed_side_id, backup_unit, state, on_event, true, is_damage_step)
		return false

	# 3. Opponent did not rout a backup unit -> routed unit is destroyed (or retreated under Fire & Movement / Raider Tactics during Assess Damage Step)
	if is_damage_step and int(routed_side[S.RETREAT_DESTROYED_IN_DAMAGE_STEP]) != 0 and not CombatUnitOps.is_unit_retreat_protected(routed_side, routed_unit):
		var ret_rem: int = int(routed_side[S.RETREAT_DESTROYED_IN_DAMAGE_STEP])
		if ret_rem > 0:
			routed_side[S.RETREAT_DESTROYED_IN_DAMAGE_STEP] = ret_rem - 1
		if has_log:
			on_event.call("ability_triggered", [active_card_id, " Purge the Weak: %s retreated instead of being destroyed!" % routed_unit[U.NAME], "retreat_icon"])
		CombatUnitOps.retreat_unit(routed_unit, routed_role, on_event, routed_side)
		if has_log:
			CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
		return false

	if has_log:
		on_event.call("ability_triggered", [active_card_id, " Purge the Weak: No backup unit routed! %s destroyed." % routed_unit[U.NAME], "skull_icon"])
	CombatUnitOps.destroy_unit(routed_unit, routed_role, on_event)
	check_on_unit_destroyed_triggers(routed_side, routed_unit, state, on_event, is_damage_step)
	if has_log:
		CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
	return true


static func check_spend_dice_to_destroy_routed(routed_side: Array, routed_side_id: int, routed_unit: Array, state: Array, on_event: Callable, check_ambush: bool = true, is_damage_step: bool = false) -> void:
	if check_ambush:
		check_purge_the_weak_on_rout(routed_side, routed_side_id, routed_unit, state, on_event, is_damage_step)
		if routed_unit[U.HP] <= 0:
			return
		check_rout_destruction_ransom(routed_side, routed_side_id, routed_unit, state, on_event)
		if routed_unit[U.HP] <= 0:
			return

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
	if stat_idx < 0 or killer_side[stat_idx] < cost or (stat_idx == Stat.MORALE and killer_side[S.CANNOT_GAIN_OR_SPEND_MORALE]):
		return

	# Smart "you may" guard on Round 3 when spending Morale: routed enemies contribute 0 Morale to tiebreaker,
	# so don't throw away tiebreaker Morale unless destroying this unit wipes out the opponent or still cleanly wins Morale!
	var round_index: int = int(state[M.ROUND_INDEX])
	if round_index == 2 and stat_idx == Stat.MORALE:
		var opp_living: int = CombatUnitOps.count_living_units(routed_side)
		if opp_living > 1:
			var card_db: Dictionary = state[M.CARD_DB]
			var k_icons: Array = CombatUnitOps.get_live_card_icons(killer_side, card_db, round_index)
			var o_icons: Array = CombatUnitOps.get_live_card_icons(routed_side, card_db, round_index)
			var k_mor: int = CombatUnitOps.calculate_current_morale_from_units(killer_side) + int(killer_side[S.MORALE]) + int(k_icons[IconSlot.MORALE])
			var o_mor: int = CombatUnitOps.calculate_current_morale_from_units(routed_side) + int(routed_side[S.MORALE]) + int(o_icons[IconSlot.MORALE])
			var k_wins_after: bool = (k_mor - cost > o_mor) or ((k_mor - cost == o_mor) and killer_id == Side.DEFENDER)
			if not k_wins_after:
				if has_log:
					on_event.call("ability_triggered", [killer_card_id, " Purestrain Stalker declined: Preserving Round 3 Morale tiebreaker.", "brain_icon"])
				return

	killer_side[stat_idx] -= cost
	var routed_role: String = CombatSchema.ROLE_NAMES[routed_side_id]
	if has_log:
		var killer_role: String = CombatSchema.ROLE_NAMES[killer_id]
		on_event.call("ability_triggered", [killer_card_id, " %s spent %d %s die to destroy routed %s!" % [killer_role, cost, CombatSchema.STAT_LABELS[stat_idx], routed_unit[U.NAME]], "axe_icon"])
		on_event.call("dice_updated", [killer_role, killer_side[S.OFFENCE], killer_side[S.DEFENCE], killer_side[S.MORALE]])

	if is_damage_step and int(routed_side[S.RETREAT_DESTROYED_IN_DAMAGE_STEP]) != 0 and not CombatUnitOps.is_unit_retreat_protected(routed_side, routed_unit):
		var ret_rem_st: int = int(routed_side[S.RETREAT_DESTROYED_IN_DAMAGE_STEP])
		if ret_rem_st > 0:
			routed_side[S.RETREAT_DESTROYED_IN_DAMAGE_STEP] = ret_rem_st - 1
		CombatUnitOps.retreat_unit(routed_unit, routed_role, on_event, routed_side)
		if has_log:
			CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
		return

	CombatUnitOps.destroy_unit(routed_unit, routed_role, on_event)
	check_on_unit_destroyed_triggers(routed_side, routed_unit, state, on_event, is_damage_step)

	if has_log:
		CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")


static func check_on_unit_destroyed_triggers(destroyed_side: Array, destroyed_unit: Array, state: Array, on_event: Callable, is_damage_step: bool = false) -> void:
	state[M.UNITS_DESTROYED_THIS_ROUND] += 1
	destroyed_side[S.UNITS_DESTROYED_THIS_ROUND] = int(destroyed_side[S.UNITS_DESTROYED_THIS_ROUND]) + 1

	# 1. Track Replace Casualties (spawns 1 CL0 unit at end of assess damage step if ANY unit died this round)
	var replace_fx = destroyed_side[S.REPLACE_CASUALTIES_FX]
	if replace_fx != null:
		replace_fx[2] = true

	# 2. Revive matching destroyed unit routed via fresh copy (e.g. TS All Is Dust)
	# Original dead entry stays HP=0 with U.RETURNED=true so AFTER_DAMAGE hooks skip it and materiel loss = 0.
	var revive_fx = destroyed_side[S.REVIVE_UNIT_ROUTED_FX]
	if revive_fx != null and destroyed_unit[U.HP] <= 0 and not destroyed_unit[U.RETURNED]:
		var allowed_types: Array = revive_fx[0]
		var remaining: int = int(revive_fx[1])
		if (remaining > 0 or remaining == -1) and allowed_types.has(destroyed_unit[U.TYPE]):
			CombatUnitOps.spawn_returned_copy(destroyed_side, destroyed_unit, true)
			if remaining > 0:
				remaining -= 1
				if remaining <= 0:
					destroyed_side[S.REVIVE_UNIT_ROUTED_FX] = null
				else:
					revive_fx[1] = remaining
			if on_event.is_valid():
				on_event.call("ability_triggered", [int(revive_fx[2]), " All Is Dust: %s returned to the battlefield routed!" % destroyed_unit[U.NAME], "saved_from_destruction_icon"])
				CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")

	# 3. Spend die to revive destroyed unit routed via fresh copy (e.g. TS Return to Dust; optional — preserve R3 tiebreaker Morale!)
	var spend_revive_fx = destroyed_side[S.SPEND_DIE_REVIVE_ROUTED_FX]
	if spend_revive_fx != null and destroyed_unit[U.HP] <= 0 and not destroyed_unit[U.RETURNED]:
		var cost: int = int(spend_revive_fx[0])
		var rem_revives: int = int(spend_revive_fx[1])
		var spendable_dice: int = get_spendable_dice_count(destroyed_side)
		if (rem_revives > 0 or rem_revives == -1) and spendable_dice >= cost:
			var destroyed_side_id: int = Side.ATTACKER if is_same(destroyed_side, state[M.ATTACKER]) else Side.DEFENDER
			var sr_card_id: int = int(spend_revive_fx[2])
			var round_index: int = int(state[M.ROUND_INDEX])
			var living_left: int = CombatUnitOps.count_living_units(destroyed_side)
			var should_revive: bool = true
			if int(destroyed_unit[U.MATERIEL_COST]) == 0 and living_left > 0 and round_index < 2:
				should_revive = false
			var non_morale_dice: int = int(destroyed_side[S.OFFENCE]) + int(destroyed_side[S.DEFENCE])
			if should_revive and round_index == 2 and non_morale_dice < cost and living_left > 0:
				# On Round 3, spending Morale to revive a routed unit (0 Morale) loses tiebreak unless TS still wins Morale after spending
				var card_db: Dictionary = state[M.CARD_DB]
				var opp_side_r: Array = state[1 - destroyed_side_id]
				var my_ic: Array = CombatUnitOps.get_live_card_icons(destroyed_side, card_db, round_index)
				var op_ic: Array = CombatUnitOps.get_live_card_icons(opp_side_r, card_db, round_index)
				var my_m: int = CombatUnitOps.calculate_current_morale_from_units(destroyed_side) + int(destroyed_side[S.MORALE]) + int(my_ic[IconSlot.MORALE])
				var op_m: int = CombatUnitOps.calculate_current_morale_from_units(opp_side_r) + int(opp_side_r[S.MORALE]) + int(op_ic[IconSlot.MORALE])
				var mor_needed: int = cost - non_morale_dice
				var wins_after: bool = (my_m - mor_needed > op_m) or ((my_m - mor_needed == op_m) and destroyed_side_id == Side.DEFENDER)
				if not wins_after:
					should_revive = false

			if should_revive:
				if round_index == 2 and non_morale_dice > 0:
					# Spend post-damage Offense/Defense dice first on Round 3 so Morale tiebreaker dice are preserved!
					var rem_cost: int = cost
					while rem_cost > 0 and (destroyed_side[S.OFFENCE] > 0 or destroyed_side[S.DEFENCE] > 0):
						var pick_s: int = Stat.OFFENCE if destroyed_side[S.OFFENCE] >= destroyed_side[S.DEFENCE] else Stat.DEFENCE
						destroyed_side[pick_s] -= 1
						rem_cost -= 1
					if rem_cost > 0:
						spend_any_dice(destroyed_side, destroyed_side_id, rem_cost, sr_card_id, destroyed_side, on_event, true)
					elif on_event.is_valid():
						on_event.call("dice_updated", [CombatSchema.ROLE_NAMES[destroyed_side_id], destroyed_side[S.OFFENCE], destroyed_side[S.DEFENCE], destroyed_side[S.MORALE]])
				else:
					spend_any_dice(destroyed_side, destroyed_side_id, cost, sr_card_id, destroyed_side, on_event, round_index < 2)
				CombatUnitOps.spawn_returned_copy(destroyed_side, destroyed_unit, true)
				if rem_revives > 0:
					rem_revives -= 1
					if rem_revives <= 0:
						destroyed_side[S.SPEND_DIE_REVIVE_ROUTED_FX] = null
					else:
						spend_revive_fx[1] = rem_revives
				if on_event.is_valid():
					on_event.call("ability_triggered", [sr_card_id, " Return to Dust: Spent %d die to return %s to the battlefield routed!" % [cost, destroyed_unit[U.NAME]], "saved_from_destruction_icon"])
					CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")

	# 3b. Strategic-layer rescue of destroyed units (e.g. TS Renewal of Death -> rescued to friendly city world)
	if destroyed_side[S.RESCUE_DESTROYED_THIS_ROUND] and not destroyed_unit[U.RETURNED]:
		destroyed_unit[U.RETURNED] = true
	elif not destroyed_unit[U.RETURNED] and not destroyed_unit[U.RETREATED]:
		var dead_mat: int = int(destroyed_unit[U.MATERIEL_COST])
		if dead_mat > 0:
			destroyed_side[S.ROUND_DESTROYED_MATERIEL] = int(destroyed_side[S.ROUND_DESTROYED_MATERIEL]) + dead_mat
			# 3c. Votann Return to Ancestors: refund (materiel_cost - 1) on every destroyed real unit
			if destroyed_side[S.MATERIEL_REFUND_MINUS_ONE] and dead_mat > 1:
				destroyed_side[S.MATERIEL_REFUNDED] = int(destroyed_side[S.MATERIEL_REFUNDED]) + (dead_mat - 1)

	# 4. Deadly Demise / Driven Onwards retaliation: when a matching friendly unit is destroyed, destroy 1 enemy unit
	var dd_fx = destroyed_side[S.DESTROY_ENEMY_ON_UNIT_DESTROYED_FX]
	if dd_fx != null:
		var dd_types: Array = dd_fx[0]
		var dd_rem: int = int(dd_fx[1])
		var dd_enemy_tier: int = int(dd_fx[3])
		var dd_damage_only: bool = bool(dd_fx[4])
		if (not dd_damage_only or is_damage_step) and (dd_rem > 0 or dd_rem == -1) and dd_types.has(destroyed_unit[U.TYPE]):
			var dd_card_id: int = int(dd_fx[2])
			var opp_id: int = Side.DEFENDER if is_same(destroyed_side, state[M.ATTACKER]) else Side.ATTACKER
			var opp_side: Array = state[opp_id]
			var target_unit: Array = []
			var best_tier: int = -1
			for unit in opp_side[S.UNITS]:
				if unit[U.HP] <= 0:
					continue
				if dd_enemy_tier != -1 and unit[U.TIER] != dd_enemy_tier:
					continue
				if CombatUnitOps.is_unit_ability_destroy_protected(opp_side, unit):
					continue
				var utier: int = unit[U.TIER]
				if utier > best_tier:
					best_tier = utier
					target_unit = unit
				elif utier == best_tier and not target_unit.is_empty():
					if not unit[U.ROUTED] and target_unit[U.ROUTED]:
						target_unit = unit
					elif unit[U.ROUTED] == target_unit[U.ROUTED] and unit[U.MATERIEL_COST] > target_unit[U.MATERIEL_COST]:
						target_unit = unit
			if not target_unit.is_empty():
				if dd_rem > 0:
					dd_rem -= 1
					if dd_rem <= 0:
						destroyed_side[S.DESTROY_ENEMY_ON_UNIT_DESTROYED_FX] = null
					else:
						dd_fx[1] = dd_rem
				var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
				CombatUnitOps.destroy_unit(target_unit, opp_role, on_event)
				if on_event.is_valid():
					on_event.call("ability_triggered", [dd_card_id, " Retaliation: %s destroyed! Destroyed enemy %s!" % [destroyed_unit[U.NAME], target_unit[U.NAME]], "boom_icon"])
					CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
				check_on_unit_destroyed_triggers(opp_side, target_unit, state, on_event, is_damage_step)

	# 5. Immediate per-destruction ground reinforcement (e.g. GSC The Purebrood)
	var trigger = destroyed_side[S.REINFORCE_ON_GROUND_DESTROY_FX]
	if trigger == null:
		return
	if destroyed_unit[U.IS_SHIP]:
		return
	if destroyed_side[S.CANNOT_RALLY_OR_REINFORCE]:
		if on_event.is_valid():
			on_event.call("ability_triggered", [int(trigger[3]), " Reinforcement token blocked: Cannot place reinforcement tokens this round.", "x_icon"])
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
		CombatUnitOps.spawn_unit_from_blueprint(destroyed_side, blueprint, true)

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
		var pool_label: String = CombatSchema.POOL_LABELS_UK.get(pool_type, "Random")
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

	if gain_pool_type <= 0:
		var allowed: int = mini(dice_to_gain, CombatUnitOps.get_dice_headroom(target_side))
		if allowed <= 0:
			if on_event.is_valid():
				on_event.call("ability_triggered", [card_id, " Gain skipped: %s is already at the maximum %d dice cap." % [CombatSchema.ROLE_NAMES[target_id], target_side[S.MAX_DICE_CAP]], "reroll_icon"])
			return
		var def_gain: int = allowed >> 1
		var off_gain: int = allowed - def_gain
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Dice Scaling (Split): Found %d source dice. Gaining +%d Offense / +%d Defense dice." % [current_dice_count, off_gain, def_gain], "dice_icon"])
		if off_gain > 0:
			add_dice_to_pool(target_side, target_id, off_gain, CardData.DicePoolType.OFFENSE, card_id, side, on_event)
		if def_gain > 0:
			add_dice_to_pool(target_side, target_id, def_gain, CardData.DicePoolType.DEFENSE, card_id, side, on_event)
		return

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
	var allow_mirror: bool = not (fx.size() == 5 and int(fx[4]) == -999)
	var state = side[S.PARENT_STATE]

	var token_idx: int = target_id * 2 + (0 if effective_token == CardData.CombatTokenType.OFFENSE else 1)
	var before_val: int = int(token_pools[token_idx]) if (token_idx >= 0 and token_idx < token_pools.size()) else 0

	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, effective_token, val, is_opponent, state, allow_mirror, on_event)

	if on_event.is_valid():
		var after_val: int = int(token_pools[token_idx]) if (token_idx >= 0 and token_idx < token_pools.size()) else 0
		var target_role: String = CombatSchema.ROLE_NAMES[target_id]
		var label: String = "Offence" if effective_token == CardData.CombatTokenType.OFFENSE else "Defence"
		if val > 0:
			if after_val > before_val:
				on_event.call("ability_triggered", [card_id, "Resolved GAIN_COMBAT_TOKEN: %s gained +%d %s Token(s)." % [target_role, after_val - before_val, label], "token_icon"])
			else:
				on_event.call("ability_triggered", [card_id, "Token gain suppressed: %s cannot gain %s Token(s) this round." % [target_role, label], "x_icon"])
		elif val < 0:
			on_event.call("ability_triggered", [card_id, "Resolved LOSE_COMBAT_TOKEN: %s lost %d %s Token(s)." % [target_role, before_val - after_val, label], "token_icon"])
		var target_base_idx: int = target_id * 2
		on_event.call("tokens_updated", [target_role, token_pools[target_base_idx], token_pools[target_base_idx + 1]])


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
		var def_blocked: bool = CombatUnitOps.is_cannot_gain_defense_tokens_active(target_side)
		var off_blocked: bool = target_side[S.CANNOT_GAIN_OFF_TOKENS]
		if def_blocked and off_blocked:
			return
		elif def_blocked:
			off_gain = total_allocations
		elif off_blocked:
			def_gain = total_allocations
		else:
			# Deterministic even split (matches excess-units & tier-scaling split resolvers; non-stochastic for Tier 3)
			def_gain = total_allocations >> 1
			off_gain = total_allocations - def_gain

		var base_idx_m: int = target_id * 2
		var before_om: int = int(token_pools[base_idx_m])
		var before_dm: int = int(token_pools[base_idx_m + 1])
		if off_gain > 0:
			CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, off_gain, is_opponent, side[S.PARENT_STATE], true, on_event)
		if def_gain > 0:
			CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, def_gain, is_opponent, side[S.PARENT_STATE], true, on_event)

		if on_event.is_valid():
			var actual_om: int = int(token_pools[base_idx_m]) - before_om
			var actual_dm: int = int(token_pools[base_idx_m + 1]) - before_dm
			var target_role: String = CombatSchema.ROLE_NAMES[target_id]
			on_event.call("ability_triggered", [
				card_id,
				" Scanned %d %s dice on %s's side. Awarded +%d Offense / +%d Defense token(s)." % [current_dice, CombatSchema.STAT_LABELS[source_stat], target_role, actual_om, actual_dm],
				"scan_icon"
			])
			on_event.call("tokens_updated", [target_role, token_pools[base_idx_m], token_pools[base_idx_m + 1]])
		return

	var verified_token: int = CombatUnitOps.validate_token_type(target_token_type)
	var tok_idx: int = target_id * 2 + (0 if verified_token == CardData.CombatTokenType.OFFENSE else 1)
	var before_tok: int = int(token_pools[tok_idx]) if (tok_idx >= 0 and tok_idx < token_pools.size()) else 0
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, verified_token, total_allocations, is_opponent, side[S.PARENT_STATE], true, on_event)

	if on_event.is_valid():
		var gained_tok: int = (int(token_pools[tok_idx]) - before_tok) if (tok_idx >= 0 and tok_idx < token_pools.size()) else 0
		var target_role: String = CombatSchema.ROLE_NAMES[target_id]
		var token_label: String = "Offense" if verified_token == CardData.CombatTokenType.OFFENSE else "Defense"
		if gained_tok > 0:
			on_event.call("ability_triggered", [
				card_id,
				" Scanned %d %s dice on %s's side (x%d payout). Awarded +%d %s token(s)." % [current_dice, CombatSchema.STAT_LABELS[source_stat], target_role, multiplier, gained_tok, token_label],
				"scan_icon"
			])
		else:
			on_event.call("ability_triggered", [card_id, " Token gain suppressed: %s cannot gain %s token(s) this round." % [target_role, token_label], "x_icon"])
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
	if gain_token_type == 1 and side[S.CANNOT_GAIN_OFF_TOKENS]:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Conversion blocked: Offense token suppression active!", "x_icon"])
		return

	var source_stat: int = Stat.DEFENCE if pool_type == CardData.DicePoolType.DEFENSE else (Stat.MORALE if pool_type == CardData.DicePoolType.MORALE else Stat.OFFENCE)
	if source_stat == Stat.MORALE and side[S.CANNOT_GAIN_OR_SPEND_MORALE]:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Conversion blocked: Cannot spend Morale dice during this combat!", "x_icon"])
		return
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
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, gain_token_type, tokens_gained, false, side[S.PARENT_STATE], true, on_event)

	if on_event.is_valid():
		var verified_token: int = CombatUnitOps.validate_token_type(gain_token_type)
		var token_label: String = "Defense" if verified_token == CardData.CombatTokenType.DEFENSE else "Offense"
		on_event.call("ability_triggered", [card_id, " Converted %d %s dice into +%d %s tokens!" % [spend_amount, CombatSchema.STAT_LABELS[source_stat], tokens_gained, token_label], "token_icon"])
		var base_idx: int = side_id * 2
		on_event.call("tokens_updated", [CombatSchema.ROLE_NAMES[side_id], token_pools[base_idx], token_pools[base_idx + 1]])


static func execute_spend_token_to_gain_specific_dice(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var max_spend: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var token_type: int = CombatUnitOps.validate_token_type(int(fx[Fx.POOL]))
	var gain_dice_type: int = int(fx[Fx.GAIN_DICE_TYPE]) if fx.size() > Fx.GAIN_DICE_TYPE else 0

	if gain_dice_type == CardData.DicePoolType.MORALE and side[S.CANNOT_GAIN_OR_SPEND_MORALE]:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Token conversion blocked: Cannot gain Morale dice during this combat.", "x_icon"])
		return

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
	var filter_mode: int = int(fx[Fx.MAX_SPEND])
	var allowed_unit_types: Array = fx[Fx.REQ_UNIT_TYPES] if fx.size() > Fx.REQ_UNIT_TYPES and fx[Fx.REQ_UNIT_TYPES] is Array else []
	var max_cap: int = int(fx[Fx.MAX_VALUE]) if fx.size() > Fx.MAX_VALUE else -1

	var has_log: bool = on_event.is_valid()
	var matching_unit_count: int = 0
	var counted_names: Array[String] = []
	if filter_mode < 0:
		filter_mode = CardData.UnitFilterMode.ALL_UNITS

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

	var verified_token: int = CombatUnitOps.validate_token_type(token_type)
	var tok_idx: int = side_id * 2 + (0 if verified_token == CardData.CombatTokenType.OFFENSE else 1)
	var before_tok: int = int(token_pools[tok_idx]) if (tok_idx >= 0 and tok_idx < token_pools.size()) else 0
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, verified_token, tokens_to_gain, false, side[S.PARENT_STATE], true, on_event)

	if has_log:
		var gained_tok: int = (int(token_pools[tok_idx]) - before_tok) if (tok_idx >= 0 and tok_idx < token_pools.size()) else 0
		var base_idx: int = side_id * 2
		var pool_label: String = "Offence ⚔️" if verified_token == CardData.CombatTokenType.OFFENSE else "Defence 🛡️"
		if gained_tok > 0:
			on_event.call("ability_triggered", [card_id, " Scaling: Found %d unrouted units (%s). Gained +%d %s tokens." % [matching_unit_count, ", ".join(counted_names), gained_tok, pool_label], "token_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " Token gain suppressed: Cannot gain %s tokens this round." % pool_label, "x_icon"])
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

	var verified_tok: int = CombatUnitOps.validate_token_type(token_type)
	var tok_idx: int = target_id * 2 + (0 if verified_tok == CardData.CombatTokenType.OFFENSE else 1)
	var before_tok: int = int(token_pools[tok_idx]) if (tok_idx >= 0 and tok_idx < token_pools.size()) else 0
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, verified_tok, tokens_to_gain, is_opponent, side[S.PARENT_STATE], true, on_event)

	if on_event.is_valid():
		var gained_tok: int = (int(token_pools[tok_idx]) - before_tok) if (tok_idx >= 0 and tok_idx < token_pools.size()) else 0
		var target_role: String = CombatSchema.ROLE_NAMES[target_id]
		var pool_label: String = "Offence" if verified_tok == CardData.CombatTokenType.OFFENSE else "Defence"
		if gained_tok > 0:
			on_event.call("ability_triggered", [card_id, " Scaling: Found %d units. Gained +%d %s tokens for %s." % [matching_unit_count, gained_tok, pool_label, target_role], "token_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " Token gain suppressed: %s cannot gain %s tokens this round." % [target_role, pool_label], "x_icon"])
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

	if pool_type <= 0:
		var def_blocked: bool = target_side[S.CANNOT_GAIN_DEF_TOKENS]
		var off_blocked: bool = target_side[S.CANNOT_GAIN_OFF_TOKENS]
		if def_blocked and off_blocked:
			return
		var off_gain: int = 0
		var def_gain: int = 0
		if def_blocked:
			off_gain = unique_tier_count * multiplier
		elif off_blocked:
			def_gain = unique_tier_count * multiplier
		else:
			var def_tiers: int = unique_tier_count >> 1
			var off_tiers: int = unique_tier_count - def_tiers
			off_gain = off_tiers * multiplier
			def_gain = def_tiers * multiplier
		if max_cap > 0 and (off_gain + def_gain) > max_cap:
			var excess_cap: int = (off_gain + def_gain) - max_cap
			var cut_def: int = mini(def_gain, excess_cap)
			def_gain -= cut_def
			off_gain = maxi(0, off_gain - (excess_cap - cut_def))
		if off_gain > 0:
			CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, off_gain, is_opponent, side[S.PARENT_STATE], true, on_event)
		if def_gain > 0:
			CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, def_gain, is_opponent, side[S.PARENT_STATE], true, on_event)
		if on_event.is_valid():
			var target_role: String = CombatSchema.ROLE_NAMES[target_id]
			on_event.call("ability_triggered", [card_id, " %d unique unrouted command levels. Gained +%d Offence / +%d Defence Token(s) for %s." % [unique_tier_count, off_gain, def_gain, target_role], "token_icon"])
			var target_base_idx: int = target_id * 2
			on_event.call("tokens_updated", [target_role, token_pools[target_base_idx], token_pools[target_base_idx + 1]])
		return

	var tokens_to_gain: int = unique_tier_count * multiplier
	if max_cap > 0 and tokens_to_gain > max_cap:
		tokens_to_gain = max_cap

	var effective_token: int = CombatUnitOps.validate_token_type(pool_type)
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, effective_token, tokens_to_gain, is_opponent, side[S.PARENT_STATE], true, on_event)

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
	var target_id: int = (1 - side_id) if is_opponent else side_id
	var target_side: Array = state[target_id]
	var mult: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var total_tokens: int = excess_count * mult
	var pool_type: int = int(fx[Fx.POOL])

	if pool_type <= 0:
		var def_blocked: bool = target_side[S.CANNOT_GAIN_DEF_TOKENS]
		var off_blocked: bool = target_side[S.CANNOT_GAIN_OFF_TOKENS]
		if def_blocked and off_blocked:
			return
		var off_gain: int = 0
		var def_gain: int = 0
		if def_blocked:
			off_gain = total_tokens
		elif off_blocked:
			def_gain = total_tokens
		else:
			var def_u: int = excess_count >> 1
			var off_u: int = excess_count - def_u
			off_gain = off_u * mult
			def_gain = def_u * mult
		if off_gain > 0:
			CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, off_gain, is_opponent, state, true, on_event)
		if def_gain > 0:
			CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, def_gain, is_opponent, state, true, on_event)
		if on_event.is_valid():
			var target_role: String = CombatSchema.ROLE_NAMES[target_id]
			on_event.call("ability_triggered", [card_id, " Overwhelming Swarm: %s gained +%d Offence / +%d Defence Token(s) from %d excess unrouted unit(s)!" % [target_role, off_gain, def_gain, excess_count], "token_icon"])
			var target_base_idx: int = target_id * 2
			on_event.call("tokens_updated", [target_role, token_pools[target_base_idx], token_pools[target_base_idx + 1]])
		return

	var effective_token: int = CombatUnitOps.validate_token_type(pool_type)
	var token_idx: int = target_id * 2 + (0 if effective_token == CardData.CombatTokenType.OFFENSE else 1)
	var before_val: int = int(token_pools[token_idx]) if (token_idx >= 0 and token_idx < token_pools.size()) else 0

	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, effective_token, total_tokens, is_opponent, state, true, on_event)

	if on_event.is_valid():
		var after_val: int = int(token_pools[token_idx]) if (token_idx >= 0 and token_idx < token_pools.size()) else 0
		var target_role: String = CombatSchema.ROLE_NAMES[target_id]
		var label: String = "Offence" if effective_token == CardData.CombatTokenType.OFFENSE else "Defence"
		if after_val > before_val:
			on_event.call("ability_triggered", [card_id, " Overwhelming Swarm: %s gained +%d %s Token(s) from %d excess unrouted unit(s)!" % [target_role, after_val - before_val, label, excess_count], "token_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " Token gain suppressed: %s cannot gain %s Token(s) this round." % [target_role, label], "x_icon"])
		var target_base_idx: int = target_id * 2
		on_event.call("tokens_updated", [target_role, token_pools[target_base_idx], token_pools[target_base_idx + 1]])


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
	var tok_idx: int = side_id * 2 + (0 if effective_token == CardData.CombatTokenType.OFFENSE else 1)
	var before_tok: int = int(token_pools[tok_idx])

	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, effective_token, total_tokens, false, state, true, on_event)

	if on_event.is_valid():
		var gained_tok: int = int(token_pools[tok_idx]) - before_tok
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var label: String = "Offence" if effective_token == CardData.CombatTokenType.OFFENSE else "Defence"
		if gained_tok > 0:
			on_event.call("ability_triggered", [card_id, " %s gained +%d %s Token(s) from %d excess enemy unrouted unit(s)!" % [self_role, gained_tok, label, excess_count], "token_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " Token gain suppressed: %s cannot gain %s Token(s) this round." % [self_role, label], "x_icon"])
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
	var tok_idx: int = side_id * 2 + (0 if effective_token == CardData.CombatTokenType.OFFENSE else 1)
	var before_tok: int = int(token_pools[tok_idx])
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, effective_token, highest_morale, false, state, true, on_event)

	if on_event.is_valid():
		var gained_tok: int = int(token_pools[tok_idx]) - before_tok
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var label: String = "Offence" if effective_token == CardData.CombatTokenType.OFFENSE else "Defence"
		if gained_tok > 0:
			on_event.call("ability_triggered", [card_id, " %s gained +%d %s Token(s) from %s's Morale!" % [self_role, gained_tok, label, chosen_name], "token_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " Token gain suppressed: %s cannot gain %s Token(s) this round." % [self_role, label], "x_icon"])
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
	var raw_tok: int = int(fx[Fx.GAIN_TOKEN_TYPE]) if fx.size() > Fx.GAIN_TOKEN_TYPE else 0
	var total_tokens: int = excess_dice * multiplier
	var target_id: int = (1 - side_id) if is_opponent else side_id
	var target_base_idx: int = target_id * 2

	if raw_tok <= 0:
		var def_gain: int = total_tokens >> 1
		var off_gain: int = total_tokens - def_gain
		var before_o: int = int(token_pools[target_base_idx])
		var before_d: int = int(token_pools[target_base_idx + 1])
		if off_gain > 0:
			CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, off_gain, is_opponent, state, true, on_event)
		if def_gain > 0:
			CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, def_gain, is_opponent, state, true, on_event)
		if on_event.is_valid():
			var gain_o: int = int(token_pools[target_base_idx]) - before_o
			var gain_d: int = int(token_pools[target_base_idx + 1]) - before_d
			var target_role: String = CombatSchema.ROLE_NAMES[target_id]
			on_event.call("ability_triggered", [card_id, " %s gained +%d Offence / +%d Defence Token(s) from %d excess %s dice!" % [target_role, gain_o, gain_d, excess_dice, CombatSchema.STAT_LABELS[stat_idx]], "token_icon"])
			on_event.call("tokens_updated", [target_role, token_pools[target_base_idx], token_pools[target_base_idx + 1]])
		return

	var token_type: int = CombatUnitOps.validate_token_type(raw_tok)
	var tok_idx: int = target_base_idx + (0 if token_type == CardData.CombatTokenType.OFFENSE else 1)
	var before_tok: int = int(token_pools[tok_idx])
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, token_type, total_tokens, is_opponent, state, true, on_event)

	if on_event.is_valid():
		var gained_tok: int = int(token_pools[tok_idx]) - before_tok
		var target_role: String = CombatSchema.ROLE_NAMES[target_id]
		var label: String = "Offence" if token_type == CardData.CombatTokenType.OFFENSE else "Defence"
		if gained_tok > 0:
			on_event.call("ability_triggered", [card_id, " %s gained +%d %s Token(s) from %d excess %s dice!" % [target_role, gained_tok, label, excess_dice, CombatSchema.STAT_LABELS[stat_idx]], "token_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " Token gain suppressed: %s cannot gain %s Token(s) this round." % [target_role, label], "x_icon"])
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

	if side[S.CANNOT_RALLY_OR_REINFORCE]:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Rally blocked: Cannot rally units this round.", "x_icon"])
		return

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

	if side[S.CANNOT_RALLY_OR_REINFORCE]:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Rally blocked: Cannot rally units this round.", "x_icon"])
		return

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
	if side[S.CANNOT_RALLY_OR_REINFORCE]:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Rally blocked: Cannot rally units this round.", "x_icon"])
		return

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

	if pool_type == 0:
		var eligible_pools: Array[int] = []
		for p in [1, 2, 3]:
			if p == 3 and opp_side[S.CANNOT_GAIN_OR_SPEND_MORALE]:
				continue
			if opp_side[CombatSchema.STAT_BY_POOL[p]] >= penalty_amount:
				eligible_pools.append(p)
		if eligible_pools.is_empty():
			pool_type = 1
		else:
			pool_type = eligible_pools[CombatSchema.rand_index(eligible_pools.size(), state[M.RNG])]

	var target_stat: int = CombatSchema.STAT_BY_POOL.get(pool_type, -1)
	if target_stat == -1:
		push_error("CRITICAL ENGINE ERROR: Card ID %d used ROUT_OR_SPEND_UNCONDITIONAL but has no matching pool!" % card_id)
		return

	perform_rout_or_spend_tax(opp_side, opp_id, target_stat, penalty_amount, card_id, state, on_event)


static func execute_rout_unit_to_rally_higher_tier(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	if side[S.CANNOT_RALLY_OR_REINFORCE]:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Rout-to-rally blocked: Cannot rally units this round.", "x_icon"])
		return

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
			if unit[U.HP] <= 0:
				continue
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
	var max_tier_cap: int = int(fx[Fx.MAX_VALUE]) if fx.size() > Fx.MAX_VALUE else -1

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
			var unit_tier: int = unit[U.TIER]
			if max_tier_cap >= 0 and unit_tier > max_tier_cap:
				continue
			var is_routed: bool = unit[U.ROUTED]
			if target_mode == CardData.DestructionMode.ROUTED and not is_routed: continue
			if target_mode == CardData.DestructionMode.UNROUTED and is_routed: continue

			if unit_tier < lowest_tier:
				lowest_tier = unit_tier
				target_unit = unit
			elif unit_tier == lowest_tier and not target_unit.is_empty():
				if target_mode == CardData.DestructionMode.ANY and is_routed and not target_unit[U.ROUTED]:
					target_unit = unit
				elif (target_mode != CardData.DestructionMode.ANY or is_routed == target_unit[U.ROUTED]) and unit[U.MATERIEL_COST] < target_unit[U.MATERIEL_COST]:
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
			elif unit_tier == highest_tier and not target_unit.is_empty():
				if target_mode == CardData.DestructionMode.ANY and is_routed and not target_unit[U.ROUTED]:
					target_unit = unit
				elif (target_mode != CardData.DestructionMode.ANY or is_routed == target_unit[U.ROUTED]):
					if (is_opp and unit[U.MATERIEL_COST] > target_unit[U.MATERIEL_COST]) or (not is_opp and unit[U.MATERIEL_COST] < target_unit[U.MATERIEL_COST]):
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
	var secondary_val: int = int(fx[Fx.MAX_VALUE]) if fx.size() > Fx.MAX_VALUE else -1

	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id

	var effective_token: int = CombatUnitOps.validate_token_type(pool_type)
	var secondary_token: int = CardData.CombatTokenType.DEFENSE if effective_token == CardData.CombatTokenType.OFFENSE else CardData.CombatTokenType.OFFENSE
	var primary_blocked: bool = (effective_token == CardData.CombatTokenType.OFFENSE and target_side[S.CANNOT_GAIN_OFF_TOKENS]) or (effective_token == CardData.CombatTokenType.DEFENSE and target_side[S.CANNOT_GAIN_DEF_TOKENS])
	var secondary_blocked: bool = secondary_val <= 0 or (secondary_token == CardData.CombatTokenType.OFFENSE and target_side[S.CANNOT_GAIN_OFF_TOKENS]) or (secondary_token == CardData.CombatTokenType.DEFENSE and target_side[S.CANNOT_GAIN_DEF_TOKENS])
	if not is_opp and (CombatUnitOps.is_damage_immunity_active(side) or (primary_blocked and secondary_blocked)):
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Sacrifice skipped: Token gain blocked or damage immunity active.", "skip_icon"])
		return

	var has_log: bool = on_event.is_valid()
	var target_role: String = CombatSchema.ROLE_NAMES[target_id] if has_log else ""
	var target_unit: Array = []
	var best_tier: int = 999

	for unit in target_side[S.UNITS]:
		if unit[U.HP] <= 0:
			continue
		if target_tier_filter >= 0 and unit[U.TIER] != target_tier_filter:
			continue
		if is_opp and CombatUnitOps.is_unit_ability_destroy_protected(target_side, unit):
			continue
		var is_routed: bool = unit[U.ROUTED]
		if target_mode == CardData.DestructionMode.ROUTED and not is_routed: continue
		if target_mode == CardData.DestructionMode.UNROUTED and is_routed: continue

		var unit_tier: int = unit[U.TIER]
		if target_unit.is_empty() or unit_tier < best_tier:
			best_tier = unit_tier
			target_unit = unit
			continue

		if unit_tier == best_tier:
			if target_mode == CardData.DestructionMode.ANY and not is_routed and target_unit[U.ROUTED]:
				target_unit = unit
			elif (target_mode != CardData.DestructionMode.ANY or is_routed == target_unit[U.ROUTED]) and unit[U.MATERIEL_COST] < target_unit[U.MATERIEL_COST]:
				target_unit = unit

	if not target_unit.is_empty():
		var victim_name: String = target_unit[U.NAME] if has_log else ""
		var victim_tier: int = target_unit[U.TIER]
		CombatUnitOps.destroy_unit(target_unit, target_role, on_event)
		if side[S.PARENT_STATE] != null:
			check_on_unit_destroyed_triggers(target_side, target_unit, side[S.PARENT_STATE], on_event)

		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, effective_token, token_val, is_opp, side[S.PARENT_STATE], true, on_event)
		if secondary_val > 0:
			CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, secondary_token, secondary_val, is_opp, side[S.PARENT_STATE], true, on_event)

		if has_log:
			var mode_label: String = CardData.DestructionMode.keys()[target_mode]
			var label: String = "Offence" if effective_token == CardData.CombatTokenType.OFFENSE else "Defence"
			on_event.call("ability_triggered", [card_id, " Destroyed %s tier %d unit (%s Mode): [%s]" % [target_role, victim_tier, mode_label, victim_name], "skull_icon"])
			if secondary_val > 0:
				var sec_label: String = "Defence" if effective_token == CardData.CombatTokenType.OFFENSE else "Offence"
				on_event.call("ability_triggered", [card_id, "Resolved GAIN_COMBAT_TOKEN: %s gained +%d %s and +%d %s Token(s) via Sacrifice." % [target_role, token_val, label, secondary_val, sec_label], "token_icon"])
			else:
				on_event.call("ability_triggered", [card_id, "Resolved GAIN_COMBAT_TOKEN: %s gained +%d %s Token(s) via Sacrifice." % [target_role, token_val, label], "token_icon"])
			var target_base_idx: int = target_id * 2
			on_event.call("tokens_updated", [target_role, token_pools[target_base_idx], token_pools[target_base_idx + 1]])
	else:
		if has_log:
			var mode_label: String = CardData.DestructionMode.keys()[target_mode]
			var tier_desc: String = "any-tier" if target_tier_filter < 0 else ("tier %d" % target_tier_filter)
			on_event.call("ability_triggered", [card_id, " Effect skipped: No matching %s units (%s Mode) found on %s's board." % [tier_desc, mode_label, target_role], "skip_icon"])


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

	while retreated_count < count_to_retreat:
		var target_unit: Array = []
		var lowest_tier: int = 999

		for unit in target_side[S.UNITS]:
			if unit[U.HP] <= 0:
				continue
			if CombatUnitOps.is_unit_retreat_protected(target_side, unit):
				continue
			var is_routed: bool = unit[U.ROUTED]
			if target_mode == CardData.DestructionMode.ROUTED and not is_routed: continue
			if target_mode == CardData.DestructionMode.UNROUTED and is_routed: continue

			var unit_tier: int = unit[U.TIER]
			if unit_tier < lowest_tier:
				lowest_tier = unit_tier
				target_unit = unit
			elif unit_tier == lowest_tier and not target_unit.is_empty():
				if target_mode == CardData.DestructionMode.ANY and is_routed and not target_unit[U.ROUTED]:
					target_unit = unit
				elif (target_mode != CardData.DestructionMode.ANY or is_routed == target_unit[U.ROUTED]) and int(unit[U.MATERIEL_COST]) > int(target_unit[U.MATERIEL_COST]):
					target_unit = unit

		if not target_unit.is_empty():
			if has_log:
				victim_names.append(target_unit[U.NAME])
			CombatUnitOps.retreat_unit(target_unit, target_role, on_event, target_side)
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

	if side[S.CANNOT_RALLY_OR_REINFORCE]:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Reinforcement token blocked: Cannot place reinforcement tokens this round.", "x_icon"])
		return

	var is_ground: bool = state[M.IS_GROUND]
	var faction: int = side[S.FACTION_ID]
	var spawn_count: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1

	var target_unit_cfg: Dictionary = FactionRegistry.get_tier_0_blueprint(faction, not is_ground)
	if not target_unit_cfg.is_empty():
		for _i in range(spawn_count):
			CombatUnitOps.spawn_unit_from_blueprint(side, target_unit_cfg, true)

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

	var blocks_retreat: bool = (int(fx[Fx.VALUE]) == 0)
	side[S.NO_ROUT_OR_RETREAT_UNIT] = chosen_unit
	side[S.NO_ROUT_UNIT_BLOCKS_RETREAT] = blocks_retreat
	if on_event.is_valid():
		var prot_desc: String = "cannot become routed or retreat" if blocks_retreat else "cannot become routed"
		on_event.call("ability_triggered", [card_id, " %s %s this round!" % [chosen_unit[U.NAME], prot_desc], "shield_icon"])


static func execute_protect_unit_from_ability_destruction(_fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	# Pick highest-tier living unit overall (routed or unrouted; routed high-tier units are prime targets for card-ability destruction!)
	var chosen_unit: Array = []
	var best_tier: int = -1
	for unit in side[S.UNITS]:
		if unit[U.HP] <= 0:
			continue
		var ut: int = int(unit[U.TIER])
		if ut > best_tier:
			best_tier = ut
			chosen_unit = unit
		elif ut == best_tier and not chosen_unit.is_empty():
			if int(unit[U.MATERIEL_COST]) > int(chosen_unit[U.MATERIEL_COST]):
				chosen_unit = unit
			elif int(unit[U.MATERIEL_COST]) == int(chosen_unit[U.MATERIEL_COST]) and unit[U.ROUTED] and not chosen_unit[U.ROUTED]:
				chosen_unit = unit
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
	var opp_side: Array = state[1 - side_id]
	var suppressed: bool = CombatUnitOps.is_damage_immunity_active(side) or CombatUnitOps.is_routing_lethal(side, opp_side) or (token_type == CardData.CombatTokenType.OFFENSE and side[S.CANNOT_GAIN_OFF_TOKENS]) or (token_type == CardData.CombatTokenType.DEFENSE and side[S.CANNOT_GAIN_DEF_TOKENS])
	if suppressed:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Effect skipped: Routing unit for tokens is blocked or lethal this round.", "skip_icon"])
		return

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
	var tok_idx: int = side_id * 2 + (0 if token_type == CardData.CombatTokenType.OFFENSE else 1)
	var before_tok: int = int(token_pools[tok_idx])
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, token_type, token_val, false, state, true, on_event)

	if on_event.is_valid():
		var gained_tok: int = int(token_pools[tok_idx]) - before_tok
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var label: String = "Offence" if token_type == CardData.CombatTokenType.OFFENSE else "Defence"
		on_event.call("ability_triggered", [card_id, " Routed %s to gain +%d %s Token(s)!" % [target_unit[U.NAME], gained_tok, label], "token_icon"])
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
	if stat_idx == -1 or side[stat_idx] < cost or (stat_idx == Stat.MORALE and side[S.CANNOT_GAIN_OR_SPEND_MORALE]):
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
	if stat_idx == -1 or side[stat_idx] < cost or (stat_idx == Stat.MORALE and side[S.CANNOT_GAIN_OR_SPEND_MORALE]):
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Retreat skipped: Insufficient %s dice to spend." % CombatSchema.POOL_LABELS.get(pool_type, ""), "skip_icon"])
		return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]

	var target_unit: Array = []
	for unit in opp_side[S.UNITS]:
		if unit[U.HP] <= 0 or unit[U.TIER] != target_tier:
			continue
		if CombatUnitOps.is_unit_retreat_protected(opp_side, unit):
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
	CombatUnitOps.retreat_unit(target_unit, opp_role, on_event, opp_side)

	if on_event.is_valid():
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		on_event.call("ability_triggered", [card_id, " %s spent %d %s die to force %s to retreat %s!" % [self_role, cost, CombatSchema.STAT_LABELS[stat_idx], opp_role, target_unit[U.NAME]], "retreat_icon"])
		on_event.call("dice_updated", [self_role, side[S.OFFENCE], side[S.DEFENCE], side[S.MORALE]])
		CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")


static func execute_spend_any_dice_to_remove_opponent_dice(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var spend_pool: int = int(fx[Fx.POOL])
	var opp_pool: int = int(fx[Fx.GAIN_DICE_TYPE]) if fx.size() > Fx.GAIN_DICE_TYPE else 0
	var spend_stat: int = CombatSchema.STAT_BY_POOL.get(spend_pool, -1)
	var opp_stat: int = CombatSchema.STAT_BY_POOL.get(opp_pool, -1)
	if spend_stat == -1 or opp_stat == -1:
		return

	if opp_stat == Stat.OFFENCE and (CombatUnitOps.is_damage_immunity_active(side) or bool(state[M.IGNORE_OFFENCE_DICE])):
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Dice trade skipped: Opponent Offense dice have no effect this round.", "skip_icon"])
		return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var my_avail: int = 0 if (spend_stat == Stat.MORALE and side[S.CANNOT_GAIN_OR_SPEND_MORALE]) else int(side[spend_stat])
	var opp_avail: int = int(opp_side[opp_stat])
	if my_avail <= 0 or opp_avail <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Dice trade skipped: No matching dice to trade.", "skip_icon"])
		return

	# fx[Fx.VALUE] acts as max_spend cap (0 or 99 = unlimited; 1/2 = capped spend for C.choice)
	var max_cap: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 99
	var spend_count: int = mini(my_avail, mini(opp_avail, max_cap))
	var remove_count: int = spend_count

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
	var already_lost: bool = int(side[S.UNITS_DESTROYED_THIS_ROUND]) > 0
	side[S.REPLACE_CASUALTIES_FX] = [spawn_tier, card_id, already_lost]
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
	if stat_idx == Stat.MORALE and side[S.CANNOT_GAIN_OR_SPEND_MORALE]:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Destroy blocked: Cannot spend Morale dice during this combat.", "x_icon"])
		return
	if opp_side[stat_idx] < cost:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Destroy skipped: Opponent has insufficient %s dice." % CombatSchema.POOL_LABELS.get(pool_type, ""), "skip_icon"])
		return

	# Opponent chooses which CL0 unit to destroy: prefer routed first, then unrouted; prefer free reinforcement tokens on tie
	var target_unit: Array = []
	for unit in opp_side[S.UNITS]:
		if unit[U.HP] <= 0 or unit[U.TIER] != target_tier:
			continue
		if CombatUnitOps.is_unit_ability_destroy_protected(opp_side, unit):
			continue
		if target_unit.is_empty():
			target_unit = unit
		elif unit[U.ROUTED] and not target_unit[U.ROUTED]:
			target_unit = unit
		elif unit[U.ROUTED] == target_unit[U.ROUTED] and unit[U.MATERIEL_COST] < target_unit[U.MATERIEL_COST]:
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
	var enemy_tier_filter: int = int(fx[Fx.SPECIFIC_UNIT_TIER]) if fx.size() > Fx.SPECIFIC_UNIT_TIER else -1
	var damage_step_only: bool = (int(fx[Fx.POOL]) != 0)
	side[S.DESTROY_ENEMY_ON_UNIT_DESTROYED_FX] = [allowed_types, max_triggers, card_id, enemy_tier_filter, damage_step_only]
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

	var base_idx: int = side_id * 2
	var before_o: int = int(token_pools[base_idx])
	var before_d: int = int(token_pools[base_idx + 1])
	if new_o > 0:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, new_o, false, state, true, on_event)
	if new_d > 0:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, new_d, false, state, true, on_event)

	if on_event.is_valid():
		var gained_o: int = int(token_pools[base_idx]) - before_o
		var gained_d: int = int(token_pools[base_idx + 1]) - before_d
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		on_event.call("ability_triggered", [card_id, " Chaotic Future: Rerolled %d dice -> %d⚔️ %d🛡️ %d🎖️ (Gained +%d⚔️ / +%d🛡️ tokens)!" % [total_dice, new_o, new_d, new_m, gained_o, gained_d], "reroll_icon"])
		on_event.call("dice_updated", [self_role, new_o, new_d, new_m])
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])
		CombatTelemetry.log_current_dice_pools(on_event, state[M.ATTACKER], state[M.DEFENDER], "Reroll")


static func execute_replace_unit_type_with_unit_type(fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var source_types: Array = fx[Fx.GAIN_PER_UNIT_TYPE] if fx.size() > Fx.GAIN_PER_UNIT_TYPE and fx[Fx.GAIN_PER_UNIT_TYPE] is Array else []
	var replacement_type: int = int(fx[Fx.POOL])
	var replace_count: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	if source_types.is_empty():
		return

	var blueprint: Dictionary = FactionRegistry.get_unit_blueprint(side[S.FACTION_ID], replacement_type)
	if blueprint.is_empty():
		return

	var units: Array = side[S.UNITS]
	var replaced_count: int = 0

	for _c in range(replace_count):
		var chosen_idx: int = -1
		# Prioritize replacing a routed matching unit first, otherwise an unrouted matching unit
		for i in range(units.size()):
			var u: Array = units[i]
			if u[U.HP] > 0 and source_types.has(u[U.TYPE]):
				if u[U.ROUTED]:
					chosen_idx = i
					break
				if chosen_idx == -1:
					chosen_idx = i

		if chosen_idx == -1:
			break

		var old_unit: Array = units[chosen_idx]
		var new_unit: Array = CombatSchema.create_unit(blueprint)
		var bonus_hp: int = side[S.COMBAT_BONUS_HP]
		if bonus_hp > 0:
			new_unit[U.MAX_HP] += bonus_hp
			new_unit[U.HP] += bonus_hp
		units[chosen_idx] = new_unit
		# Clear stale single-unit references pointing to the replaced unit (e.g. Tau Mont'ka / Custodes protection)
		if side[S.FORCED_FIRST_TARGET_UNIT] != null and is_same(side[S.FORCED_FIRST_TARGET_UNIT], old_unit):
			side[S.FORCED_FIRST_TARGET_UNIT] = null
		if side[S.NO_ROUT_OR_RETREAT_UNIT] != null and is_same(side[S.NO_ROUT_OR_RETREAT_UNIT], old_unit):
			side[S.NO_ROUT_OR_RETREAT_UNIT] = new_unit
		if side[S.NO_ABILITY_DESTROY_UNIT] != null and is_same(side[S.NO_ABILITY_DESTROY_UNIT], old_unit):
			side[S.NO_ABILITY_DESTROY_UNIT] = new_unit
		replaced_count += 1

	if replaced_count > 0 and on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Replaced %d unit(s) with unrouted %s!" % [replaced_count, blueprint.get("unit_name", "")], "guard_icon"])
		CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
	elif replaced_count == 0 and on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Replace skipped: No matching living unit found.", "skip_icon"])


static func execute_prevent_opponent_rally_and_reinforcements_this_round(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var opp_side: Array = CombatSchema.get_opponent_side(side, side_id)
	if opp_side.is_empty(): return

	opp_side[S.CANNOT_RALLY_OR_REINFORCE] = true
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " %s cannot rally units or place reinforcement tokens during this execution round!" % CombatSchema.ROLE_NAMES[1 - side_id], "x_icon"])


static func execute_prime_martyrdom_excess_damage_stop(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var dice_gain: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var pool_type: int = int(fx[Fx.POOL]) if int(fx[Fx.POOL]) > 0 else CardData.DicePoolType.DEFENSE
	side[S.MARTYRDOM_FX] = [dice_gain, pool_type, card_id]
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Martyrdom primed: First %s unit destroyed during Assess Damage grants +%d Defense die and discards all excess damage!" % [CombatSchema.ROLE_NAMES[side_id], dice_gain], "shield_icon"])


static func execute_force_opponent_assign_damage_one_at_a_time(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var opp_side: Array = CombatSchema.get_opponent_side(side, side_id)
	if opp_side.is_empty(): return

	opp_side[S.ASSIGN_DAMAGE_ONE_AT_A_TIME] = true
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Angelic Descent: %s must assign damage 1 at a time with no damage accumulation!" % CombatSchema.ROLE_NAMES[1 - side_id], "zap_icon"])


static func execute_gain_token_per_living_unit(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var count_opp: bool = (int(fx[Fx.TARGET]) == CardData.TargetType.OPPONENT)
	var multiplier: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var token_type: int = int(fx[Fx.POOL])
	var max_cap: int = int(fx[Fx.MAX_VALUE]) if fx.size() > Fx.MAX_VALUE else -1

	var count_side: Array = CombatSchema.get_opponent_side(side, side_id) if count_opp else side
	if count_side.is_empty(): return

	var living_count: int = CombatUnitOps.count_living_units(count_side)
	if living_count <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Scaling failed: Zero living units found.", "x_icon"])
		return

	var tokens_to_gain: int = living_count * multiplier
	if max_cap > 0 and tokens_to_gain > max_cap:
		tokens_to_gain = max_cap

	var verified_tok: int = CombatUnitOps.validate_token_type(token_type)
	var tok_idx: int = side_id * 2 + (0 if verified_tok == CardData.CombatTokenType.OFFENSE else 1)
	var before_tok: int = int(token_pools[tok_idx]) if (tok_idx >= 0 and tok_idx < token_pools.size()) else 0
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, verified_tok, tokens_to_gain, false, side[S.PARENT_STATE], true, on_event)

	if on_event.is_valid():
		var gained_tok: int = (int(token_pools[tok_idx]) - before_tok) if (tok_idx >= 0 and tok_idx < token_pools.size()) else 0
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var base_idx: int = side_id * 2
		var label: String = "Offence" if verified_tok == CardData.CombatTokenType.OFFENSE else "Defence"
		var side_desc: String = "enemy" if count_opp else "friendly"
		if gained_tok > 0:
			on_event.call("ability_triggered", [card_id, " Scaling: Found %d living %s unit(s). %s gained +%d %s token(s)!" % [living_count, side_desc, self_role, gained_tok, label], "token_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " Token gain suppressed: %s cannot gain %s token(s) this round." % [self_role, label], "x_icon"])
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


static func execute_spend_def_or_morale_to_remove_opp_offence(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return
	if CombatUnitOps.is_damage_immunity_active(side) or state[M.IGNORE_OFFENCE_DICE]:
		return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var opp_off: int = opp_side[S.OFFENCE]
	if opp_off <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Divine Blessing skipped: Opponent has 0 Offense dice.", "skip_icon"])
		return

	var pool_filter: int = int(fx[Fx.POOL]) if fx.size() > Fx.POOL else 0
	var max_spend: int = int(fx[Fx.VALUE]) if fx.size() > Fx.VALUE and int(fx[Fx.VALUE]) > 0 else 99
	var cap_total: int = mini(opp_off, max_spend)
	var avail_m: int = 0 if side[S.CANNOT_GAIN_OR_SPEND_MORALE] else int(side[S.MORALE])
	var avail_d: int = side[S.DEFENCE]

	var spend_m: int = 0
	var spend_d: int = 0
	if pool_filter == CardData.DicePoolType.MORALE:
		spend_m = mini(cap_total, avail_m)
	elif pool_filter == CardData.DicePoolType.DEFENSE:
		spend_d = mini(cap_total, avail_d)
	else:
		if int(state[M.ROUND_INDEX]) == 2:
			spend_d = mini(cap_total, avail_d)
			spend_m = mini(cap_total - spend_d, avail_m)
		else:
			spend_m = mini(cap_total, avail_m)
			spend_d = mini(cap_total - spend_m, avail_d)

	var total_spent: int = spend_m + spend_d
	if total_spent <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Divine Blessing skipped: No eligible Morale or Defense dice to spend.", "skip_icon"])
		return

	side[S.MORALE] -= spend_m
	side[S.DEFENCE] -= spend_d
	opp_side[S.OFFENCE] -= total_spent

	if on_event.is_valid():
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
		on_event.call("ability_triggered", [card_id, " Divine Blessing: %s spent %d Morale + %d Defense dice -> %s lost %d Offense dice!" % [self_role, spend_m, spend_d, opp_role, total_spent], "dice_icon"])
		on_event.call("dice_updated", [self_role, side[S.OFFENCE], side[S.DEFENCE], side[S.MORALE]])
		on_event.call("dice_updated", [opp_role, opp_side[S.OFFENCE], opp_side[S.DEFENCE], opp_side[S.MORALE]])
		CombatTelemetry.log_current_dice_pools(on_event, state[M.ATTACKER], state[M.DEFENDER], "Divine Blessing")


static func execute_ignore_all_offence_dice_this_round(_fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	state[M.IGNORE_OFFENCE_DICE] = true
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Divine Smiting: Offense dice will not be added to either player's offence value this round!", "shield_icon"])


static func execute_allow_assign_damage_to_routed_this_round(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	side[S.CAN_ASSIGN_DAMAGE_TO_ROUTED] = true
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " %s may assign damage to routed units during this round's Assess Damage Step!" % CombatSchema.ROLE_NAMES[side_id], "shield_icon"])


static func execute_steal_random_dice(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var steal_count: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var rng: RandomNumberGenerator = state[M.RNG]

	for _i in range(steal_count):
		var available_pools: Array[int] = []
		if opp_side[S.OFFENCE] > 0:
			available_pools.append(CardData.DicePoolType.OFFENSE)
		if opp_side[S.DEFENCE] > 0:
			available_pools.append(CardData.DicePoolType.DEFENSE)
		if opp_side[S.MORALE] > 0:
			available_pools.append(CardData.DicePoolType.MORALE)

		if available_pools.is_empty():
			if on_event.is_valid():
				on_event.call("ability_triggered", [card_id, " Steal skipped: %s has no dice remaining." % CombatSchema.ROLE_NAMES[opp_id], "skip_icon"])
			break

		var chosen_pool: int = available_pools[CombatSchema.rand_index(available_pools.size(), rng)]
		remove_dice_from_pool(opp_side, opp_id, 1, chosen_pool, card_id, side, on_event)
		add_dice_to_pool(side, side_id, 1, chosen_pool, card_id, side, on_event)


static func execute_gain_tokens_unless_opponent_spends_dice(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var token_amount: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var opp_spend_pool: int = int(fx[Fx.POOL])
	var opp_spend_cost: int = int(fx[Fx.MAX_SPEND]) if fx.size() > Fx.MAX_SPEND and int(fx[Fx.MAX_SPEND]) > 0 else 1
	var gain_token_type: int = CombatUnitOps.validate_token_type(int(fx[Fx.GAIN_TOKEN_TYPE]) if fx.size() > Fx.GAIN_TOKEN_TYPE else CardData.CombatTokenType.OFFENSE)

	var opp_stat: int = CombatSchema.STAT_BY_POOL.get(opp_spend_pool, -1)
	var token_suppressed: bool = CombatUnitOps.is_damage_immunity_active(side) \
		or (gain_token_type == CardData.CombatTokenType.OFFENSE and side[S.CANNOT_GAIN_OFF_TOKENS]) \
		or (gain_token_type == CardData.CombatTokenType.DEFENSE and side[S.CANNOT_GAIN_DEF_TOKENS])

	var can_spend: bool = (not token_suppressed) and opp_stat != -1 and opp_side[opp_stat] >= opp_spend_cost and not (opp_stat == Stat.MORALE and opp_side[S.CANNOT_GAIN_OR_SPEND_MORALE])
	var should_spend: bool = false

	if can_spend:
		var round_index: int = int(state[M.ROUND_INDEX])
		var card_db: Dictionary = state[M.CARD_DB]
		# Opponent knows their own played card + active side's revealed card
		var my_icons: Array = CombatUnitOps.get_live_card_icons(side, card_db, round_index)
		var opp_icons: Array = CombatUnitOps.get_live_card_icons(opp_side, card_db, round_index)
		var ign_off: bool = state[M.IGNORE_OFFENCE_DICE]
		var my_off: int = (0 if ign_off else int(side[S.OFFENCE])) + my_icons[IconSlot.OFFENCE] + int(token_pools[side_id * 2]) + side[S.EXTRA_ICONS][IconSlot.OFFENCE]
		var my_def: int = side[S.DEFENCE] + my_icons[IconSlot.DEFENCE] + int(token_pools[side_id * 2 + 1]) + side[S.EXTRA_ICONS][IconSlot.DEFENCE]
		var opp_off: int = (0 if ign_off else int(opp_side[S.OFFENCE])) + opp_icons[IconSlot.OFFENCE] + int(token_pools[opp_id * 2]) + opp_side[S.EXTRA_ICONS][IconSlot.OFFENCE]
		var opp_def: int = opp_side[S.DEFENCE] + opp_icons[IconSlot.DEFENCE] + int(token_pools[opp_id * 2 + 1]) + opp_side[S.EXTRA_ICONS][IconSlot.DEFENCE]

		if gain_token_type == CardData.CombatTokenType.OFFENSE:
			# Active side would gain Offense tokens -> increases damage to opponent
			var dmg_dont: int = maxi(0, my_off + token_amount - opp_def)
			var opp_def_after: int = opp_def - (opp_spend_cost if opp_stat == Stat.DEFENCE else 0)
			var dmg_spend: int = maxi(0, my_off - opp_def_after)
			var saved: int = dmg_dont - dmg_spend
			if saved > 0:
				var min_opp_hp: int = 999
				for u in opp_side[S.UNITS]:
					if u[U.HP] > 0 and u[U.HP] < min_opp_hp:
						min_opp_hp = int(u[U.HP])
				var prevents_kill: bool = (dmg_dont >= min_opp_hp and dmg_spend < min_opp_hp)
				if round_index == 2 or prevents_kill or (saved >= 2 and opp_side[opp_stat] >= 2):
					should_spend = true
		else:
			# Active side would gain Defense tokens -> reduces opponent's damage to active side
			var opp_off_after: int = opp_off - (opp_spend_cost if (opp_stat == Stat.OFFENCE and not ign_off) else 0)
			var opp_dmg_spend: int = maxi(0, opp_off_after - my_def)
			var opp_dmg_dont: int = maxi(0, opp_off - (my_def + token_amount))
			var preserved: int = opp_dmg_spend - opp_dmg_dont
			if preserved > 0:
				var min_my_hp: int = 999
				for u in side[S.UNITS]:
					if u[U.HP] > 0 and u[U.HP] < min_my_hp:
						min_my_hp = int(u[U.HP])
				var secures_kill: bool = (opp_dmg_spend >= min_my_hp and opp_dmg_dont < min_my_hp)
				if round_index == 2 or secures_kill or (preserved >= 2 and opp_side[opp_stat] >= 2):
					should_spend = true

	if should_spend:
		remove_dice_from_pool(opp_side, opp_id, opp_spend_cost, opp_spend_pool, card_id, side, on_event)
		if on_event.is_valid():
			var tok_label: String = "Offense" if gain_token_type == CardData.CombatTokenType.OFFENSE else "Defense"
			on_event.call("ability_triggered", [card_id, " %s spent %d %s die to deny %d %s tokens!" % [CombatSchema.ROLE_NAMES[opp_id], opp_spend_cost, CombatSchema.STAT_LABELS[opp_stat], token_amount, tok_label], "dice_icon"])
		return

	var tok_idx: int = side_id * 2 + (0 if gain_token_type == CardData.CombatTokenType.OFFENSE else 1)
	var before_tok: int = int(token_pools[tok_idx]) if (tok_idx >= 0 and tok_idx < token_pools.size()) else 0
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, gain_token_type, token_amount, false, state, true, on_event)
	if on_event.is_valid():
		var gained_tok: int = (int(token_pools[tok_idx]) - before_tok) if (tok_idx >= 0 and tok_idx < token_pools.size()) else 0
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var base_idx: int = side_id * 2
		var tok_label: String = "Offense" if gain_token_type == CardData.CombatTokenType.OFFENSE else "Defense"
		if gained_tok > 0:
			on_event.call("ability_triggered", [card_id, " %s declined spending a die -> %s gained +%d %s tokens." % [CombatSchema.ROLE_NAMES[opp_id], self_role, gained_tok, tok_label], "token_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " %s declined spending a die (%s token gain suppressed)." % [CombatSchema.ROLE_NAMES[opp_id], tok_label], "x_icon"])
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


static func execute_convert_opponent_largest_combat_dice_to_morale(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var max_convert: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 2
	var opp_o: int = opp_side[S.OFFENCE]
	var opp_d: int = opp_side[S.DEFENCE]

	if opp_o <= 0 and opp_d <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Conversion skipped: %s has no Offense or Defense dice." % CombatSchema.ROLE_NAMES[opp_id], "skip_icon"])
		return

	var src_pool: int
	if opp_o > opp_d:
		src_pool = CardData.DicePoolType.OFFENSE
	elif opp_d > opp_o:
		src_pool = CardData.DicePoolType.DEFENSE
	else:
		src_pool = CardData.DicePoolType.OFFENSE if CombatSchema.rand_index(2, state[M.RNG]) == 0 else CardData.DicePoolType.DEFENSE

	convert_dice_in_pool(opp_side, opp_id, max_convert, CardData.DicePoolType.MORALE, card_id, side, on_event, src_pool)


static func execute_retain_tokens_at_end_of_round(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var token_type: int = int(fx[Fx.POOL])
	if token_type == CardData.CombatTokenType.DEFENSE:
		side[S.RETAIN_DEF_TOKENS_CARD] = card_id
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " %s will retain all Defense tokens at the end of this execution round!" % CombatSchema.ROLE_NAMES[side_id], "shield_icon"])
	else:
		side[S.RETAIN_OFF_TOKENS_CARD] = card_id
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " %s will retain all Offense tokens at the end of this execution round!" % CombatSchema.ROLE_NAMES[side_id], "sword_icon"])


static func execute_rout_highest_tier_up_to_own_max_unrouted_tier(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var max_friendly_tier: int = -1
	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and not unit[U.ROUTED] and unit[U.TIER] > max_friendly_tier:
			max_friendly_tier = unit[U.TIER]

	if max_friendly_tier < 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Rout skipped: No unrouted friendly units on the battlefield.", "skip_icon"])
		return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var target_unit: Array = []
	var best_tier: int = -1

	for unit in opp_side[S.UNITS]:
		if unit[U.HP] > 0 and not unit[U.ROUTED] and unit[U.TIER] <= max_friendly_tier:
			if CombatUnitOps.is_unit_rout_protected(opp_side, unit):
				continue
			if unit[U.TIER] > best_tier:
				best_tier = unit[U.TIER]
				target_unit = unit

	if target_unit.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Rout skipped: No routable enemy units of CL <= %d." % max_friendly_tier, "skip_icon"])
		return

	target_unit[U.ROUTED] = true
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Elimination Volley (max CL %d): Routed enemy %s (CL %d)!" % [max_friendly_tier, target_unit[U.NAME], target_unit[U.TIER]], "routed_icon"])
		on_event.call("unit_routed", [CombatSchema.ROLE_NAMES[opp_id], target_unit[U.NAME], 0])
		CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
	check_spend_dice_to_destroy_routed(opp_side, opp_id, target_unit, state, on_event)


static func execute_prime_no_damage_taken_rout_opponent(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	side[S.NO_DMG_ROUT_CARD] = card_id
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Primed: If %s suffers 0 damage this round, opponent's highest-tier unit will be routed!" % CombatSchema.ROLE_NAMES[side_id], "zap_icon"])


static func execute_spend_any_dice_to_destroy_specific_tier(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var dice_cost: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 2
	var target_tier: int = int(fx[Fx.SPECIFIC_UNIT_TIER]) if fx.size() > Fx.SPECIFIC_UNIT_TIER else 0
	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]

	var spendable_dice: int = get_spendable_dice_count(side)
	if spendable_dice < dice_cost:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Destroy skipped: Need %d spendable dice (have %d)." % [dice_cost, spendable_dice], "skip_icon"])
		return

	# Pick a destroyable enemy unit of target_tier (prioritizing unrouted first, then highest materiel value)
	var target_unit: Array = []
	for unit in opp_side[S.UNITS]:
		if unit[U.HP] <= 0 or unit[U.TIER] != target_tier:
			continue
		if CombatUnitOps.is_unit_ability_destroy_protected(opp_side, unit):
			continue
		if target_unit.is_empty():
			target_unit = unit
		elif not unit[U.ROUTED] and target_unit[U.ROUTED]:
			target_unit = unit
		elif unit[U.ROUTED] == target_unit[U.ROUTED] and unit[U.MATERIEL_COST] > target_unit[U.MATERIEL_COST]:
			target_unit = unit

	if target_unit.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Destroy skipped: Opponent has no destroyable CL %d units." % target_tier, "skip_icon"])
		return

	# Spend dice smartly: on Round 3 preserve Morale for tiebreak; if NO_DMG_ROUT_CARD is armed, preserve Defense dice
	var round_index: int = int(state[M.ROUND_INDEX])
	var morale_blocked: bool = side[S.CANNOT_GAIN_OR_SPEND_MORALE]
	var keep_def: bool = (side[S.NO_DMG_ROUT_CARD] != 0)
	for _s in range(dice_cost):
		if round_index < 2 and not morale_blocked and side[S.MORALE] > 0:
			remove_dice_from_pool(side, side_id, 1, CardData.DicePoolType.MORALE, card_id, side, on_event)
		elif keep_def and side[S.OFFENCE] > 0:
			remove_dice_from_pool(side, side_id, 1, CardData.DicePoolType.OFFENSE, card_id, side, on_event)
		elif side[S.OFFENCE] > 0 and round_index == 2:
			remove_dice_from_pool(side, side_id, 1, CardData.DicePoolType.OFFENSE, card_id, side, on_event)
		elif side[S.DEFENCE] > 0 and not keep_def:
			remove_dice_from_pool(side, side_id, 1, CardData.DicePoolType.DEFENSE, card_id, side, on_event)
		elif side[S.OFFENCE] > 0:
			remove_dice_from_pool(side, side_id, 1, CardData.DicePoolType.OFFENSE, card_id, side, on_event)
		elif side[S.DEFENCE] > 0:
			remove_dice_from_pool(side, side_id, 1, CardData.DicePoolType.DEFENSE, card_id, side, on_event)
		elif not morale_blocked and side[S.MORALE] > 0:
			remove_dice_from_pool(side, side_id, 1, CardData.DicePoolType.MORALE, card_id, side, on_event)

	var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
	CombatUnitOps.destroy_unit(target_unit, opp_role, on_event)
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Spent %d dice to destroy enemy CL %d unit: %s!" % [dice_cost, target_tier, target_unit[U.NAME]], "skull_icon"])
		CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
	check_on_unit_destroyed_triggers(opp_side, target_unit, state, on_event)


static func execute_prevent_opponent_gaining_offense_tokens_this_round(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var opp_side: Array = CombatSchema.get_opponent_side(side, side_id)
	if opp_side.is_empty(): return

	opp_side[S.CANNOT_GAIN_OFF_TOKENS] = true
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Suppression active: %s cannot gain Offence tokens this round." % CombatSchema.ROLE_NAMES[1 - side_id], "x_icon"])


static func execute_spend_specific_dice_to_spawn_reinforcement(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	if side[S.CANNOT_RALLY_OR_REINFORCE]:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Reinforcement token blocked: Cannot place reinforcement tokens this round.", "x_icon"])
		return

	var dice_cost: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var pool_type: int = int(fx[Fx.POOL])
	var stat_idx: int = CombatSchema.STAT_BY_POOL.get(pool_type, -1)
	if stat_idx == -1 or side[stat_idx] < dice_cost or (stat_idx == Stat.MORALE and side[S.CANNOT_GAIN_OR_SPEND_MORALE]):
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Spend-to-reinforce skipped: Insufficient required dice.", "skip_icon"])
		return

	remove_dice_from_pool(side, side_id, dice_cost, pool_type, card_id, side, on_event)
	execute_spawn_reinforcement_token([CardData.EffectType.SPAWN_REINFORCEMENT_TOKEN, 0, 1], token_pools, side, side_id, card_id, units_valid, on_event)


static func execute_prevent_opponent_gain_or_spend_morale_for_combat(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var opp_side: Array = CombatSchema.get_opponent_side(side, side_id)
	if opp_side.is_empty(): return

	opp_side[S.CANNOT_GAIN_OR_SPEND_MORALE] = true
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Crucible of Malediction: %s cannot gain or spend Morale dice for the rest of this combat!" % CombatSchema.ROLE_NAMES[1 - side_id], "crystal_ball_icon"])


static func execute_block_opponent_next_card_ability_block(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var opp_side: Array = CombatSchema.get_opponent_side(side, side_id)
	if opp_side.is_empty(): return

	var block_unit_block: bool = (int(fx[Fx.VALUE]) == 1)
	if block_unit_block:
		opp_side[S.BLOCK_NEXT_CARD_UNIT] = true
	else:
		opp_side[S.BLOCK_NEXT_CARD_GENERAL] = true

	if on_event.is_valid():
		var block_label: String = "Unit" if block_unit_block else "General"
		on_event.call("ability_triggered", [card_id, " Suppression primed: %s cannot resolve %s abilities on their next revealed combat card!" % [CombatSchema.ROLE_NAMES[1 - side_id], block_label], "x_icon"])


static func execute_spend_tokens_to_spawn_reinforcement(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	if side[S.CANNOT_RALLY_OR_REINFORCE]:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Reinforcement token blocked: Cannot place reinforcement tokens this round.", "x_icon"])
		return

	var token_cost: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 2
	var token_type: int = CombatUnitOps.validate_token_type(int(fx[Fx.POOL]))
	var token_idx: int = CombatUnitOps.get_token_index(side_id, token_type, false)
	if token_pools[token_idx] < token_cost:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Spend-to-reinforce skipped: Insufficient combat tokens.", "skip_icon"])
		return

	token_pools[token_idx] -= token_cost
	if on_event.is_valid():
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var base_idx: int = side_id * 2
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])

	execute_spawn_reinforcement_token([CardData.EffectType.SPAWN_REINFORCEMENT_TOKEN, 0, 1], token_pools, side, side_id, card_id, units_valid, on_event)


static func execute_spend_tokens_to_convert_all_dice(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var token_cost: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 2
	var token_type: int = CombatUnitOps.validate_token_type(int(fx[Fx.POOL]))
	var from_pool: int = int(fx[Fx.MAX_SPEND]) if fx.size() > Fx.MAX_SPEND else CardData.DicePoolType.MORALE
	var to_pool: int = int(fx[Fx.GAIN_DICE_TYPE]) if fx.size() > Fx.GAIN_DICE_TYPE else CardData.DicePoolType.OFFENSE

	var from_stat: int = CombatSchema.STAT_BY_POOL.get(from_pool, -1)
	if from_stat == -1 or side[from_stat] <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Token-to-convert skipped: No source dice to convert.", "skip_icon"])
		return

	var token_idx: int = CombatUnitOps.get_token_index(side_id, token_type, false)
	if token_pools[token_idx] < token_cost:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Token-to-convert skipped: Insufficient combat tokens.", "skip_icon"])
		return

	token_pools[token_idx] -= token_cost
	if on_event.is_valid():
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var base_idx: int = side_id * 2
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])

	convert_dice_in_pool(side, side_id, 99, to_pool, card_id, side, on_event, from_pool)


static func execute_lose_dice_morale_first(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var is_opp: bool = (int(fx[Fx.TARGET]) == CardData.TargetType.OPPONENT)
	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id
	var loss_count: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1

	var morale_loss: int = mini(loss_count, target_side[S.MORALE])
	if morale_loss > 0:
		remove_dice_from_pool(target_side, target_id, morale_loss, CardData.DicePoolType.MORALE, card_id, side, on_event)

	var rem_loss: int = loss_count - morale_loss
	if rem_loss > 0:
		remove_dice_from_pool(target_side, target_id, rem_loss, CardData.DicePoolType.RANDOM, card_id, side, on_event)


static func execute_reroll_preferred_pool_to_remove_opp_die(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var opp_loss_count: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var fallback_and_opp_pool: int = int(fx[Fx.POOL])
	var preferred_pool: int = int(fx[Fx.MAX_SPEND]) if fx.size() > Fx.MAX_SPEND and int(fx[Fx.MAX_SPEND]) > 0 else CardData.DicePoolType.MORALE

	var pref_stat: int = CombatSchema.STAT_BY_POOL.get(preferred_pool, -1)
	var fall_stat: int = CombatSchema.STAT_BY_POOL.get(fallback_and_opp_pool, -1)

	var chosen_reroll_pool: int = 0
	if pref_stat != -1 and side[pref_stat] > 0:
		# User ruling: always reroll preferred pool (Morale) even if opponent has 0 target dice
		chosen_reroll_pool = preferred_pool
	elif fall_stat != -1 and side[fall_stat] > 0 and opp_side[fall_stat] > 0:
		# Only reroll own Offense/Defense die when opponent actually has a target die to strip
		chosen_reroll_pool = fallback_and_opp_pool

	if chosen_reroll_pool == 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Reroll-to-strip skipped: No eligible dice to reroll.", "skip_icon"])
		return

	reroll_dice_in_pool(side, side_id, 1, chosen_reroll_pool, card_id, on_event)
	remove_dice_from_pool(opp_side, opp_id, opp_loss_count, fallback_and_opp_pool, card_id, side, on_event)


static func execute_increase_units_health_for_combat(fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var delta: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	side[S.COMBAT_BONUS_HP] += delta

	for unit in side[S.UNITS]:
		if unit[U.HP] > 0:
			unit[U.MAX_HP] += delta
			unit[U.HP] += delta

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Truesilver Armour: %s units' health value increased by +%d for the rest of this combat!" % [side[S.NAME], delta], "shield_icon"])


static func execute_prime_any_damage_destroys_opponent_units(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var opp_side: Array = CombatSchema.get_opponent_side(side, side_id)
	if opp_side.is_empty(): return

	opp_side[S.ANY_DAMAGE_DESTROYS] = true
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Deep Strike: Any damage suffered by %s's units this round is immediately lethal!" % CombatSchema.ROLE_NAMES[1 - side_id], "skull_icon"])


static func execute_prime_rescue_destroyed_units_this_round(_fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	side[S.RESCUE_DESTROYED_THIS_ROUND] = true
	# Retroactively rescue any Gate-1 casualties from earlier this round without mutating shared dead-unit arrays
	var prev_mat: int = int(side[S.ROUND_DESTROYED_MATERIEL])
	if prev_mat > 0:
		side[S.MATERIEL_REFUNDED] = int(side[S.MATERIEL_REFUNDED]) + prev_mat
		side[S.ROUND_DESTROYED_MATERIEL] = 0
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Renewal of Death: Units destroyed this round will be rescued to a friendly city world (0 materiel lost).", "saved_from_destruction_icon"])


## Spawns free plastic Tier 0 unit(s) matching the active theater (not reinforcement tokens, so not blocked by CANNOT_RALLY_OR_REINFORCE).
static func execute_spawn_free_tier_0_unit(fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var is_ground: bool = state[M.IS_GROUND]
	var faction: int = side[S.FACTION_ID]
	var spawn_count: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1

	var target_unit_cfg: Dictionary = FactionRegistry.get_tier_0_blueprint(faction, not is_ground)
	if not target_unit_cfg.is_empty():
		for _i in range(spawn_count):
			CombatUnitOps.spawn_unit_from_blueprint(side, target_unit_cfg, false)
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Free Unit Deployed: Placed %d unrouted %s unit(s)." % [spawn_count, target_unit_cfg["unit_name"]], "guard_icon"])
			CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")


## Gain tokens unless opponent allows active player to choose and discard 1 of opponent's faceup combat cards (e.g. Eldar Psychic Lance).
static func execute_gain_tokens_unless_opponent_discards_faceup(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var token_amount: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 4
	var token_type: int = CombatUnitOps.validate_token_type(int(fx[Fx.POOL]))
	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var round_index: int = int(state[M.ROUND_INDEX])
	var card_db: Dictionary = state[M.CARD_DB]
	var ignored_slot: int = round_index if side_id == Side.ATTACKER else -1

	var best_slot: int = CombatUnitOps.find_faceup_card_with_most_icons(opp_side, card_db, ignored_slot, state[M.RNG])
	var token_suppressed: bool = CombatUnitOps.is_damage_immunity_active(side) or (token_type == CardData.CombatTokenType.OFFENSE and side[S.CANNOT_GAIN_OFF_TOKENS]) or (token_type == CardData.CombatTokenType.DEFENSE and side[S.CANNOT_GAIN_DEF_TOKENS])

	# Opponent only allows active player to discard their best faceup card if it is weak enough relative to eating token_amount tokens
	var opp_allows_discard: bool = false
	if best_slot != -1 and not token_suppressed:
		var best_cid: int = int(opp_side[S.PLAY_AREA][best_slot])
		var entry = card_db.get(best_cid, [0, 0, 0])
		var best_icons: int = int(entry[CardField.OFFENCE]) + int(entry[CardField.DEFENCE]) + int(entry[CardField.MORALE])
		var max_sacrificable: int = 2 if round_index == 2 else 1
		if best_icons <= max_sacrificable:
			opp_allows_discard = true

	if opp_allows_discard:
		var discarded_id: int = CombatUnitOps.discard_and_recycle_faceup_card(opp_side, best_slot, state[M.RNG])
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " %s allowed faceup card (#%d) to be discarded to deny +%d tokens!" % [CombatSchema.ROLE_NAMES[opp_id], discarded_id, token_amount], "discard_icon"])
			on_event.call("opponent_card_discarded", [CombatSchema.ROLE_NAMES[opp_id], discarded_id])
	else:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, token_type, token_amount, false, state, true, on_event)
		if on_event.is_valid():
			var label: String = "Offense" if token_type == CardData.CombatTokenType.OFFENSE else "Defense"
			var base_idx: int = side_id * 2
			on_event.call("ability_triggered", [card_id, " %s gained +%d %s tokens!" % [CombatSchema.ROLE_NAMES[side_id], token_amount, label], "token_icon"])
			on_event.call("tokens_updated", [CombatSchema.ROLE_NAMES[side_id], token_pools[base_idx], token_pools[base_idx + 1]])


## Rerolls a specific split across two dice pools in a single batch (e.g. IG Ogryn Shock Troops / Bullgryn Bulwark).
## fx[Fx.POOL] = primary pool, fx[Fx.VALUE] = primary count, fx[Fx.GAIN_DICE_TYPE] = secondary pool, fx[Fx.MAX_VALUE] = secondary count.
static func execute_reroll_split_two_pools(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var is_opp: bool = (fx[Fx.TARGET] != 0)
	var target_side: Array = CombatSchema.get_opponent_side(side, side_id) if is_opp else side
	if target_side.is_empty(): return
	var target_id: int = (1 - side_id) if is_opp else side_id

	var p1: int = int(fx[Fx.POOL])
	var p2: int = int(fx[Fx.GAIN_DICE_TYPE]) if fx.size() > Fx.GAIN_DICE_TYPE else 0
	var req1: int = maxi(0, int(fx[Fx.VALUE]))
	var req2: int = maxi(0, int(fx[Fx.MAX_VALUE])) if fx.size() > Fx.MAX_VALUE else 0
	var s1: int = CombatSchema.STAT_BY_POOL.get(p1, -1)
	var s2: int = CombatSchema.STAT_BY_POOL.get(p2, -1)
	if s1 == -1 or s2 == -1:
		return

	var rem1: int = mini(req1, target_side[s1])
	var rem2: int = mini(req2, target_side[s2])
	var total_reroll: int = rem1 + rem2
	if total_reroll <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Reroll skipped: No matching dice available to reroll.", "skip_icon"])
		return

	target_side[s1] -= rem1
	target_side[s2] -= rem2

	var removed_o: int = (rem1 if s1 == Stat.OFFENCE else 0) + (rem2 if s2 == Stat.OFFENCE else 0)
	var removed_d: int = (rem1 if s1 == Stat.DEFENCE else 0) + (rem2 if s2 == Stat.DEFENCE else 0)
	var removed_m: int = (rem1 if s1 == Stat.MORALE else 0) + (rem2 if s2 == Stat.MORALE else 0)

	var rng: RandomNumberGenerator = CombatSchema.get_rng(target_side)
	var added_o: int = 0
	var added_d: int = 0
	var added_m: int = 0
	for _i in range(total_reroll):
		match CombatSchema.roll_custom_die_index(rng):
			0: added_o += 1
			1: added_d += 1
			2: added_m += 1

	target_side[S.OFFENCE] += added_o
	target_side[S.DEFENCE] += added_d
	target_side[S.MORALE] += added_m

	if on_event.is_valid():
		var target_role: String = CombatSchema.ROLE_NAMES[target_id]
		var pool_label: String
		if rem1 > 0 and rem2 > 0:
			pool_label = "%s/%s" % [CombatSchema.POOL_LABELS.get(p1, ""), CombatSchema.POOL_LABELS.get(p2, "")]
		elif rem1 > 0:
			pool_label = CombatSchema.POOL_LABELS.get(p1, "")
		else:
			pool_label = CombatSchema.POOL_LABELS.get(p2, "")
		on_event.call("batch_dice_roll", [
			card_id,
			target_role,
			false,
			total_reroll,
			pool_label,
			removed_o, removed_d, removed_m,
			added_o, added_d, added_m
		])
		on_event.call("dice_updated", [target_role, target_side[S.OFFENCE], target_side[S.DEFENCE], target_side[S.MORALE]])


## Spends up to max_spend spendable dice from any pool to gain value tokens per die (e.g. Tau Mont'ka Unit).
static func execute_spend_any_dice_for_tokens(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var per_die: int = maxi(1, int(fx[Fx.VALUE]))
	var want_spend: int = int(fx[Fx.MAX_SPEND]) if fx.size() > Fx.MAX_SPEND and int(fx[Fx.MAX_SPEND]) > 0 else 1
	var tok_type: int = CombatUnitOps.validate_token_type(int(fx[Fx.GAIN_TOKEN_TYPE]))

	if CombatUnitOps.is_damage_immunity_active(side):
		return
	if (tok_type == CardData.CombatTokenType.OFFENSE and side[S.CANNOT_GAIN_OFF_TOKENS]) or (tok_type == CardData.CombatTokenType.DEFENSE and side[S.CANNOT_GAIN_DEF_TOKENS]):
		return

	var spendable: int = get_spendable_dice_count(side)
	var actual_spend: int = mini(want_spend, spendable)
	if actual_spend <= 0:
		return

	var round_index: int = int(state[M.ROUND_INDEX])
	var morale_blocked: bool = side[S.CANNOT_GAIN_OR_SPEND_MORALE]
	var spent_o: int = 0
	var spent_d: int = 0
	var spent_m: int = 0

	for _i in range(actual_spend):
		if tok_type == CardData.CombatTokenType.OFFENSE:
			if round_index < 2 and not morale_blocked and side[S.MORALE] > 0:
				side[S.MORALE] -= 1
				spent_m += 1
			elif side[S.DEFENCE] > 0:
				side[S.DEFENCE] -= 1
				spent_d += 1
			elif not morale_blocked and side[S.MORALE] > 0:
				side[S.MORALE] -= 1
				spent_m += 1
			elif side[S.OFFENCE] > 0:
				side[S.OFFENCE] -= 1
				spent_o += 1
		else:
			if round_index < 2 and not morale_blocked and side[S.MORALE] > 0:
				side[S.MORALE] -= 1
				spent_m += 1
			elif side[S.OFFENCE] > 0:
				side[S.OFFENCE] -= 1
				spent_o += 1
			elif not morale_blocked and side[S.MORALE] > 0:
				side[S.MORALE] -= 1
				spent_m += 1
			elif side[S.DEFENCE] > 0:
				side[S.DEFENCE] -= 1
				spent_d += 1

	var total_spent: int = spent_o + spent_d + spent_m
	if total_spent <= 0:
		return

	var tokens_gained: int = total_spent * per_die
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, tok_type, tokens_gained, false, state, true, on_event)

	if on_event.is_valid():
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var tok_label: String = "Offense" if tok_type == CardData.CombatTokenType.OFFENSE else "Defense"
		on_event.call("dice_lost", [card_id, self_role, spent_o, spent_d, spent_m])
		on_event.call("dice_updated", [self_role, side[S.OFFENCE], side[S.DEFENCE], side[S.MORALE]])
		on_event.call("ability_triggered", [card_id, " Spent %d dice to gain +%d %s Token(s)!" % [total_spent, tokens_gained, tok_label], "token_icon"])
		var base_idx: int = side_id * 2
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


## Primes round-scoped effect: friendly units destroyed during Assess Damage Step retreat instead.
## fx[Fx.VALUE] <= 0 -> unlimited (-1, Tau Fire and Movement); > 0 -> remaining count (1, Dark Eldar Raider Tactics).
static func execute_prime_retreat_on_damage_destroy(fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var count: int = int(fx[Fx.VALUE]) if fx.size() > Fx.VALUE and int(fx[Fx.VALUE]) > 0 else -1
	if side[S.RETREAT_DESTROYED_IN_DAMAGE_STEP] != -1:
		if count == -1:
			side[S.RETREAT_DESTROYED_IN_DAMAGE_STEP] = -1
		else:
			side[S.RETREAT_DESTROYED_IN_DAMAGE_STEP] += count
	if on_event.is_valid():
		var desc: String = "Friendly units" if count == -1 else ("The first %d friendly unit(s)" % count)
		on_event.call("ability_triggered", [card_id, " %s destroyed during the Assess Damage Step will retreat instead!" % desc, "retreat_icon"])


## Steals fx[Fx.VALUE] dice of specific pool fx[Fx.POOL] from opponent and gains the same pool (e.g. AdMech Transcendent Cogitation).
static func execute_steal_specific_dice(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var steal_count: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 1
	var pool_type: int = int(fx[Fx.POOL])
	var stat_idx: int = CombatSchema.STAT_BY_POOL.get(pool_type, -1)
	if stat_idx == -1:
		return

	var actual: int = mini(steal_count, opp_side[stat_idx])
	if actual <= 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Steal skipped: %s has 0 %s dice." % [CombatSchema.ROLE_NAMES[opp_id], CombatSchema.STAT_LABELS[stat_idx]], "skip_icon"])
		return

	remove_dice_from_pool(opp_side, opp_id, actual, pool_type, card_id, side, on_event)
	add_dice_to_pool(side, side_id, actual, pool_type, card_id, side, on_event)


## Forces opponent to EITHER rout 1 unit OR spend 1 die of choice (e.g. Inquisition Shadow Assignment).
## Unlike "rout unless he spends", if opponent has 0 routable units they MUST still spend a die if able.
static func execute_rout_or_spend_either_choice(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var cost: int = maxi(1, int(fx[Fx.VALUE]))
	var pool_type: int = int(fx[Fx.POOL])

	if pool_type == 0:
		var eligible_pools: Array[int] = []
		for p in [1, 2, 3]:
			if p == 3 and opp_side[S.CANNOT_GAIN_OR_SPEND_MORALE]:
				continue
			if opp_side[CombatSchema.STAT_BY_POOL[p]] >= cost:
				eligible_pools.append(p)
		if not eligible_pools.is_empty():
			pool_type = eligible_pools[CombatSchema.rand_index(eligible_pools.size(), state[M.RNG])]
		else:
			pool_type = 1

	var target_stat: int = CombatSchema.STAT_BY_POOL.get(pool_type, -1)
	if target_stat == -1:
		return

	var can_pay: bool = opp_side[target_stat] >= cost and not (target_stat == Stat.MORALE and opp_side[S.CANNOT_GAIN_OR_SPEND_MORALE])
	if can_pay:
		# Opponent pays die even if they have 0 routable units (mandatory either/or choice)
		opp_side[target_stat] -= cost
		if on_event.is_valid():
			var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
			on_event.call("ability_triggered", [card_id, " %s paid %d %s die to satisfy forced choice!" % [opp_role, cost, CombatSchema.STAT_LABELS[target_stat]], "dice_icon"])
			on_event.call("dice_updated", [opp_role, opp_side[S.OFFENCE], opp_side[S.DEFENCE], opp_side[S.MORALE]])
			CombatTelemetry.log_current_dice_pools(on_event, state[M.ATTACKER], state[M.DEFENDER], "Tax Paid")
		return

	var target_unit: Array = CombatUnitOps.find_lowest_tier_routable_unit(opp_side)
	if not target_unit.is_empty():
		target_unit[U.ROUTED] = true
		if on_event.is_valid():
			var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
			on_event.call("ability_triggered", [card_id, " %s had no spendable dice! Forced to rout %s." % [opp_role, target_unit[U.NAME]], "routed_icon"])
			on_event.call("unit_routed", [opp_role, target_unit[U.NAME], 0])
			CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
		check_spend_dice_to_destroy_routed(opp_side, opp_id, target_unit, state, on_event)
	elif on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Shadow Assignment skipped: %s has neither spendable dice nor routable units." % CombatSchema.ROLE_NAMES[opp_id], "skip_icon"])


## Grants fx[Fx.VALUE] Offense AND fx[Fx.VALUE] Defense tokens atomically (e.g. AdMech Tech-Priest Engineer).
static func execute_gain_off_and_def_tokens(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var amt: int = maxi(1, int(fx[Fx.VALUE]))
	var base_idx: int = side_id * 2
	var before_o: int = token_pools[base_idx]
	var before_d: int = token_pools[base_idx + 1]

	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, amt, false, state, true, on_event)
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, amt, false, state, true, on_event)

	if on_event.is_valid():
		var gain_o: int = token_pools[base_idx] - before_o
		var gain_d: int = token_pools[base_idx + 1] - before_d
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		if gain_o > 0 or gain_d > 0:
			on_event.call("ability_triggered", [card_id, " %s gained +%d Offense and +%d Defense token(s)!" % [self_role, gain_o, gain_d], "token_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " Token gains suppressed for %s this round." % self_role, "x_icon"])
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


## Spends fx[Fx.VALUE] spendable dice to rally 1 friendly unit (e.g. Dark Eldar Prey on the Weak).
static func execute_spend_any_die_to_rally(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return
	if side[S.CANNOT_RALLY_OR_REINFORCE] or not CombatUnitOps.has_any_routed_units(side):
		return

	var cost: int = maxi(1, int(fx[Fx.VALUE]))
	if get_spendable_dice_count(side) < cost:
		return

	var round_index: int = int(state[M.ROUND_INDEX])
	spend_any_dice(side, side_id, cost, card_id, side, on_event, round_index < 2)
	execute_rally([CardData.EffectType.RALLY, 0, 1], token_pools, side, side_id, card_id, units_valid, on_event)


## Primes GSC Beauty of the Patriarch repeatable start-of-damage-step Defense-per-Morale passive (works across Armoured Advance passes).
static func execute_prime_start_of_damage_step_def_per_morale(_fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	side[S.START_OF_DAMAGE_STEP_DEF_PER_MORALE_CARD] = card_id
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Beauty of the Patriarch armed: Gain 1 Defense token per Morale die at the start of every Assess Damage step this round!", "shield_icon"])


## Primes Votann Return to Ancestors combat-persistent materiel refund (cost - 1 per destroyed real unit).
static func execute_prime_materiel_refund_minus_one(_fx: Array, _token_pools: Array, side: Array, _side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	side[S.MATERIEL_REFUND_MINUS_ONE] = true
	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Return to Ancestors active: Destroyed friendly units refund (materiel cost - 1) for this combat!", "saved_from_destruction_icon"])


## Rerolling ALL dice from two distinct pools at once (e.g. TS Chaotic Future second selective reroll).
static func execute_reroll_all_two_pools(fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var is_opp: bool = (int(fx[Fx.TARGET]) != 0)
	var target_side: Array = (state[1 - side_id] as Array) if is_opp else side
	var target_id: int = (1 - side_id) if is_opp else side_id
	var s1: int = CombatSchema.STAT_BY_POOL.get(int(fx[Fx.POOL]), -1)
	var s2: int = CombatSchema.STAT_BY_POOL.get(int(fx[Fx.GAIN_DICE_TYPE]), -1)
	if s1 == -1 or s2 == -1 or s1 == s2:
		return

	var c1: int = int(target_side[s1])
	var c2: int = int(target_side[s2])
	var total: int = c1 + c2
	if total <= 0:
		return

	target_side[s1] = 0
	target_side[s2] = 0
	var rng: RandomNumberGenerator = CombatSchema.get_rng(side)
	var add_o: int = 0
	var add_d: int = 0
	var add_m: int = 0
	for _i in range(total):
		match CombatSchema.roll_custom_die_index(rng):
			0: add_o += 1
			1: add_d += 1
			2: add_m += 1
	target_side[S.OFFENCE] += add_o
	target_side[S.DEFENCE] += add_d
	target_side[S.MORALE] += add_m

	if on_event.is_valid():
		var t_role: String = CombatSchema.ROLE_NAMES[target_id]
		on_event.call("ability_triggered", [card_id, " Rerolled all %s & %s (%d dice) -> +%d⚔️ +%d🛡️ +%d🎖️!" % [CombatSchema.STAT_LABELS[s1], CombatSchema.STAT_LABELS[s2], total, add_o, add_d, add_m], "reroll_icon"])
		on_event.call("dice_updated", [t_role, target_side[S.OFFENCE], target_side[S.DEFENCE], target_side[S.MORALE]])
		CombatTelemetry.log_current_dice_pools(on_event, state[M.ATTACKER], state[M.DEFENDER], "Reroll")


## GSC Undivided Devotion atomic 2-Morale spend -> +2 (Offense) and +2 (Defense).
static func execute_undivided_devotion_spend_two(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return
	if side[S.CANNOT_GAIN_OR_SPEND_MORALE] or side[S.MORALE] < 2 or CombatUnitOps.is_damage_immunity_active(side):
		return

	side[S.MORALE] -= 2
	var base_idx: int = side_id * 2
	var before_o: int = int(token_pools[base_idx])
	var before_d: int = int(token_pools[base_idx + 1])
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, 2, false, state, true, on_event)
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, 2, false, state, true, on_event)

	if on_event.is_valid():
		var gain_o: int = int(token_pools[base_idx]) - before_o
		var gain_d: int = int(token_pools[base_idx + 1]) - before_d
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		on_event.call("ability_triggered", [card_id, " Undivided Devotion: Spent 2 Morale dice -> gained +%d Offense and +%d Defense tokens!" % [gain_o, gain_d], "token_icon"])
		on_event.call("dice_updated", [self_role, side[S.OFFENCE], side[S.DEFENCE], side[S.MORALE]])
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


## GSC Cult Ambush General: Spend 1 [Morale] to place 1 free reinforcement token unless opponent spends 1 [Morale].
static func execute_spend_morale_to_reinforce_unless_opp_spends(_fx: Array, _token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return
	if side[S.CANNOT_RALLY_OR_REINFORCE] or side[S.CANNOT_GAIN_OR_SPEND_MORALE] or side[S.MORALE] < 1:
		return

	side[S.MORALE] -= 1
	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var self_role: String = CombatSchema.ROLE_NAMES[side_id]
	var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]

	if on_event.is_valid():
		on_event.call("dice_updated", [self_role, side[S.OFFENCE], side[S.DEFENCE], side[S.MORALE]])

	if opp_side[S.MORALE] >= 1 and not opp_side[S.CANNOT_GAIN_OR_SPEND_MORALE]:
		opp_side[S.MORALE] -= 1
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Cult Ambush: %s spent 1 Morale die; %s spent 1 Morale die to block the reinforcement token!" % [self_role, opp_role], "dice_icon"])
			on_event.call("dice_updated", [opp_role, opp_side[S.OFFENCE], opp_side[S.DEFENCE], opp_side[S.MORALE]])
		return

	var bp: Dictionary = FactionRegistry.get_tier_0_blueprint(side[S.FACTION_ID], not state[M.IS_GROUND])
	if not bp.is_empty():
		CombatUnitOps.spawn_unit_from_blueprint(side, bp, true)
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Cult Ambush: %s spent 1 Morale die -> placed 1 free %s reinforcement token!" % [self_role, bp["unit_name"]], "guard_icon"])
			CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")


## Votann Swift Approach (16013): Smart opponent Morale-spend tax.
## pool == OFFENSE/DEFENSE -> General (+3 Off or +3 Def unless opp spends 1 [Morale]);
## pool == 0 -> Unit (+2 Off AND +2 Def unless opp spends 1 [Morale]).
static func execute_swift_approach_ability(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var pool_mode: int = int(fx[Fx.POOL])
	var amt: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else (2 if pool_mode <= 0 else 3)
	var off_gain_req: int = amt if (pool_mode <= 0 or pool_mode == CardData.CombatTokenType.OFFENSE) else 0
	var def_gain_req: int = amt if (pool_mode <= 0 or pool_mode == CardData.CombatTokenType.DEFENSE) else 0
	if side[S.CANNOT_GAIN_OFF_TOKENS]:
		off_gain_req = 0
	if side[S.CANNOT_GAIN_DEF_TOKENS]:
		def_gain_req = 0

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var should_spend: bool = false
	var opp_can_spend: bool = opp_side[S.MORALE] >= 1 and not opp_side[S.CANNOT_GAIN_OR_SPEND_MORALE]
	var tokens_useless: bool = CombatUnitOps.is_damage_immunity_active(side) or (off_gain_req == 0 and def_gain_req == 0)

	if opp_can_spend and not tokens_useless:
		var round_index: int = int(state[M.ROUND_INDEX])
		var card_db: Dictionary = state[M.CARD_DB]
		var my_icons: Array = CombatUnitOps.get_live_card_icons(side, card_db, round_index)
		var opp_icons: Array = CombatUnitOps.get_live_card_icons(opp_side, card_db, round_index)
		var ign_off: bool = bool(state[M.IGNORE_OFFENCE_DICE])
		var my_off: int = (0 if ign_off else int(side[S.OFFENCE])) + int(my_icons[IconSlot.OFFENCE]) + int(token_pools[side_id * 2]) + int(side[S.EXTRA_ICONS][IconSlot.OFFENCE])
		var my_def: int = int(side[S.DEFENCE]) + int(my_icons[IconSlot.DEFENCE]) + int(token_pools[side_id * 2 + 1]) + int(side[S.EXTRA_ICONS][IconSlot.DEFENCE])
		var opp_off: int = (0 if ign_off else int(opp_side[S.OFFENCE])) + int(opp_icons[IconSlot.OFFENCE]) + int(token_pools[opp_id * 2]) + int(opp_side[S.EXTRA_ICONS][IconSlot.OFFENCE])
		var opp_def: int = int(opp_side[S.DEFENCE]) + int(opp_icons[IconSlot.DEFENCE]) + int(token_pools[opp_id * 2 + 1]) + int(opp_side[S.EXTRA_ICONS][IconSlot.DEFENCE])

		var dmg_to_opp_without: int = maxi(0, my_off - opp_def)
		var dmg_to_opp_with: int = maxi(0, (my_off + off_gain_req) - opp_def)
		var extra_dmg_taken: int = dmg_to_opp_with - dmg_to_opp_without

		var dmg_to_me_without: int = maxi(0, opp_off - my_def)
		var dmg_to_me_with: int = maxi(0, opp_off - (my_def + def_gain_req))
		var dmg_dealt_lost: int = dmg_to_me_without - dmg_to_me_with
		var total_swing: int = extra_dmg_taken + dmg_dealt_lost

		if total_swing > 0:
			var min_opp_hp: int = 999
			for u_o in opp_side[S.UNITS]:
				if u_o[U.HP] > 0 and int(u_o[U.HP]) < min_opp_hp:
					min_opp_hp = int(u_o[U.HP])
			var min_my_hp: int = 999
			for u_m in side[S.UNITS]:
				if u_m[U.HP] > 0 and int(u_m[U.HP]) < min_my_hp:
					min_my_hp = int(u_m[U.HP])
			var saves_opp_kill: bool = (dmg_to_opp_with >= min_opp_hp and dmg_to_opp_without < min_opp_hp)
			var secures_my_kill: bool = (dmg_to_me_without >= min_my_hp and dmg_to_me_with < min_my_hp)
			if round_index < 2:
				should_spend = (total_swing >= 2 or saves_opp_kill or secures_my_kill)
			else:
				# On Round 3, spending Morale costs -1 tiebreak Morale, so only spend if it changes a unit kill/rout swing!
				var avoids_opp_rout: bool = (dmg_to_opp_without == 0 and dmg_to_opp_with > 0)
				var keeps_my_rout: bool = (dmg_to_me_without > 0 and dmg_to_me_with == 0)
				should_spend = saves_opp_kill or secures_my_kill or avoids_opp_rout or keeps_my_rout

	if should_spend:
		opp_side[S.MORALE] -= 1
		if on_event.is_valid():
			var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
			on_event.call("ability_triggered", [card_id, " Swift Approach: %s spent 1 Morale die to deny Votann's tokens!" % opp_role, "dice_icon"])
			on_event.call("dice_updated", [opp_role, opp_side[S.OFFENCE], opp_side[S.DEFENCE], opp_side[S.MORALE]])
		return

	var base_idx: int = side_id * 2
	var before_o: int = int(token_pools[base_idx])
	var before_d: int = int(token_pools[base_idx + 1])
	if off_gain_req > 0:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, off_gain_req, false, state, true, on_event)
	if def_gain_req > 0:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.DEFENSE, def_gain_req, false, state, true, on_event)

	if on_event.is_valid():
		var gain_o: int = int(token_pools[base_idx]) - before_o
		var gain_d: int = int(token_pools[base_idx + 1]) - before_d
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		if gain_o > 0 or gain_d > 0:
			on_event.call("ability_triggered", [card_id, " Swift Approach: %s declined spending Morale -> %s gained +%d Off / +%d Def tokens!" % [CombatSchema.ROLE_NAMES[opp_id], self_role, gain_o, gain_d], "token_icon"])
		else:
			on_event.call("ability_triggered", [card_id, " Swift Approach: Token gains suppressed for %s this round." % self_role, "x_icon"])
		on_event.call("tokens_updated", [self_role, token_pools[base_idx], token_pools[base_idx + 1]])


## Votann Ancestors Are Watching (16015) Unit: 50/50 check to move in a real stage-scaled unit (CL0 Early / CL1 Mid / CL2 Late)
## and if it moves in, gain 3 (Offense) or 3 (Defense) tokens. Not blocked by CANNOT_RALLY_OR_REINFORCE.
static func execute_ancestors_are_watching_spawn(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var rng: RandomNumberGenerator = state[M.RNG]
	if CombatSchema.rand_index(2, rng) != 0:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Ancestors Are Watching: No adjacent unit available to move in (50% check).", "skip_icon"])
		return

	var is_ground: bool = bool(state[M.IS_GROUND])
	var stage: int = clampi(int(state[M.GAME_STAGE]), 0, 2)
	var bp: Dictionary = FactionRegistry.get_unit_by_tier_blueprint(side[S.FACTION_ID], stage, not is_ground)
	if bp.is_empty():
		bp = FactionRegistry.get_tier_0_blueprint(side[S.FACTION_ID], not is_ground)
	if bp.is_empty():
		return

	CombatUnitOps.spawn_unit_from_blueprint(side, bp, false)
	var tok_type: int = CombatUnitOps.validate_token_type(int(fx[Fx.POOL]))
	var tok_amt: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 3
	var tok_idx: int = side_id * 2 + (0 if tok_type == CardData.CombatTokenType.OFFENSE else 1)
	var before_tok: int = int(token_pools[tok_idx])
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, tok_type, tok_amt, false, state, true, on_event)

	if on_event.is_valid():
		var gained_tok: int = int(token_pools[tok_idx]) - before_tok
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var lbl: String = "Offense" if tok_type == CardData.CombatTokenType.OFFENSE else "Defense"
		on_event.call("ability_triggered", [card_id, " Ancestors Are Watching: Moved in %s -> gained +%d %s token(s)!" % [bp.get("unit_name", ""), gained_tok, lbl], "guard_icon"])
		on_event.call("tokens_updated", [self_role, token_pools[side_id * 2], token_pools[side_id * 2 + 1]])
		CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")
