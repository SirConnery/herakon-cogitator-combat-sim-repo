extends RefCounted
class_name GameStageGenerator

enum Stage { EARLY, MID, LATE }

# --- SHORTCUT ALIASES FOR ENUMS ---
const STARTER = CardData.CardTier.STARTER
const TIER_0  = CardData.CardTier.TIER_0
const TIER_2  = CardData.CardTier.TIER_2
const TIER_3  = CardData.CardTier.TIER_3

# =========================================================================
# --- CONFIGURABLE BALANCING TUNERS ---
# =========================================================================

# --- UNIT SELECTION PROBABILITIES (TIER 0, TIER 1, TIER 2, TIER 3) ---
static var early_unit_weights := PackedFloat32Array([0.65, 0.30, 0.05, 0.00])
static var mid_unit_weights   := PackedFloat32Array([0.35, 0.40, 0.25, 0.00])
static var late_unit_weights  := PackedFloat32Array([0.15, 0.25, 0.35, 0.25])

# --- CARD UPGRADE TOTAL COUNT PROBABILITIES ---
# Index maps directly to total card counts: [1 Card, 2 Cards, 3 Cards, 4 Cards, 5 Cards]
static var early_card_upgrade_count_weights := PackedFloat32Array([0.30, 0.50, 0.20, 0.00, 0.00]) # 1 to 3 cards
static var mid_card_upgrade_count_weights   := PackedFloat32Array([0.00, 0.00, 0.50, 0.50, 0.00]) # 3 to 4 cards
static var late_card_upgrade_count_weights  := PackedFloat32Array([0.00, 0.00, 0.00, 0.80, 0.20]) # 4 to 5 cards

# --- CARD UPGRADE TIER SELECTION PROBABILITIES ---
# Index maps directly to upgrade card pools: [Index 0 = Tier 0 Pool, Index 1 = Tier 2 Pool, Index 2 = Tier 3 Pool]
static var early_card_tier_weights := PackedFloat32Array([1.00, 0.00, 0.00]) # 100% Tier 0 upgrades
static var mid_card_tier_weights   := PackedFloat32Array([0.5714, 0.4286, 0.00]) # Matches 2x T0 + 1.5x T2 average
static var late_card_tier_weights  := PackedFloat32Array([0.2381, 0.4762, 0.2857]) # Matches 1x T0 + 2x T2 + 1.2x T3 average

# --- MASTER ENGINE DEBUG OVERRIDES ---
static var use_debug_deck_for_testing := false
static var debug_deck_uses_1_card := true

# --- READ-ONLY GENERATION CACHE (Populated once on main thread before threading) ---
static var _cached_card_tiers: Dictionary = {}

# =========================================================================


## Builds normalized Void weights (Tier 0 & Tier 2 only) from a Ground stage weight vector.
static func _build_void_weights(ground_weights: PackedFloat32Array) -> PackedFloat32Array:
	var void_w := PackedFloat32Array([ground_weights[0], 0.0, ground_weights[2], 0.0])
	var remaining_sum: float = void_w[0] + void_w[2]
	if remaining_sum > 0.0:
		void_w[0] /= remaining_sum
		void_w[2] /= remaining_sum
	else:
		void_w[0] = 0.70
		void_w[2] = 0.30
	return void_w


static func _get_stage_tables() -> Dictionary:
	return {
		"ground_unit_weights": [early_unit_weights, mid_unit_weights, late_unit_weights],
		"void_unit_weights": [
			_build_void_weights(early_unit_weights),
			_build_void_weights(mid_unit_weights),
			_build_void_weights(late_unit_weights),
		],
		"upgrade_count_weights": [
			early_card_upgrade_count_weights,
			mid_card_upgrade_count_weights,
			late_card_upgrade_count_weights,
		],
		"upgrade_tier_weights": [
			early_card_tier_weights,
			mid_card_tier_weights,
			late_card_tier_weights,
		],
	}


## Pre-computes per-faction theater unit maps, flat max-count arrays, starter pair IDs,
## card-tier upgrade buckets, and stage weight tables ONCE on the main thread.
static func build_generation_cache(factions_db: Dictionary, card_db: Dictionary) -> Dictionary:
	_cached_card_tiers.clear()
	for card_id in card_db:
		var card_profile = card_db[card_id]
		if card_profile != null:
			_cached_card_tiers[card_id] = card_profile.get("card_tier")

	var cache: Dictionary = {}
	cache["__stage_tables"] = _get_stage_tables()

	for faction_id in factions_db:
		var faction_raw: Dictionary = factions_db[faction_id]
		var ground_units_by_tier: Dictionary = {}
		var ground_max_counts := PackedInt32Array([99, 99, 99, 99])
		var void_units_by_tier: Dictionary = {}
		var void_max_counts := PackedInt32Array([99, 99, 99, 99])

		var tier_offset: int = faction_raw.get("tier_offset", 0)
		for unit_data in faction_raw.get("units", []):
			var slot: int = int(unit_data["tier"]) - tier_offset
			var max_cnt: int = unit_data.get("unit_count", 99)
			if unit_data["is_ship"]:
				void_units_by_tier[slot] = unit_data
				if slot >= 0 and slot < 4:
					void_max_counts[slot] = max_cnt
			else:
				ground_units_by_tier[slot] = unit_data
				if slot >= 0 and slot < 4:
					ground_max_counts[slot] = max_cnt

		var upgrade_pool: Array = faction_raw.get("upgrade_deck", [])
		var tier_0_pool: Array[int] = []
		var tier_2_pool: Array[int] = []
		var tier_3_pool: Array[int] = []

		for card_id in upgrade_pool:
			var card_tier = _cached_card_tiers.get(card_id, null)
			if card_tier == null:
				continue
			match card_tier:
				TIER_0: tier_0_pool.append(card_id)
				TIER_2: tier_2_pool.append(card_id)
				TIER_3: tier_3_pool.append(card_id)

		# Extract distinct starter pair IDs once (eliminates O(N^2) count/erase swaps per match)
		var starting_deck: Array = faction_raw.get("starting_combat_deck", [])
		var starter_pair_ids: Array[int] = []
		for cid in starting_deck:
			var cid_int: int = int(cid)
			if not starter_pair_ids.has(cid_int):
				starter_pair_ids.append(cid_int)

		var all_faction_card_ids: Array[int] = starter_pair_ids.duplicate()
		for cid in upgrade_pool:
			var cid_int: int = int(cid)
			if not all_faction_card_ids.has(cid_int):
				all_faction_card_ids.append(cid_int)

		cache[faction_id] = {
			"ground_units_by_tier": ground_units_by_tier,
			"ground_max_counts": ground_max_counts,
			"void_units_by_tier": void_units_by_tier,
			"void_max_counts": void_max_counts,
			"tier_0_upgrades": tier_0_pool,
			"tier_2_upgrades": tier_2_pool,
			"tier_3_upgrades": tier_3_pool,
			"starter_pair_ids": starter_pair_ids,
			"all_faction_card_ids": all_faction_card_ids,
			"starting_combat_deck": starting_deck,
			"combat_deck": faction_raw.get("combat_deck", []),
			"debug_deck": faction_raw.get("debug_deck", []),
			"max_deployment_units": faction_raw.get("max_deployment_units", -1),
			"post_generation_injection": faction_raw.get("post_generation_injection", []),
		}

	return cache


## Weighted index selection that safely ignores zero-weight entries (even on a 0.0 roll).
static func choose_weighted(weights: PackedFloat32Array, precomputed_sum: float = -1.0, rng: RandomNumberGenerator = null) -> int:
	var sum: float = precomputed_sum
	if sum < 0.0:
		sum = 0.0
		for w in weights:
			if w > 0.0:
				sum += w

	var roll: float = (rng.randf() * sum) if rng != null else (randf() * sum)
	var running_sum: float = 0.0
	var last_valid: int = 0
	for i in range(weights.size()):
		var w: float = weights[i]
		if w <= 0.0:
			continue
		last_valid = i
		running_sum += w
		if roll <= running_sum:
			return i
	return last_valid


## Draws up to hand_size cards off the back of an already-shuffled deck in O(1) per card.
static func draw_hand_from_deck(deck: Array, hand_size: int = 5) -> Array:
	var drawn_hand: Array = []
	var draw_count: int = min(hand_size, deck.size())
	drawn_hand.resize(draw_count)
	for i in range(draw_count):
		drawn_hand[i] = deck.pop_back()
	return drawn_hand


## Constructs, compiles, and delivers the operational faction deployment bundle for combat.
static func generate_faction_blueprint(faction_id: int, stage: Stage, unit_count: int, is_ground_combat: bool, factions_db: Dictionary, gen_cache: Dictionary = {}, rng: RandomNumberGenerator = null) -> Dictionary:
	var faction_cache: Dictionary = gen_cache.get(faction_id, {})
	var stage_tables: Dictionary = gen_cache.get("__stage_tables", {})
	var faction_raw: Dictionary = factions_db[faction_id]

	var max_counts: PackedInt32Array
	var registry_units_by_tier: Dictionary
	var post_injection: Array

	if not faction_cache.is_empty():
		var max_deploy: int = faction_cache["max_deployment_units"]
		if max_deploy != -1:
			unit_count = min(max_deploy, unit_count)

		if is_ground_combat:
			registry_units_by_tier = faction_cache["ground_units_by_tier"]
			max_counts = faction_cache["ground_max_counts"]
		else:
			registry_units_by_tier = faction_cache["void_units_by_tier"]
			max_counts = faction_cache["void_max_counts"]

		post_injection = faction_cache["post_generation_injection"]
	else:
		if faction_raw.has("max_deployment_units"):
			unit_count = min(faction_raw["max_deployment_units"], unit_count)

		max_counts = PackedInt32Array([99, 99, 99, 99])
		registry_units_by_tier = {}
		var tier_offset: int = faction_raw.get("tier_offset", 0)
		for unit_data in faction_raw["units"]:
			if is_ground_combat == unit_data["is_ship"]:
				continue
			var slot: int = int(unit_data["tier"]) - tier_offset
			registry_units_by_tier[slot] = unit_data
			if slot >= 0 and slot < 4:
				max_counts[slot] = unit_data.get("unit_count", 99)

		post_injection = faction_raw.get("post_generation_injection", [])

	var unit_weights: PackedFloat32Array
	if not stage_tables.is_empty():
		unit_weights = stage_tables["ground_unit_weights"][stage] if is_ground_combat else stage_tables["void_unit_weights"][stage]
	else:
		var fallback_tables: Dictionary = _get_stage_tables()
		unit_weights = fallback_tables["ground_unit_weights"][stage] if is_ground_combat else fallback_tables["void_unit_weights"][stage]

	# 1. Generate randomized unit tiers matching stage weights and database pool limits
	var randomized_tiers := generate_composition(stage, unit_count, is_ground_combat, max_counts, unit_weights, rng)

	# 2. Ground-only bonus unit injections (e.g. Imperial Guard / Tyranids free Tier 0 unit)
	if is_ground_combat:
		for bonus_tier in post_injection:
			if registry_units_by_tier.has(bonus_tier):
				randomized_tiers.append(bonus_tier)

	# 3. Collect read-only unit template references
	var selected_units_blueprints: Array = []
	selected_units_blueprints.resize(randomized_tiers.size())
	var out_idx: int = 0
	for tier in randomized_tiers:
		if registry_units_by_tier.has(tier):
			selected_units_blueprints[out_idx] = registry_units_by_tier[tier]
			out_idx += 1
		elif is_ground_combat:
			push_error("Faction %d lacks ground units for Tier %d!" % [faction_id, tier])
	if out_idx < selected_units_blueprints.size():
		selected_units_blueprints.resize(out_idx)

	# 4. Compile, shuffle, and deal 5-card combat hand
	var unique_card_ids: Array[int] = []
	var compiled_deck := compile_combat_deck(faction_raw, stage, faction_cache, stage_tables, unique_card_ids, rng)
	CombatSchema.shuffle_array(compiled_deck, rng)
	var drawn_hand := draw_hand_from_deck(compiled_deck, 5)

	return {
		"combat_deck": compiled_deck,
		"cards_in_hand": drawn_hand,
		"selected_units": selected_units_blueprints,
		"unique_card_ids": unique_card_ids,
	}


## Compiles the combat deck by replacing k random starter pairs with k rolled upgrade pairs.
## If out_unique_ids is passed, populates it with the distinct card IDs in the compiled deck.
static func compile_combat_deck(faction_raw: Dictionary, stage: Stage, faction_cache: Dictionary = {}, stage_tables: Dictionary = {}, out_unique_ids: Array[int] = [], rng: RandomNumberGenerator = null) -> Array:
	if use_debug_deck_for_testing:
		var debug_pool: Array = faction_raw.get("debug_deck", [])
		if debug_deck_uses_1_card:
			assert(debug_pool.size() > 0, "CRITICAL CONFIG ERROR: debug_deck is empty but debug_deck_uses_1_card is enabled!")
			var target_card: int = int(debug_pool[0])
			out_unique_ids.append(target_card)
			var single_card_deck: Array = []
			single_card_deck.resize(10)
			single_card_deck.fill(target_card)
			return single_card_deck
		for cid in debug_pool:
			var cid_int: int = int(cid)
			if not out_unique_ids.has(cid_int):
				out_unique_ids.append(cid_int)
		return debug_pool.duplicate()

	var starter_ids: Array[int]
	var tier_0_pool: Array[int]
	var tier_2_pool: Array[int]
	var tier_3_pool: Array[int]

	if not faction_cache.is_empty():
		starter_ids = faction_cache["starter_pair_ids"].duplicate()
		tier_0_pool = faction_cache["tier_0_upgrades"].duplicate()
		tier_2_pool = faction_cache["tier_2_upgrades"].duplicate()
		tier_3_pool = faction_cache["tier_3_upgrades"].duplicate()
	else:
		var starting_deck: Array = faction_raw.get("starting_combat_deck", [])
		if starting_deck.is_empty():
			push_error("Faction configuration missing 'starting_combat_deck'. Falling back to default deck pool.")
			return faction_raw.get("combat_deck", []).duplicate()

		starter_ids = []
		for cid in starting_deck:
			var cid_int: int = int(cid)
			if not starter_ids.has(cid_int):
				starter_ids.append(cid_int)

		tier_0_pool = []
		tier_2_pool = []
		tier_3_pool = []
		if _cached_card_tiers.is_empty():
			var card_db: Dictionary = CardRegistry.get_database()
			for card_id in card_db:
				var card_profile = card_db[card_id]
				if card_profile != null:
					_cached_card_tiers[card_id] = card_profile.get("card_tier")

		for card_id in faction_raw.get("upgrade_deck", []):
			var card_tier = _cached_card_tiers.get(card_id, null)
			if card_tier == null:
				continue
			match card_tier:
				TIER_0: tier_0_pool.append(card_id)
				TIER_2: tier_2_pool.append(card_id)
				TIER_3: tier_3_pool.append(card_id)

	var tables: Dictionary = stage_tables if not stage_tables.is_empty() else _get_stage_tables()
	var total_upgrades: int = choose_weighted(tables["upgrade_count_weights"][stage], -1.0, rng) + 1
	var tier_weights: PackedFloat32Array = tables["upgrade_tier_weights"][stage]

	# Roll k unique upgrade IDs directly from disjoint tier buckets (zero .erase() scans)
	var rolled_upgrades: Array[int] = []
	for c in range(total_upgrades):
		var rolled_tier_idx: int = choose_weighted(tier_weights, -1.0, rng)
		var chosen_id: int = -1

		match rolled_tier_idx:
			0: chosen_id = _pop_random_from_pool(tier_0_pool, rng)
			1: chosen_id = _pop_random_from_pool(tier_2_pool, rng)
			2: chosen_id = _pop_random_from_pool(tier_3_pool, rng)

		if chosen_id == -1:
			chosen_id = _pop_random_from_remaining_buckets(tier_0_pool, tier_2_pool, tier_3_pool, rng)

		if chosen_id != -1:
			rolled_upgrades.append(chosen_id)

	# Shuffle the starter pairs and keep (N - k) starter pairs + k upgrade pairs (2 copies each)
	var keep_starters: int = max(0, starter_ids.size() - rolled_upgrades.size())
	if keep_starters > 0 and keep_starters < starter_ids.size():
		CombatSchema.shuffle_array(starter_ids, rng)

	var total_pairs: int = keep_starters + rolled_upgrades.size()
	var compiled_deck: Array = []
	compiled_deck.resize(total_pairs * 2)
	out_unique_ids.resize(total_pairs)

	var write_idx: int = 0
	var unique_idx: int = 0
	for i in range(keep_starters):
		var sid: int = starter_ids[i]
		compiled_deck[write_idx] = sid
		compiled_deck[write_idx + 1] = sid
		out_unique_ids[unique_idx] = sid
		write_idx += 2
		unique_idx += 1

	for uid in rolled_upgrades:
		compiled_deck[write_idx] = uid
		compiled_deck[write_idx + 1] = uid
		out_unique_ids[unique_idx] = uid
		write_idx += 2
		unique_idx += 1

	return compiled_deck


static func _pop_random_from_pool(source_pool: Array[int], rng: RandomNumberGenerator = null) -> int:
	if source_pool.is_empty():
		return -1
	var random_idx: int = CombatSchema.rand_index(source_pool.size(), rng)
	return source_pool.pop_at(random_idx)


## Uniformly draws one remaining upgrade across all 3 disjoint tier buckets without allocating a combined array.
static func _pop_random_from_remaining_buckets(t0: Array[int], t2: Array[int], t3: Array[int], rng: RandomNumberGenerator = null) -> int:
	var n0: int = t0.size()
	var n2: int = t2.size()
	var total: int = n0 + n2 + t3.size()
	if total == 0:
		return -1
	var pick: int = CombatSchema.rand_index(total, rng)
	if pick < n0:
		return t0.pop_at(pick)
	elif pick < n0 + n2:
		return t2.pop_at(pick - n0)
	return t3.pop_at(pick - n0 - n2)


## Generates a randomized list of unit tiers based on stage weights and per-tier pool limits.
static func generate_composition(stage: Stage, unit_count: int, is_ground_combat: bool, max_counts: PackedInt32Array, precomputed_weights: PackedFloat32Array = PackedFloat32Array(), rng: RandomNumberGenerator = null) -> PackedInt32Array:
	var composition := PackedInt32Array()
	var active_weights: PackedFloat32Array

	if not precomputed_weights.is_empty():
		active_weights = precomputed_weights.duplicate()
	else:
		var tables: Dictionary = _get_stage_tables()
		active_weights = (tables["ground_unit_weights"][stage] if is_ground_combat else tables["void_unit_weights"][stage]).duplicate()

	var tier_counts := PackedInt32Array([0, 0, 0, 0])
	var total_weight: float = 0.0
	for t in range(4):
		if max_counts[t] <= 0:
			active_weights[t] = 0.0
		else:
			total_weight += active_weights[t]

	while composition.size() < unit_count:
		if total_weight <= 0.0:
			push_warning("GameStageGenerator: Generation stopped. Pools are exhausted at %d units." % composition.size())
			break

		var chosen_tier: int = choose_weighted(active_weights, total_weight, rng)
		composition.append(chosen_tier)
		tier_counts[chosen_tier] += 1

		if tier_counts[chosen_tier] >= max_counts[chosen_tier]:
			total_weight -= active_weights[chosen_tier]
			active_weights[chosen_tier] = 0.0

	return composition
