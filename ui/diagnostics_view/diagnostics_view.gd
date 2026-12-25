extends Control
class_name DiagnosticsView

# --- SCENE REFERENCES ---
const FACTION_BAR_SCENE_H := preload("uid://lxbnnqywg5un")
const FACTION_BAR_SCENE_V := preload("uid://bpwm0ac0xfcbw")
const MATCHUP_OVERALL_PANEL_SCENE = preload("uid://cu1crqrtqyfop")
const FACTION_TAB_SCENE = preload("uid://n4uue0fn6735")
const CARDS_ALL_FACTIONS_TOP_TEN = preload("uid://4jdu0mca08bf")

# --- UI ELEMENT NODES (Scene Unique Names) ---
@export_group("Global Win Rates")
@onready var overall_faction_winrates: VBoxContainer = %OverallWinrates
@onready var attacker_win_rates: VBoxContainer = %AttackerWinRates
@onready var defender_win_rates: VBoxContainer = %DefenderWinRates

@export_group("Early Stage Win Rates")
@onready var overall_early_stage_win_rates: VBoxContainer = %OverallEarlyStageWinRates
@onready var attacker_early_stage_win_rates: VBoxContainer = %AttackerEarlyStageWinRates
@onready var defender_early_stage_win_rates: VBoxContainer = %DefenderEarlyStageWinRates

@export_group("Middle Stage Win Rates")
@onready var overall_middle_stage_win_rates: VBoxContainer = %OverallMiddleStageWinRates
@onready var attacker_middle_stage_win_rates: VBoxContainer = %AttackerMiddleStageWinRates
@onready var defender_middle_stage_win_rates: VBoxContainer = %DefenderMiddleStageWinRates

@export_group("Late Stage Win Rates")
@onready var overall_late_stage_win_rates: VBoxContainer = %OverallLateStageWinRates
@onready var attacker_late_stage_win_rates: VBoxContainer = %AttackerLateStageWinRates
@onready var defender_late_stage_win_rates: VBoxContainer = %DefenderLateStageWinRates

# -- MATCHUP NODES ---
@export_group("Matchup Matrix Containers")
@onready var matchups_overall_values: VBoxContainer = %MatchupsOverallValues
@onready var matchups_overall_attacker_values: VBoxContainer = %MatchupsOverallAttackerValues
@onready var matchups_overall_defender_values: VBoxContainer = %MatchupsOverallDefenderValues

@onready var matchups_early_stage_overall_values: VBoxContainer = %MatchupsEarlyStageOverallValues
@onready var matchups_middle_stage_overall_values: VBoxContainer = %MatchupsMiddleStageOverallValues
@onready var matchups_late_stage_overall_values: VBoxContainer = %MatchupsLateStageOverallValues

@onready var matchups_early_stage_attacker_values: VBoxContainer = %MatchupsEarlyStageAttackerValues
@onready var matchups_middle_stage_attacker_values: VBoxContainer = %MatchupsMiddleStageAttackerValues
@onready var matchups_late_stage_attacker_values: VBoxContainer = %MatchupsLateStageAttackerValues

@onready var matchups_early_stage_defender_values: VBoxContainer = %MatchupsEarlyStageDefenderValues
@onready var matchups_middle_stage_defender_values: VBoxContainer = %MatchupsMiddleStageDefenderValues
@onready var matchups_late_stage_defender_values: VBoxContainer = %MatchupsLateStageDefenderValues

# -- CARD NODES ---
@export_group("Card Performance Containers")
@onready var cards_add_factions_tab: TabContainer = %CardsAddFactionsTab

# -- MATERIEL LOST TAB ---
@onready var materiel_lost_tab: MaterielLostTab = %MaterielLost

# -- COMPARE TAB ---
@onready var compare_tab: CompareTab = %Compare


# --- CONTROLLER REFS ---
@onready var ui: UI = owner
var sim_controller: SimController

var data_processed := false

func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)

func _on_visibility_changed() -> void:
	if visible:
		populate_diagnostics_dashboard()


func populate_diagnostics_dashboard() -> void:
	if ui == null or ui.sim_controller == null:
		return
		
	if data_processed:
		return
	
	sim_controller = ui.sim_controller
	var binary_path := "res://export/simulation_summary_data.dat"
	
	# Kept only your hard scene containers and tab sheets here to protect structural elements
	var all_containers: Array[Control] = [
		overall_faction_winrates, attacker_win_rates, defender_win_rates,
		overall_early_stage_win_rates, attacker_early_stage_win_rates, defender_early_stage_win_rates,
		overall_middle_stage_win_rates, attacker_middle_stage_win_rates, defender_middle_stage_win_rates,
		overall_late_stage_win_rates, attacker_late_stage_win_rates, defender_late_stage_win_rates,
		matchups_overall_values, matchups_overall_attacker_values, matchups_overall_defender_values,
		matchups_early_stage_overall_values, matchups_middle_stage_overall_values, matchups_late_stage_overall_values,
		matchups_early_stage_attacker_values, matchups_middle_stage_attacker_values, matchups_late_stage_attacker_values,
		matchups_early_stage_defender_values, matchups_middle_stage_defender_values, matchups_late_stage_defender_values,
		cards_add_factions_tab
	]
	for container in all_containers:
		if container != null:
			UI_Utils.clear_children(container)
		
	# WEB COMPATIBILITY FIX: Bypass FileAccess.file_exists() which returns false inside .pck web bundles.
	var file = FileAccess.open(binary_path, FileAccess.READ)
	
	# Safely abort if the file doesn't exist or isn't baked into the build yet
	if file == null:
		push_error("❌ Diagnostics View Error: Unable to open data stream at: " + binary_path)
		return

	# Lock the calculation execution gate only after confirming the stream is active
	data_processed = true

	# 2. INITIALIZE TRACKING DATA STRUCTURE FOR LEADERBOARDS
	var matrix_cache := {}
	for stage_idx in [-1, 0, 1, 2]:
		matrix_cache[stage_idx] = {}
		for f_id in sim_controller.factions_to_sim:
			matrix_cache[stage_idx][f_id] = {
				"atk_wins": 0, "atk_games": 0,
				"def_wins": 0, "def_games": 0
			}

	# Multi-Stage Cross-Faction Matchup Tracking Matrix Initialization
	var head_to_head_matrix := {}
	for stage_idx in [-1, 0, 1, 2]:
		head_to_head_matrix[stage_idx] = {}
		for f_id in sim_controller.factions_to_sim:
			head_to_head_matrix[stage_idx][f_id] = {}
			for enemy_id in sim_controller.factions_to_sim:
				if f_id != enemy_id:
					head_to_head_matrix[stage_idx][f_id][enemy_id] = {
						"atk_wins": 0, "atk_games": 0,
						"def_wins": 0, "def_games": 0
					}

	# ─── MULTI-LANE CARD PERFORMANCE CACHE INITIALIZATION ───
	var card_stats_cache := {} 
	card_stats_cache[-1] = {} # Global/Overall matrix tracking
	for f_id in sim_controller.factions_to_sim:
		card_stats_cache[f_id] = {}

	# ─── INITIALIZE CARD MATCHUP TRACKING MATRIX MAP ───
	var card_matchup_cache := {} # Schema: player_faction -> card_id -> enemy_faction -> stats
	for f_id in sim_controller.factions_to_sim:
		card_matchup_cache[f_id] = {}

	# ==============================================================================
	# 3. HIGH-SPEED SUMMARY CONTRACT EXTRACTION LAYER
	# ==============================================================================
	# Replaces the massive parsing loop pass with an instant single-frame unpack.
	var summary_package = file.get_var()
	file.close()

	if summary_package is Dictionary:
		matrix_cache = summary_package.get("matrix_cache", matrix_cache)
		head_to_head_matrix = summary_package.get("head_to_head_matrix", head_to_head_matrix)
		card_stats_cache = summary_package.get("card_stats_cache", card_stats_cache)
		card_matchup_cache = summary_package.get("card_matchup_cache", card_matchup_cache)
	else:
		push_error("❌ Diagnostics View Error: Summary data package structure is corrupted or invalid.")
		return

	# Resolve the exact faction list present in the loaded summary file (supports custom subset sims)
	var active_factions: Array[int] = []
	var saved_factions = summary_package.get("factions_simulated", [])
	if saved_factions is Array and not saved_factions.is_empty():
		for raw_f_id in saved_factions:
			active_factions.append(int(raw_f_id))
	else:
		for raw_f_id in matrix_cache.get(-1, {}).keys():
			active_factions.append(int(raw_f_id))
		active_factions.sort()

	# 4. RESOLVE IDENTITY NAMING STRINGS
	var raw_cards: Dictionary = CardRegistry.get_database()

	# 5. PROCESS, SORT, AND FILL ALL 4 DASHBOARD GROUPS
	_process_and_render_group(matrix_cache[-1], overall_faction_winrates, attacker_win_rates, defender_win_rates)
	_process_and_render_group(matrix_cache[0], overall_early_stage_win_rates, attacker_early_stage_win_rates, defender_early_stage_win_rates)
	_process_and_render_group(matrix_cache[1], overall_middle_stage_win_rates, attacker_middle_stage_win_rates, defender_middle_stage_win_rates)
	_process_and_render_group(matrix_cache[2], overall_late_stage_win_rates, attacker_late_stage_win_rates, defender_late_stage_win_rates)

	if materiel_lost_tab != null:
		materiel_lost_tab.populate_materiel_dashboard(matrix_cache, head_to_head_matrix)

	if compare_tab != null:
		compare_tab.populate_compare_dashboard(summary_package)

	# DEPLOY TARGETED MATCHUP FEEDS TO ALL STAGE SUBSYSTEMS
	_render_matchup_stage_group(head_to_head_matrix[-1], matchups_overall_values, "overall_rate", "overall_wins", active_factions)
	_render_matchup_stage_group(head_to_head_matrix[-1], matchups_overall_attacker_values, "atk_rate", "atk_wins", active_factions)
	_render_matchup_stage_group(head_to_head_matrix[-1], matchups_overall_defender_values, "def_rate", "def_wins", active_factions)
	
	_render_matchup_stage_group(head_to_head_matrix[0], matchups_early_stage_overall_values, "overall_rate", "overall_wins", active_factions)
	_render_matchup_stage_group(head_to_head_matrix[0], matchups_early_stage_attacker_values, "atk_rate", "atk_wins", active_factions)
	_render_matchup_stage_group(head_to_head_matrix[0], matchups_early_stage_defender_values, "def_rate", "def_wins", active_factions)
	
	_render_matchup_stage_group(head_to_head_matrix[1], matchups_middle_stage_overall_values, "overall_rate", "overall_wins", active_factions)
	_render_matchup_stage_group(head_to_head_matrix[1], matchups_middle_stage_attacker_values, "atk_rate", "atk_wins", active_factions)
	_render_matchup_stage_group(head_to_head_matrix[1], matchups_middle_stage_defender_values, "def_rate", "def_wins", active_factions)
	
	_render_matchup_stage_group(head_to_head_matrix[2], matchups_late_stage_overall_values, "overall_rate", "overall_wins", active_factions)
	_render_matchup_stage_group(head_to_head_matrix[2], matchups_late_stage_attacker_values, "atk_rate", "atk_wins", active_factions)
	_render_matchup_stage_group(head_to_head_matrix[2], matchups_late_stage_defender_values, "def_rate", "def_wins", active_factions)

	# ─── CARD LEADERBOARD DATA PROCESSING ───
	var sorted_card_list: Array[Dictionary] = []
	for card_id in card_stats_cache[-1]:
		var stats = card_stats_cache[-1][card_id]
		var total_wins: int = stats["atk_wins"] + stats["def_wins"]
		var total_games: int = stats["atk_games"] + stats["def_games"]
		var win_rate := 0.0
		if total_games > 0:
			win_rate = (float(total_wins) / float(total_games)) * 100.0
			
		var card_profile = raw_cards.get(card_id)
		var card_name: String = "Card ID %d" % card_id
		if card_profile:
			card_name = card_profile.card_name
		
		sorted_card_list.append({
			"name": card_name,
			"rate": win_rate,
			"wins": total_wins,
			"games": total_games
		})
		
	sorted_card_list.sort_custom(func(a, b): return a["rate"] > b["rate"])

	# ─── DEPLOY THE NEW OVERALL TOP 10 LEADERBOARD TAB SCENE ───
	if cards_add_factions_tab != null:
		var global_tab_instance = CARDS_ALL_FACTIONS_TOP_TEN.instantiate()
		cards_add_factions_tab.add_child(global_tab_instance)
		global_tab_instance.name = "TOP 10 CARDS"
		
		if global_tab_instance.has_method("initialize_global_card_rows"):
			global_tab_instance.initialize_global_card_rows(sorted_card_list)

	# ─── DYNAMIC MULTI-CONTAINER TACTICAL FACTION TAB COMPILER ───
	for faction_id in active_factions:
		var faction_name: String = FactionRegistry.get_faction_name(faction_id)
		
		var overall_list: Array[Dictionary] = []
		var attacker_list: Array[Dictionary] = []
		var defender_list: Array[Dictionary] = []
		var card_matchup_row_list: Array[Dictionary] = []
		
		var faction_stats_map: Dictionary = card_stats_cache.get(faction_id, {})
		var faction_matchups_map: Dictionary = card_matchup_cache.get(faction_id, {})
		
		for card_id in faction_stats_map:
			var stats = faction_stats_map[card_id]
			
			var card_profile = raw_cards.get(card_id)
			var card_name: String = "Card ID %d" % card_id
			if card_profile:
				card_name = card_profile.card_name
				
			# 1. Tabulate Combined Matrix Metrics
			var combined_wins: int = stats["atk_wins"] + stats["def_wins"]
			var combined_games: int = stats["atk_games"] + stats["def_games"]
			var combined_rate := 0.0
			if combined_games > 0:
				combined_rate = (float(combined_wins) / float(combined_games)) * 100.0
			overall_list.append({"name": card_name, "rate": combined_rate, "wins": combined_wins, "games": combined_games})
			
			# 2. Tabulate Attacking Metric Lane
			var atk_rate := 0.0
			if stats["atk_games"] > 0:
				atk_rate = (float(stats["atk_wins"]) / float(stats["atk_games"])) * 100.0
			attacker_list.append({"name": card_name, "rate": atk_rate, "wins": stats["atk_wins"], "games": stats["atk_games"]})
			
			# 3. Tabulate Defending Metric Lane
			var def_rate := 0.0
			if stats["def_games"] > 0:
				def_rate = (float(stats["def_wins"]) / float(stats["def_games"])) * 100.0
			defender_list.append({"name": card_name, "rate": def_rate, "wins": stats["def_wins"], "games": stats["def_games"]})
			
			# 4. Tabulate Cross-Faction Performance Matchups for this Specific Card
			var compiled_card_matchups: Array[Dictionary] = []
			var enemy_map: Dictionary = faction_matchups_map.get(card_id, {})
			
			for enemy_id in active_factions:
				if faction_id == enemy_id:
					continue
					
				var enemy_name_string: String = FactionRegistry.get_faction_name(enemy_id)
				
				var m_stats: Dictionary = enemy_map.get(enemy_id, {"atk_wins": 0, "atk_games": 0, "def_wins": 0, "def_games": 0})
				var m_wins: int = m_stats["atk_wins"] + m_stats["def_wins"]
				var m_games: int = m_stats["atk_games"] + m_stats["def_games"]
				var m_rate := 0.0
				if m_games > 0:
					m_rate = (float(m_wins) / float(m_games)) * 100.0
					
				var card_atk_rate := 0.0
				if m_stats["atk_games"] > 0:
					card_atk_rate = (float(m_stats["atk_wins"]) / float(m_stats["atk_games"])) * 100.0

				var card_def_rate := 0.0
				if m_stats["def_games"] > 0:
					card_def_rate = (float(m_stats["def_wins"]) / float(m_stats["def_games"])) * 100.0
					
				compiled_card_matchups.append({
					"enemy_name": enemy_name_string,
					"overall_rate": m_rate,
					"overall_wins": m_wins,
					"overall_games": m_games,
					"atk_rate": card_atk_rate,
					"atk_wins": m_stats["atk_wins"],
					"atk_games": m_stats["atk_games"],
					"def_rate": card_def_rate,
					"def_wins": m_stats["def_wins"],
					"def_games": m_stats["def_games"]
				})
				
			card_matchup_row_list.append({
				"card_name": card_name,
				"matchups": compiled_card_matchups,
				"sorting_rate": combined_rate
			})
			
		# Sort each visual collection independently before pushing down to tabs
		overall_list.sort_custom(func(a, b): return a["rate"] > b["rate"])
		attacker_list.sort_custom(func(a, b): return a["rate"] > b["rate"])
		defender_list.sort_custom(func(a, b): return a["rate"] > b["rate"])
		card_matchup_row_list.sort_custom(func(a, b): return a["sorting_rate"] > b["sorting_rate"])
		
		# Instantiate, customize, and map the sub-tab node
		var tab_instance = FACTION_TAB_SCENE.instantiate()
		cards_add_factions_tab.add_child(tab_instance)
		tab_instance.name = faction_name
		
		# Hand off datasets to update all three lane panels cleanly
		if tab_instance.has_method("initialize_faction_card_rows"):
			tab_instance.initialize_faction_card_rows(overall_list, attacker_list, defender_list, card_matchup_row_list, faction_name)


func _process_and_render_group(stage_data: Dictionary, overall_box: VBoxContainer, atk_box: VBoxContainer, def_box: VBoxContainer) -> void:
	var overall_list: Array[Dictionary] = []
	var attack_list: Array[Dictionary] = []
	var defense_list: Array[Dictionary] = []
	
	for f_id in stage_data:
		var stats: Dictionary = stage_data[f_id]
		var name_string: String = FactionRegistry.get_faction_name(f_id)
		
		var total_wins: int = stats["atk_wins"] + stats["def_wins"]
		var total_games: int = stats["atk_games"] + stats["def_games"]
		var total_mat_lost: int = int(stats.get("atk_materiel_lost", 0)) + int(stats.get("def_materiel_lost", 0))
		var overall_rate := 0.0
		var overall_mat_avg := -1.0
		if total_games > 0:
			overall_rate = (float(total_wins) / float(total_games)) * 100.0
			if total_mat_lost > 0:
				overall_mat_avg = float(total_mat_lost) / float(total_games)
		overall_list.append({"name": name_string, "rate": overall_rate, "wins": total_wins, "games": total_games, "avg_mat_lost": overall_mat_avg})
		
		var atk_rate := 0.0
		var atk_mat_avg := -1.0
		var atk_mat_lost: int = int(stats.get("atk_materiel_lost", 0))
		if stats["atk_games"] > 0:
			atk_rate = (float(stats["atk_wins"]) / float(stats["atk_games"])) * 100.0
			if atk_mat_lost > 0:
				atk_mat_avg = float(atk_mat_lost) / float(stats["atk_games"])
		attack_list.append({"name": name_string, "rate": atk_rate, "wins": stats["atk_wins"], "games": stats["atk_games"], "avg_mat_lost": atk_mat_avg})
		
		var def_rate := 0.0
		var def_mat_avg := -1.0
		var def_mat_lost: int = int(stats.get("def_materiel_lost", 0))
		if stats["def_games"] > 0:
			def_rate = (float(stats["def_wins"]) / float(stats["def_games"])) * 100.0
			if def_mat_lost > 0:
				def_mat_avg = float(def_mat_lost) / float(stats["def_games"])
		defense_list.append({"name": name_string, "rate": def_rate, "wins": stats["def_wins"], "games": stats["def_games"], "avg_mat_lost": def_mat_avg})
		
	overall_list.sort_custom(func(a, b): return a["rate"] > b["rate"])
	attack_list.sort_custom(func(a, b): return a["rate"] > b["rate"])
	defense_list.sort_custom(func(a, b): return a["rate"] > b["rate"])
	
	_spawn_leaderboard_bars(overall_list, overall_box)
	_spawn_leaderboard_bars(attack_list, atk_box)
	_spawn_leaderboard_bars(defense_list, def_box)


func _spawn_leaderboard_bars(sorted_data: Array[Dictionary], target_container: VBoxContainer) -> void:
	for faction in sorted_data:
		var bar_instance = FACTION_BAR_SCENE_H.instantiate()
		target_container.add_child(bar_instance)
		
		var total_games: int = faction.get("games", faction["wins"])
		var avg_mat_lost: float = faction.get("avg_mat_lost", -1.0)
		bar_instance.populate_bar(faction["name"], faction["rate"], faction["wins"], total_games, avg_mat_lost)


# ─── MODULAR MATCHUP MATRIX GENERATION SUB-ENGINE ───

func _render_matchup_stage_group(stage_matrix_slice: Dictionary, target_container: VBoxContainer, rate_key: String, wins_key: String, active_factions: Array[int]) -> void:
	if target_container == null: return
	
	for focus_id in active_factions:
		var focus_name: String = FactionRegistry.get_faction_name(focus_id)
		
		var compiled_matchups_list: Array[Dictionary] = []
		var focus_slice: Dictionary = stage_matrix_slice.get(focus_id, {})
		
		for enemy_id in active_factions:
			if focus_id == enemy_id:
				continue
				
			var enemy_name: String = FactionRegistry.get_faction_name(enemy_id)
			
			var stats: Dictionary = focus_slice.get(enemy_id, {"atk_wins": 0, "atk_games": 0, "def_wins": 0, "def_games": 0})
			
			var atk_rate := 0.0
			if stats["atk_games"] > 0:
				atk_rate = (float(stats["atk_wins"]) / float(stats["atk_games"])) * 100.0
				
			var def_rate := 0.0
			if stats["def_games"] > 0:
				def_rate = (float(stats["def_wins"]) / float(stats["def_games"])) * 100.0
				
			var overall_rate := 0.0
			var total_games: int = stats["atk_games"] + stats["def_games"]
			if total_games > 0:
				overall_rate = (float(stats["atk_wins"] + stats["def_wins"]) / float(total_games)) * 100.0
				
			compiled_matchups_list.append({
				"enemy_name": enemy_name,
				"overall_rate": overall_rate,
				"overall_wins": stats["atk_wins"] + stats["def_wins"],
				"overall_games": total_games,
				"atk_rate": atk_rate,
				"atk_wins": stats["atk_wins"],
				"atk_games": stats["atk_games"],
				"def_rate": def_rate,
				"def_wins": stats["def_wins"],
				"def_games": stats["def_games"]
			})
		
		var row = MATCHUP_OVERALL_PANEL_SCENE.instantiate()
		target_container.add_child(row)
		row.initialize_real_matchup_row(focus_name, compiled_matchups_list, rate_key, wins_key)
