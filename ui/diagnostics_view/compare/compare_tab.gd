extends Control
class_name CompareTab

enum RoleFilter {
	OVERALL = 0,
	ATTACKER = 1,
	DEFENDER = 2,
}

enum SortMode {
	ABS_DELTA = 0,
	BUFFS_FIRST = 1,
	NERFS_FIRST = 2,
	CURRENT_WR = 3,
}

const COLOR_POS_SIG := Color(0.32, 0.88, 0.45)
const COLOR_NEG_SIG := Color(0.95, 0.36, 0.36)
const COLOR_POS_MUTED := Color(0.55, 0.72, 0.58)
const COLOR_NEG_MUTED := Color(0.75, 0.55, 0.55)
const COLOR_NEUTRAL := Color(0.72, 0.74, 0.78)
const COLOR_SIG_HIGH := Color(1.0, 0.84, 0.28)
const COLOR_SIG_MED := Color(0.92, 0.72, 0.36)
const COLOR_SIG_NOISE := Color(0.52, 0.54, 0.58)
const COLOR_HEADER_TEXT := Color(0.84, 0.86, 0.90)

var _layout_built: bool = false
var _is_web: bool = OS.has_feature("web")

var _current_summary: Dictionary = {}
var _baseline_summary: Dictionary = {}
var _baseline_entries: Array[Dictionary] = []
var _selected_baseline_path: String = ""

# Toolbar controls
var _baseline_select: OptionButton
var _delete_baseline_btn: Button
var _baseline_name_input: LineEdit
var _save_baseline_btn: Button
var _feedback_label: Label
var _meta_banner: Label

# Global filter controls
var _stage_select: OptionButton
var _role_select: OptionButton
var _sort_select: OptionButton
var _sig_only_check: CheckBox

# Sub-tab 1: Factions
var _faction_summary_label: Label
var _faction_rows_box: VBoxContainer

# Sub-tab 2: Cards
var _card_faction_select: OptionButton
var _card_search_input: LineEdit
var _card_min_games_select: OptionButton
var _card_status_label: Label
var _card_rows_box: VBoxContainer

# Sub-tab 3: Matchups
var _matchup_faction_select: OptionButton
var _matchup_status_label: Label
var _matchup_rows_box: VBoxContainer

var _row_alt_style: StyleBoxFlat
var _header_bar_style: StyleBoxFlat


func _ready() -> void:
	_ensure_layout_built()


func _ensure_layout_built() -> void:
	if _layout_built:
		return
	_layout_built = true

	_row_alt_style = StyleBoxFlat.new()
	_row_alt_style.bg_color = Color(1.0, 1.0, 1.0, 0.035)
	_row_alt_style.corner_radius_top_left = 3
	_row_alt_style.corner_radius_top_right = 3
	_row_alt_style.corner_radius_bottom_left = 3
	_row_alt_style.corner_radius_bottom_right = 3
	_row_alt_style.content_margin_left = 6.0
	_row_alt_style.content_margin_right = 6.0
	_row_alt_style.content_margin_top = 3.0
	_row_alt_style.content_margin_bottom = 3.0

	_header_bar_style = StyleBoxFlat.new()
	_header_bar_style.bg_color = Color(0.0, 0.0, 0.0, 0.28)
	_header_bar_style.corner_radius_top_left = 4
	_header_bar_style.corner_radius_top_right = 4
	_header_bar_style.corner_radius_bottom_left = 4
	_header_bar_style.corner_radius_bottom_right = 4
	_header_bar_style.content_margin_left = 6.0
	_header_bar_style.content_margin_right = 6.0
	_header_bar_style.content_margin_top = 5.0
	_header_bar_style.content_margin_bottom = 5.0

	var outer_margin := MarginContainer.new()
	outer_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	outer_margin.add_theme_constant_override("margin_left", 24)
	outer_margin.add_theme_constant_override("margin_top", 16)
	outer_margin.add_theme_constant_override("margin_right", 24)
	outer_margin.add_theme_constant_override("margin_bottom", 16)
	add_child(outer_margin)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 10)
	outer_margin.add_child(root_vbox)

	# ─── TOP CONTROL PANEL ───
	var top_panel := PanelContainer.new()
	top_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(top_panel)

	var top_margin := MarginContainer.new()
	top_margin.add_theme_constant_override("margin_left", 12)
	top_margin.add_theme_constant_override("margin_top", 10)
	top_margin.add_theme_constant_override("margin_right", 12)
	top_margin.add_theme_constant_override("margin_bottom", 10)
	top_panel.add_child(top_margin)

	var top_vbox := VBoxContainer.new()
	top_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_vbox.add_theme_constant_override("separation", 8)
	top_margin.add_child(top_vbox)

	# Row 1: Baseline Selector + Save Snapshot
	var row1 := HBoxContainer.new()
	row1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row1.add_theme_constant_override("separation", 8)
	top_vbox.add_child(row1)

	var base_lbl := Label.new()
	base_lbl.text = "Baseline:"
	row1.add_child(base_lbl)

	_baseline_select = OptionButton.new()
	_baseline_select.custom_minimum_size = Vector2(260, 0)
	_baseline_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_baseline_select.clip_text = true
	_baseline_select.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_baseline_select.item_selected.connect(_on_baseline_selected)
	row1.add_child(_baseline_select)

	_delete_baseline_btn = Button.new()
	_delete_baseline_btn.text = "Delete"
	_delete_baseline_btn.tooltip_text = "Delete the currently selected baseline snapshot from export/baselines/"
	_delete_baseline_btn.disabled = true
	_delete_baseline_btn.visible = not _is_web
	_delete_baseline_btn.pressed.connect(_on_delete_baseline_pressed)
	row1.add_child(_delete_baseline_btn)

	var vsep := VSeparator.new()
	vsep.visible = not _is_web
	row1.add_child(vsep)

	_baseline_name_input = LineEdit.new()
	_baseline_name_input.placeholder_text = "Label (e.g. Pre-SoB Buff)..."
	_baseline_name_input.custom_minimum_size = Vector2(230, 0)
	_baseline_name_input.editable = not _is_web
	_baseline_name_input.visible = not _is_web
	row1.add_child(_baseline_name_input)

	_save_baseline_btn = Button.new()
	_save_baseline_btn.text = "Save Current as Baseline"
	_save_baseline_btn.disabled = _is_web
	_save_baseline_btn.visible = not _is_web
	if _is_web:
		_save_baseline_btn.tooltip_text = "Saving baselines is only supported on local desktop builds."
	else:
		_save_baseline_btn.tooltip_text = "Snapshot the current simulation_summary_data.dat into export/baselines/ for before/after comparisons."
	_save_baseline_btn.pressed.connect(_on_save_baseline_pressed)
	row1.add_child(_save_baseline_btn)

	# Row 2: Run metadata banner + feedback
	var row2 := HBoxContainer.new()
	row2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row2.add_theme_constant_override("separation", 12)
	top_vbox.add_child(row2)

	_meta_banner = Label.new()
	_meta_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_meta_banner.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_meta_banner.add_theme_color_override("font_color", COLOR_HEADER_TEXT)
	row2.add_child(_meta_banner)

	_feedback_label = Label.new()
	_feedback_label.add_theme_color_override("font_color", COLOR_POS_SIG)
	_feedback_label.visible = false
	row2.add_child(_feedback_label)

	# Row 3: Global Filters (Stage / Role / Sort / Significant Only / Legend)
	var row3 := HBoxContainer.new()
	row3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row3.add_theme_constant_override("separation", 10)
	top_vbox.add_child(row3)

	var stage_lbl := Label.new()
	stage_lbl.text = "Stage:"
	row3.add_child(stage_lbl)

	_stage_select = OptionButton.new()
	_stage_select.add_item("All Stages", -1)
	_stage_select.add_item("Early", 0)
	_stage_select.add_item("Middle", 1)
	_stage_select.add_item("Late", 2)
	_stage_select.select(0)
	_stage_select.item_selected.connect(_on_filter_changed)
	row3.add_child(_stage_select)

	var role_lbl := Label.new()
	role_lbl.text = "Role:"
	row3.add_child(role_lbl)

	_role_select = OptionButton.new()
	_role_select.add_item("Overall", RoleFilter.OVERALL)
	_role_select.add_item("Attacker", RoleFilter.ATTACKER)
	_role_select.add_item("Defender", RoleFilter.DEFENDER)
	_role_select.select(0)
	_role_select.item_selected.connect(_on_filter_changed)
	row3.add_child(_role_select)

	var sort_lbl := Label.new()
	sort_lbl.text = "Sort:"
	row3.add_child(sort_lbl)

	_sort_select = OptionButton.new()
	_sort_select.add_item("Largest |Δ|", SortMode.ABS_DELTA)
	_sort_select.add_item("Biggest Buffs (+)", SortMode.BUFFS_FIRST)
	_sort_select.add_item("Biggest Nerfs (-)", SortMode.NERFS_FIRST)
	_sort_select.add_item("Current WR", SortMode.CURRENT_WR)
	_sort_select.select(0)
	_sort_select.item_selected.connect(_on_filter_changed)
	row3.add_child(_sort_select)

	_sig_only_check = CheckBox.new()
	_sig_only_check.text = "Significant only (p < 0.05)"
	_sig_only_check.toggled.connect(_on_sig_only_toggled)
	row3.add_child(_sig_only_check)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row3.add_child(spacer)

	var legend_lbl := Label.new()
	legend_lbl.text = "★★ p<0.01   ★ p<0.05   ~ noise"
	legend_lbl.add_theme_color_override("font_color", COLOR_NEUTRAL)
	row3.add_child(legend_lbl)

	# ─── SUB-TABS (Factions / Cards / Matchups) ───
	var sub_tabs := TabContainer.new()
	sub_tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sub_tabs.tab_alignment = TabBar.ALIGNMENT_RIGHT
	root_vbox.add_child(sub_tabs)

	_build_factions_subtab(sub_tabs)
	_build_cards_subtab(sub_tabs)
	_build_matchups_subtab(sub_tabs)


func _build_factions_subtab(parent_tabs: TabContainer) -> void:
	var tab := Control.new()
	tab.name = "Faction Deltas"
	parent_tabs.add_child(tab)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 8)
	tab.add_child(vbox)

	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_left", 10)
	pad.add_theme_constant_override("margin_top", 10)
	pad.add_theme_constant_override("margin_right", 10)
	pad.add_theme_constant_override("margin_bottom", 10)
	vbox.add_child(pad)

	var inner := VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("separation", 8)
	pad.add_child(inner)

	_faction_summary_label = Label.new()
	_faction_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_faction_summary_label.add_theme_color_override("font_color", COLOR_HEADER_TEXT)
	inner.add_child(_faction_summary_label)

	# Header bar
	var header_panel := PanelContainer.new()
	header_panel.add_theme_stylebox_override("panel", _header_bar_style)
	inner.add_child(header_panel)

	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 8)
	header_panel.add_child(hrow)

	hrow.add_child(_make_col_label("Faction", 185, HORIZONTAL_ALIGNMENT_LEFT, COLOR_HEADER_TEXT))
	hrow.add_child(_make_col_label("Base → Current", 145, HORIZONTAL_ALIGNMENT_CENTER, COLOR_HEADER_TEXT))
	hrow.add_child(_make_col_label("Δ Win Rate", 92, HORIZONTAL_ALIGNMENT_RIGHT, COLOR_HEADER_TEXT))
	hrow.add_child(_make_col_label("Sig", 38, HORIZONTAL_ALIGNMENT_CENTER, COLOR_HEADER_TEXT))
	var bar_hdr := _make_col_label("Delta Visual (Centered at 0%)", 150, HORIZONTAL_ALIGNMENT_CENTER, COLOR_HEADER_TEXT)
	bar_hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hrow.add_child(bar_hdr)
	hrow.add_child(_make_col_label("Δ Mat Lost", 88, HORIZONTAL_ALIGNMENT_RIGHT, COLOR_HEADER_TEXT))
	hrow.add_child(_make_col_label("Δ Opp Killed", 94, HORIZONTAL_ALIGNMENT_RIGHT, COLOR_HEADER_TEXT))
	hrow.add_child(_make_col_label("Δ Net Mat", 88, HORIZONTAL_ALIGNMENT_RIGHT, COLOR_HEADER_TEXT))

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	inner.add_child(scroll)

	_faction_rows_box = VBoxContainer.new()
	_faction_rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_faction_rows_box.add_theme_constant_override("separation", 4)
	scroll.add_child(_faction_rows_box)


func _build_cards_subtab(parent_tabs: TabContainer) -> void:
	var tab := Control.new()
	tab.name = "Card Deltas"
	parent_tabs.add_child(tab)

	var pad := MarginContainer.new()
	pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	pad.add_theme_constant_override("margin_left", 10)
	pad.add_theme_constant_override("margin_top", 10)
	pad.add_theme_constant_override("margin_right", 10)
	pad.add_theme_constant_override("margin_bottom", 10)
	tab.add_child(pad)

	var inner := VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("separation", 8)
	pad.add_child(inner)

	# Card filter row
	var frow := HBoxContainer.new()
	frow.add_theme_constant_override("separation", 10)
	inner.add_child(frow)

	var flbl := Label.new()
	flbl.text = "Faction:"
	frow.add_child(flbl)

	_card_faction_select = OptionButton.new()
	_card_faction_select.custom_minimum_size = Vector2(180, 0)
	_card_faction_select.item_selected.connect(_on_card_filter_changed)
	frow.add_child(_card_faction_select)

	var slbl := Label.new()
	slbl.text = "Search:"
	frow.add_child(slbl)

	_card_search_input = LineEdit.new()
	_card_search_input.placeholder_text = "Filter card name..."
	_card_search_input.custom_minimum_size = Vector2(200, 0)
	_card_search_input.text_changed.connect(_on_card_search_changed)
	frow.add_child(_card_search_input)

	var mlbl := Label.new()
	mlbl.text = "Min Games:"
	frow.add_child(mlbl)

	_card_min_games_select = OptionButton.new()
	_card_min_games_select.add_item("Any", 0)
	_card_min_games_select.add_item("50+", 50)
	_card_min_games_select.add_item("250+", 250)
	_card_min_games_select.add_item("1,000+", 1000)
	_card_min_games_select.select(0)
	_card_min_games_select.item_selected.connect(_on_card_filter_changed)
	frow.add_child(_card_min_games_select)

	_card_status_label = Label.new()
	_card_status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_card_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_card_status_label.add_theme_color_override("font_color", COLOR_NEUTRAL)
	frow.add_child(_card_status_label)

	# Header bar
	var header_panel := PanelContainer.new()
	header_panel.add_theme_stylebox_override("panel", _header_bar_style)
	inner.add_child(header_panel)

	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 8)
	header_panel.add_child(hrow)

	hrow.add_child(_make_col_label("Faction", 155, HORIZONTAL_ALIGNMENT_LEFT, COLOR_HEADER_TEXT))
	hrow.add_child(_make_col_label("Combat Card", 215, HORIZONTAL_ALIGNMENT_LEFT, COLOR_HEADER_TEXT))
	hrow.add_child(_make_col_label("Base → Current", 140, HORIZONTAL_ALIGNMENT_CENTER, COLOR_HEADER_TEXT))
	hrow.add_child(_make_col_label("Δ Win Rate", 90, HORIZONTAL_ALIGNMENT_RIGHT, COLOR_HEADER_TEXT))
	hrow.add_child(_make_col_label("Sig", 38, HORIZONTAL_ALIGNMENT_CENTER, COLOR_HEADER_TEXT))
	var cbar_hdr := _make_col_label("Delta Visual", 130, HORIZONTAL_ALIGNMENT_CENTER, COLOR_HEADER_TEXT)
	cbar_hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hrow.add_child(cbar_hdr)
	var rel_hdr := _make_col_label("Δ vs Faction", 96, HORIZONTAL_ALIGNMENT_RIGHT, COLOR_HEADER_TEXT)
	rel_hdr.tooltip_text = "Card Δ WR minus its own faction's Δ WR — isolates card-specific buffs/nerfs from faction-wide shifts."
	hrow.add_child(rel_hdr)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	inner.add_child(scroll)

	_card_rows_box = VBoxContainer.new()
	_card_rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_card_rows_box.add_theme_constant_override("separation", 3)
	scroll.add_child(_card_rows_box)


func _build_matchups_subtab(parent_tabs: TabContainer) -> void:
	var tab := Control.new()
	tab.name = "Matchup Swings"
	parent_tabs.add_child(tab)

	var pad := MarginContainer.new()
	pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	pad.add_theme_constant_override("margin_left", 10)
	pad.add_theme_constant_override("margin_top", 10)
	pad.add_theme_constant_override("margin_right", 10)
	pad.add_theme_constant_override("margin_bottom", 10)
	tab.add_child(pad)

	var inner := VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("separation", 8)
	pad.add_child(inner)

	# Matchup filter row
	var frow := HBoxContainer.new()
	frow.add_theme_constant_override("separation", 10)
	inner.add_child(frow)

	var flbl := Label.new()
	flbl.text = "Focus Faction:"
	frow.add_child(flbl)

	_matchup_faction_select = OptionButton.new()
	_matchup_faction_select.custom_minimum_size = Vector2(210, 0)
	_matchup_faction_select.item_selected.connect(_on_matchup_filter_changed)
	frow.add_child(_matchup_faction_select)

	_matchup_status_label = Label.new()
	_matchup_status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_matchup_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_matchup_status_label.add_theme_color_override("font_color", COLOR_NEUTRAL)
	frow.add_child(_matchup_status_label)

	# Header bar
	var header_panel := PanelContainer.new()
	header_panel.add_theme_stylebox_override("panel", _header_bar_style)
	inner.add_child(header_panel)

	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 8)
	header_panel.add_child(hrow)

	hrow.add_child(_make_col_label("Faction", 165, HORIZONTAL_ALIGNMENT_LEFT, COLOR_HEADER_TEXT))
	hrow.add_child(_make_col_label("vs", 24, HORIZONTAL_ALIGNMENT_CENTER, COLOR_HEADER_TEXT))
	hrow.add_child(_make_col_label("Opponent", 165, HORIZONTAL_ALIGNMENT_LEFT, COLOR_HEADER_TEXT))
	hrow.add_child(_make_col_label("Base → Current", 140, HORIZONTAL_ALIGNMENT_CENTER, COLOR_HEADER_TEXT))
	hrow.add_child(_make_col_label("Δ Win Rate", 90, HORIZONTAL_ALIGNMENT_RIGHT, COLOR_HEADER_TEXT))
	hrow.add_child(_make_col_label("Sig", 38, HORIZONTAL_ALIGNMENT_CENTER, COLOR_HEADER_TEXT))
	var mbar_hdr := _make_col_label("Delta Visual", 130, HORIZONTAL_ALIGNMENT_CENTER, COLOR_HEADER_TEXT)
	mbar_hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hrow.add_child(mbar_hdr)
	hrow.add_child(_make_col_label("Δ Net Mat", 88, HORIZONTAL_ALIGNMENT_RIGHT, COLOR_HEADER_TEXT))

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	inner.add_child(scroll)

	_matchup_rows_box = VBoxContainer.new()
	_matchup_rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_matchup_rows_box.add_theme_constant_override("separation", 3)
	scroll.add_child(_matchup_rows_box)


# ==============================================================================
# PUBLIC ENTRY POINT
# ==============================================================================

func populate_compare_dashboard(current_summary: Dictionary) -> void:
	_ensure_layout_built()
	_current_summary = current_summary
	_feedback_label.visible = false
	_reload_baseline_list(_selected_baseline_path)
	_populate_faction_filter_dropdowns()
	_refresh_comparison()


# ==============================================================================
# BASELINE MANAGEMENT
# ==============================================================================

func _reload_baseline_list(preferred_path: String = "") -> void:
	_baseline_entries = SimDataCompressor.list_baselines()
	_baseline_select.clear()

	if _baseline_entries.is_empty():
		_baseline_select.add_item("(No saved baselines yet)", 0)
		_baseline_select.disabled = true
		_delete_baseline_btn.disabled = true
		_selected_baseline_path = ""
		_baseline_summary = {}
		return

	_baseline_select.disabled = false
	_delete_baseline_btn.disabled = _is_web

	var select_idx: int = 0
	for i in range(_baseline_entries.size()):
		var entry: Dictionary = _baseline_entries[i]
		_baseline_select.add_item("%s  [%s]" % [entry["label"], entry["meta_summary"]], i)
		if not preferred_path.is_empty() and str(entry["path"]) == preferred_path:
			select_idx = i

	_baseline_select.select(select_idx)
	_selected_baseline_path = str(_baseline_entries[select_idx]["path"])
	_baseline_summary = SimDataCompressor.load_summary_package(_selected_baseline_path)


func _on_baseline_selected(idx: int) -> void:
	if idx < 0 or idx >= _baseline_entries.size():
		return
	_selected_baseline_path = str(_baseline_entries[idx]["path"])
	_baseline_summary = SimDataCompressor.load_summary_package(_selected_baseline_path)
	_feedback_label.visible = false
	_populate_faction_filter_dropdowns()
	_refresh_comparison()


func _on_save_baseline_pressed() -> void:
	if _current_summary.is_empty():
		_show_feedback("No current simulation loaded.", COLOR_NEG_SIG)
		return
	var res: Dictionary = SimDataCompressor.save_baseline(_current_summary, _baseline_name_input.text)
	if not bool(res.get("ok", false)):
		_show_feedback(str(res.get("error", "Save failed.")), COLOR_NEG_SIG)
		return
	_baseline_name_input.text = ""
	var saved_path: String = str(res["path"])
	_reload_baseline_list(saved_path)
	_populate_faction_filter_dropdowns()
	_refresh_comparison()
	_show_feedback("Saved baseline '%s'." % str(res.get("label", "")), COLOR_POS_SIG)


func _on_delete_baseline_pressed() -> void:
	if _selected_baseline_path.is_empty():
		return
	var ok: bool = SimDataCompressor.delete_baseline(_selected_baseline_path)
	if ok:
		_selected_baseline_path = ""
		_reload_baseline_list("")
		_populate_faction_filter_dropdowns()
		_refresh_comparison()
		_show_feedback("Deleted baseline.", COLOR_NEUTRAL)
	else:
		_show_feedback("Could not delete baseline.", COLOR_NEG_SIG)


func _show_feedback(msg: String, color: Color) -> void:
	_feedback_label.text = msg
	_feedback_label.add_theme_color_override("font_color", color)
	_feedback_label.visible = true


# ==============================================================================
# FILTER CALLBACKS
# ==============================================================================

func _on_filter_changed(_idx: int) -> void:
	_refresh_comparison()


func _on_sig_only_toggled(_pressed: bool) -> void:
	_refresh_comparison()


func _on_card_filter_changed(_idx: int) -> void:
	_refresh_cards_table()


func _on_card_search_changed(_new_text: String) -> void:
	_refresh_cards_table()


func _on_matchup_filter_changed(_idx: int) -> void:
	_refresh_matchups_table()


func _populate_faction_filter_dropdowns() -> void:
	var prev_card_fid: int = _card_faction_select.get_selected_id() if _card_faction_select.item_count > 0 else -1
	var prev_matchup_fid: int = _matchup_faction_select.get_selected_id() if _matchup_faction_select.item_count > 0 else -1

	_card_faction_select.clear()
	_card_faction_select.add_item("All Factions", -1)

	_matchup_faction_select.clear()
	_matchup_faction_select.add_item("All Factions (Top 60)", -1)

	var shared_factions: Array[int] = _get_shared_factions()
	var card_sel_idx: int = 0
	var matchup_sel_idx: int = 0

	for i in range(shared_factions.size()):
		var fid: int = shared_factions[i]
		var fname: String = FactionRegistry.get_faction_name(fid)
		_card_faction_select.add_item(fname, fid)
		_matchup_faction_select.add_item(fname, fid)
		if fid == prev_card_fid:
			card_sel_idx = i + 1
		if fid == prev_matchup_fid:
			matchup_sel_idx = i + 1

	_card_faction_select.select(card_sel_idx)
	_matchup_faction_select.select(matchup_sel_idx)


# ==============================================================================
# STATISTICAL HELPERS
# ==============================================================================

func _get_shared_factions() -> Array[int]:
	var curr_stage: Dictionary = _current_summary.get("matrix_cache", {}).get(-1, {})
	if _baseline_summary.is_empty():
		var only_curr: Array[int] = []
		for raw_id in curr_stage.keys():
			only_curr.append(int(raw_id))
		only_curr.sort()
		return only_curr

	var base_stage: Dictionary = _baseline_summary.get("matrix_cache", {}).get(-1, {})
	var shared: Array[int] = []
	for raw_id in curr_stage.keys():
		var fid: int = int(raw_id)
		if base_stage.has(fid) or base_stage.has(raw_id):
			shared.append(fid)
	shared.sort()
	return shared


## Extracts [wins, games] from a stats dict according to RoleFilter.
static func _extract_wins_games(stats: Dictionary, role_filter: int) -> PackedInt32Array:
	var atk_w: int = int(stats.get("atk_wins", 0))
	var atk_g: int = int(stats.get("atk_games", 0))
	var def_w: int = int(stats.get("def_wins", 0))
	var def_g: int = int(stats.get("def_games", 0))
	match role_filter:
		RoleFilter.ATTACKER:
			return PackedInt32Array([atk_w, atk_g])
		RoleFilter.DEFENDER:
			return PackedInt32Array([def_w, def_g])
		_:
			return PackedInt32Array([atk_w + def_w, atk_g + def_g])


## Computes two-proportion z-test & 95% confidence interval for (base_w/base_n) vs (curr_w/curr_n).
## Returns Dictionary: base_wr, curr_wr, delta_wr, ci95, z, sig_level (0=noise, 1=p<0.05, 2=p<0.01)
static func _compute_proportion_diff(base_w: int, base_n: int, curr_w: int, curr_n: int) -> Dictionary:
	if base_n <= 0 or curr_n <= 0:
		return {
			"valid": false,
			"base_wr": 0.0,
			"curr_wr": 0.0,
			"delta_wr": 0.0,
			"ci95": 0.0,
			"z": 0.0,
			"sig_level": 0,
		}
	var p1: float = float(base_w) / float(base_n)
	var p2: float = float(curr_w) / float(curr_n)
	var diff: float = p2 - p1

	var se_unpooled: float = sqrt(maxf(0.0, (p1 * (1.0 - p1) / float(base_n)) + (p2 * (1.0 - p2) / float(curr_n))))
	var ci95_pct: float = 1.96 * se_unpooled * 100.0

	var p_pool: float = float(base_w + curr_w) / float(base_n + curr_n)
	var se_pool: float = sqrt(maxf(0.0, p_pool * (1.0 - p_pool) * (1.0 / float(base_n) + 1.0 / float(curr_n))))
	var z_val: float = (diff / se_pool) if se_pool > 0.0000001 else 0.0
	var az: float = absf(z_val)

	var sig_level: int = 0
	if az >= 2.576:
		sig_level = 2
	elif az >= 1.960:
		sig_level = 1

	return {
		"valid": true,
		"base_wr": p1 * 100.0,
		"curr_wr": p2 * 100.0,
		"delta_wr": diff * 100.0,
		"ci95": ci95_pct,
		"z": z_val,
		"sig_level": sig_level,
	}


static func _has_materiel_data(summary_pkg: Dictionary) -> bool:
	var global_stage: Dictionary = summary_pkg.get("matrix_cache", {}).get(-1, {})
	for f_id in global_stage:
		var st: Dictionary = global_stage[f_id]
		if int(st.get("atk_materiel_lost", 0)) > 0 or int(st.get("def_materiel_lost", 0)) > 0:
			return true
	return false


static func _extract_mat_avg(stats: Dictionary, atk_key: String, def_key: String, role_filter: int) -> float:
	var atk_g: int = int(stats.get("atk_games", 0))
	var def_g: int = int(stats.get("def_games", 0))
	var atk_m: int = int(stats.get(atk_key, 0))
	var def_m: int = int(stats.get(def_key, 0))
	match role_filter:
		RoleFilter.ATTACKER:
			return float(atk_m) / float(atk_g) if atk_g > 0 else 0.0
		RoleFilter.DEFENDER:
			return float(def_m) / float(def_g) if def_g > 0 else 0.0
		_:
			var tot_g: int = atk_g + def_g
			return float(atk_m + def_m) / float(tot_g) if tot_g > 0 else 0.0


static func _sig_badge(sig_level: int) -> String:
	if sig_level >= 2:
		return "★★"
	if sig_level == 1:
		return "★"
	return "~"


static func _sig_color(sig_level: int) -> Color:
	if sig_level >= 2:
		return COLOR_SIG_HIGH
	if sig_level == 1:
		return COLOR_SIG_MED
	return COLOR_SIG_NOISE


static func _delta_color(delta_val: float, sig_level: int, higher_is_better: bool = true) -> Color:
	if absf(delta_val) < 0.005:
		return COLOR_NEUTRAL
	var is_good: bool = (delta_val > 0.0) if higher_is_better else (delta_val < 0.0)
	if sig_level > 0:
		return COLOR_POS_SIG if is_good else COLOR_NEG_SIG
	return COLOR_POS_MUTED if is_good else COLOR_NEG_MUTED


static func _format_signed_pct(val: float) -> String:
	return ("%+.2f%%" % val) if absf(val) >= 0.005 else "0.00%"


static func _format_signed_mat(val: float) -> String:
	return ("%+.2f" % val) if absf(val) >= 0.005 else "0.00"


# ==============================================================================
# MASTER REFRESH & RENDERING
# ==============================================================================

func _refresh_comparison() -> void:
	if _current_summary.is_empty():
		_meta_banner.text = "No current simulation summary loaded. Run a Mass Combat Simulation first."
		_clear_all_tables("No current simulation loaded.")
		return

	var curr_meta_str: String = SimDataCompressor.format_summary_meta(_current_summary)
	if _baseline_summary.is_empty():
		if _is_web:
			_meta_banner.text = "Current: %s\nNo baseline snapshots are bundled in this web build." % curr_meta_str
			_clear_all_tables("No baseline snapshots bundled in this web build.")
		else:
			_meta_banner.text = "Current: %s\nNo baseline selected — click 'Save Current as Baseline' above before editing balance, then run a new simulation to see deltas." % curr_meta_str
			_clear_all_tables("Save a baseline snapshot first to compare before/after balance changes.")
		return

	var base_label: String = "Baseline"
	var sel_i: int = _baseline_select.selected
	if sel_i >= 0 and sel_i < _baseline_entries.size():
		base_label = str(_baseline_entries[sel_i]["label"])
	var base_meta_str: String = SimDataCompressor.format_summary_meta(_baseline_summary)
	_meta_banner.text = "Current: %s   |   Baseline (%s): %s" % [curr_meta_str, base_label, base_meta_str]

	_refresh_factions_table()
	_refresh_cards_table()
	_refresh_matchups_table()


func _clear_all_tables(placeholder: String) -> void:
	UI_Utils.clear_children(_faction_rows_box)
	UI_Utils.clear_children(_card_rows_box)
	UI_Utils.clear_children(_matchup_rows_box)
	_faction_summary_label.text = placeholder
	_card_status_label.text = ""
	_matchup_status_label.text = ""


func _sort_diff_rows(rows: Array[Dictionary], sort_mode: int) -> void:
	match sort_mode:
		SortMode.BUFFS_FIRST:
			rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["delta_wr"]) > float(b["delta_wr"]))
		SortMode.NERFS_FIRST:
			rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["delta_wr"]) < float(b["delta_wr"]))
		SortMode.CURRENT_WR:
			rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["curr_wr"]) > float(b["curr_wr"]))
		_:
			rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
				var da: float = absf(float(a["delta_wr"]))
				var db: float = absf(float(b["delta_wr"]))
				if absf(da - db) > 0.0001:
					return da > db
				return int(a["sig_level"]) > int(b["sig_level"])
			)


func _refresh_factions_table() -> void:
	UI_Utils.clear_children(_faction_rows_box)
	if _current_summary.is_empty() or _baseline_summary.is_empty():
		return

	var stage_idx: int = _stage_select.get_selected_id()
	var role_filter: int = _role_select.get_selected_id()
	var sort_mode: int = _sort_select.get_selected_id()
	var sig_only: bool = _sig_only_check.button_pressed

	var base_stage: Dictionary = _baseline_summary.get("matrix_cache", {}).get(stage_idx, {})
	var curr_stage: Dictionary = _current_summary.get("matrix_cache", {}).get(stage_idx, {})
	var both_have_mat: bool = _has_materiel_data(_baseline_summary) and _has_materiel_data(_current_summary)
	var base_dealt_stage: Dictionary = {}
	var curr_dealt_stage: Dictionary = {}
	if both_have_mat:
		base_dealt_stage = MaterielLostTab._build_opponent_materiel_destroyed_cache(_baseline_summary.get("head_to_head_matrix", {})).get(stage_idx, {})
		curr_dealt_stage = MaterielLostTab._build_opponent_materiel_destroyed_cache(_current_summary.get("head_to_head_matrix", {})).get(stage_idx, {})

	var shared_factions: Array[int] = _get_shared_factions()
	var rows: Array[Dictionary] = []
	var sig_count: int = 0
	var max_abs_delta: float = 4.0
	var best_gain_row: Dictionary = {}
	var worst_drop_row: Dictionary = {}

	for fid in shared_factions:
		var b_stats: Dictionary = base_stage.get(fid, {})
		var c_stats: Dictionary = curr_stage.get(fid, {})
		var b_wg: PackedInt32Array = _extract_wins_games(b_stats, role_filter)
		var c_wg: PackedInt32Array = _extract_wins_games(c_stats, role_filter)
		var diff: Dictionary = _compute_proportion_diff(b_wg[0], b_wg[1], c_wg[0], c_wg[1])
		if not bool(diff["valid"]):
			continue

		var fname: String = FactionRegistry.get_faction_name(fid)
		var b_atk: PackedInt32Array = _extract_wins_games(b_stats, RoleFilter.ATTACKER)
		var c_atk: PackedInt32Array = _extract_wins_games(c_stats, RoleFilter.ATTACKER)
		var atk_diff: Dictionary = _compute_proportion_diff(b_atk[0], b_atk[1], c_atk[0], c_atk[1])

		var b_def: PackedInt32Array = _extract_wins_games(b_stats, RoleFilter.DEFENDER)
		var c_def: PackedInt32Array = _extract_wins_games(c_stats, RoleFilter.DEFENDER)
		var def_diff: Dictionary = _compute_proportion_diff(b_def[0], b_def[1], c_def[0], c_def[1])

		var d_mat_lost: float = 0.0
		var d_mat_dealt: float = 0.0
		var d_net_mat: float = 0.0
		var b_mat_lost: float = 0.0
		var c_mat_lost: float = 0.0
		var b_mat_dealt: float = 0.0
		var c_mat_dealt: float = 0.0

		if both_have_mat:
			b_mat_lost = _extract_mat_avg(b_stats, "atk_materiel_lost", "def_materiel_lost", role_filter)
			c_mat_lost = _extract_mat_avg(c_stats, "atk_materiel_lost", "def_materiel_lost", role_filter)
			b_mat_dealt = _extract_mat_avg(base_dealt_stage.get(fid, {}), "atk_materiel_dealt", "def_materiel_dealt", role_filter)
			c_mat_dealt = _extract_mat_avg(curr_dealt_stage.get(fid, {}), "atk_materiel_dealt", "def_materiel_dealt", role_filter)
			d_mat_lost = c_mat_lost - b_mat_lost
			d_mat_dealt = c_mat_dealt - b_mat_dealt
			d_net_mat = (c_mat_dealt - c_mat_lost) - (b_mat_dealt - b_mat_lost)

		var row: Dictionary = {
			"fid": fid,
			"name": fname,
			"base_w": b_wg[0],
			"base_n": b_wg[1],
			"curr_w": c_wg[0],
			"curr_n": c_wg[1],
			"base_wr": diff["base_wr"],
			"curr_wr": diff["curr_wr"],
			"delta_wr": diff["delta_wr"],
			"ci95": diff["ci95"],
			"z": diff["z"],
			"sig_level": diff["sig_level"],
			"atk_delta": atk_diff["delta_wr"],
			"def_delta": def_diff["delta_wr"],
			"has_mat": both_have_mat,
			"b_mat_lost": b_mat_lost,
			"c_mat_lost": c_mat_lost,
			"b_mat_dealt": b_mat_dealt,
			"c_mat_dealt": c_mat_dealt,
			"d_mat_lost": d_mat_lost,
			"d_mat_dealt": d_mat_dealt,
			"d_net_mat": d_net_mat,
		}

		if int(diff["sig_level"]) > 0:
			sig_count += 1
		if best_gain_row.is_empty() or float(row["delta_wr"]) > float(best_gain_row["delta_wr"]):
			best_gain_row = row
		if worst_drop_row.is_empty() or float(row["delta_wr"]) < float(worst_drop_row["delta_wr"]):
			worst_drop_row = row

		if sig_only and int(diff["sig_level"]) == 0:
			continue
		max_abs_delta = maxf(max_abs_delta, absf(float(diff["delta_wr"])))
		rows.append(row)

	var summary_parts: PackedStringArray = PackedStringArray()
	summary_parts.append("%d of %d factions shifted significantly (p < 0.05)" % [sig_count, shared_factions.size()])
	if not best_gain_row.is_empty() and float(best_gain_row["delta_wr"]) > 0.005:
		summary_parts.append("Biggest gain: %s (%s %s)" % [best_gain_row["name"], _format_signed_pct(best_gain_row["delta_wr"]), _sig_badge(best_gain_row["sig_level"])])
	if not worst_drop_row.is_empty() and float(worst_drop_row["delta_wr"]) < -0.005:
		summary_parts.append("Biggest drop: %s (%s %s)" % [worst_drop_row["name"], _format_signed_pct(worst_drop_row["delta_wr"]), _sig_badge(worst_drop_row["sig_level"])])
	_faction_summary_label.text = "  •  ".join(summary_parts)

	if rows.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "No factions match the current filter."
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_faction_rows_box.add_child(empty_lbl)
		return

	_sort_diff_rows(rows, sort_mode)
	var bar_scale: float = maxf(4.0, max_abs_delta * 1.1)

	for i in range(rows.size()):
		var r: Dictionary = rows[i]
		var sig_lvl: int = int(r["sig_level"])
		var d_wr: float = float(r["delta_wr"])

		var row_container: Control = _make_row_wrapper(i % 2 == 1)
		var hbox := HBoxContainer.new()
		hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_theme_constant_override("separation", 8)
		row_container.add_child(hbox)

		var name_lbl := _make_col_label(str(r["name"]), 185, HORIZONTAL_ALIGNMENT_LEFT, Color.WHITE)
		UI_Utils.apply_faction_plate(name_lbl, str(r["name"]), false)
		hbox.add_child(name_lbl)

		hbox.add_child(_make_col_label("%.2f%% → %.2f%%" % [r["base_wr"], r["curr_wr"]], 145, HORIZONTAL_ALIGNMENT_CENTER, COLOR_HEADER_TEXT))
		hbox.add_child(_make_col_label(_format_signed_pct(d_wr), 92, HORIZONTAL_ALIGNMENT_RIGHT, _delta_color(d_wr, sig_lvl, true)))
		hbox.add_child(_make_col_label(_sig_badge(sig_lvl), 38, HORIZONTAL_ALIGNMENT_CENTER, _sig_color(sig_lvl)))
		hbox.add_child(_make_diverging_bar(d_wr, bar_scale, sig_lvl > 0))

		if bool(r["has_mat"]):
			var d_lost: float = float(r["d_mat_lost"])
			var d_dealt: float = float(r["d_mat_dealt"])
			var d_net: float = float(r["d_net_mat"])
			var mat_sig_flag: int = 1 if absf(d_lost) >= 0.05 else 0
			var dealt_sig_flag: int = 1 if absf(d_dealt) >= 0.05 else 0
			var net_sig_flag: int = 1 if absf(d_net) >= 0.08 else 0
			hbox.add_child(_make_col_label(_format_signed_mat(d_lost), 88, HORIZONTAL_ALIGNMENT_RIGHT, _delta_color(d_lost, mat_sig_flag, false)))
			hbox.add_child(_make_col_label(_format_signed_mat(d_dealt), 94, HORIZONTAL_ALIGNMENT_RIGHT, _delta_color(d_dealt, dealt_sig_flag, true)))
			hbox.add_child(_make_col_label(_format_signed_mat(d_net), 88, HORIZONTAL_ALIGNMENT_RIGHT, _delta_color(d_net, net_sig_flag, true)))
		else:
			hbox.add_child(_make_col_label("—", 88, HORIZONTAL_ALIGNMENT_RIGHT, COLOR_SIG_NOISE))
			hbox.add_child(_make_col_label("—", 94, HORIZONTAL_ALIGNMENT_RIGHT, COLOR_SIG_NOISE))
			hbox.add_child(_make_col_label("—", 88, HORIZONTAL_ALIGNMENT_RIGHT, COLOR_SIG_NOISE))

		var tip: String = "%s\nBaseline: %.2f%% (%s / %s)\nCurrent:  %.2f%% (%s / %s)\nDelta: %s ± %.2f%% (95%% CI) | z = %+.2f (%s)\nRole Split: Atk %s | Def %s" % [
			r["name"],
			r["base_wr"], SimDataCompressor.format_int_commas(r["base_w"]), SimDataCompressor.format_int_commas(r["base_n"]),
			r["curr_wr"], SimDataCompressor.format_int_commas(r["curr_w"]), SimDataCompressor.format_int_commas(r["curr_n"]),
			_format_signed_pct(d_wr), r["ci95"], r["z"], _sig_badge(sig_lvl),
			_format_signed_pct(r["atk_delta"]), _format_signed_pct(r["def_delta"]),
		]
		if bool(r["has_mat"]):
			tip += "\nMateriel Lost: %.2f → %.2f (%s)\nOpp Materiel Destroyed: %.2f → %.2f (%s)\nNet Materiel Trade: %+.2f → %+.2f (%s)" % [
				r["b_mat_lost"], r["c_mat_lost"], _format_signed_mat(r["d_mat_lost"]),
				r["b_mat_dealt"], r["c_mat_dealt"], _format_signed_mat(r["d_mat_dealt"]),
				float(r["b_mat_dealt"]) - float(r["b_mat_lost"]), float(r["c_mat_dealt"]) - float(r["c_mat_lost"]), _format_signed_mat(r["d_net_mat"]),
			]
		row_container.tooltip_text = tip
		_faction_rows_box.add_child(row_container)


func _refresh_cards_table() -> void:
	UI_Utils.clear_children(_card_rows_box)
	if _current_summary.is_empty() or _baseline_summary.is_empty():
		return

	var role_filter: int = _role_select.get_selected_id()
	var sort_mode: int = _sort_select.get_selected_id()
	var sig_only: bool = _sig_only_check.button_pressed
	var filter_fid: int = _card_faction_select.get_selected_id()
	var search_q: String = _card_search_input.text.strip_edges().to_lower()
	var min_games: int = _card_min_games_select.get_selected_id()

	var raw_cards: Dictionary = CardRegistry.get_database()
	var base_cards_by_f: Dictionary = _baseline_summary.get("card_stats_cache", {})
	var curr_cards_by_f: Dictionary = _current_summary.get("card_stats_cache", {})

	# Compute All-Stages faction deltas for the same role so we can show "Δ vs Faction"
	var base_global_m: Dictionary = _baseline_summary.get("matrix_cache", {}).get(-1, {})
	var curr_global_m: Dictionary = _current_summary.get("matrix_cache", {}).get(-1, {})
	var faction_delta_map: Dictionary = {}
	var shared_factions: Array[int] = _get_shared_factions()
	for fid in shared_factions:
		var bw: PackedInt32Array = _extract_wins_games(base_global_m.get(fid, {}), role_filter)
		var cw: PackedInt32Array = _extract_wins_games(curr_global_m.get(fid, {}), role_filter)
		var fd: Dictionary = _compute_proportion_diff(bw[0], bw[1], cw[0], cw[1])
		faction_delta_map[fid] = float(fd["delta_wr"])

	var rows: Array[Dictionary] = []
	var total_compared: int = 0
	var total_sig: int = 0
	var max_abs_delta: float = 5.0

	for fid in shared_factions:
		if filter_fid != -1 and fid != filter_fid:
			continue
		var fname: String = FactionRegistry.get_faction_name(fid)
		var b_map: Dictionary = base_cards_by_f.get(fid, {})
		var c_map: Dictionary = curr_cards_by_f.get(fid, {})

		for raw_cid in c_map.keys():
			var cid: int = int(raw_cid)
			if not b_map.has(cid) and not b_map.has(raw_cid):
				continue
			var b_st: Dictionary = b_map.get(cid, b_map.get(raw_cid, {}))
			var c_st: Dictionary = c_map[raw_cid]

			var b_wg: PackedInt32Array = _extract_wins_games(b_st, role_filter)
			var c_wg: PackedInt32Array = _extract_wins_games(c_st, role_filter)
			if b_wg[1] < min_games or c_wg[1] < min_games:
				continue

			var diff: Dictionary = _compute_proportion_diff(b_wg[0], b_wg[1], c_wg[0], c_wg[1])
			if not bool(diff["valid"]):
				continue

			var card_profile = raw_cards.get(cid)
			var cname: String = str(card_profile.card_name) if card_profile != null else ("Card #%d" % cid)
			if not search_q.is_empty() and not cname.to_lower().contains(search_q) and not fname.to_lower().contains(search_q):
				continue

			total_compared += 1
			if int(diff["sig_level"]) > 0:
				total_sig += 1
			if sig_only and int(diff["sig_level"]) == 0:
				continue

			var f_delta: float = float(faction_delta_map.get(fid, 0.0))
			var rel_delta: float = float(diff["delta_wr"]) - f_delta
			max_abs_delta = maxf(max_abs_delta, absf(float(diff["delta_wr"])))
			rows.append({
				"fid": fid,
				"fname": fname,
				"cid": cid,
				"cname": cname,
				"base_w": b_wg[0],
				"base_n": b_wg[1],
				"curr_w": c_wg[0],
				"curr_n": c_wg[1],
				"base_wr": diff["base_wr"],
				"curr_wr": diff["curr_wr"],
				"delta_wr": diff["delta_wr"],
				"ci95": diff["ci95"],
				"z": diff["z"],
				"sig_level": diff["sig_level"],
				"rel_delta": rel_delta,
				"f_delta": f_delta,
			})

	var stage_note: String = "  (Card stats are All-Stages)" if _stage_select.get_selected_id() != -1 else ""
	_card_status_label.text = "Showing %d of %d cards (%d significant)%s" % [rows.size(), total_compared, total_sig, stage_note]

	if rows.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "No cards match the current filter."
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_card_rows_box.add_child(empty_lbl)
		return

	_sort_diff_rows(rows, sort_mode)
	var bar_scale: float = maxf(5.0, max_abs_delta * 1.1)

	for i in range(rows.size()):
		var r: Dictionary = rows[i]
		var sig_lvl: int = int(r["sig_level"])
		var d_wr: float = float(r["delta_wr"])
		var rel_d: float = float(r["rel_delta"])

		var row_container: Control = _make_row_wrapper(i % 2 == 1)
		var hbox := HBoxContainer.new()
		hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_theme_constant_override("separation", 8)
		row_container.add_child(hbox)

		var flbl := _make_col_label(str(r["fname"]), 155, HORIZONTAL_ALIGNMENT_LEFT, Color.WHITE)
		UI_Utils.apply_faction_plate(flbl, str(r["fname"]), false)
		hbox.add_child(flbl)

		var clbl := _make_col_label(str(r["cname"]), 215, HORIZONTAL_ALIGNMENT_LEFT, Color.WHITE)
		clbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		hbox.add_child(clbl)

		hbox.add_child(_make_col_label("%.2f%% → %.2f%%" % [r["base_wr"], r["curr_wr"]], 140, HORIZONTAL_ALIGNMENT_CENTER, COLOR_HEADER_TEXT))
		hbox.add_child(_make_col_label(_format_signed_pct(d_wr), 90, HORIZONTAL_ALIGNMENT_RIGHT, _delta_color(d_wr, sig_lvl, true)))
		hbox.add_child(_make_col_label(_sig_badge(sig_lvl), 38, HORIZONTAL_ALIGNMENT_CENTER, _sig_color(sig_lvl)))
		hbox.add_child(_make_diverging_bar(d_wr, bar_scale, sig_lvl > 0))
		var rel_sig: int = 1 if absf(rel_d) >= 1.0 and sig_lvl > 0 else 0
		hbox.add_child(_make_col_label(_format_signed_pct(rel_d), 96, HORIZONTAL_ALIGNMENT_RIGHT, _delta_color(rel_d, rel_sig, true)))

		row_container.tooltip_text = "%s — %s\nBaseline: %.2f%% (%s / %s)\nCurrent:  %.2f%% (%s / %s)\nCard Delta: %s ± %.2f%% (z = %+.2f, %s)\nFaction Delta: %s  |  Relative Card Shift (Δ vs Faction): %s" % [
			r["fname"], r["cname"],
			r["base_wr"], SimDataCompressor.format_int_commas(r["base_w"]), SimDataCompressor.format_int_commas(r["base_n"]),
			r["curr_wr"], SimDataCompressor.format_int_commas(r["curr_w"]), SimDataCompressor.format_int_commas(r["curr_n"]),
			_format_signed_pct(d_wr), r["ci95"], r["z"], _sig_badge(sig_lvl),
			_format_signed_pct(r["f_delta"]), _format_signed_pct(rel_d),
		]
		_card_rows_box.add_child(row_container)


func _refresh_matchups_table() -> void:
	UI_Utils.clear_children(_matchup_rows_box)
	if _current_summary.is_empty() or _baseline_summary.is_empty():
		return

	var stage_idx: int = _stage_select.get_selected_id()
	var role_filter: int = _role_select.get_selected_id()
	var sort_mode: int = _sort_select.get_selected_id()
	var sig_only: bool = _sig_only_check.button_pressed
	var focus_fid: int = _matchup_faction_select.get_selected_id()

	var base_h2h: Dictionary = _baseline_summary.get("head_to_head_matrix", {}).get(stage_idx, {})
	var curr_h2h: Dictionary = _current_summary.get("head_to_head_matrix", {}).get(stage_idx, {})
	var both_have_mat: bool = _has_materiel_data(_baseline_summary) and _has_materiel_data(_current_summary)

	var shared_factions: Array[int] = _get_shared_factions()
	var rows: Array[Dictionary] = []
	var total_pairs: int = 0
	var total_sig: int = 0
	var max_abs_delta: float = 5.0

	# In Overall role with All Factions, deduplicate exact mirror pairs (A vs B == -(B vs A))
	var dedup_mirrors: bool = (focus_fid == -1 and role_filter == RoleFilter.OVERALL)

	for fid in shared_factions:
		if focus_fid != -1 and fid != focus_fid:
			continue
		var b_f_slice: Dictionary = base_h2h.get(fid, {})
		var c_f_slice: Dictionary = curr_h2h.get(fid, {})
		for eid in shared_factions:
			if fid == eid:
				continue
			if dedup_mirrors and fid > eid:
				continue
			var b_st: Dictionary = b_f_slice.get(eid, {})
			var c_st: Dictionary = c_f_slice.get(eid, {})
			var b_wg: PackedInt32Array = _extract_wins_games(b_st, role_filter)
			var c_wg: PackedInt32Array = _extract_wins_games(c_st, role_filter)
			var diff: Dictionary = _compute_proportion_diff(b_wg[0], b_wg[1], c_wg[0], c_wg[1])
			if not bool(diff["valid"]):
				continue

			total_pairs += 1
			if int(diff["sig_level"]) > 0:
				total_sig += 1
			if sig_only and int(diff["sig_level"]) == 0:
				continue

			var d_net_mat: float = 0.0
			var b_net_mat: float = 0.0
			var c_net_mat: float = 0.0
			if both_have_mat:
				var b_own_lost: float = _extract_mat_avg(b_st, "atk_materiel_lost", "def_materiel_lost", role_filter)
				var c_own_lost: float = _extract_mat_avg(c_st, "atk_materiel_lost", "def_materiel_lost", role_filter)
				var b_opp_st: Dictionary = base_h2h.get(eid, {}).get(fid, {})
				var c_opp_st: Dictionary = curr_h2h.get(eid, {}).get(fid, {})
				var opp_role: int = RoleFilter.OVERALL
				if role_filter == RoleFilter.ATTACKER:
					opp_role = RoleFilter.DEFENDER
				elif role_filter == RoleFilter.DEFENDER:
					opp_role = RoleFilter.ATTACKER
				var b_opp_lost: float = _extract_mat_avg(b_opp_st, "atk_materiel_lost", "def_materiel_lost", opp_role)
				var c_opp_lost: float = _extract_mat_avg(c_opp_st, "atk_materiel_lost", "def_materiel_lost", opp_role)
				b_net_mat = b_opp_lost - b_own_lost
				c_net_mat = c_opp_lost - c_own_lost
				d_net_mat = c_net_mat - b_net_mat

			var fname: String = FactionRegistry.get_faction_name(fid)
			var ename: String = FactionRegistry.get_faction_name(eid)
			var display_row: Dictionary = {
				"fname": fname,
				"ename": ename,
				"base_w": b_wg[0],
				"base_n": b_wg[1],
				"curr_w": c_wg[0],
				"curr_n": c_wg[1],
				"base_wr": diff["base_wr"],
				"curr_wr": diff["curr_wr"],
				"delta_wr": diff["delta_wr"],
				"ci95": diff["ci95"],
				"z": diff["z"],
				"sig_level": diff["sig_level"],
				"has_mat": both_have_mat,
				"b_net_mat": b_net_mat,
				"c_net_mat": c_net_mat,
				"d_net_mat": d_net_mat,
			}

			# When deduplicating Overall mirrors with BUFFS_FIRST/NERFS_FIRST, orient the pair cleanly for ABS_DELTA
			if dedup_mirrors and sort_mode == SortMode.ABS_DELTA and float(display_row["delta_wr"]) < 0.0:
				display_row["fname"] = ename
				display_row["ename"] = fname
				display_row["base_w"] = b_wg[1] - b_wg[0]
				display_row["curr_w"] = c_wg[1] - c_wg[0]
				display_row["base_wr"] = 100.0 - float(diff["base_wr"])
				display_row["curr_wr"] = 100.0 - float(diff["curr_wr"])
				display_row["delta_wr"] = -float(diff["delta_wr"])
				display_row["z"] = -float(diff["z"])
				display_row["b_net_mat"] = -b_net_mat
				display_row["c_net_mat"] = -c_net_mat
				display_row["d_net_mat"] = -d_net_mat

			max_abs_delta = maxf(max_abs_delta, absf(float(display_row["delta_wr"])))
			rows.append(display_row)

	_sort_diff_rows(rows, sort_mode)
	var limit: int = 60 if focus_fid == -1 else rows.size()
	var shown: int = mini(rows.size(), limit)
	_matchup_status_label.text = "Showing %d of %d matchups (%d significant)" % [shown, total_pairs, total_sig]

	if shown == 0:
		var empty_lbl := Label.new()
		empty_lbl.text = "No matchups match the current filter."
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_matchup_rows_box.add_child(empty_lbl)
		return

	var bar_scale: float = maxf(5.0, max_abs_delta * 1.1)

	for i in range(shown):
		var r: Dictionary = rows[i]
		var sig_lvl: int = int(r["sig_level"])
		var d_wr: float = float(r["delta_wr"])

		var row_container: Control = _make_row_wrapper(i % 2 == 1)
		var hbox := HBoxContainer.new()
		hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_theme_constant_override("separation", 8)
		row_container.add_child(hbox)

		var f_lbl := _make_col_label(str(r["fname"]), 165, HORIZONTAL_ALIGNMENT_LEFT, Color.WHITE)
		UI_Utils.apply_faction_plate(f_lbl, str(r["fname"]), false)
		hbox.add_child(f_lbl)

		hbox.add_child(_make_col_label("vs", 24, HORIZONTAL_ALIGNMENT_CENTER, COLOR_NEUTRAL))

		var e_lbl := _make_col_label(str(r["ename"]), 165, HORIZONTAL_ALIGNMENT_LEFT, Color.WHITE)
		UI_Utils.apply_faction_plate(e_lbl, str(r["ename"]), false)
		hbox.add_child(e_lbl)

		hbox.add_child(_make_col_label("%.2f%% → %.2f%%" % [r["base_wr"], r["curr_wr"]], 140, HORIZONTAL_ALIGNMENT_CENTER, COLOR_HEADER_TEXT))
		hbox.add_child(_make_col_label(_format_signed_pct(d_wr), 90, HORIZONTAL_ALIGNMENT_RIGHT, _delta_color(d_wr, sig_lvl, true)))
		hbox.add_child(_make_col_label(_sig_badge(sig_lvl), 38, HORIZONTAL_ALIGNMENT_CENTER, _sig_color(sig_lvl)))
		hbox.add_child(_make_diverging_bar(d_wr, bar_scale, sig_lvl > 0))

		if bool(r["has_mat"]):
			var d_net: float = float(r["d_net_mat"])
			var net_sig: int = 1 if absf(d_net) >= 0.10 else 0
			hbox.add_child(_make_col_label(_format_signed_mat(d_net), 88, HORIZONTAL_ALIGNMENT_RIGHT, _delta_color(d_net, net_sig, true)))
		else:
			hbox.add_child(_make_col_label("—", 88, HORIZONTAL_ALIGNMENT_RIGHT, COLOR_SIG_NOISE))

		var tip: String = "%s vs %s\nBaseline: %.2f%% (%s / %s)\nCurrent:  %.2f%% (%s / %s)\nDelta: %s ± %.2f%% (95%% CI) | z = %+.2f (%s)" % [
			r["fname"], r["ename"],
			r["base_wr"], SimDataCompressor.format_int_commas(r["base_w"]), SimDataCompressor.format_int_commas(r["base_n"]),
			r["curr_wr"], SimDataCompressor.format_int_commas(r["curr_w"]), SimDataCompressor.format_int_commas(r["curr_n"]),
			_format_signed_pct(d_wr), r["ci95"], r["z"], _sig_badge(sig_lvl),
		]
		if bool(r["has_mat"]):
			tip += "\nNet Materiel Trade: %+.2f → %+.2f (%s)" % [r["b_net_mat"], r["c_net_mat"], _format_signed_mat(r["d_net_mat"])]
		row_container.tooltip_text = tip
		_matchup_rows_box.add_child(row_container)


# ==============================================================================
# ROW & WIDGET BUILDERS
# ==============================================================================

func _make_row_wrapper(is_alt: bool) -> Control:
	if is_alt:
		var p := PanelContainer.new()
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.add_theme_stylebox_override("panel", _row_alt_style)
		return p
	var m := MarginContainer.new()
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.add_theme_constant_override("margin_left", 6)
	m.add_theme_constant_override("margin_right", 6)
	m.add_theme_constant_override("margin_top", 3)
	m.add_theme_constant_override("margin_bottom", 3)
	return m


static func _make_col_label(text_val: String, min_width: float, align: HorizontalAlignment, color: Color) -> Label:
	var lbl := Label.new()
	lbl.text = text_val
	lbl.custom_minimum_size = Vector2(min_width, 0)
	lbl.horizontal_alignment = align
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_color_override("font_color", color)
	return lbl


static func _make_diverging_bar(delta_pct: float, max_scale: float, is_significant: bool) -> HBoxContainer:
	var container := HBoxContainer.new()
	container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	container.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	container.custom_minimum_size = Vector2(130, 16)
	container.add_theme_constant_override("separation", 0)

	var alpha_mod := Color(1.0, 1.0, 1.0, 1.0 if is_significant else 0.42)

	var neg_bar := ProgressBar.new()
	neg_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	neg_bar.custom_minimum_size = Vector2(0, 16)
	neg_bar.show_percentage = false
	neg_bar.fill_mode = ProgressBar.FILL_END_TO_BEGIN
	neg_bar.min_value = 0.0
	neg_bar.max_value = max_scale
	neg_bar.value = maxf(0.0, -delta_pct)
	neg_bar.theme_type_variation = &"ProgressBarKhorneRed"
	neg_bar.modulate = alpha_mod
	container.add_child(neg_bar)

	var center_tick := ColorRect.new()
	center_tick.custom_minimum_size = Vector2(2, 16)
	center_tick.color = Color(0.8, 0.82, 0.86, 0.65)
	container.add_child(center_tick)

	var pos_bar := ProgressBar.new()
	pos_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pos_bar.custom_minimum_size = Vector2(0, 16)
	pos_bar.show_percentage = false
	pos_bar.fill_mode = ProgressBar.FILL_BEGIN_TO_END
	pos_bar.min_value = 0.0
	pos_bar.max_value = max_scale
	pos_bar.value = maxf(0.0, delta_pct)
	pos_bar.theme_type_variation = &"ProgressBarCalibanGreen"
	pos_bar.modulate = alpha_mod
	container.add_child(pos_bar)

	return container
