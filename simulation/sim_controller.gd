extends Node
class_name SimController


#region Mass Combat Sim variables
# ─── RUN MODE CONFIGURATION ───
var iterations_per_matchup: int = 250
var mass_atk_ai_worlds: int = 5
var mass_def_ai_worlds: int = 5
var mass_atk_ai_mode: int = SimCombatEngine.CardAIMode.TIER2_NASH
var mass_def_ai_mode: int = SimCombatEngine.CardAIMode.TIER2_NASH
@export_range(1, 24) var simulation_workers := 20
@export var simulate_void: bool = false

# ─── MATRIX BATCH CONFIGURATION ───
## Automatically includes every faction registered in FactionRegistry.FactionID.
var factions_to_sim: Array[FactionRegistry.FactionID] = _get_all_factions()

static func _get_all_factions() -> Array[FactionRegistry.FactionID]:
	var list: Array[FactionRegistry.FactionID] = []
	for fid in FactionRegistry.FactionID.values():
		list.append(fid as FactionRegistry.FactionID)
	return list

var total_chunks: int = 0
var completed_chunks: int = 0
var _progress_mutex := Mutex.new()
var _active_mass_sim_task_id: int = -1

#endregion

#region Single Combat variables
# ─── ENVIRONMENT & FORMATS ───
var is_random_stage := true
var debug_stage: GameStageGenerator.Stage = GameStageGenerator.Stage.LATE
var is_ground_combat := true
var single_combat_ai_mode: int = SimCombatEngine.CardAIMode.TIER2_NASH
var single_combat_ai_worlds: int = 8

# ─── CUSTOM DECK OVERRIDES ───
var use_custom_combat_decks: bool = false
var custom_attacker_combat_deck: Array[int] = []
var custom_defender_combat_deck: Array[int] = []
var custom_attacker_units: Array[int] = []
var custom_defender_units: Array[int] = []

# ─── ENGINE CORE REGISTRIES ───
@onready var card_db: Dictionary = CardRegistry.get_database()
@onready var _cached_flat_card_db: Dictionary = _flatten_card_database(card_db)
@onready var _cached_factions_db: Dictionary = FactionRegistry.warm_cache()
@onready var _cached_gen_cache: Dictionary = GameStageGenerator.build_generation_cache(_cached_factions_db, card_db)
var max_stage_index: int = GameStageGenerator.Stage.keys().size() - 1
var current_stage: GameStageGenerator.Stage

#endregion

#region Variables for UI
var attacker_starting_hand := []
var defender_starting_hand := []
var attacker_faction_name := ""
var defender_faction_name := ""
#endregion

#region Ready function

func _ready() -> void:
	_ensure_caches_ready()

func _ensure_caches_ready() -> void:
	if factions_to_sim.is_empty():
		factions_to_sim = _get_all_factions()
	if card_db.is_empty():
		card_db = CardRegistry.get_database()
	if _cached_factions_db.is_empty():
		_cached_factions_db = FactionRegistry.warm_cache()
	if _cached_flat_card_db.is_empty():
		_cached_flat_card_db = _flatten_card_database(card_db)
	if _cached_gen_cache.is_empty():
		_cached_gen_cache = GameStageGenerator.build_generation_cache(_cached_factions_db, card_db)

#endregion

#region Mass Combat Simulation

## High-speed round-robin matrix simulation with direct in-worker stat aggregation.
func run_mass_combat_simulation() -> void:
	_ensure_caches_ready()
	if _active_mass_sim_task_id != -1:
		WorkerThreadPool.wait_for_task_completion(_active_mass_sim_task_id)
		_active_mass_sim_task_id = -1
	_active_mass_sim_task_id = WorkerThreadPool.add_task(_execute_simulation_heavy_lifting)


func _on_mass_sim_worker_finished() -> void:
	if _active_mass_sim_task_id != -1:
		WorkerThreadPool.wait_for_task_completion(_active_mass_sim_task_id)
		_active_mass_sim_task_id = -1
	G_SimEvents.emit_signal("mass_sim_completed")


@warning_ignore("confusable_capture_reassignment")
func _execute_simulation_heavy_lifting() -> void:
	var start_ms: int = Time.get_ticks_msec()
	_ensure_caches_ready()
	var raw_factions: Dictionary = _cached_factions_db
	var flat_card_db: Dictionary = _cached_flat_card_db
	var gen_cache: Dictionary = _cached_gen_cache

	_progress_mutex.lock()
	completed_chunks = 0
	_progress_mutex.unlock()

	var active_theaters: Array[bool] = [true]
	if simulate_void:
		active_theaters.append(false)

	var matchups_per_stage: int = factions_to_sim.size() * max(0, factions_to_sim.size() - 1)
	total_chunks = active_theaters.size() * 3 * matchups_per_stage
	var total_matches_simulated: int = total_chunks * iterations_per_matchup
	var atk_ai_worlds: int = mass_atk_ai_worlds
	var def_ai_worlds: int = mass_def_ai_worlds
	var atk_ai_mode: int = mass_atk_ai_mode
	var def_ai_mode: int = mass_def_ai_mode

	print("============ STARTING THREADED MATRIX SIMULATION (Atk: mode=%d/%dw, Def: mode=%d/%dw) ============" % [atk_ai_mode, atk_ai_worlds, def_ai_mode, def_ai_worlds])

	for active_ground_combat in active_theaters:
		var summary_path := "res://export/simulation_summary_data.dat" if active_ground_combat else "res://export/simulation_void_summary_data.dat"
		var summary_package: Dictionary = SimDataCompressor.create_empty_summary_package(factions_to_sim)

		# Compile task queue: [atk_id, def_id, stage_idx, is_ground, atk_override, def_override, atk_override_unique, def_override_unique]
		var task_queue: Array[Array] = []
		for stage_idx in [0, 1, 2]:
			for atk_id in factions_to_sim:
				for def_id in factions_to_sim:
					if atk_id == def_id:
						continue

					var atk_debug: Array = raw_factions.get(atk_id, {}).get("debug_deck", [])
					var def_debug: Array = raw_factions.get(def_id, {}).get("debug_deck", [])

					var atk_override: Array = []
					var atk_override_unique: Array[int] = []
					if GameStageGenerator.use_debug_deck_for_testing and not atk_debug.is_empty():
						var cid: int = int(atk_debug[0])
						atk_override.resize(10)
						atk_override.fill(cid)
						atk_override_unique.append(cid)

					var def_override: Array = []
					var def_override_unique: Array[int] = []
					if GameStageGenerator.use_debug_deck_for_testing and not def_debug.is_empty():
						var cid: int = int(def_debug[0])
						def_override.resize(10)
						def_override.fill(cid)
						def_override_unique.append(cid)

					task_queue.append([
						atk_id,
						def_id,
						stage_idx,
						active_ground_combat,
						atk_override,
						def_override,
						atk_override_unique,
						def_override_unique,
					])

		var queue_size: int = task_queue.size()
		var chunk_summaries: Array = []
		chunk_summaries.resize(queue_size)

		var group_id: int = WorkerThreadPool.add_group_task(
			func(task_idx: int):
				var job: Array = task_queue[task_idx]
				var job_atk_id: int = job[0]
				var job_def_id: int = job[1]
				var job_stage: int = job[2]
				var is_ground: bool = job[3]
				var cached_atk_override: Array = job[4]
				var cached_def_override: Array = job[5]
				var cached_atk_unique: Array[int] = job[6]
				var cached_def_unique: Array[int] = job[7]

				var has_atk_override: bool = not cached_atk_override.is_empty()
				var has_def_override: bool = not cached_def_override.is_empty()
				var empty_callback := Callable()

				# Pre-seed card counters for all cards of both factions (zero .has() checks in the match loop!)
				var atk_card_games: Dictionary = {}
				var atk_card_wins: Dictionary = {}
				var def_card_games: Dictionary = {}
				var def_card_wins: Dictionary = {}

				for cid in gen_cache[job_atk_id]["all_faction_card_ids"]:
					atk_card_games[cid] = 0
					atk_card_wins[cid] = 0
				for cid in cached_atk_unique:
					atk_card_games[cid] = 0
					atk_card_wins[cid] = 0

				for cid in gen_cache[job_def_id]["all_faction_card_ids"]:
					def_card_games[cid] = 0
					def_card_wins[cid] = 0
				for cid in cached_def_unique:
					def_card_games[cid] = 0
					def_card_wins[cid] = 0

				var atk_wins: int = 0
				var atk_materiel_lost: int = 0
				var def_materiel_lost: int = 0

				# Per-worker thread-local RNG avoids global RNG mutex contention across workers
				var rng := RandomNumberGenerator.new()
				rng.randomize()
				var ai_scratch_rngs: Array = []
				if atk_ai_worlds > 0 or def_ai_worlds > 0:
					ai_scratch_rngs = [RandomNumberGenerator.new(), RandomNumberGenerator.new(), CombatSchema.create_rollout_scratch()]

				for i in range(iterations_per_matchup):
					var att_count: int = rng.randi_range(1, 5)
					var def_count: int = rng.randi_range(1, 5)

					var attacker_blueprint: Dictionary = GameStageGenerator.generate_faction_blueprint(job_atk_id, job_stage, att_count, is_ground, raw_factions, gen_cache, rng)
					var defender_blueprint: Dictionary = GameStageGenerator.generate_faction_blueprint(job_def_id, job_stage, def_count, is_ground, raw_factions, gen_cache, rng)

					var atk_deck: Array
					var atk_hand: Array
					var atk_unique: Array[int]
					if has_atk_override:
						atk_deck = cached_atk_override.duplicate()
						CombatSchema.shuffle_array(atk_deck, rng)
						atk_hand = GameStageGenerator.draw_hand_from_deck(atk_deck, 5)
						atk_unique = cached_atk_unique
					else:
						atk_deck = attacker_blueprint["combat_deck"]
						atk_hand = attacker_blueprint["cards_in_hand"]
						atk_unique = attacker_blueprint["unique_card_ids"]

					var def_deck: Array
					var def_hand: Array
					var def_unique: Array[int]
					if has_def_override:
						def_deck = cached_def_override.duplicate()
						CombatSchema.shuffle_array(def_deck, rng)
						def_hand = GameStageGenerator.draw_hand_from_deck(def_deck, 5)
						def_unique = cached_def_unique
					else:
						def_deck = defender_blueprint["combat_deck"]
						def_hand = defender_blueprint["cards_in_hand"]
						def_unique = defender_blueprint["unique_card_ids"]

					var atk_side: Array = CombatSchema.create_side("", job_atk_id, _build_match_units(attacker_blueprint["selected_units"]), atk_deck, atk_hand)
					var def_side: Array = CombatSchema.create_side("", job_def_id, _build_match_units(defender_blueprint["selected_units"]), def_deck, def_hand)
					var match_state: Array = CombatSchema.create_match_state(atk_side, def_side, flat_card_db, is_ground, rng)
					match_state[CombatSchema.M.GAME_STAGE] = job_stage

					var attacker_won: bool = SimCombatEngine.run_full_match(match_state, flat_card_db, empty_callback, atk_ai_worlds, def_ai_worlds, ai_scratch_rngs, atk_ai_mode, def_ai_mode)
					atk_materiel_lost += CombatUnitOps.calculate_destroyed_materiel(atk_side)
					def_materiel_lost += CombatUnitOps.calculate_destroyed_materiel(def_side)

					if attacker_won:
						atk_wins += 1
						for cid in atk_unique:
							atk_card_games[cid] += 1
							atk_card_wins[cid] += 1
						for cid in def_unique:
							def_card_games[cid] += 1
					else:
						for cid in atk_unique:
							atk_card_games[cid] += 1
						for cid in def_unique:
							def_card_games[cid] += 1
							def_card_wins[cid] += 1

				chunk_summaries[task_idx] = [
					job_stage,
					job_atk_id,
					job_def_id,
					iterations_per_matchup,
					atk_wins,
					atk_card_games,
					atk_card_wins,
					def_card_games,
					def_card_wins,
					atk_materiel_lost,
					def_materiel_lost,
				]

				_progress_mutex.lock()
				completed_chunks += 1
				_progress_mutex.unlock()
		, queue_size, simulation_workers)

		# Native blocking wait cleanly frees the WorkerThreadPool group task handle
		WorkerThreadPool.wait_for_group_task_completion(group_id)

		for chunk_summary in chunk_summaries:
			if chunk_summary != null:
				SimDataCompressor.merge_chunk_summary(summary_package, chunk_summary)

		chunk_summaries.clear()
		summary_package["meta"] = {
			"timestamp": Time.get_datetime_string_from_system(false, true),
			"iterations_per_matchup": iterations_per_matchup,
			"atk_ai_mode": atk_ai_mode,
			"atk_ai_worlds": atk_ai_worlds,
			"def_ai_mode": def_ai_mode,
			"def_ai_worlds": def_ai_worlds,
			"ai_label": _describe_ai_mode(atk_ai_mode, atk_ai_worlds, def_ai_mode, def_ai_worlds),
			"is_ground": active_ground_combat,
			"total_matches": queue_size * iterations_per_matchup,
			"elapsed_sec": float(Time.get_ticks_msec() - start_ms) / 1000.0,
		}
		SimDataCompressor.save_summary_package(summary_package, summary_path)

	var elapsed_sec: float = float(Time.get_ticks_msec() - start_ms) / 1000.0
	var matches_per_sec: float = float(total_matches_simulated) / max(0.001, elapsed_sec)
	print("\n============ THREADED MATRIX SIMULATION COMPLETE ============")
	print("Simulated %d matches in %.2fs (%.0f matches/sec)" % [total_matches_simulated, elapsed_sec, matches_per_sec])
	call_deferred("_on_mass_sim_worker_finished")


static func _describe_ai_mode(atk_mode: int, atk_worlds: int, def_mode: int, def_worlds: int) -> String:
	var atk_on: bool = (atk_mode != SimCombatEngine.CardAIMode.RANDOM and atk_worlds > 0)
	var def_on: bool = (def_mode != SimCombatEngine.CardAIMode.RANDOM and def_worlds > 0)
	if not atk_on and not def_on:
		return "Fast, No selection AI"
	if atk_on and def_on:
		if atk_mode == SimCombatEngine.CardAIMode.TIER2_NASH and def_mode == SimCombatEngine.CardAIMode.TIER2_NASH:
			return "Tier 3 Nash AI (%dw)" % atk_worlds
		return "Smart AI (%dw/%dw)" % [atk_worlds, def_worlds]
	if atk_on:
		return "Benchmark: ATK Tier 3 Nash AI (%dw) vs DEF No selection AI" % atk_worlds
	return "ATK No selection AI vs DEF Tier 3 Nash AI (%dw)" % def_worlds

#endregion

#region Single Combat simulation

## Runs a single, highly configurable battle sandbox with full step-by-step logging telemetry
## Config comes from single_combat_view.gd start_new_combat_btn_pressed
func run_single_logged_combat(config: Dictionary) -> void:
	print("🚨 run_single_logged_battle() is executing!")

	current_stage = get_current_stage()
	var active_ground_combat := is_ground_combat

	var global_pool: Array = FactionRegistry.FactionID.values()
	var input_atk_id: int = config.get("attacker_id", 999)
	var input_def_id: int = config.get("defender_id", 999)

	var current_atk_id: FactionRegistry.FactionID
	var current_def_id: FactionRegistry.FactionID

	var is_atk_random: bool = (input_atk_id == 999)
	var is_def_random: bool = (input_def_id == 999)

	if is_atk_random and is_def_random:
		current_atk_id = global_pool.pick_random() as FactionRegistry.FactionID
		var filtered_pool = global_pool.filter(func(f): return int(f) != int(current_atk_id))
		current_def_id = filtered_pool.pick_random() as FactionRegistry.FactionID
	elif is_atk_random and not is_def_random:
		current_def_id = input_def_id as FactionRegistry.FactionID
		var allowed_attackers = global_pool.filter(func(f): return int(f) != int(current_def_id))
		current_atk_id = allowed_attackers.pick_random() as FactionRegistry.FactionID
	elif not is_atk_random and is_def_random:
		current_atk_id = input_atk_id as FactionRegistry.FactionID
		var allowed_defenders = global_pool.filter(func(f): return int(f) != int(current_atk_id))
		current_def_id = allowed_defenders.pick_random() as FactionRegistry.FactionID
	else:
		current_atk_id = input_atk_id as FactionRegistry.FactionID
		current_def_id = input_def_id as FactionRegistry.FactionID

	_ensure_caches_ready()
	var raw_factions: Dictionary = _cached_factions_db
	var flat_card_db: Dictionary = _cached_flat_card_db
	var gen_cache: Dictionary = _cached_gen_cache

	var att_count: int = randi_range(1, 5)
	var def_count: int = randi_range(1, 5)

	var attacker_blueprint: Dictionary = GameStageGenerator.generate_faction_blueprint(current_atk_id, current_stage, att_count, active_ground_combat, raw_factions, gen_cache)
	var defender_blueprint: Dictionary = GameStageGenerator.generate_faction_blueprint(current_def_id, current_stage, def_count, active_ground_combat, raw_factions, gen_cache)

	if config.get("attacker_has_custom_units", false):
		_apply_custom_units(attacker_blueprint, raw_factions[current_atk_id].get("units", []), custom_attacker_units, active_ground_combat)
	if config.get("defender_has_custom_units", false):
		_apply_custom_units(defender_blueprint, raw_factions[current_def_id].get("units", []), custom_defender_units, active_ground_combat)

	var atk_debug_deck: Array = raw_factions.get(current_atk_id, {}).get("debug_deck", [])
	if not atk_debug_deck.is_empty():
		var debug_fill: Array = []
		debug_fill.resize(10)
		debug_fill.fill(atk_debug_deck[0])
		_apply_deck_override(attacker_blueprint, debug_fill)

	var def_debug_deck: Array = raw_factions.get(current_def_id, {}).get("debug_deck", [])
	if not def_debug_deck.is_empty():
		var debug_fill: Array = []
		debug_fill.resize(10)
		debug_fill.fill(def_debug_deck[0])
		_apply_deck_override(defender_blueprint, debug_fill)

	if use_custom_combat_decks:
		if not custom_attacker_combat_deck.is_empty():
			_apply_deck_override(attacker_blueprint, custom_attacker_combat_deck)
		if not custom_defender_combat_deck.is_empty():
			_apply_deck_override(defender_blueprint, custom_defender_combat_deck)

	attacker_starting_hand = attacker_blueprint["cards_in_hand"].duplicate()
	defender_starting_hand = defender_blueprint["cards_in_hand"].duplicate()

	var attacker_power: int = _calculate_units_weight(attacker_blueprint["selected_units"])
	var defender_power: int = _calculate_units_weight(defender_blueprint["selected_units"])

	var atk_name_string: String = FactionRegistry.get_faction_name(current_atk_id)
	var def_name_string: String = FactionRegistry.get_faction_name(current_def_id)

	attacker_faction_name = atk_name_string
	defender_faction_name = def_name_string

	var match_state: Array = _instantiate_match_state(
		attacker_blueprint,
		defender_blueprint,
		atk_name_string,
		def_name_string,
		current_atk_id,
		current_def_id,
		flat_card_db,
		active_ground_combat,
		true
	)
	match_state[CombatSchema.M.GAME_STAGE] = int(current_stage)

	var atk_side: Array = match_state[CombatSchema.M.ATTACKER]
	var def_side: Array = match_state[CombatSchema.M.DEFENDER]

	var logging_context := {
		"game_stage_string": GameStageGenerator.Stage.keys()[current_stage].capitalize(),
		"matchup_scale": _get_weighted_matchup_string(attacker_power, defender_power),
		"attacker_composition": _format_unit_composition_string(atk_side[CombatSchema.S.UNITS]),
		"defender_composition": _format_unit_composition_string(def_side[CombatSchema.S.UNITS]),
		"attacker_faction_id": current_atk_id,
		"defender_faction_id": current_def_id,
		"controller_ref": self
	}

	G_Logger.initialize_battle_logger(logging_context)

	G_Logger.engine_callback("cards_drawn_to_hand", [
		atk_side[CombatSchema.S.HAND],
		def_side[CombatSchema.S.HAND]
	])

	var ai_mode: int = int(config.get("ai_mode", single_combat_ai_mode))
	var ai_worlds: int = int(config.get("ai_worlds", single_combat_ai_worlds))
	var attacker_won: bool = SimCombatEngine.run_full_match(match_state, flat_card_db, G_Logger.engine_callback, ai_worlds, ai_worlds, [], ai_mode, ai_mode)
	G_Logger.finalize_battle_logger(attacker_won)


func _apply_custom_units(blueprint: Dictionary, faction_units: Array, custom_tiers: Array[int], ground_combat: bool) -> void:
	var custom_blueprints: Array = []
	for tier in custom_tiers:
		for unit_data in faction_units:
			if unit_data["tier"] == tier and ground_combat != unit_data.get("is_ship", false):
				custom_blueprints.append(unit_data)
				break
	blueprint["selected_units"] = custom_blueprints


func _apply_deck_override(blueprint: Dictionary, source_deck: Array) -> void:
	var deck: Array = source_deck.duplicate()
	deck.shuffle()
	blueprint["cards_in_hand"] = GameStageGenerator.draw_hand_from_deck(deck, 5)
	blueprint["combat_deck"] = deck

#endregion

#region Database Flattening

func _flatten_card_database(raw_db: Dictionary) -> Dictionary:
	var flat_db: Dictionary = {}
	for card_id in raw_db:
		var card: CardData = raw_db[card_id]

		assert(card.card_tier != CardData.CardTier.UNASSIGNED,
			"CRITICAL DATA ERROR: Card '%s' (ID: %d) has an unassigned or missing CardTier property!" % [card.card_name, card_id])

		var effects_list: Array = []

		for fx in card.general_ability:
			effects_list.append(_flatten_single_effect(fx, true, []))

		for fx in card.unit_ability:
			effects_list.append(_flatten_single_effect(fx, false, card.required_unit_types))

		flat_db[card_id] = [
			card.offence_icons,  # CombatSchema.CardField.OFFENCE
			card.defence_icons,  # CombatSchema.CardField.DEFENCE
			card.morale_icons,   # CombatSchema.CardField.MORALE
			effects_list,        # CombatSchema.CardField.EFFECTS
			card.card_tier,      # CombatSchema.CardField.TIER
		]
	return flat_db


func _flatten_single_effect(fx: CardEffect, is_general_ability: bool, req_unit_types: Array) -> Array:
	var raw_effect_type: int = int(fx.effect_type)
	var value_slot: Variant = fx.value
	var flattened_else_choices: Array = []

	if (raw_effect_type == CardData.EffectType.CHOICE or
		raw_effect_type == CardData.EffectType.CONDITIONAL or
		raw_effect_type == CardData.EffectType.DELAY_UNTIL_START_OF_DAMAGE_STEP or
		raw_effect_type == CardData.EffectType.DELAY_UNTIL_END_OF_DAMAGE_STEP or
		raw_effect_type == CardData.EffectType.DELAY_UNTIL_START_OF_NEXT_ROUND):

		var flattened_choices: Array = []
		var raw_choices = fx.choices

		if not raw_choices.is_empty():
			for sub_fx in raw_choices:
				if sub_fx != null:
					flattened_choices.append(_flatten_single_effect(sub_fx, is_general_ability, req_unit_types))

		value_slot = flattened_choices

		if raw_effect_type == CardData.EffectType.CONDITIONAL and not fx.else_choices.is_empty():
			for else_fx in fx.else_choices:
				if else_fx != null:
					flattened_else_choices.append(_flatten_single_effect(else_fx, is_general_ability, req_unit_types))
	else:
		if value_slot is Array:
			value_slot = 1
		else:
			value_slot = int(value_slot)

	var ability_block_type_id: int = CombatSchema.AbilityBlock.GENERAL if is_general_ability else CombatSchema.AbilityBlock.UNIT

	return [
		fx.effect_type,          # CombatSchema.Fx.TYPE
		fx.target_type,          # CombatSchema.Fx.TARGET
		value_slot,              # CombatSchema.Fx.VALUE
		fx.pool_type,            # CombatSchema.Fx.POOL
		ability_block_type_id,   # CombatSchema.Fx.ABILITY_BLOCK
		req_unit_types,          # CombatSchema.Fx.REQ_UNIT_TYPES
		fx.max_spend,            # CombatSchema.Fx.MAX_SPEND
		fx.condition_type,       # CombatSchema.Fx.CONDITION
		fx.destruction_mode,     # CombatSchema.Fx.DESTRUCTION_MODE
		fx.gain_token_type,      # CombatSchema.Fx.GAIN_TOKEN_TYPE
		flattened_else_choices,  # CombatSchema.Fx.ELSE_CHOICES
		fx.max_value,            # CombatSchema.Fx.MAX_VALUE
		fx.gain_per_unit_type,   # CombatSchema.Fx.GAIN_PER_UNIT_TYPE
		fx.gain_dice_type,       # CombatSchema.Fx.GAIN_DICE_TYPE
		fx.specific_unit_tier,   # CombatSchema.Fx.SPECIFIC_UNIT_TIER
	]

#endregion

#region Match State Helpers

func _instantiate_match_state(
	atk_blueprint: Dictionary,
	def_blueprint: Dictionary,
	atk_name: String,
	def_name: String,
	atk_faction_id: int,
	def_faction_id: int,
	flat_card_db: Dictionary,
	is_ground: bool,
	duplicate_decks: bool = true
) -> Array:
	var atk_units: Array[Array] = _build_match_units(atk_blueprint["selected_units"])
	var def_units: Array[Array] = _build_match_units(def_blueprint["selected_units"])
	var atk_deck: Array = atk_blueprint["combat_deck"].duplicate() if duplicate_decks else atk_blueprint["combat_deck"]
	var atk_hand: Array = atk_blueprint["cards_in_hand"].duplicate() if duplicate_decks else atk_blueprint["cards_in_hand"]
	var def_deck: Array = def_blueprint["combat_deck"].duplicate() if duplicate_decks else def_blueprint["combat_deck"]
	var def_hand: Array = def_blueprint["cards_in_hand"].duplicate() if duplicate_decks else def_blueprint["cards_in_hand"]

	var atk_side: Array = CombatSchema.create_side(atk_name, atk_faction_id, atk_units, atk_deck, atk_hand)
	var def_side: Array = CombatSchema.create_side(def_name, def_faction_id, def_units, def_deck, def_hand)
	return CombatSchema.create_match_state(atk_side, def_side, flat_card_db, is_ground, null)


func _build_match_units(selected_units: Array) -> Array[Array]:
	var runtime_units: Array[Array] = []
	runtime_units.resize(selected_units.size())
	for i in range(selected_units.size()):
		runtime_units[i] = CombatSchema.create_unit(selected_units[i])
	return runtime_units

#endregion

#region Matchup Helpers

func _calculate_units_weight(selected_units: Array) -> int:
	var total_weight := 0
	for unit in selected_units:
		total_weight += unit["combat_value"] + unit["health_value"] + unit["morale_value"]
	return total_weight


func _get_weighted_matchup_string(atk_weight: int, def_weight: int) -> String:
	var max_weight := float(max(atk_weight, def_weight))
	if max_weight == 0: return "Equal Matchup"

	var difference_pct = abs(atk_weight - def_weight) / max_weight

	if difference_pct <= 0.25:
		return "Equal Matchup (Power: %d vs %d)" % [atk_weight, def_weight]
	elif atk_weight > def_weight:
		return "AttLarger (Power: %d vs %d)" % [atk_weight, def_weight]
	else:
		return "AttSmaller (Power: %d vs %d)" % [atk_weight, def_weight]

#endregion

#region Basic Helper functions

func _format_unit_composition_string(units: Array) -> String:
	if units.is_empty():
		return "None"

	var counts: Dictionary = {}
	for u in units:
		var u_name: String = u[CombatSchema.U.NAME]
		if counts.has(u_name):
			counts[u_name] += 1
		else:
			counts[u_name] = 1

	var items: Array[String] = []
	for unit_name in counts:
		items.append("%dx %s" % [counts[unit_name], unit_name])

	return ", ".join(items)


func _print_cards_drawn(atk_drawn_ids: Array, def_drawn_ids: Array) -> void:
	print("\n=== PHASE 1.5: DRAWING COMBAT HANDS ===")
	print("Attacker Draws:")
	for card_id in atk_drawn_ids:
		var card: CardData = card_db.get(card_id)
		var card_name: String = card.card_name if card != null else "Card #" + str(card_id)
		print("  - " + card_name)

	print("")

	print("Defender Draws:")
	for card_id in def_drawn_ids:
		var card: CardData = card_db.get(card_id)
		var card_name: String = card.card_name if card != null else "Card #" + str(card_id)
		print("  - " + card_name)
	print("=======================================")


func get_card_metadata(card_id: int, property_name: String) -> Variant:
	if not card_db.has(card_id):
		push_error("Metadata Error: Card ID %d not found." % card_id)
		return null

	var card: CardData = card_db[card_id]
	if not property_name in card:
		push_error("Metadata Error: Property '%s' does not exist on CardData." % property_name)
		return null

	var value: Variant = card.get(property_name)
	if property_name == "required_unit_types" and value is int:
		return CardData.UnitType.keys()[value].capitalize()

	return value


func get_current_stage() -> GameStageGenerator.Stage:
	if is_random_stage:
		return randi_range(0, max_stage_index) as GameStageGenerator.Stage

	return debug_stage

#endregion
