extends Control

const ITERATION_PRESETS: Array[int] = [100, 250, 500, 1000, 2500, 5000, 10000, 20000]
const DEFAULT_ITERATIONS: int = 250

enum CardAIPreset {
	RANDOM_FAST = 0,
	TIER3_BOTH_FAST = 1,
	BENCH_TIER3_VS_RANDOM = 2,
}

@onready var iterations_select_btn: OptionButton = %IterationsSelectBtn
@onready var card_ai_select_btn: OptionButton = %CardAISelectBtn
@onready var select_all_factions_btn: Button = %SelectAllFactionsBtn
@onready var clear_all_factions_btn: Button = %ClearAllFactionsBtn
@onready var factions_grid: GridContainer = %FactionsGrid
@onready var match_summary_label: Label = %MatchSummaryLabel
@onready var simulate_mass_combat_btn: Button = %SimulateMassCombatBtn
@onready var mass_sim_progress_bar: ProgressBar = %MassSimProgressBar

@onready var ui: UI = owner

var sim: SimController
var ui_refresh_timer: Timer
var _faction_checkboxes: Dictionary = {}
var _is_sim_running: bool = false
var _is_web: bool = OS.has_feature("web")


func _ready() -> void:
	init_connections()
	setup_heartbeat_timer()
	_populate_iteration_presets()
	_populate_card_ai_presets()
	_populate_faction_checkboxes()
	if _is_web:
		simulate_mass_combat_btn.tooltip_text = "Mass simulation is only available in local builds."
	_update_match_summary()


func init_connections() -> void:
	simulate_mass_combat_btn.pressed.connect(simulate_mass_combat_btn_pressed)
	iterations_select_btn.item_selected.connect(_on_iterations_selected)
	card_ai_select_btn.item_selected.connect(_on_card_ai_selected)
	select_all_factions_btn.pressed.connect(_on_select_all_factions_pressed)
	clear_all_factions_btn.pressed.connect(_on_clear_all_factions_pressed)
	G_SimEvents.mass_sim_completed.connect(_on_mass_sim_completed)


func setup_heartbeat_timer() -> void:
	# Create a dedicated UI polling timer childed completely inside this view
	ui_refresh_timer = Timer.new()
	ui_refresh_timer.wait_time = 1.5 # Check progress every 1.5 seconds
	ui_refresh_timer.timeout.connect(_on_ui_refresh_timer_timeout)
	add_child(ui_refresh_timer)


func _populate_iteration_presets() -> void:
	iterations_select_btn.clear()
	var default_idx: int = 0
	for i in range(ITERATION_PRESETS.size()):
		var count: int = ITERATION_PRESETS[i]
		iterations_select_btn.add_item(_format_int(count), count)
		if count == DEFAULT_ITERATIONS:
			default_idx = i
	iterations_select_btn.select(default_idx)


func _populate_card_ai_presets() -> void:
	card_ai_select_btn.clear()
	card_ai_select_btn.add_item("Fast (Random)", CardAIPreset.RANDOM_FAST)
	card_ai_select_btn.add_item("Tier 3 — Both Sides Fast (Nash + Choices)", CardAIPreset.TIER3_BOTH_FAST)
	card_ai_select_btn.add_item("Benchmark: Tier 3 Atk vs Random Def", CardAIPreset.BENCH_TIER3_VS_RANDOM)
	card_ai_select_btn.select(1)


## Returns PackedInt32Array([atk_mode, atk_worlds, def_mode, def_worlds])
func _get_selected_card_ai_config() -> PackedInt32Array:
	match card_ai_select_btn.get_selected_id():
		CardAIPreset.TIER3_BOTH_FAST:
			return PackedInt32Array([SimCombatEngine.CardAIMode.TIER2_NASH, 5, SimCombatEngine.CardAIMode.TIER2_NASH, 5])
		CardAIPreset.BENCH_TIER3_VS_RANDOM:
			return PackedInt32Array([SimCombatEngine.CardAIMode.TIER2_NASH, 5, SimCombatEngine.CardAIMode.RANDOM, 0])
		_:
			return PackedInt32Array([SimCombatEngine.CardAIMode.RANDOM, 0, SimCombatEngine.CardAIMode.RANDOM, 0])


func _on_card_ai_selected(_index: int) -> void:
	_update_match_summary()


func _populate_faction_checkboxes() -> void:
	for child in factions_grid.get_children():
		child.queue_free()
	_faction_checkboxes.clear()

	for raw_fid in FactionRegistry.FactionID.values():
		var fid: int = int(raw_fid)
		var faction_name: String = FactionRegistry.get_faction_name(fid)

		var cb := CheckBox.new()
		cb.text = faction_name
		cb.button_pressed = true
		cb.toggled.connect(_on_faction_checkbox_toggled)
		factions_grid.add_child(cb)
		_faction_checkboxes[fid] = cb


func _get_selected_factions() -> Array[FactionRegistry.FactionID]:
	var selected: Array[FactionRegistry.FactionID] = []
	for raw_fid in FactionRegistry.FactionID.values():
		var fid: int = int(raw_fid)
		var cb: CheckBox = _faction_checkboxes.get(fid, null)
		if cb != null and cb.button_pressed:
			selected.append(fid as FactionRegistry.FactionID)
	return selected


func _get_selected_iterations() -> int:
	var selected_id: int = iterations_select_btn.get_selected_id()
	return selected_id if selected_id > 0 else DEFAULT_ITERATIONS


func _on_iterations_selected(_index: int) -> void:
	_update_match_summary()


func _on_faction_checkbox_toggled(_pressed: bool) -> void:
	_update_match_summary()


func _on_select_all_factions_pressed() -> void:
	for cb in _faction_checkboxes.values():
		cb.set_pressed_no_signal(true)
	_update_match_summary()


func _on_clear_all_factions_pressed() -> void:
	for cb in _faction_checkboxes.values():
		cb.set_pressed_no_signal(false)
	_update_match_summary()


func _set_config_controls_disabled(is_disabled: bool) -> void:
	iterations_select_btn.disabled = is_disabled
	card_ai_select_btn.disabled = is_disabled
	select_all_factions_btn.disabled = is_disabled
	clear_all_factions_btn.disabled = is_disabled
	for cb in _faction_checkboxes.values():
		cb.disabled = is_disabled


func _update_match_summary() -> void:
	var selected_count: int = _get_selected_factions().size()
	var iters: int = _get_selected_iterations()

	if selected_count < 2:
		match_summary_label.text = "Select at least 2 factions to run a mass simulation."
		simulate_mass_combat_btn.disabled = true
		return

	var theater_count: int = 2 if (sim != null and sim.simulate_void) else 1
	var matchups: int = theater_count * 3 * selected_count * (selected_count - 1)
	var total_matches: int = matchups * iters
	var summary_text: String = "%d factions • 3 stages • %s/matchup = %s total matches" % [
		selected_count,
		_format_int(iters),
		_format_int(total_matches)
	]
	var ai_cfg: PackedInt32Array = _get_selected_card_ai_config()
	if ai_cfg[1] > 0 or ai_cfg[3] > 0:
		summary_text += " • %s" % card_ai_select_btn.get_item_text(card_ai_select_btn.selected)
		if iters > 1000:
			summary_text += "\n(Tip: 100–500 matches/matchup recommended for Smart AI speed)"
	if _is_web:
		summary_text += "\n(Mass simulation is disabled in web builds — local desktop only)"
	match_summary_label.text = summary_text
	simulate_mass_combat_btn.disabled = _is_sim_running or _is_web


func simulate_mass_combat_btn_pressed() -> void:
	if _is_web or sim == null:
		return

	var selected_factions: Array[FactionRegistry.FactionID] = _get_selected_factions()
	if selected_factions.size() < 2:
		return

	var ai_cfg: PackedInt32Array = _get_selected_card_ai_config()
	sim.factions_to_sim = selected_factions
	sim.iterations_per_matchup = _get_selected_iterations()
	sim.mass_atk_ai_mode = ai_cfg[0]
	sim.mass_atk_ai_worlds = ai_cfg[1]
	sim.mass_def_ai_mode = ai_cfg[2]
	sim.mass_def_ai_worlds = ai_cfg[3]

	_is_sim_running = true
	_set_config_controls_disabled(true)
	mass_sim_progress_bar.value = 0
	mass_sim_progress_bar.max_value = 100
	simulate_mass_combat_btn.disabled = true

	# Pass execution up to the orchestrator, then start ticking visually
	ui.start_mass_combat_sim()
	ui_refresh_timer.start()


func _on_ui_refresh_timer_timeout() -> void:
	if sim and sim.total_chunks > 0:
		update_mass_sim_progress_bar(sim.completed_chunks, sim.total_chunks)


func update_mass_sim_progress_bar(current_progress: int, total_progress: int) -> void:
	mass_sim_progress_bar.max_value = total_progress
	mass_sim_progress_bar.value = current_progress


func _on_mass_sim_completed() -> void:
	ui_refresh_timer.stop()
	if sim:
		update_mass_sim_progress_bar(sim.total_chunks, sim.total_chunks)

	_is_sim_running = false
	_set_config_controls_disabled(false)
	_update_match_summary()


static func _format_int(value: int) -> String:
	var s: String = str(value)
	var out: String = ""
	var count: int = 0
	for i in range(s.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			out = "," + out
		out = s[i] + out
		count += 1
	return out
