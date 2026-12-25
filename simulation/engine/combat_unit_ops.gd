extends Object
class_name CombatUnitOps

const Side = CombatSchema.Side
const Stat = CombatSchema.Stat
const U = CombatSchema.U
const S = CombatSchema.S
const M = CombatSchema.M
const Fx = CombatSchema.Fx
const CardField = CombatSchema.CardField
const IconSlot = CombatSchema.IconSlot


# ==============================================================================
# UNIT MUTATIONS
# ==============================================================================

static func rally_specific_unit(unit: Array, side_id: int, card_id: int, on_event: Callable) -> void:
	unit[U.ROUTED] = false
	if on_event.is_valid():
		on_event.call("unit_rallied", [CombatSchema.ROLE_NAMES[side_id], unit[U.NAME], unit[U.HP], card_id])


static func rally_highest_health_unit(side: Array, side_id: int, card_id: int, on_event: Callable) -> bool:
	var target_unit: Array = []
	var highest_health: int = -1

	for unit in side[S.UNITS]:
		var hp: int = unit[U.HP]
		if hp > 0 and unit[U.ROUTED]:
			if hp > highest_health or (hp == highest_health and not target_unit.is_empty() and unit[U.MATERIEL_COST] < target_unit[U.MATERIEL_COST]):
				highest_health = hp
				target_unit = unit

	if not target_unit.is_empty():
		rally_specific_unit(target_unit, side_id, card_id, on_event)
		return true

	return false


static func rally_highest_health_specific_unit_type(side: Array, allowed_unit_types: Array, side_id: int, card_id: int, on_event: Callable) -> bool:
	var target_unit: Array = []
	var highest_health: int = -1

	for unit in side[S.UNITS]:
		var hp: int = unit[U.HP]
		if hp > 0 and unit[U.ROUTED] and allowed_unit_types.has(unit[U.TYPE]):
			if hp > highest_health or (hp == highest_health and not target_unit.is_empty() and unit[U.MATERIEL_COST] < target_unit[U.MATERIEL_COST]):
				highest_health = hp
				target_unit = unit

	if not target_unit.is_empty():
		rally_specific_unit(target_unit, side_id, card_id, on_event)
		return true

	return false


static func rout_unit(unit: Array, side_name: String, damage: int, newly_routed_units: Array, on_event: Callable) -> void:
	unit[U.ROUTED] = true
	newly_routed_units.append(unit)

	if on_event.is_valid():
		on_event.call("unit_routed", [side_name, unit[U.NAME], damage])


static func spawn_unit(side: Array, unit_name: String, unit_type: int, tier: int, combat: int, health: int, morale: int, is_ship: bool) -> void:
	var bonus_hp: int = side[S.COMBAT_BONUS_HP]
	side[S.UNITS].append(CombatSchema.create_unit_raw(unit_name, unit_type, tier, combat, health + bonus_hp, morale, is_ship))


static func spawn_unit_from_blueprint(side: Array, blueprint: Dictionary, is_reinforcement_token: bool = false) -> void:
	var new_unit: Array = CombatSchema.create_unit(blueprint)
	if is_reinforcement_token:
		new_unit[U.MATERIEL_COST] = 0
	var bonus_hp: int = side[S.COMBAT_BONUS_HP]
	if bonus_hp > 0:
		new_unit[U.MAX_HP] += bonus_hp
		new_unit[U.HP] += bonus_hp
	side[S.UNITS].append(new_unit)


static func destroy_unit(unit: Array, role_or_name: String, on_event: Callable) -> void:
	var pre_death_hp: int = unit[U.HP]
	var pre_death_routed: bool = unit[U.ROUTED]

	unit[U.HP] = 0
	unit[U.ROUTED] = true

	if on_event.is_valid():
		on_event.call("unit_destroyed", [role_or_name, unit[U.NAME], pre_death_hp, pre_death_routed])


static func retreat_unit(unit: Array, role_or_name: String, on_event: Callable, side: Array = []) -> void:
	var pre_death_hp: int = unit[U.HP]
	var pre_death_routed: bool = unit[U.ROUTED]

	unit[U.HP] = 0
	unit[U.ROUTED] = true
	unit[U.RETREATED] = true
	if not side.is_empty():
		side[S.UNITS_RETREATED_THIS_ROUND] = true

	if on_event.is_valid():
		on_event.call("unit_retreated", [role_or_name, unit[U.NAME], pre_death_hp, pre_death_routed])


## Marks an already-destroyed unit as returned/saved (so it stays HP=0 for cascading effects
## and adds 0 to lost materiel) and spawns a fresh copy with clean base HP (+ combat bonus HP)
## preserving the original unit's materiel cost (0 for reinforcement tokens, real cost for real units).
static func spawn_returned_copy(side: Array, original_unit: Array, start_routed: bool) -> void:
	original_unit[U.RETURNED] = true
	var blueprint: Dictionary = FactionRegistry.get_unit_blueprint(side[S.FACTION_ID], original_unit[U.TYPE])
	var new_unit: Array
	if not blueprint.is_empty():
		new_unit = CombatSchema.create_unit(blueprint)
		var bonus_hp: int = side[S.COMBAT_BONUS_HP]
		if bonus_hp > 0:
			new_unit[U.MAX_HP] += bonus_hp
			new_unit[U.HP] += bonus_hp
	else:
		new_unit = CombatSchema.create_unit_raw(
			original_unit[U.NAME],
			original_unit[U.TYPE],
			original_unit[U.TIER],
			original_unit[U.COMBAT],
			original_unit[U.MAX_HP],
			original_unit[U.MORALE],
			original_unit[U.IS_SHIP],
			original_unit[U.MATERIEL_COST]
		)
	new_unit[U.MATERIEL_COST] = original_unit[U.MATERIEL_COST]
	new_unit[U.ROUTED] = start_routed
	if side[S.ROUND_HP_CAP] > 0:
		new_unit[U.HP] = mini(new_unit[U.HP], side[S.ROUND_HP_CAP])
	side[S.UNITS].append(new_unit)


static func calculate_destroyed_materiel(side: Array) -> int:
	var total: int = 0
	for unit in side[S.UNITS]:
		if unit[U.HP] <= 0 and not unit[U.RETREATED] and not unit[U.RETURNED]:
			total += unit[U.MATERIEL_COST]
	return maxi(0, total - int(side[S.MATERIEL_REFUNDED]))


# ==============================================================================
# UNIT TARGET SEARCHERS (Return flat unit Array directly, or [] if none)
# ==============================================================================

static func find_perfect_absorption_target(units: Array, total_damage: int, restrict_to_unrouted: bool, routing_is_lethal: bool, side: Array = []) -> Array:
	var perfect_target: Array = []
	var best_prot: bool = false
	var smallest_surviving_hp: int = 9999

	for unit in units:
		var hp_left: int = unit[U.HP]
		if hp_left <= 0:
			continue

		var is_routed: bool = unit[U.ROUTED]
		if restrict_to_unrouted and is_routed:
			continue
		var is_rout_prot: bool = (not is_routed) and (not side.is_empty()) and is_unit_rout_protected(side, unit)
		if routing_is_lethal and not is_routed:
			var safe_from_ambush: bool = is_rout_prot or ((not side.is_empty()) and is_unit_ability_destroy_protected(side, unit))
			if not safe_from_ambush:
				continue

		if total_damage < hp_left:
			if is_rout_prot and not best_prot:
				best_prot = true
				smallest_surviving_hp = hp_left
				perfect_target = unit
			elif is_rout_prot == best_prot:
				if hp_left < smallest_surviving_hp:
					smallest_surviving_hp = hp_left
					perfect_target = unit
				elif hp_left == smallest_surviving_hp and not perfect_target.is_empty() and is_routed == perfect_target[U.ROUTED]:
					if (not is_routed and unit[U.MATERIEL_COST] > perfect_target[U.MATERIEL_COST]) or (is_routed and unit[U.MATERIEL_COST] < perfect_target[U.MATERIEL_COST]):
						perfect_target = unit

	return perfect_target


static func find_perfect_routed_absorption_target(units: Array, total_damage: int) -> Array:
	var perfect_target: Array = []
	var smallest_surviving_hp: int = 9999

	for unit in units:
		var hp_left: int = unit[U.HP]
		if hp_left <= 0 or not unit[U.ROUTED]:
			continue
		if total_damage < hp_left:
			if hp_left < smallest_surviving_hp or (hp_left == smallest_surviving_hp and not perfect_target.is_empty() and unit[U.MATERIEL_COST] < perfect_target[U.MATERIEL_COST]):
				smallest_surviving_hp = hp_left
				perfect_target = unit

	return perfect_target


static func find_lethal_sacrifice_target(units: Array, total_damage: int, round_index: int, restrict_to_unrouted: bool, routing_is_lethal: bool) -> Array:
	var sacrifice_target: Array = []

	if round_index < 2:
		var highest_health_unit: Array = find_highest_health_living_unit(units, restrict_to_unrouted)

		if not highest_health_unit.is_empty():
			var big_hp: int = highest_health_unit[U.HP]
			var lowest_tier_unit: Array = find_lowest_tier_living_unit(units, restrict_to_unrouted)
			var low_hp: int = lowest_tier_unit[U.HP]

			var overflow_survivable: bool = (total_damage - low_hp) < big_hp
			if routing_is_lethal:
				overflow_survivable = (total_damage - low_hp) <= 0

			if lowest_tier_unit != highest_health_unit and overflow_survivable:
				sacrifice_target = lowest_tier_unit
			else:
				sacrifice_target = highest_health_unit
	else:
		var lowest_priority: float = 9999.0

		for unit in units:
			if unit[U.HP] <= 0:
				continue
			if restrict_to_unrouted and unit[U.ROUTED]:
				continue

			var priority: float = float(unit[U.MORALE]) / float(unit[U.MAX_HP])

			if priority < lowest_priority:
				lowest_priority = priority
				sacrifice_target = unit
			elif abs(priority - lowest_priority) < 0.001 and not sacrifice_target.is_empty():
				if unit[U.ROUTED] and not sacrifice_target[U.ROUTED]:
					sacrifice_target = unit
				elif unit[U.ROUTED] == sacrifice_target[U.ROUTED] and unit[U.MATERIEL_COST] < sacrifice_target[U.MATERIEL_COST]:
					sacrifice_target = unit

	return sacrifice_target


static func find_highest_health_living_unit(units: Array, restrict_to_unrouted: bool) -> Array:
	var target: Array = []
	var max_hp: int = -1

	for unit in units:
		var current_hp: int = unit[U.HP]
		if current_hp > 0:
			if restrict_to_unrouted and unit[U.ROUTED]:
				continue
			if current_hp > max_hp:
				max_hp = current_hp
				target = unit
			elif current_hp == max_hp and not target.is_empty():
				if unit[U.ROUTED] and not target[U.ROUTED]:
					target = unit
				elif unit[U.ROUTED] == target[U.ROUTED] and unit[U.MATERIEL_COST] < target[U.MATERIEL_COST]:
					target = unit
	return target


static func find_lowest_tier_living_unit(units: Array, restrict_to_unrouted: bool) -> Array:
	var target: Array = []
	var lowest_tier: int = 9999

	for unit in units:
		var tier: int = unit[U.TIER]
		if unit[U.HP] > 0:
			if restrict_to_unrouted and unit[U.ROUTED]:
				continue
			if tier < lowest_tier:
				lowest_tier = tier
				target = unit
			elif tier == lowest_tier and not target.is_empty():
				if unit[U.ROUTED] and not target[U.ROUTED]:
					target = unit
				elif unit[U.ROUTED] == target[U.ROUTED] and unit[U.MATERIEL_COST] < target[U.MATERIEL_COST]:
					target = unit
	return target


static func find_lowest_tier_unit_to_destroy(units: Array) -> Array:
	var target: Array = []
	var lowest_tier: int = 9999

	for unit in units:
		if unit[U.HP] <= 0:
			continue
		var tier: int = unit[U.TIER]
		if tier < lowest_tier:
			lowest_tier = tier
			target = unit
		elif tier == lowest_tier and not target.is_empty():
			if unit[U.ROUTED] and not target[U.ROUTED]:
				target = unit
			elif unit[U.ROUTED] == target[U.ROUTED] and unit[U.MATERIEL_COST] < target[U.MATERIEL_COST]:
				target = unit

	return target


static func find_lowest_tier_matching_unit(units: Array, required_types: Array) -> Array:
	var target: Array = []
	var lowest_tier: int = 9999

	for unit in units:
		if unit[U.HP] > 0 and not unit[U.ROUTED]:
			if required_types.has(unit[U.TYPE]):
				var tier: int = unit[U.TIER]
				if tier < lowest_tier or (tier == lowest_tier and not target.is_empty() and unit[U.MATERIEL_COST] < target[U.MATERIEL_COST]):
					lowest_tier = tier
					target = unit
	return target


static func find_lowest_tier_routable_unit(side: Array) -> Array:
	var target: Array = []
	var lowest_tier: int = 9999

	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and not unit[U.ROUTED]:
			if is_unit_rout_protected(side, unit):
				continue
			var tier: int = unit[U.TIER]
			if tier < lowest_tier or (tier == lowest_tier and not target.is_empty() and unit[U.MATERIEL_COST] > target[U.MATERIEL_COST]):
				lowest_tier = tier
				target = unit
	return target


static func find_highest_tier_routable_unit(side: Array) -> Array:
	var best_unit: Array = []
	var best_tier: int = -1

	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and not unit[U.ROUTED]:
			if is_unit_rout_protected(side, unit):
				continue
			var unit_tier: int = unit[U.TIER]
			if unit_tier > best_tier:
				best_tier = unit_tier
				best_unit = unit
	return best_unit


static func find_lowest_tier_unrouted_unit(units: Array, excluded_unit = null) -> Array:
	var target: Array = []
	var lowest_tier: int = 9999

	for unit in units:
		if unit[U.HP] > 0 and not unit[U.ROUTED]:
			if excluded_unit != null and is_same(unit, excluded_unit):
				continue
			if unit[U.TIER] < lowest_tier:
				lowest_tier = unit[U.TIER]
				target = unit
	return target


static func find_highest_tier_unrouted_unit(units: Array, excluded_unit = null) -> Array:
	var best_unit: Array = []
	var best_tier: int = -1

	for unit in units:
		if unit[U.HP] > 0 and not unit[U.ROUTED]:
			if excluded_unit != null and is_same(unit, excluded_unit):
				continue
			var unit_tier: int = unit[U.TIER]
			if unit_tier > best_tier:
				best_tier = unit_tier
				best_unit = unit
	return best_unit


static func find_highest_tier_routed_unit(units: Array, excluded_unit = null) -> Array:
	var best_unit: Array = []
	var best_tier: int = -1

	for unit in units:
		if unit[U.HP] > 0 and unit[U.ROUTED]:
			if excluded_unit != null and is_same(unit, excluded_unit):
				continue
			var unit_tier: int = unit[U.TIER]
			if unit_tier > best_tier:
				best_tier = unit_tier
				best_unit = unit
	return best_unit


# ==============================================================================
# UNIT COUNTS & BOARD QUERIES
# ==============================================================================

static func count_living_units(side: Array) -> int:
	var count: int = 0
	for unit in side[S.UNITS]:
		if unit[U.HP] > 0:
			count += 1
	return count


static func count_unrouted_units(side: Array) -> int:
	var count: int = 0
	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and not unit[U.ROUTED]:
			count += 1
	return count


static func count_excess_unrouted_units_compared_to_opponent(side: Array, opp_side: Array) -> int:
	return max(0, count_unrouted_units(side) - count_unrouted_units(opp_side))


static func has_at_least_2_units(side: Array) -> bool:
	var count: int = 0
	for unit in side[S.UNITS]:
		if unit[U.HP] > 0:
			count += 1
			if count >= 2:
				return true
	return false


static func has_more_unrouted_units_than_opponent(side: Array, opp_side: Array) -> bool:
	return count_unrouted_units(side) > count_unrouted_units(opp_side)


static func has_more_living_units_than_opponent(side: Array, opp_side: Array) -> bool:
	return count_living_units(side) > count_living_units(opp_side)


static func has_more_tier_0_units_than_opponent(side: Array, opp_side: Array) -> bool:
	return count_tier_0_units(side) > count_tier_0_units(opp_side)


static func count_tier_0_units(side: Array) -> int:
	var count: int = 0
	for unit in side[S.UNITS]:
		if unit[U.TIER] == 0 and unit[U.HP] > 0:
			count += 1
	return count


static func count_unrouted_tier_0_units(side: Array) -> int:
	var count: int = 0
	for unit in side[S.UNITS]:
		if unit[U.TIER] == 0 and unit[U.HP] > 0 and not unit[U.ROUTED]:
			count += 1
	return count


static func count_routed_units(side: Array) -> int:
	var count: int = 0
	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and unit[U.ROUTED]:
			count += 1
	return count


static func has_destroyable_routed_unit_up_to_tier(side: Array, max_tier: int) -> bool:
	if side[S.ALL_UNITS_NO_ABILITY_DESTROY]:
		return false
	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and unit[U.ROUTED] and unit[U.TIER] <= max_tier and not is_unit_ability_destroy_protected(side, unit):
			return true
	return false


static func has_destroyable_unit_of_tier(side: Array, tier_value: int) -> bool:
	if side[S.ALL_UNITS_NO_ABILITY_DESTROY]:
		return false
	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and unit[U.TIER] == tier_value and not is_unit_ability_destroy_protected(side, unit):
			return true
	return false


static func has_unrouted_unit_of_tier(side: Array, tier_value: int) -> bool:
	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and not unit[U.ROUTED]:
			if tier_value < 0 or unit[U.TIER] == tier_value:
				return true
	return false


static func calculate_current_morale_from_units(side: Array) -> int:
	var total: int = 0
	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and not unit[U.ROUTED]:
			total += unit[U.MORALE]
	return total


static func is_mutual_annihilation(state: Array) -> bool:
	return count_living_units(state[M.ATTACKER]) == 0 and count_living_units(state[M.DEFENDER]) == 0


static func has_units(side: Array) -> bool:
	for unit in side[S.UNITS]:
		if unit[U.HP] > 0:
			return true
	return false


static func has_active_unit_type(side: Array, required_types: Array) -> bool:
	if required_types.is_empty():
		return true

	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and not unit[U.ROUTED] and required_types.has(unit[U.TYPE]):
			return true
	return false


static func has_any_routed_units(side: Array) -> bool:
	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and unit[U.ROUTED]:
			return true
	return false


static func has_any_unrouted_units(side: Array) -> bool:
	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and not unit[U.ROUTED]:
			return true
	return false


static func has_any_routable_units(side: Array) -> bool:
	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and not unit[U.ROUTED] and not is_unit_rout_protected(side, unit):
			return true
	return false


static func has_any_destroyable_routed_units(side: Array) -> bool:
	if side[S.ALL_UNITS_NO_ABILITY_DESTROY]:
		return false
	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and unit[U.ROUTED] and not is_unit_ability_destroy_protected(side, unit):
			return true
	return false


static func find_highest_tier_destroyable_unit(side: Array) -> Array:
	if side[S.ALL_UNITS_NO_ABILITY_DESTROY]:
		return []
	var target: Array = []
	var max_tier: int = -1
	for unit in side[S.UNITS]:
		if unit[U.HP] <= 0 or is_unit_ability_destroy_protected(side, unit):
			continue
		var t: int = unit[U.TIER]
		if t > max_tier:
			max_tier = t
			target = unit
		elif t == max_tier and not target.is_empty():
			# Within the same tier, prefer unrouted threats, then higher materiel value
			if not unit[U.ROUTED] and target[U.ROUTED]:
				target = unit
			elif unit[U.ROUTED] == target[U.ROUTED] and unit[U.MATERIEL_COST] > target[U.MATERIEL_COST]:
				target = unit
	return target


static func has_routed_unit_of_specific_tier(side: Array, tier_value: int) -> bool:
	for unit in side[S.UNITS]:
		if unit[U.TIER] == tier_value and unit[U.HP] > 0 and unit[U.ROUTED]:
			return true
	return false


static func has_specific_unit(side: Array, unit_type: int) -> bool:
	for unit in side[S.UNITS]:
		if unit[U.TYPE] == unit_type and unit[U.HP] > 0:
			return true
	return false


static func get_specific_unit_amount_in_this_combat(side: Array, unit_type: int) -> int:
	var count: int = 0
	for unit in side[S.UNITS]:
		if unit[U.TYPE] == unit_type and unit[U.HP] > 0:
			count += 1
	return count


static func get_specific_unrouted_unit_amount_in_this_combat(side: Array, unit_type: int) -> int:
	var count: int = 0
	for unit in side[S.UNITS]:
		if unit[U.TYPE] == unit_type and unit[U.HP] > 0 and not unit[U.ROUTED]:
			count += 1
	return count


static func has_specific_tier_units(side: Array, tier_value: int) -> bool:
	for unit in side[S.UNITS]:
		if unit[U.TIER] == tier_value and unit[U.HP] > 0:
			return true
	return false


static func has_unrouted_non_tier_0_unit(side: Array) -> bool:
	for unit in side[S.UNITS]:
		if unit[U.TIER] > 0 and unit[U.HP] > 0 and not unit[U.ROUTED]:
			return true
	return false


static func count_unrouted_units_of_different_tier(side: Array) -> int:
	var seen_mask: int = 0
	var count: int = 0
	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and not unit[U.ROUTED]:
			var bit: int = 1 << int(unit[U.TIER])
			if (seen_mask & bit) == 0:
				seen_mask |= bit
				count += 1
	return count


# ==============================================================================
# STATE, DICE, TOKEN & CARD PRIMITIVE HELPERS
# ==============================================================================

static func is_ground_combat(side: Array) -> bool:
	var state = side[S.PARENT_STATE]
	return state[M.IS_GROUND] if state != null else true


static func is_damage_immunity_active(side: Array) -> bool:
	if side.is_empty():
		return false
	var state = side[S.PARENT_STATE]
	return state[M.ALL_DAMAGE_IMMUNE] if state != null else false


static func is_cannot_gain_defense_tokens_active(side: Array) -> bool:
	if side.is_empty():
		return false
	return side[S.CANNOT_GAIN_DEF_TOKENS]


static func is_unit_rout_protected(side: Array, unit: Array) -> bool:
	var max_tier: int = side[S.CANNOT_ROUT_MAX_TIER]
	if max_tier != -1 and unit[U.TIER] <= max_tier:
		return true
	var exact_tier: int = side[S.NO_ROUT_EXACT_TIER]
	if exact_tier != -1 and unit[U.TIER] == exact_tier:
		return true
	var protected_unit = side[S.NO_ROUT_OR_RETREAT_UNIT]
	return protected_unit != null and is_same(unit, protected_unit)


static func is_unit_ability_destroy_protected(side: Array, unit: Array) -> bool:
	if side[S.ALL_UNITS_NO_ABILITY_DESTROY]:
		return true
	var protected_unit = side[S.NO_ABILITY_DESTROY_UNIT]
	return protected_unit != null and is_same(unit, protected_unit)


static func is_unit_retreat_protected(side: Array, unit: Array) -> bool:
	if side.is_empty() or not side[S.NO_ROUT_UNIT_BLOCKS_RETREAT]:
		return false
	var protected_unit = side[S.NO_ROUT_OR_RETREAT_UNIT]
	return protected_unit != null and is_same(unit, protected_unit)


static func has_any_retreatable_routed_unit(side: Array) -> bool:
	if side.is_empty():
		return false
	for u in side[S.UNITS]:
		if u[U.HP] > 0 and u[U.ROUTED] and not is_unit_retreat_protected(side, u):
			return true
	return false


static func is_ambush_routing_lethal(my_side: Array, opp_side: Array) -> bool:
	var fx = opp_side[S.ROUT_DESTRUCTION_FX]
	if fx == null or my_side[S.ALL_UNITS_NO_ABILITY_DESTROY]:
		return false

	var ransom_cost: int = fx[Fx.VALUE]
	var source_pool_type: int = fx[Fx.POOL]
	var target_stat_key: int = CombatSchema.STAT_BY_POOL.get(source_pool_type, -1)

	if target_stat_key == -1:
		return false
	if target_stat_key == Stat.MORALE and my_side[S.CANNOT_GAIN_OR_SPEND_MORALE]:
		return true
	return my_side[target_stat_key] < ransom_cost


static func is_stalker_routing_lethal(my_side: Array, opp_side: Array) -> bool:
	var stalker_fx = opp_side[S.SPEND_DICE_TO_DESTROY_ROUTED_FX]
	if stalker_fx == null or my_side[S.ALL_UNITS_NO_ABILITY_DESTROY]:
		return false
	var st_cost: int = int(stalker_fx[0])
	var st_stat: int = int(stalker_fx[1])
	if st_stat < 0:
		return false
	if st_stat == Stat.MORALE and opp_side[S.CANNOT_GAIN_OR_SPEND_MORALE]:
		return false
	return opp_side[st_stat] >= st_cost


static func is_routing_lethal(my_side: Array, opp_side: Array) -> bool:
	return is_ambush_routing_lethal(my_side, opp_side) or is_stalker_routing_lethal(my_side, opp_side)


static func is_rout_destruction_active(opp_side: Array) -> bool:
	if opp_side[S.ROUT_DESTRUCTION_FX] != null:
		return true
	var stalker_fx = opp_side[S.SPEND_DICE_TO_DESTROY_ROUTED_FX]
	if stalker_fx != null:
		var st_cost: int = int(stalker_fx[0])
		var st_stat: int = int(stalker_fx[1])
		if st_stat >= 0 and not (st_stat == Stat.MORALE and opp_side[S.CANNOT_GAIN_OR_SPEND_MORALE]) and opp_side[st_stat] >= st_cost:
			return true
	return false


static func get_current_combat_round_index(side: Array) -> int:
	if side.is_empty():
		return 0
	var state = side[S.PARENT_STATE]
	return state[M.ROUND_INDEX] if state != null else 0


static func has_any_dice(side: Array, pool_type: int, amount: int = 1) -> bool:
	if side.is_empty():
		return false
	if pool_type == 0:
		return max(side[S.OFFENCE], side[S.DEFENCE], side[S.MORALE]) >= amount

	var target_stat: int = CombatSchema.STAT_BY_POOL.get(pool_type, -1)
	if target_stat == -1:
		return false
	return side[target_stat] >= amount


static func has_specific_dice(side: Array, pool_type: int, amount: int) -> bool:
	if side.is_empty():
		return false
	var target_stat: int = Stat.DEFENCE if pool_type == 2 else (Stat.MORALE if pool_type == 3 else Stat.OFFENCE)
	return side[target_stat] >= amount


static func count_specific_dice_amount(side: Array, pool_type: int) -> int:
	if side.is_empty():
		return 0
	if pool_type == 0:
		return side[S.OFFENCE] + side[S.DEFENCE] + side[S.MORALE]
	var target_stat: int = Stat.DEFENCE if pool_type == 2 else (Stat.MORALE if pool_type == 3 else Stat.OFFENCE)
	return side[target_stat]


static func count_stat_dice_amount(side: Array, stat_type: int) -> int:
	return side[stat_type]


static func has_more_specific_dice_than_opponent(side: Array, opp_side: Array, pool_type: int) -> bool:
	var target_stat: int = Stat.DEFENCE if pool_type == 2 else (Stat.MORALE if pool_type == 3 else Stat.OFFENCE)
	var self_count: int = 0 if side.is_empty() else side[target_stat]
	var opp_count: int = 0 if opp_side.is_empty() else opp_side[target_stat]
	return self_count > opp_count


static func has_reached_max_dice(side: Array) -> bool:
	return side[S.OFFENCE] + side[S.DEFENCE] + side[S.MORALE] >= side[S.MAX_DICE_CAP]


static func get_dice_headroom(side: Array) -> int:
	return maxi(0, side[S.MAX_DICE_CAP] - (side[S.OFFENCE] + side[S.DEFENCE] + side[S.MORALE]))


static func get_highest_amount_of_dice_type(target_side: Array, rng: RandomNumberGenerator = null) -> int:
	var off_count: int = target_side[S.OFFENCE]
	var def_count: int = target_side[S.DEFENCE]
	var mor_count: int = target_side[S.MORALE]

	if off_count == 0 and def_count == 0 and mor_count == 0:
		return 0

	var max_val: int = max(off_count, max(def_count, mor_count))
	var tied_pools: Array[int] = []

	if off_count == max_val: tied_pools.append(1)
	if def_count == max_val: tied_pools.append(2)
	if mor_count == max_val: tied_pools.append(3)

	if tied_pools.size() == 1:
		return tied_pools[0]
	return tied_pools[CombatSchema.rand_index(tied_pools.size(), rng)]


static func spend_die_to_continue(side: Array, stat_key: int, amount: int, side_id: int, on_event: Callable) -> bool:
	if side[stat_key] < amount:
		return false

	side[stat_key] -= amount

	if on_event.is_valid():
		on_event.call("dice_updated", [CombatSchema.ROLE_NAMES[side_id], side[S.OFFENCE], side[S.DEFENCE], side[S.MORALE]])

	return true


static func get_token_amount(token_pools: Array, side_id: int, pool_type: int) -> int:
	if token_pools.size() < 4:
		return 0
	var offset: int = 0 if pool_type == 1 else 1
	return int(token_pools[side_id * 2 + offset])


static func has_tokens(token_pools: Array, side_id: int) -> bool:
	var base_idx: int = side_id * 2
	return int(token_pools[base_idx]) > 0 or int(token_pools[base_idx + 1]) > 0


static func get_token_index(side_id: int, token_type: int, target_opponent: bool) -> int:
	var subject_id: int = (1 - side_id) if target_opponent else side_id
	var offset: int = 0 if token_type == CardData.CombatTokenType.OFFENSE else 1
	return subject_id * 2 + offset


static func validate_token_type(token_type: int) -> int:
	assert(token_type == CardData.CombatTokenType.OFFENSE or token_type == CardData.CombatTokenType.DEFENSE,
		"CRITICAL ENGINE ERROR: Attempted to process a token transaction with an invalid token type (%d). Tokens must explicitly be CombatTokenType.OFFENSE or DEFENSE!" % token_type)
	return token_type


static func gain_or_lose_tokens(token_pools: Array, side_id: int, token_type: int, amount: int, is_opponent: bool = false, state: Variant = null, allow_weirdboyz_mirror: bool = true, on_event: Callable = Callable()) -> void:
	var verified_type: int = validate_token_type(token_type)
	var subject_id: int = (1 - side_id) if is_opponent else side_id

	if amount > 0 and state != null:
		var target_side: Array = state[subject_id]
		if verified_type == CardData.CombatTokenType.DEFENSE and target_side[S.CANNOT_GAIN_DEF_TOKENS]:
			return
		if verified_type == CardData.CombatTokenType.OFFENSE and target_side[S.CANNOT_GAIN_OFF_TOKENS]:
			return

	var offset: int = 0 if verified_type == CardData.CombatTokenType.OFFENSE else 1
	var token_idx: int = subject_id * 2 + offset
	if token_idx >= 0 and token_idx < token_pools.size():
		token_pools[token_idx] = max(0, token_pools[token_idx] + amount)

	# Ork Weirdboyz (3010) passive aura: each unlocked faceup copy mirrors every opponent token gain
	if amount > 0 and allow_weirdboyz_mirror and state != null:
		var opp_id: int = 1 - subject_id
		var opp_side: Array = state[opp_id]
		var opp_play_area: Array = opp_side[S.PLAY_AREA]
		var opp_unlocked: Array = opp_side[S.UNIT_ABILITIES_UNLOCKED]
		var active_copies: int = 0
		for i in range(opp_play_area.size()):
			if opp_play_area[i] == 3010:
				if i < opp_unlocked.size():
					if opp_unlocked[i]:
						active_copies += 1
				else:
					active_copies += 1
		if active_copies > 0:
			var mirrored_amount: int = amount * active_copies
			var opp_idx: int = opp_id * 2 + offset
			var before_opp: int = int(token_pools[opp_idx]) if (opp_idx >= 0 and opp_idx < token_pools.size()) else 0
			gain_or_lose_tokens(token_pools, opp_id, verified_type, mirrored_amount, false, state, false, on_event)
			var actual_gained: int = (int(token_pools[opp_idx]) - before_opp) if (opp_idx >= 0 and opp_idx < token_pools.size()) else 0
			if actual_gained > 0 and on_event.is_valid():
				var tok_sym: String = "⚔️" if verified_type == CardData.CombatTokenType.OFFENSE else "🛡️"
				var opp_base: int = opp_id * 2
				on_event.call("ability_triggered", [3010, " Weirdboyz (Aura): Mirrored opponent token gain! Gained +%d %s token(s)." % [actual_gained, tok_sym], "crystal_ball_icon"])
				on_event.call("tokens_updated", [CombatSchema.ROLE_NAMES[opp_id], token_pools[opp_base], token_pools[opp_base + 1]])


static func get_live_card_icons(side: Array, card_db: Dictionary, _up_to_round: int, exclude_slot: int = -1) -> Array[int]:
	var totals: Array[int] = [0, 0, 0]
	var play_area: Array = side[S.PLAY_AREA]

	for i in range(play_area.size()):
		if i == exclude_slot:
			continue
		var card_id: int = play_area[i]
		if card_id != 0 and card_db.has(card_id):
			var card_entry: Array = card_db[card_id]
			totals[IconSlot.OFFENCE] += card_entry[CardField.OFFENCE]
			totals[IconSlot.DEFENCE] += card_entry[CardField.DEFENCE]
			totals[IconSlot.MORALE] += card_entry[CardField.MORALE]

	return totals


static func check_card_unit_reqs_met(card_id: int, card_db: Dictionary, side: Array) -> bool:
	if not card_db.has(card_id):
		return false
	var effects_list: Array = card_db[card_id][CardField.EFFECTS]

	for fx in effects_list:
		if fx[Fx.ABILITY_BLOCK] == CombatSchema.AbilityBlock.UNIT:
			var req_types: Array = fx[Fx.REQ_UNIT_TYPES]
			if not req_types.is_empty() and not has_active_unit_type(side, req_types):
				return false
	return true


static func find_faceup_card_with_least_icons(side: Array, card_db: Dictionary, ignored_index: int = -1, rng: RandomNumberGenerator = null) -> int:
	var play_area: Array = side[S.PLAY_AREA]
	var best_indices: Array[int] = []
	var min_icons: int = 999999

	for i in range(play_area.size()):
		if i == ignored_index:
			continue
		var card_id: int = play_area[i]
		if card_id <= 0:
			continue
		var card_entry = card_db.get(card_id, [0, 0, 0])
		var total_icons: int = card_entry[CardField.OFFENCE] + card_entry[CardField.DEFENCE] + card_entry[CardField.MORALE]

		if total_icons < min_icons:
			min_icons = total_icons
			best_indices = [i]
		elif total_icons == min_icons:
			best_indices.append(i)

	if best_indices.is_empty():
		return -1
	if best_indices.size() == 1:
		return best_indices[0]
	return best_indices[CombatSchema.rand_index(best_indices.size(), rng)]


static func find_faceup_card_with_most_icons(side: Array, card_db: Dictionary, ignored_index: int = -1, rng: RandomNumberGenerator = null) -> int:
	var play_area: Array = side[S.PLAY_AREA]
	var best_indices: Array[int] = []
	var max_icons: int = -1

	for i in range(play_area.size()):
		if i == ignored_index:
			continue
		var card_id: int = play_area[i]
		if card_id <= 0:
			continue
		var card_entry = card_db.get(card_id, [0, 0, 0])
		var total_icons: int = card_entry[CardField.OFFENCE] + card_entry[CardField.DEFENCE] + card_entry[CardField.MORALE]

		if total_icons > max_icons:
			max_icons = total_icons
			best_indices = [i]
		elif total_icons == max_icons:
			best_indices.append(i)

	if best_indices.is_empty():
		return -1
	if best_indices.size() == 1:
		return best_indices[0]
	return best_indices[CombatSchema.rand_index(best_indices.size(), rng)]


static func add_specific_card_to_combat_deck(target_side: Array, card_id: int, rng: RandomNumberGenerator = null) -> void:
	var deck: Array = target_side[S.DECK]
	deck.append(card_id)
	CombatSchema.shuffle_array(deck, rng)


static func add_card_to_play_area(side: Array, card_id: int, round_index: int = -1) -> void:
	var play_area: Array = side[S.PLAY_AREA]
	if round_index >= 0:
		if play_area.size() <= round_index:
			play_area.resize(round_index + 1)
		play_area[round_index] = card_id
	else:
		play_area.append(card_id)


static func draw_cards_from_combat_deck(target_side: Array, amount: int) -> int:
	var deck: Array = target_side[S.DECK]
	var hand: Array = target_side[S.HAND]
	var actual_drawn: int = 0

	for i in range(amount):
		if not deck.is_empty():
			hand.append(deck.pop_at(0))
			actual_drawn += 1

	return actual_drawn


static func discard_random_card_from_hand(target_side: Array, rng: RandomNumberGenerator = null) -> int:
	var hand: Array = target_side[S.HAND]
	if hand.is_empty():
		return -1

	var rand_idx: int = CombatSchema.rand_index(hand.size(), rng)
	var discarded_card_id: int = int(hand.pop_at(rand_idx))

	var deck: Array = target_side[S.DECK]
	deck.append(discarded_card_id)
	CombatSchema.shuffle_array(deck, rng)
	return discarded_card_id


static func discard_and_recycle_faceup_card(target_side: Array, target_idx: int, rng: RandomNumberGenerator = null) -> int:
	var discarded_card_id: int = target_side[S.PLAY_AREA][target_idx]
	target_side[S.PLAY_AREA][target_idx] = 0
	add_specific_card_to_combat_deck(target_side, discarded_card_id, rng)
	return discarded_card_id


static func add_extra_icons(target_side: Array, offence: int, defence: int, morale: int) -> void:
	var extra_icons: Array = target_side[S.EXTRA_ICONS]
	extra_icons[IconSlot.OFFENCE] += offence
	extra_icons[IconSlot.DEFENCE] += defence
	extra_icons[IconSlot.MORALE] += morale


static func add_next_round_extra_icons(target_side: Array, offence: int, defence: int, morale: int) -> void:
	var next_ex = target_side[S.NEXT_ROUND_EXTRA_ICONS]
	if next_ex == null:
		target_side[S.NEXT_ROUND_EXTRA_ICONS] = [offence, defence, morale]
	else:
		next_ex[IconSlot.OFFENCE] += offence
		next_ex[IconSlot.DEFENCE] += defence
		next_ex[IconSlot.MORALE] += morale
