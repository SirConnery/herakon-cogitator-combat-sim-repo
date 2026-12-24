extends Control
class_name MaterielLostTab

const FACTION_BAR_SCENE_H := preload("uid://lxbnnqywg5un")

var _lost_status_label: Label
var _dealt_status_label: Label
var _lost_containers: Dictionary = {}  # stage_idx (-1, 0, 1, 2) -> { "overall": VBoxContainer, "atk": VBoxContainer, "def": VBoxContainer }
var _dealt_containers: Dictionary = {} # stage_idx (-1, 0, 1, 2) -> { "overall": VBoxContainer, "atk": VBoxContainer, "def": VBoxContainer }
var _layout_built: bool = false


func _ready() -> void:
	_ensure_layout_built()


func _ensure_layout_built() -> void:
	if _layout_built:
		return
	_layout_built = true

	var sub_tabs := TabContainer.new()
	sub_tabs.set_anchors_preset(Control.PRESET_FULL_RECT)
	sub_tabs.tab_alignment = TabBar.ALIGNMENT_RIGHT
	add_child(sub_tabs)

	var lost_built: Dictionary = _build_materiel_subtab(
		sub_tabs,
		"Materiel Lost",
		"Average Materiel Lost per Combat",
		"Total materiel cost of own destroyed units per combat (excludes retreats, revives, rescued units, and free reinforcement tokens). Sorted highest loss first.",
		"Materiel Lost by Faction (All Stages)",
		"Overall Avg Materiel Lost",
		"Attacker Avg Materiel Lost",
		"Defender Avg Materiel Lost",
		"Materiel Lost by Stage",
		"Materiel Lost"
	)
	_lost_status_label = lost_built["status_label"]
	_lost_containers = lost_built["containers"]

	var dealt_built: Dictionary = _build_materiel_subtab(
		sub_tabs,
		"Opponent Materiel Destroyed",
		"Average Opponent Materiel Destroyed per Combat",
		"Total materiel cost of enemy units destroyed by each faction per combat (excludes retreats, revives, rescued units, and free reinforcement tokens). Sorted highest destroyed first.",
		"Opponent Materiel Destroyed by Faction (All Stages)",
		"Overall Avg Opponent Materiel Destroyed",
		"Attacker Avg Opponent Materiel Destroyed",
		"Defender Avg Opponent Materiel Destroyed",
		"Opponent Materiel Destroyed by Stage",
		"Opponent Materiel Destroyed"
	)
	_dealt_status_label = dealt_built["status_label"]
	_dealt_containers = dealt_built["containers"]


func _build_materiel_subtab(
	parent_tabs: TabContainer,
	tab_title: String,
	page_title: String,
	page_subtitle: String,
	global_heading: String,
	global_overall_title: String,
	global_atk_title: String,
	global_def_title: String,
	stage_section_title: String,
	stage_suffix: String
) -> Dictionary:
	var tab_root := Control.new()
	tab_root.name = tab_title
	parent_tabs.add_child(tab_root)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tab_root.add_child(scroll)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 40)
	margin.add_theme_constant_override("margin_top", 30)
	margin.add_theme_constant_override("margin_right", 40)
	margin.add_theme_constant_override("margin_bottom", 30)
	scroll.add_child(margin)

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	margin.add_child(content)

	# Header block
	var header_panel := PanelContainer.new()
	header_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(header_panel)

	var header_vbox := VBoxContainer.new()
	header_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_panel.add_child(header_vbox)

	var title := Label.new()
	title.text = page_title
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.theme_type_variation = &"FactionTitleLabel"
	header_vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = page_subtitle
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header_vbox.add_child(subtitle)

	var status_label := Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.visible = false
	header_vbox.add_child(status_label)

	# Main outer block matching Overall tab structure
	var main_block := PanelContainer.new()
	main_block.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(main_block)

	var main_vbox := VBoxContainer.new()
	main_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_vbox.add_theme_constant_override("separation", 16)
	main_block.add_child(main_vbox)

	var containers: Dictionary = {}

	# 1. Global Overall + Role Split (Stage -1)
	var global_title := Label.new()
	global_title.text = global_heading
	global_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main_vbox.add_child(global_title)

	var global_overall_row := HBoxContainer.new()
	global_overall_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_vbox.add_child(global_overall_row)
	var g_overall_box: VBoxContainer = _add_stat_panel(global_overall_row, global_overall_title)

	var global_role_row := HBoxContainer.new()
	global_role_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_vbox.add_child(global_role_row)
	var g_atk_box: VBoxContainer = _add_stat_panel(global_role_row, global_atk_title)
	var g_def_box: VBoxContainer = _add_stat_panel(global_role_row, global_def_title)

	containers[-1] = {"overall": g_overall_box, "atk": g_atk_box, "def": g_def_box}

	# 2. Per-Stage Breakdown (Early = 0, Middle = 1, Late = 2)
	var stage_heading := Label.new()
	stage_heading.text = stage_section_title
	stage_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main_vbox.add_child(stage_heading)

	var stage_defs: Array = [
		[0, "Early Stage %s" % stage_suffix],
		[1, "Middle Stage %s" % stage_suffix],
		[2, "Late Stage %s" % stage_suffix],
	]
	for s_def in stage_defs:
		var s_idx: int = int(s_def[0])
		var s_label := Label.new()
		s_label.text = str(s_def[1])
		s_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		main_vbox.add_child(s_label)

		var row := HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		main_vbox.add_child(row)

		containers[s_idx] = {
			"overall": _add_stat_panel(row, "Overall"),
			"atk": _add_stat_panel(row, "Attacker"),
			"def": _add_stat_panel(row, "Defender"),
		}

	return {"status_label": status_label, "containers": containers}


func _add_stat_panel(parent_row: HBoxContainer, heading: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent_row.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_child(vbox)

	var lbl := Label.new()
	lbl.text = heading
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(lbl)

	var bars_box := VBoxContainer.new()
	bars_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(bars_box)
	return bars_box


func populate_materiel_dashboard(matrix_cache: Dictionary, head_to_head_matrix: Dictionary = {}) -> void:
	_ensure_layout_built()

	var has_any_materiel_data: bool = false
	var global_stage: Dictionary = matrix_cache.get(-1, {})
	for f_id in global_stage:
		var st: Dictionary = global_stage[f_id]
		if int(st.get("atk_materiel_lost", 0)) > 0 or int(st.get("def_materiel_lost", 0)) > 0:
			has_any_materiel_data = true
			break

	var empty_msg: String = "No materiel data found in this summary file yet — run a new Mass Combat Simulation to populate."
	_lost_status_label.text = empty_msg
	_lost_status_label.visible = not has_any_materiel_data
	_dealt_status_label.text = empty_msg
	_dealt_status_label.visible = not has_any_materiel_data

	var dealt_cache: Dictionary = _build_opponent_materiel_destroyed_cache(head_to_head_matrix)

	for stage_idx in [-1, 0, 1, 2]:
		var lost_stage_data: Dictionary = matrix_cache.get(stage_idx, {})
		var lost_boxes: Dictionary = _lost_containers[stage_idx]
		UI_Utils.clear_children(lost_boxes["overall"])
		UI_Utils.clear_children(lost_boxes["atk"])
		UI_Utils.clear_children(lost_boxes["def"])
		_populate_stage_group(
			lost_stage_data,
			lost_boxes["overall"],
			lost_boxes["atk"],
			lost_boxes["def"],
			"atk_materiel_lost",
			"def_materiel_lost",
			false,
			"Avg Materiel Lost"
		)

		var dealt_stage_data: Dictionary = dealt_cache.get(stage_idx, {})
		var dealt_boxes: Dictionary = _dealt_containers[stage_idx]
		UI_Utils.clear_children(dealt_boxes["overall"])
		UI_Utils.clear_children(dealt_boxes["atk"])
		UI_Utils.clear_children(dealt_boxes["def"])
		_populate_stage_group(
			dealt_stage_data,
			dealt_boxes["overall"],
			dealt_boxes["atk"],
			dealt_boxes["def"],
			"atk_materiel_dealt",
			"def_materiel_dealt",
			true,
			"Avg Opponent Materiel Destroyed"
		)


## Derives opponent materiel destroyed BY each faction (split by attacker/defender role) directly from head_to_head_matrix.
## When faction F attacks enemy E, E is defender -> E's def_materiel_lost is F's atk_materiel_dealt.
## When faction F defends vs enemy E, E is attacker -> E's atk_materiel_lost is F's def_materiel_dealt.
static func _build_opponent_materiel_destroyed_cache(head_to_head_matrix: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	for stage_idx in [-1, 0, 1, 2]:
		var stage_h2h: Dictionary = head_to_head_matrix.get(stage_idx, {})
		var stage_out: Dictionary = {}
		for f_id in stage_h2h:
			stage_out[f_id] = {
				"atk_games": 0,
				"def_games": 0,
				"atk_materiel_dealt": 0,
				"def_materiel_dealt": 0,
			}
		for enemy_id in stage_h2h:
			var enemy_rows: Dictionary = stage_h2h[enemy_id]
			for f_id in enemy_rows:
				if not stage_out.has(f_id):
					stage_out[f_id] = {
						"atk_games": 0,
						"def_games": 0,
						"atk_materiel_dealt": 0,
						"def_materiel_dealt": 0,
					}
				var e_vs_f: Dictionary = enemy_rows[f_id]
				var acc: Dictionary = stage_out[f_id]
				acc["atk_games"] += int(e_vs_f.get("def_games", 0))
				acc["atk_materiel_dealt"] += int(e_vs_f.get("def_materiel_lost", 0))
				acc["def_games"] += int(e_vs_f.get("atk_games", 0))
				acc["def_materiel_dealt"] += int(e_vs_f.get("atk_materiel_lost", 0))
		result[stage_idx] = stage_out
	return result


func _populate_stage_group(
	stage_data: Dictionary,
	overall_box: VBoxContainer,
	atk_box: VBoxContainer,
	def_box: VBoxContainer,
	atk_mat_key: String,
	def_mat_key: String,
	higher_is_better: bool,
	metric_label: String
) -> void:
	var overall_list: Array[Dictionary] = []
	var atk_list: Array[Dictionary] = []
	var def_list: Array[Dictionary] = []

	for f_id in stage_data:
		var stats: Dictionary = stage_data[f_id]
		var name_string: String = FactionRegistry.get_faction_name(f_id)

		var atk_games: int = int(stats.get("atk_games", 0))
		var def_games: int = int(stats.get("def_games", 0))
		var total_games: int = atk_games + def_games

		var atk_mat: int = int(stats.get(atk_mat_key, 0))
		var def_mat: int = int(stats.get(def_mat_key, 0))
		var total_mat: int = atk_mat + def_mat

		var overall_avg: float = float(total_mat) / float(total_games) if total_games > 0 else 0.0
		var atk_avg: float = float(atk_mat) / float(atk_games) if atk_games > 0 else 0.0
		var def_avg: float = float(def_mat) / float(def_games) if def_games > 0 else 0.0

		overall_list.append({"name": name_string, "avg": overall_avg, "total_mat": total_mat, "games": total_games})
		atk_list.append({"name": name_string, "avg": atk_avg, "total_mat": atk_mat, "games": atk_games})
		def_list.append({"name": name_string, "avg": def_avg, "total_mat": def_mat, "games": def_games})

	overall_list.sort_custom(func(a, b): return a["avg"] > b["avg"])
	atk_list.sort_custom(func(a, b): return a["avg"] > b["avg"])
	def_list.sort_custom(func(a, b): return a["avg"] > b["avg"])

	_spawn_materiel_bars(overall_list, overall_box, higher_is_better, metric_label)
	_spawn_materiel_bars(atk_list, atk_box, higher_is_better, metric_label)
	_spawn_materiel_bars(def_list, def_box, higher_is_better, metric_label)


func _spawn_materiel_bars(sorted_data: Array[Dictionary], target_container: VBoxContainer, higher_is_better: bool, metric_label: String) -> void:
	if sorted_data.is_empty():
		return

	var max_avg: float = 0.0
	var sum_avg: float = 0.0
	for entry in sorted_data:
		var v: float = entry["avg"]
		if v > max_avg:
			max_avg = v
		sum_avg += v

	var field_avg: float = sum_avg / float(sorted_data.size())
	var bar_max_scale: float = maxf(1.0, max_avg * 1.05)

	for entry in sorted_data:
		var bar_instance = FACTION_BAR_SCENE_H.instantiate()
		target_container.add_child(bar_instance)
		bar_instance.populate_materiel_bar(
			entry["name"],
			entry["avg"],
			bar_max_scale,
			field_avg,
			entry["total_mat"],
			entry["games"],
			higher_is_better,
			metric_label
		)
