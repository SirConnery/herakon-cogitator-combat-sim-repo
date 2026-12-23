extends Node
class_name SimController


#region Mass Combat Sim variables
# ─── RUN MODE CONFIGURATION ───
var iterations_per_matchup: int = 10000
@export_range(1, 24) var simulation_workers := 20
@export var simulate_void: bool = false
const CHUNK_BATCH_SIZE: int = 64

# ─── MATRIX BATCH CONFIGURATION ───
var factions_to_sim: Array[FactionRegistry.FactionID] = [
	FactionRegistry.FactionID.SPACE_MARINES,
	FactionRegistry.FactionID.CHAOS_SPACE_MARINES,
	FactionRegistry.FactionID.ORKS,
	FactionRegistry.FactionID.ELDAR,
	FactionRegistry.FactionID.IMPERIAL_GUARD,
	FactionRegistry.FactionID.TYRANIDS,
	FactionRegistry.FactionID.NECRONS,
	FactionRegistry.FactionID.TAU_EMPIRE,
]

#endregion

#region Single Combat variables
# ─── ENVIRONMENT & FORMATS ───
var is_random_stage := true
var debug_stage: GameStageGenerator.Stage = GameStageGenerator.Stage.LATE
var random_combat_type: bool = false
var is_ground_combat := true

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

## High-speed round-robin matrix simulation.
var total_chunks: int = 0
var completed_chunks: int = 0

func run_mass_combat_simulation() -> void:
	_ensure_caches_ready()
	WorkerThreadPool.add_task(_execute_simulation_heavy_lifting)

@warning_ignore("confusable_capture_reassignment")
func _execute_simulation_heavy_lifting() -> void:
	_ensure_caches_ready()
	var raw_factions: Dictionary = _cached_factions_db
	var flat_card_db: Dictionary = _cached_flat_card_db
	var gen_cache: Dictionary = _cached_gen_cache
	var exporter := SimDataExporter.new()

	completed_chunks = 0
	var active_theaters: Array[bool] = [true]
	if simulate_void:
		active_theaters.append(false)

	var matchups_per_stage: int = factions_to_sim.size() * max(0, factions_to_sim.size() - 1)
	total_chunks = active_theaters.size() * 3 * matchups_per_stage

	print("============ STARTING THREADED MATRIX SIMULATION ============")

	for active_ground_combat in active_theaters:
		var file_suffix := "ground" if active_ground_combat else "void"
		exporter.file_path_binary = "res://export/raw_data/simulation_%s_data.dat" % file_suffix
		exporter.clear_previous_data()

		# Compile queue using flat arrays
		# Layout: [atk_id, def_id, current_stage, active_ground_combat, atk_override, def_override]
		var task_queue: Array[Array] = []

		for stage_idx in [0, 1, 2]:
			for atk_id in factions_to_sim:
				for def_id in factions_to_sim:
					if atk_id == def_id:
						continue

					var atk_profile: Dictionary = raw_factions.get(atk_id, {})
					var def_profile: Dictionary = raw_factions.get(def_id, {})
					var atk_debug: Array = atk_profile.get("debug_deck", [])
					var def_debug: Array = def_profile.get("debug_deck", [])

					var atk_override: Array = []
					if GameStageGenerator.use_debug_deck_for_testing and not atk_debug.is_empty():
						atk_override.resize(10)
						atk_override.fill(atk_debug[0])

					var def_override: Array = []
					if GameStageGenerator.use_debug_deck_for_testing and not def_debug.is_empty():
						def_override.resize(10)
						def_override.fill(def_debug[0])

					task_queue.append([
						atk_id,
						def_id,
						stage_idx,
						active_ground_combat,
						atk_override,
						def_override
					])

		# Execute and flush in bounded batches so scaling to 16 factions caps peak RAM
		var final_match_index := 0
		var queue_size: int = task_queue.size()
		var batch_start := 0

		while batch_start < queue_size:
			var batch_count: int = min(CHUNK_BATCH_SIZE, queue_size - batch_start)
			var batch_results_buffer: Array = []
			batch_results_buffer.resize(batch_count)

			var group_id = WorkerThreadPool.add_group_task(
				func(local_idx: int):
					var job: Array = task_queue[batch_start + local_idx]
					var local_matches: Array = []
					local_matches.resize(iterations_per_matchup)

					var job_atk_id: int = job[0]
					var job_def_id: int = job[1]
					var job_stage: int  = job[2]
					var is_ground: bool = job[3]
					var cached_atk_override: Array = job[4]
					var cached_def_override: Array = job[5]

					for i in range(iterations_per_matchup):
						var att_count := randi_range(1, 5)
						var def_count := randi_range(1, 5)

						var attacker_blueprint: Dictionary = GameStageGenerator.generate_faction_blueprint(job_atk_id, job_stage, att_count, is_ground, raw_factions, gen_cache)
						var defender_blueprint: Dictionary = GameStageGenerator.generate_faction_blueprint(job_def_id, job_stage, def_count, is_ground, raw_factions, gen_cache)

						if not cached_atk_override.is_empty():
							var running_deck := cached_atk_override.duplicate()
							running_deck.shuffle()
							attacker_blueprint["cards_in_hand"] = GameStageGenerator.draw_hand_from_deck(running_deck, 5)
							attacker_blueprint["combat_deck"] = running_deck

						if not cached_def_override.is_empty():
							var running_deck := cached_def_override.duplicate()
							running_deck.shuffle()
							defender_blueprint["cards_in_hand"] = GameStageGenerator.draw_hand_from_deck(running_deck, 5)
							defender_blueprint["combat_deck"] = running_deck

						# Immutable start-of-combat card pool snapshot for win-rate analytics
						var combat_start_atk_pool: Array = attacker_blueprint["combat_deck"] + attacker_blueprint["cards_in_hand"]
						var combat_start_def_pool: Array = defender_blueprint["combat_deck"] + defender_blueprint["cards_in_hand"]

						var match_state: Dictionary = _instantiate_match_state(attacker_blueprint, defender_blueprint, false)
						match_state["card_db"] = flat_card_db
						match_state["is_ground_combat"] = is_ground
						match_state[SimCombatEngine.Side.ATTACKER]["faction_id"] = job_atk_id
						match_state[SimCombatEngine.Side.DEFENDER]["faction_id"] = job_def_id
						match_state[SimCombatEngine.Side.ATTACKER]["name"] = ""
						match_state[SimCombatEngine.Side.DEFENDER]["name"] = ""

						var attacker_won: bool = SimCombatEngine.run_full_match(match_state, flat_card_db, Callable())

						local_matches[i] = [
							job_stage,
							job_atk_id,
							job_def_id,
							attacker_won,
							combat_start_atk_pool,
							combat_start_def_pool
						]

					batch_results_buffer[local_idx] = local_matches
					completed_chunks += 1
			, batch_count, simulation_workers)

			while not WorkerThreadPool.is_group_task_completed(group_id):
				OS.delay_msec(1)

			# Single-threaded batch flush to disk and release memory before next batch
			for pairing_chunk in batch_results_buffer:
				if pairing_chunk != null:
					for match_record in pairing_chunk:
						exporter.log_match(
							final_match_index,
							match_record[0],
							match_record[1],
							match_record[2],
							match_record[3],
							match_record[4],
							match_record[5]
						)
						final_match_index += 1

			exporter.flush_to_disk()
			batch_results_buffer.clear()
			batch_start += batch_count

	print("\n============ THREADED MATRIX SIMULATION COMPLETE ============")
	G_SimEvents.emit_signal.call_deferred("mass_sim_completed")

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

	var att_count := randi_range(1, 5)
	var def_count := randi_range(1, 5)

	var attacker_blueprint: Dictionary = GameStageGenerator.generate_faction_blueprint(current_atk_id, current_stage, att_count, active_ground_combat, raw_factions, gen_cache)
	var defender_blueprint: Dictionary = GameStageGenerator.generate_faction_blueprint(current_def_id, current_stage, def_count, active_ground_combat, raw_factions, gen_cache)

	# Override custom unit compositions
	if config.get("attacker_has_custom_units", false):
		var custom_atk_blueprints: Array = []
		var faction_units: Array = raw_factions[current_atk_id].get("units", [])
		for tier in custom_attacker_units:
			for unit_data in faction_units:
				if unit_data["tier"] == tier and active_ground_combat != unit_data.get("is_ship", false):
					custom_atk_blueprints.append(unit_data)
					break
		attacker_blueprint["selected_units"] = custom_atk_blueprints

	if config.get("defender_has_custom_units", false):
		var custom_def_blueprints: Array = []
		var faction_units: Array = raw_factions[current_def_id].get("units", [])
		for tier in custom_defender_units:
			for unit_data in faction_units:
				if unit_data["tier"] == tier and active_ground_combat != unit_data.get("is_ship", false):
					custom_def_blueprints.append(unit_data)
					break
		defender_blueprint["selected_units"] = custom_def_blueprints

	# Resolve faction-specific debug deck overrides
	var atk_debug_deck: Array = raw_factions.get(current_atk_id, {}).get("debug_deck", [])
	if not atk_debug_deck.is_empty():
		var new_deck: Array = []
		new_deck.resize(10)
		new_deck.fill(atk_debug_deck[0])
		new_deck.shuffle()
		attacker_blueprint["cards_in_hand"] = GameStageGenerator.draw_hand_from_deck(new_deck, 5)
		attacker_blueprint["combat_deck"] = new_deck

	var def_debug_deck: Array = raw_factions.get(current_def_id, {}).get("debug_deck", [])
	if not def_debug_deck.is_empty():
		var new_deck: Array = []
		new_deck.resize(10)
		new_deck.fill(def_debug_deck[0])
		new_deck.shuffle()
		defender_blueprint["cards_in_hand"] = GameStageGenerator.draw_hand_from_deck(new_deck, 5)
		defender_blueprint["combat_deck"] = new_deck

	# Override custom testing decks
	if use_custom_combat_decks:
		if not custom_attacker_combat_deck.is_empty():
			var custom_atk_deck: Array = custom_attacker_combat_deck.duplicate()
			custom_atk_deck.shuffle()
			attacker_blueprint["cards_in_hand"] = GameStageGenerator.draw_hand_from_deck(custom_atk_deck, 5)
			attacker_blueprint["combat_deck"] = custom_atk_deck

		if not custom_defender_combat_deck.is_empty():
			var custom_def_deck: Array = custom_defender_combat_deck.duplicate()
			custom_def_deck.shuffle()
			defender_blueprint["cards_in_hand"] = GameStageGenerator.draw_hand_from_deck(custom_def_deck, 5)
			defender_blueprint["combat_deck"] = custom_def_deck

	attacker_starting_hand = attacker_blueprint["cards_in_hand"].duplicate()
	defender_starting_hand = defender_blueprint["cards_in_hand"].duplicate()

	var attacker_power: int = _calculate_units_weight(attacker_blueprint["selected_units"])
	var defender_power: int = _calculate_units_weight(defender_blueprint["selected_units"])

	var match_state: Dictionary = _instantiate_match_state(attacker_blueprint, defender_blueprint, true)
	match_state["card_db"] = flat_card_db
	match_state["is_ground_combat"] = active_ground_combat
	match_state[SimCombatEngine.Side.ATTACKER]["faction_id"] = current_atk_id
	match_state[SimCombatEngine.Side.DEFENDER]["faction_id"] = current_def_id

	var atk_profile = raw_factions.get(current_atk_id)
	var def_profile = raw_factions.get(current_def_id)
	var atk_name_string: String = atk_profile.get("name", FactionRegistry.FactionID.keys()[current_atk_id])
	var def_name_string: String = def_profile.get("name", FactionRegistry.FactionID.keys()[current_def_id])

	attacker_faction_name = atk_name_string
	defender_faction_name = def_name_string

	match_state[SimCombatEngine.Side.ATTACKER]["name"] = atk_name_string
	match_state[SimCombatEngine.Side.DEFENDER]["name"] = def_name_string

	var logging_context := {
		"game_stage_string": GameStageGenerator.Stage.keys()[current_stage].capitalize(),
		"matchup_scale": _get_weighted_matchup_string(attacker_power, defender_power),
		"attacker_composition": _format_unit_composition_string(match_state[SimCombatEngine.Side.ATTACKER]["units"]),
		"defender_composition": _format_unit_composition_string(match_state[SimCombatEngine.Side.DEFENDER]["units"]),
		"attacker_faction_id": current_atk_id,
		"defender_faction_id": current_def_id,
		"controller_ref": self
	}

	G_Logger.initialize_battle_logger(logging_context)

	G_Logger.engine_callback("cards_drawn_to_hand", [
		match_state[SimCombatEngine.Side.ATTACKER]["cards_in_hand"],
		match_state[SimCombatEngine.Side.DEFENDER]["cards_in_hand"]
	])

	var attacker_won: bool = SimCombatEngine.run_full_match(match_state, flat_card_db, G_Logger.engine_callback)
	G_Logger.finalize_battle_logger(attacker_won)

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
			effects_list         # CombatSchema.CardField.EFFECTS
		]
	return flat_db


func _flatten_single_effect(fx: CardEffect, is_general_ability: bool, req_unit_types: Array) -> Array:
	var raw_effect_type: int = int(fx.effect_type)
	var value_slot: Variant = fx.value
	var flattened_else_choices: Array = []

	if (raw_effect_type == CardData.EffectType.CHOICE or
		raw_effect_type == CardData.EffectType.CONDITIONAL or
		raw_effect_type == CardData.EffectType.DELAY_UNTIL_START_OF_DAMAGE_STEP or
		raw_effect_type == CardData.EffectType.DELAY_UNTIL_END_OF_DAMAGE_STEP):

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

func _instantiate_match_state(atk_blueprint: Dictionary, def_blueprint: Dictionary, duplicate_decks: bool = true) -> Dictionary:
	var atk_units: Array[Array] = _build_match_units(atk_blueprint["selected_units"])
	var def_units: Array[Array] = _build_match_units(def_blueprint["selected_units"])

	return {
		SimCombatEngine.Side.ATTACKER: {
			"name": "Attacker",
			"upgrade_deck": atk_blueprint["upgrade_deck"].duplicate() if duplicate_decks else atk_blueprint["upgrade_deck"],
			"combat_deck": atk_blueprint["combat_deck"].duplicate() if duplicate_decks else atk_blueprint["combat_deck"],
			"cards_in_hand": atk_blueprint["cards_in_hand"].duplicate() if duplicate_decks else atk_blueprint["cards_in_hand"],
			"play_area": [0, 0, 0],
			"units": atk_units
		},
		SimCombatEngine.Side.DEFENDER: {
			"name": "Defender",
			"upgrade_deck": def_blueprint["upgrade_deck"].duplicate() if duplicate_decks else def_blueprint["upgrade_deck"],
			"combat_deck": def_blueprint["combat_deck"].duplicate() if duplicate_decks else def_blueprint["combat_deck"],
			"cards_in_hand": def_blueprint["cards_in_hand"].duplicate() if duplicate_decks else def_blueprint["cards_in_hand"],
			"play_area": [0, 0, 0],
			"units": def_units
		}
	}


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
