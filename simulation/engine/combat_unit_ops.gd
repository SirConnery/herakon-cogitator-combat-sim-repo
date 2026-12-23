extends Object
class_name CombatUnitOps

const Side = CombatSchema.Side
const Stat = CombatSchema.Stat
const U = CombatSchema.U
const Fx = CombatSchema.Fx
const CardField = CombatSchema.CardField
const TokenSlot = CombatSchema.TokenSlot
const IconSlot = CombatSchema.IconSlot


# ==============================================================================
# UNIT MUTATIONS
# ==============================================================================

static func rally_specific_unit(unit: Array, role: String, card_id: int, on_event: Callable) -> void:
	unit[U.ROUTED] = false
	if on_event.is_valid():
		on_event.call("unit_rallied", [role, unit[U.NAME], unit[U.HP], card_id])


## Scans all units on a side to find and rally the single living, routed unit with highest health.
static func rally_highest_health_unit(side: Dictionary, role: String, card_id: int, on_event: Callable) -> bool:
	var target_unit: Array = []
	var highest_health: int = -1

	for unit in side["units"]:
		var hp: int = unit[U.HP]
		if hp > 0 and unit[U.ROUTED]:
			if hp > highest_health:
				highest_health = hp
				target_unit = unit

	if not target_unit.is_empty():
		rally_specific_unit(target_unit, role, card_id, on_event)
		return true

	return false


static func rout_unit(unit: Array, role: String, damage: int, newly_routed_units: Array, on_event: Callable) -> void:
	unit[U.ROUTED] = true
	newly_routed_units.append(unit)

	if on_event.is_valid():
		on_event.call("unit_routed", [role, unit[U.NAME], damage])


static func spawn_unit(side: Dictionary, unit_name: String, unit_type: int, tier: int, combat: int, health: int, morale: int, is_ship: bool) -> void:
	side["units"].append(CombatSchema.create_unit_raw(unit_name, unit_type, tier, combat, health, morale, is_ship))


static func spawn_unit_from_blueprint(side: Dictionary, blueprint: Dictionary) -> void:
	side["units"].append(CombatSchema.create_unit(blueprint))


static func destroy_unit(unit: Array, role: String, on_event: Callable) -> void:
	var pre_death_hp: int = unit[U.HP]
	var pre_death_routed: bool = unit[U.ROUTED]

	unit[U.HP] = 0
	unit[U.ROUTED] = true

	if on_event.is_valid():
		on_event.call("unit_destroyed", [role, unit[U.NAME], pre_death_hp, pre_death_routed])


static func retreat_unit(unit: Array, role: String, on_event: Callable) -> void:
	var pre_death_hp: int = unit[U.HP]
	var pre_death_routed: bool = unit[U.ROUTED]

	unit[U.HP] = 0
	unit[U.ROUTED] = true

	if on_event.is_valid():
		on_event.call("unit_retreated", [role, unit[U.NAME], pre_death_hp, pre_death_routed])


# ==============================================================================
# UNIT TARGET SEARCHERS (Return the flat unit Array directly, or [] if none)
# ==============================================================================

static func find_perfect_absorption_target(units: Array, total_damage: int, restrict_to_unrouted: bool, is_routing_lethal: bool) -> Array:
	var perfect_target: Array = []
	var smallest_surviving_hp: int = 9999

	for unit in units:
		var hp_left: int = unit[U.HP]
		if hp_left <= 0:
			continue

		var is_routed: bool = unit[U.ROUTED]
		if restrict_to_unrouted and is_routed:
			continue
		if is_routing_lethal and not is_routed:
			continue

		if total_damage < hp_left and hp_left < smallest_surviving_hp:
			smallest_surviving_hp = hp_left
			perfect_target = unit

	return perfect_target


static func find_lethal_sacrifice_target(units: Array, total_damage: int, round_index: int, restrict_to_unrouted: bool, is_routing_lethal: bool) -> Array:
	var sacrifice_target: Array = []

	if round_index < 2:
		var highest_health_unit: Array = find_highest_health_living_unit(units, restrict_to_unrouted)

		if not highest_health_unit.is_empty():
			var big_hp: int = highest_health_unit[U.HP]
			var lowest_tier_unit: Array = find_lowest_tier_living_unit(units, restrict_to_unrouted)
			var low_hp: int = lowest_tier_unit[U.HP]

			var overflow_survivable: bool = (total_damage - low_hp) < big_hp
			if is_routing_lethal:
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
	return target


static func find_lowest_tier_living_unit(units: Array, restrict_to_unrouted: bool) -> Array:
	var target: Array = []
	var lowest_tier: int = 9999

	for unit in units:
		var tier: int = unit[U.TIER]
		if tier < lowest_tier and unit[U.HP] > 0:
			if restrict_to_unrouted and unit[U.ROUTED]:
				continue
			lowest_tier = tier
			target = unit
	return target


static func find_lowest_tier_unit_to_destroy(units: Array) -> Array:
	var lowest_tier: int = 9999

	for unit in units:
		if unit[U.HP] > 0 and unit[U.TIER] < lowest_tier:
			lowest_tier = unit[U.TIER]

	if lowest_tier == 9999:
		return []

	var first_candidate: Array = []
	for unit in units:
		if unit[U.TIER] == lowest_tier and unit[U.HP] > 0:
			if unit[U.ROUTED]:
				return unit
			if first_candidate.is_empty():
				first_candidate = unit

	return first_candidate


static func find_lowest_tier_matching_unit(units: Array, required_types: Array) -> Array:
	var target: Array = []
	var lowest_tier: int = 9999

	for unit in units:
		if unit[U.HP] > 0 and not unit[U.ROUTED]:
			if required_types.has(unit[U.TYPE]) and unit[U.TIER] < lowest_tier:
				lowest_tier = unit[U.TIER]
				target = unit
	return target


static func find_lowest_tier_unrouted_unit(units: Array) -> Array:
	var target: Array = []
	var lowest_tier: int = 9999

	for unit in units:
		if unit[U.HP] > 0 and not unit[U.ROUTED]:
			if unit[U.TIER] < lowest_tier:
				lowest_tier = unit[U.TIER]
				target = unit
	return target


static func find_highest_tier_unrouted_unit(units: Array) -> Array:
	var best_unit: Array = []
	var best_tier: int = -1

	for unit in units:
		if unit[U.HP] > 0 and not unit[U.ROUTED]:
			var unit_tier: int = unit[U.TIER]
			if unit_tier > best_tier:
				best_tier = unit_tier
				best_unit = unit
	return best_unit


static func find_highest_tier_routed_unit(units: Array) -> Array:
	var best_unit: Array = []
	var best_tier: int = -1

	for unit in units:
		if unit[U.HP] > 0 and unit[U.ROUTED]:
			var unit_tier: int = unit[U.TIER]
			if unit_tier > best_tier:
				best_tier = unit_tier
				best_unit = unit
	return best_unit


# ==============================================================================
# UNIT COUNTS & BOARD QUERIES
# ==============================================================================

static func count_living_units(side: Dictionary) -> int:
	var count: int = 0
	for unit in side["units"]:
		if unit[U.HP] > 0:
			count += 1
	return count


static func count_unrouted_units(side: Dictionary) -> int:
	var count: int = 0
	for unit in side["units"]:
		if unit[U.HP] > 0 and not unit[U.ROUTED]:
			count += 1
	return count


static func count_excess_unrouted_units_compared_to_opponent(side: Dictionary, opp_side: Dictionary) -> int:
	var player_count: int = count_unrouted_units(side)
	var opponent_count: int = count_unrouted_units(opp_side)
	return max(0, player_count - opponent_count)


static func has_at_least_2_units(side: Dictionary) -> bool:
	var count: int = 0
	for unit in side["units"]:
		if unit[U.HP] > 0:
			count += 1
			if count >= 2:
				return true
	return false


static func has_more_unrouted_units_than_opponent(side: Dictionary, opp_side: Dictionary) -> bool:
	return count_unrouted_units(side) > count_unrouted_units(opp_side)


static func has_more_living_units_than_opponent(side: Dictionary, opp_side: Dictionary) -> bool:
	return count_living_units(side) > count_living_units(opp_side)


static func has_more_tier_0_units_than_opponent(side: Dictionary, opp_side: Dictionary) -> bool:
	return count_tier_0_units(side) > count_tier_0_units(opp_side)


static func count_tier_0_units(side: Dictionary) -> int:
	var count: int = 0
	for unit in side.get("units", []):
		if unit[U.TIER] == 0 and unit[U.HP] > 0:
			count += 1
	return count


static func calculate_current_morale_from_units(side: Dictionary) -> int:
	var total: int = 0
	for unit in side["units"]:
		if unit[U.HP] > 0 and not unit[U.ROUTED]:
			total += unit[U.MORALE]
	return total


static func is_mutual_annihilation(state: Dictionary) -> bool:
	return count_living_units(state[Side.ATTACKER]) == 0 and count_living_units(state[Side.DEFENDER]) == 0


static func has_units(side: Dictionary) -> bool:
	for unit in side.get("units", []):
		if unit[U.HP] > 0:
			return true
	return false


static func has_active_unit_type(side: Dictionary, required_types: Array) -> bool:
	if required_types.is_empty():
		return true

	for unit in side["units"]:
		if unit[U.HP] > 0 and not unit[U.ROUTED] and required_types.has(unit[U.TYPE]):
			return true
	return false


static func has_any_routed_units(side: Dictionary) -> bool:
	for unit in side["units"]:
		if unit[U.HP] > 0 and unit[U.ROUTED]:
			return true
	return false


static func has_any_unrouted_units(side: Dictionary) -> bool:
	for unit in side["units"]:
		if unit[U.HP] > 0 and not unit[U.ROUTED]:
			return true
	return false


static func has_routed_unit_of_specific_tier(side: Dictionary, tier_value: int) -> bool:
	for unit in side.get("units", []):
		if unit[U.TIER] == tier_value and unit[U.HP] > 0 and unit[U.ROUTED]:
			return true
	return false


static func has_specific_unit(side: Dictionary, unit_type: int) -> bool:
	for unit in side.get("units", []):
		if unit[U.TYPE] == unit_type and unit[U.HP] > 0:
			return true
	return false


static func get_specific_unit_amount_in_this_combat(side: Dictionary, unit_type: int) -> int:
	var count: int = 0
	for unit in side.get("units", []):
		if unit[U.TYPE] == unit_type and unit[U.HP] > 0:
			count += 1
	return count


static func get_specific_unrouted_unit_amount_in_this_combat(side: Dictionary, unit_type: int) -> int:
	var count: int = 0
	for unit in side.get("units", []):
		if unit[U.TYPE] == unit_type and unit[U.HP] > 0 and not unit[U.ROUTED]:
			count += 1
	return count


static func has_specific_tier_units(side: Dictionary, tier_value: int) -> bool:
	for unit in side.get("units", []):
		if unit[U.TIER] == tier_value and unit[U.HP] > 0:
			return true
	return false


static func count_unrouted_units_of_different_tier(side: Dictionary) -> int:
	var unique_tiers: Array[int] = []
	for unit in side.get("units", []):
		if unit[U.HP] > 0 and not unit[U.ROUTED]:
			var unit_tier: int = unit[U.TIER]
			if not unique_tiers.has(unit_tier):
				unique_tiers.append(unit_tier)
	return unique_tiers.size()


# ==============================================================================
# STATE, DICE, TOKEN & CARD PRIMITIVE HELPERS
# ==============================================================================

static func is_ground_combat(side: Dictionary) -> bool:
	var parent_state: Dictionary = side.get("parent_state", {})
	return parent_state.get("is_ground_combat", true)


static func is_damage_immunity_active(state_data: Dictionary) -> bool:
	if state_data.is_empty():
		return false
	if state_data.get("all_units_damage_immune", false):
		return true
	var parent_state: Dictionary = state_data.get("parent_state", {})
	if not parent_state.is_empty() and parent_state.get("all_units_damage_immune", false):
		return true
	return false


static func is_cannot_gain_defense_tokens_active(side: Dictionary) -> bool:
	if side.is_empty():
		return false
	return side.get("cannot_gain_defense_tokens", false)


static func is_routing_lethal(my_state: Dictionary, opp_state: Dictionary) -> bool:
	var fx = opp_state.get("rout_destruction_effect", null)
	if fx == null:
		return false

	var ransom_cost: int = fx[Fx.VALUE]
	var source_pool_type: int = fx[Fx.POOL]

	var target_stat_key: int = -1
	match source_pool_type:
		1: target_stat_key = Stat.OFFENCE
		2: target_stat_key = Stat.DEFENCE
		3: target_stat_key = Stat.MORALE

	if target_stat_key != -1 and my_state.get(target_stat_key, 0) < ransom_cost:
		return true
	return false


static func is_rout_destruction_active(opp_state: Dictionary) -> bool:
	return opp_state.get("rout_destruction_effect", null) != null


static func get_current_combat_round_index(side: Dictionary) -> int:
	if side.is_empty():
		return 0
	var parent_state: Dictionary = side.get("parent_state", {})
	if parent_state.is_empty():
		return int(side.get("current_round_index", 0))
	return int(parent_state.get("current_round_index", 0))


static func has_any_dice(side: Dictionary, pool_type: int, amount: int = 1) -> bool:
	if side.is_empty():
		return false
	if pool_type == 0:
		return max(side.get(Stat.OFFENCE, 0), side.get(Stat.DEFENCE, 0), side.get(Stat.MORALE, 0)) >= amount

	var stat_map := {1: Stat.OFFENCE, 2: Stat.DEFENCE, 3: Stat.MORALE}
	return side.get(stat_map.get(pool_type), 0) >= amount


static func has_specific_dice(side: Dictionary, pool_type: int, amount: int) -> bool:
	if side.is_empty():
		return false

	var target_stat: int = Stat.OFFENCE
	match pool_type:
		2: target_stat = Stat.DEFENCE
		3: target_stat = Stat.MORALE

	return side.get(target_stat, 0) >= amount


static func count_specific_dice_amount(side: Dictionary, pool_type: int) -> int:
	if side.is_empty():
		return 0
	if pool_type == 0:
		return side.get(Stat.OFFENCE, 0) + side.get(Stat.DEFENCE, 0) + side.get(Stat.MORALE, 0)

	var target_stat: int = Stat.OFFENCE
	match pool_type:
		2: target_stat = Stat.DEFENCE
		3: target_stat = Stat.MORALE

	return side.get(target_stat, 0)


static func count_stat_dice_amount(side: Dictionary, stat_type: int) -> int:
	return int(side.get(stat_type, 0))


static func has_more_specific_dice_than_opponent(side: Dictionary, opp_side: Dictionary, pool_type: int) -> bool:
	var target_stat: int = Stat.OFFENCE
	match pool_type:
		2: target_stat = Stat.DEFENCE
		3: target_stat = Stat.MORALE

	var self_count: int = 0 if side.is_empty() else side.get(target_stat, 0)
	var opp_count: int = 0 if opp_side.is_empty() else opp_side.get(target_stat, 0)
	return self_count > opp_count


static func has_reached_max_dice(side: Dictionary) -> bool:
	var side_dice: int = side[Stat.OFFENCE] + side[Stat.DEFENCE] + side[Stat.MORALE]
	return side_dice >= 8


static func get_highest_amount_of_dice_type(target_side: Dictionary) -> int:
	var off_count: int = target_side.get(Stat.OFFENCE, 0)
	var def_count: int = target_side.get(Stat.DEFENCE, 0)
	var mor_count: int = target_side.get(Stat.MORALE, 0)

	if off_count == 0 and def_count == 0 and mor_count == 0:
		return 0

	var max_val: int = max(off_count, max(def_count, mor_count))
	var tied_pools: Array[int] = []

	if off_count == max_val: tied_pools.append(1)
	if def_count == max_val: tied_pools.append(2)
	if mor_count == max_val: tied_pools.append(3)

	return tied_pools[randi() % tied_pools.size()]


static func spend_die_to_continue(side: Dictionary, stat_key: int, amount: int, role: String, on_event: Callable) -> bool:
	if side[stat_key] < amount:
		return false

	side[stat_key] -= amount

	if on_event.is_valid():
		on_event.call("dice_updated", [role, side[Stat.OFFENCE], side[Stat.DEFENCE], side[Stat.MORALE]])

	return true


static func get_token_amount(token_pools: Array, role: String, pool_type: int) -> int:
	if token_pools.size() < 4:
		return 0

	var base_idx: int = TokenSlot.ATK_OFF if role == "Attacker" else TokenSlot.DEF_OFF
	var offset: int = 0 if pool_type == 1 else 1
	var target_idx: int = base_idx + offset
	if target_idx >= 0 and target_idx < token_pools.size():
		return int(token_pools[target_idx])
	return 0


static func has_tokens(token_pools: Array, role: String) -> bool:
	var base_idx: int = TokenSlot.ATK_OFF if role == "Attacker" else TokenSlot.DEF_OFF
	return int(token_pools[base_idx]) > 0 or int(token_pools[base_idx + 1]) > 0


static func get_token_index(role: String, token_type: int, target_opponent: bool) -> int:
	var is_attacker: bool = (role == "Attacker")
	var subject_is_attacker: bool = is_attacker if not target_opponent else not is_attacker

	var base_idx: int = TokenSlot.ATK_OFF if subject_is_attacker else TokenSlot.DEF_OFF
	var offset: int = 0 if token_type == CardData.CombatTokenType.OFFENSE else 1

	return base_idx + offset


static func validate_token_type(token_type: int) -> int:
	assert(token_type == CardData.CombatTokenType.OFFENSE or token_type == CardData.CombatTokenType.DEFENSE,
		"CRITICAL ENGINE ERROR: Attempted to process a token transaction with an invalid token type (%d). Tokens must explicitly be CombatTokenType.OFFENSE or DEFENSE!" % token_type)
	return token_type


static func gain_or_lose_tokens(token_pools: Array, role: String, token_type: int, amount: int, is_opponent: bool = false, parent_state: Dictionary = {}) -> void:
	var verified_type: int = validate_token_type(token_type)

	if amount > 0 and verified_type == CardData.CombatTokenType.DEFENSE and not parent_state.is_empty():
		var is_attacker: bool = (role == "Attacker")
		var subject_is_attacker: bool = is_attacker if not is_opponent else not is_attacker
		var target_side_key: int = Side.ATTACKER if subject_is_attacker else Side.DEFENDER
		var target_side: Dictionary = parent_state.get(target_side_key, {})

		if target_side.get("cannot_gain_defense_tokens", false):
			return

	var token_idx: int = get_token_index(role, verified_type, is_opponent)
	if token_idx >= 0 and token_idx < token_pools.size():
		token_pools[token_idx] = max(0, token_pools[token_idx] + amount)


static func get_live_card_icons(side: Dictionary, card_db: Dictionary, _up_to_round: int) -> Array[int]:
	var totals: Array[int] = [0, 0, 0]
	var play_area: Array = side.get("play_area", [])

	for i in range(play_area.size()):
		if play_area[i] != null:
			var card_id = play_area[i]
			var card_entry = card_db.get(card_id, [0, 0, 0])
			totals[IconSlot.OFFENCE] += card_entry[CardField.OFFENCE]
			totals[IconSlot.DEFENCE] += card_entry[CardField.DEFENCE]
			totals[IconSlot.MORALE] += card_entry[CardField.MORALE]

	return totals


static func check_card_unit_reqs_met(card_id: int, card_db: Dictionary, side: Dictionary) -> bool:
	if not card_db.has(card_id):
		return false
	var card_data: Array = card_db[card_id]
	var effects_list: Array = card_data[CardField.EFFECTS]

	for fx in effects_list:
		if fx[Fx.ABILITY_BLOCK] == CombatSchema.AbilityBlock.UNIT:
			var req_types: Array = fx[Fx.REQ_UNIT_TYPES]
			if not req_types.is_empty() and not has_active_unit_type(side, req_types):
				return false
	return true


static func find_faceup_card_with_least_icons(side: Dictionary, card_db: Dictionary, ignored_index: int = -1) -> int:
	var play_area: Array = side.get("play_area", [])
	var valid_indices: Array[int] = []

	for i in range(play_area.size()):
		if i == ignored_index:
			continue
		if play_area[i] != null and int(play_area[i]) > 0:
			valid_indices.append(i)

	if valid_indices.is_empty():
		return -1

	var best_indices: Array[int] = []
	var min_icons: int = 999999

	for idx in valid_indices:
		var card_id = play_area[idx]
		var card_entry = card_db.get(card_id, [0, 0, 0])
		var total_icons: int = card_entry[CardField.OFFENCE] + card_entry[CardField.DEFENCE] + card_entry[CardField.MORALE]

		if total_icons < min_icons:
			min_icons = total_icons
			best_indices = [idx]
		elif total_icons == min_icons:
			best_indices.append(idx)

	return best_indices[randi() % best_indices.size()]


static func find_faceup_card_with_most_icons(side: Dictionary, card_db: Dictionary, ignored_index: int = -1) -> int:
	var play_area: Array = side.get("play_area", [])
	var valid_indices: Array[int] = []

	for i in range(play_area.size()):
		if i == ignored_index:
			continue
		if play_area[i] != null and int(play_area[i]) > 0:
			valid_indices.append(i)

	if valid_indices.is_empty():
		return -1

	var best_indices: Array[int] = []
	var max_icons: int = -1

	for idx in valid_indices:
		var card_id = play_area[idx]
		var card_entry = card_db.get(card_id, [0, 0, 0])
		var total_icons: int = card_entry[CardField.OFFENCE] + card_entry[CardField.DEFENCE] + card_entry[CardField.MORALE]

		if total_icons > max_icons:
			max_icons = total_icons
			best_indices = [idx]
		elif total_icons == max_icons:
			best_indices.append(idx)

	return best_indices[randi() % best_indices.size()]


static func add_specific_card_to_combat_deck(target_side: Dictionary, card_id: int) -> void:
	var deck: Array = target_side.get("combat_deck", [])
	deck.append(card_id)
	deck.shuffle()


static func add_card_to_play_area(side: Dictionary, card_id: int, round_index: int = -1) -> void:
	if not side.has("play_area"):
		side["play_area"] = []

	var play_area = side["play_area"]

	if play_area is Array:
		if round_index >= 0:
			if play_area.size() <= round_index:
				play_area.resize(round_index + 1)
			play_area[round_index] = card_id
		else:
			play_area.append(card_id)
	elif play_area is Dictionary:
		if round_index >= 0:
			play_area[round_index] = card_id
		else:
			play_area[play_area.size()] = card_id


static func draw_cards_from_combat_deck(target_side: Dictionary, amount: int) -> int:
	var deck: Array = target_side.get("combat_deck", [])
	var hand: Array = target_side.get("cards_in_hand", [])
	var actual_drawn: int = 0

	for i in range(amount):
		if not deck.is_empty():
			hand.append(deck.pop_at(0))
			actual_drawn += 1

	return actual_drawn


static func discard_random_card_from_hand(target_side: Dictionary) -> int:
	var hand: Array = target_side.get("cards_in_hand", [])
	var deck: Array = target_side.get("combat_deck", [])

	if hand.is_empty():
		return -1

	var rand_idx: int = randi() % hand.size()
	var discarded_card_id: int = int(hand.pop_at(rand_idx))

	deck.append(discarded_card_id)
	deck.shuffle()

	return discarded_card_id


static func discard_and_recycle_faceup_card(target_side: Dictionary, target_idx: int) -> int:
	var discarded_card_id: int = target_side["play_area"][target_idx]
	target_side["play_area"][target_idx] = 0
	add_specific_card_to_combat_deck(target_side, discarded_card_id)
	return discarded_card_id


static func add_extra_icons(target_side: Dictionary, offence: int, defence: int, morale: int) -> void:
	var extra_icons: Array = target_side.get("extra_icons", [0, 0, 0])
	extra_icons[IconSlot.OFFENCE] += offence
	extra_icons[IconSlot.DEFENCE] += defence
	extra_icons[IconSlot.MORALE] += morale
	target_side["extra_icons"] = extra_icons


static func add_next_round_extra_icons(target_side: Dictionary, offence: int, defence: int, morale: int) -> void:
	var next_ex: Array = target_side.get("next_round_extra_icons", [0, 0, 0])
	next_ex[IconSlot.OFFENCE] += offence
	next_ex[IconSlot.DEFENCE] += defence
	next_ex[IconSlot.MORALE] += morale
	target_side["next_round_extra_icons"] = next_ex
