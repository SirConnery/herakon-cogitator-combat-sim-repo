extends Node

# ==============================================================================
# ICON & STAT LOOKUP TABLES (Single source of truth)
# ==============================================================================
const ICON_TEXTURES: Dictionary = {
	"axe_icon": preload("uid://cjqm3odnptdox"),
	"blue_square_icon": preload("uid://c3mh1p2tbkpbn"),
	"boom_icon": preload("uid://bb86pf3ujv2ll"),
	"brain_icon": preload("uid://cib2wu76oigcs"),
	"cards_played_icon": preload("uid://fsarkovhf8ll"),
	"crystal_ball_icon": preload("uid://i1kke1ijr24r"),
	"dice_icon": preload("uid://b51b7ogv3v08x"),
	"discard_harvest_icon": preload("uid://cdc5bhhw22cmp"),
	"discard_icon": preload("uid://cgj0u2io8yxbh"),
	"fallback_condition_icon": preload("uid://olgrn53fh3uc"),
	"flag_icon": preload("uid://cgqk18tlfu8ki"),
	"global_effect_icon": preload("uid://b4o6suck4tg0e"),
	"guard_icon": preload("uid://c7y0855sdtlee"),
	"inner_ability_icon": preload("uid://cu8d75tcp48y6"),
	"medal_icon": preload("uid://cq63x40y4n0ki"),
	"rally_icon": preload("uid://io1te3a6p5pw"),
	"red_square_icon": preload("uid://cqy2rgwfkk0k0"),
	"reroll_icon": preload("uid://865pnryo3ujp"),
	"retreat_icon": preload("uid://crxnaq3smwj13"),
	"routed_icon": preload("uid://cdxydf02sdra5"),
	"saved_from_destruction_icon": preload("uid://gnlrlamg1kuo"),
	"scan_icon": preload("uid://cqcwgny2oqivw"),
	"shield_icon": preload("uid://bnr4nvio4fy5f"),
	"skip_icon": preload("uid://dyk4ksxen13eo"),
	"skull_icon": preload("uid://bbthodxg0r8d2"),
	"sword_icon": preload("uid://bdhga5ctungo4"),
	"tax_icon": preload("uid://t0mh2p7pfps0"),
	"token_icon": preload("uid://dpl2tnt44r511"),
	"warning_icon": preload("uid://eoi5qeurd3od"),
	"x_icon": preload("uid://b8f60ffd8wqla"),
	"zap_icon": preload("uid://desyroq2a3rp4"),
}

const STAT_EMOJIS: Dictionary = {
	"Offense": "⚔️", "OFFENCE": "⚔️", 1: "⚔️",
	"Defense": "🛡️", "DEFENCE": "🛡️", 2: "🛡️",
	"Morale": "🎖️", "MORALE": "🎖️", 3: "🎖️",
}

## Set false to suppress Output-dock terminal spam while keeping UI round panels active.
var verbose_stdout: bool = true

var active_round_panels: Array[CombatRoundPanel] = []
var active_round_index: int = 0
var context: Dictionary = {}
var cached_atk_name: String = ""

var _icons: Dictionary = {}
var _stat_icons: Dictionary = {}
var _handlers: Dictionary = {}
var _card_db: Dictionary = {}
var _panel_logs: Array[PackedStringArray] = []


func _ready() -> void:
	for key in ICON_TEXTURES:
		var tex: Resource = ICON_TEXTURES[key]
		_icons[key] = "[img=18]" + tex.get_path() + "[/img]"

	var sword: String = _icons["sword_icon"]
	var shield: String = _icons["shield_icon"]
	var medal: String = _icons["medal_icon"]
	_stat_icons = {
		"Offense": sword, "OFFENCE": sword, 1: sword,
		"Defense": shield, "DEFENCE": shield, 2: shield,
		"Morale": medal, "MORALE": medal, 3: medal,
	}

	_handlers = {
		"combat_start": _on_combat_start,
		"unit_status_logged": _on_unit_status_logged,
		"unit_morale_status_logged": _on_unit_morale_status_logged,
		"roll_dice_phase": _on_roll_dice_phase,
		"dice_pool_status_logged": _on_dice_pool_status_logged,
		"bonus_dice_rolled": _on_bonus_dice_rolled,
		"dice_lost": _on_dice_lost,
		"dice_converted": _on_dice_converted,
		"batch_dice_roll": _on_batch_dice_roll,
		"cards_drawn_to_hand": _on_cards_drawn_to_hand,
		"card_icons_logged": _on_card_icons_logged,
		"opponent_card_discarded": _on_opponent_card_discarded,
		"extra_icons_logged": _on_extra_icons_logged,
		"round_start": _on_round_start,
		"assess_damage_step_start": _on_assess_damage_step_start,
		"ability_triggered": _on_ability_triggered,
		"tokens_updated": _on_tokens_updated,
		"damage_pre_calculated": _on_damage_pre_calculated,
		"damage_resolved": _on_damage_resolved,
		"unit_routed": _on_unit_routed,
		"unit_destroyed": _on_unit_destroyed,
		"unit_retreated": _on_unit_retreated,
		"damage_absorbed": _on_damage_absorbed,
		"unit_rallied": _on_unit_rallied,
		"early_termination": _on_early_termination,
		"victory_by_wipeout": _on_victory_by_wipeout,
		"victory_mutual_annihilation": _on_victory_mutual_annihilation,
		"tiebreaker_morale": _on_tiebreaker_morale,
	}


#region Session Lifecycle

func clear_session() -> void:
	active_round_panels.clear()
	_panel_logs.clear()
	active_round_index = 0
	context.clear()
	cached_atk_name = ""


func initialize_battle_logger(initialization_context: Dictionary) -> void:
	active_round_index = 0
	context = initialization_context
	_panel_logs.clear()

	if _card_db.is_empty():
		_card_db = CardRegistry.get_database()

	cached_atk_name = "Attacker"
	var atk_id = context.get("attacker_faction_id")
	if atk_id != null:
		var raw_factions: Dictionary = FactionRegistry.get_cached_database()
		var atk_profile = raw_factions.get(atk_id)
		if atk_profile != null:
			cached_atk_name = atk_profile.get("name", "Attacker")


func finalize_battle_logger(attacker_won: bool) -> void:
	# Flush buffered console lines once per round panel (1 BBCode parse per panel instead of O(N^2))
	var flush_count: int = mini(_panel_logs.size(), active_round_panels.size())
	for i in range(flush_count):
		var panel: CombatRoundPanel = active_round_panels[i]
		if panel != null and not _panel_logs[i].is_empty():
			panel.set_console_log("\n".join(_panel_logs[i]) + "\n")
	_panel_logs.clear()

	_log_stdout("\n[SANDBOX FINISHED] Combat evaluation engine sequence complete. Winner evaluated: %s"
		% ("ATTACKER" if attacker_won else "DEFENDER"))

#endregion


#region Helpers

func _log_stdout(line: String) -> void:
	if verbose_stdout:
		print(line)


func _get_panel() -> CombatRoundPanel:
	if active_round_index >= 0 and active_round_index < active_round_panels.size():
		return active_round_panels[active_round_index]
	return null


func _get_clamped_panel_index() -> int:
	return mini(active_round_index, active_round_panels.size() - 1)


func _queue_console_line(line: String, panel_idx: int = -1) -> void:
	var idx: int = active_round_index if panel_idx == -1 else panel_idx
	if idx < 0 or idx >= active_round_panels.size() or active_round_panels[idx] == null:
		return
	while _panel_logs.size() <= idx:
		_panel_logs.append(PackedStringArray())
	_panel_logs[idx].append(line)


func _get_card_name(card_id: int) -> String:
	if _card_db.is_empty():
		_card_db = CardRegistry.get_database()
	var card: CardData = _card_db.get(card_id)
	if card != null and not card.card_name.is_empty():
		return card.card_name
	return "Card #" + str(card_id)


func _role_color(role: String) -> String:
	return "🟥" if role == "Attacker" else "🟦"

#endregion


#region Engine Callback Dispatch

func engine_callback(event_type: String, data: Array) -> void:
	var handler: Callable = _handlers.get(event_type, Callable())
	if handler.is_valid():
		handler.call(data)

#endregion


#region Event Handlers — Combat Start & Round Flow

func _on_combat_start(data: Array) -> void:
	_log_stdout("\n==================  STARTED COMBAT ==================")
	var atk_side: Dictionary = data[0]
	var def_side: Dictionary = data[1]

	var atk_name: String = atk_side.get("name", "Unknown Faction")
	var def_name: String = def_side.get("name", "Unknown Faction")

	for panel in active_round_panels:
		if panel != null:
			panel.set_faction_titles(atk_name, def_name)
			panel.update_unit_displays(true, "Deploying...", "")
			panel.update_unit_displays(false, "Deploying...", "")


func _on_round_start(data: Array) -> void:
	active_round_index = data[0]
	_log_stdout("\n\n🔄--- COMBAT ROUND %d ---" % (active_round_index + 1))


func _on_assess_damage_step_start(_data: Array) -> void:
	_queue_console_line(_icons["red_square_icon"])
	_log_stdout("-- Assess Damage Step started. -- ")

#endregion


#region Event Handlers — Units

func _on_unit_status_logged(data: Array) -> void:
	_log_stdout("💂   Units unrouted and routed -> %s: %s | %s" % [data[0], data[1], data[2]])
	var panel: CombatRoundPanel = _get_panel()
	if panel != null:
		var is_attacker: bool = (data[0] == cached_atk_name)
		var phase_context: String = data[3] if data.size() > 3 else "all"
		panel.update_unit_displays(is_attacker, data[1], data[2], phase_context)


func _on_unit_morale_status_logged(data: Array) -> void:
	var role_label: String = data[0]
	var morale_val: int = data[1]
	var phase_context: String = data[2]
	_log_stdout("🧠     %s Unit 🎖️ %d (%s)" % [role_label, morale_val, phase_context])

	var panel: CombatRoundPanel = _get_panel()
	if panel != null:
		panel.set_unit_morale(role_label, morale_val, phase_context)

#endregion


#region Event Handlers — Dice

func _on_roll_dice_phase(_data: Array) -> void:
	_log_stdout("\n=== PHASE 1: ROLL DICE PHASE ===")


func _on_dice_pool_status_logged(data: Array) -> void:
	_log_stdout("🎲 %s dice updated (%s) -> %d ⚔️ | %d 🛡️ | %d 🎖️" % [data[0], data[4], data[1], data[2], data[3]])
	var panel: CombatRoundPanel = _get_panel()
	if panel != null:
		var is_attacker: bool = (data[0] == "Attacker")
		panel.update_dice_displays(is_attacker, data[1], data[2], data[3], data[4])


func _on_bonus_dice_rolled(data: Array) -> void:
	_log_stdout("🎲 -> %s dice results: +%d ⚔️ | +%d 🛡️ | +%d 🎖️" % [data[0], data[1], data[2], data[3]])
	_queue_console_line("%s +%d %s +%d %s +%d %s" % [
		_icons["dice_icon"], data[1], _icons["sword_icon"], data[2], _icons["shield_icon"], data[3], _icons["medal_icon"]
	])


func _on_dice_lost(data: Array) -> void:
	var card_name: String = _get_card_name(int(data[0]))
	_log_stdout("🎲 -> [%s] forced %s to lose dice: -%d ⚔️ | -%d 🛡️ | -%d 🎖️" % [card_name, data[1], data[2], data[3], data[4]])
	_queue_console_line("[%s]: %s lost dice \n%s -%d %s -%d %s -%d %s" % [
		card_name, data[1], _icons["dice_icon"], data[2], _icons["sword_icon"], data[3], _icons["shield_icon"], data[4], _icons["medal_icon"]
	])


func _on_dice_converted(data: Array) -> void:
	var card_id: int = data[0]
	var role: String = data[1]
	var from_count: int = data[2]
	var from_stat = data[3]
	var to_count: int = data[4]
	var to_stat = data[5]

	var src_emo: String = STAT_EMOJIS.get(from_stat, "🎲")
	var tgt_emo: String = STAT_EMOJIS.get(to_stat, "🎲")
	_log_stdout("🎲 Dice Converted %s: %d %s into %d %s" % [role, from_count, src_emo, to_count, tgt_emo])

	var dice_img: String = _icons["dice_icon"]
	var src_icon: String = _stat_icons.get(from_stat, dice_img)
	var tgt_icon: String = _stat_icons.get(to_stat, dice_img)
	_queue_console_line("%s, %s %s converted %d %s into +%d %s" % [
		_get_card_name(card_id), dice_img, role, from_count, src_icon, to_count, tgt_icon
	])


func _on_batch_dice_roll(data: Array) -> void:
	var card_id: int = data[0]
	var target_role: String = data[1]
	var is_all_flush: bool = data[2]
	var actual_reroll_count: int = data[3]
	var pool_label: String = data[4]
	var removed_o: int = data[5]
	var removed_d: int = data[6]
	var removed_m: int = data[7]
	var added_o: int = data[8]
	var added_d: int = data[9]
	var added_m: int = data[10]

	var log_prefix: String = "Batch Roll Resolved %s:" % target_role if is_all_flush else "Tactical Reroll:"
	_log_stdout("🎲 %s Selected %d %s dice (-%d Offense, -%d Defense, -%d Morale). New results -> +%d Offense | +%d Defense | +%d Morale" % [
		log_prefix, actual_reroll_count, pool_label, removed_o, removed_d, removed_m, added_o, added_d, added_m
	])

	var sword: String = _icons["sword_icon"]
	var shield: String = _icons["shield_icon"]
	var medal: String = _icons["medal_icon"]
	_queue_console_line("%s, %s %s Selected %d %s dice (-%d %s, -%d %s, -%d %s). \n New -> +%d %s | +%d %s | +%d %s" % [
		_get_card_name(card_id),
		log_prefix,
		_icons["dice_icon"],
		actual_reroll_count,
		pool_label,
		removed_o, sword,
		removed_d, shield,
		removed_m, medal,
		added_o, sword,
		added_d, shield,
		added_m, medal,
	])

#endregion


#region Event Handlers — Cards, Extra Icons, Abilities & Tokens

func _on_cards_drawn_to_hand(data: Array) -> void:
	_log_stdout("\n=== PHASE 1.5: DRAW CARDS ===")
	if verbose_stdout:
		var controller = context.get("controller_ref")
		if controller != null and controller.has_method("_print_cards_drawn"):
			controller._print_cards_drawn(data[0], data[1])


func _on_card_icons_logged(data: Array) -> void:
	var role_label: String = data[0]
	var off_icons: int = data[1]
	var def_icons: int = data[2]
	var mor_icons: int = data[3]
	var phase_context: String = data[4]
	_log_stdout("🎴 %s card icons updated (%s) -> ⚔️ %d | 🛡️ %d | 🎖️ %d" % [role_label, phase_context, off_icons, def_icons, mor_icons])

	var panel: CombatRoundPanel = _get_panel()
	if panel != null:
		panel.update_card_icons_displays(role_label == "Attacker", off_icons, def_icons, mor_icons, phase_context)


func _on_opponent_card_discarded(data: Array) -> void:
	var active_card_name: String = _get_card_name(int(data[0]))
	var discarded_card_name: String = _get_card_name(int(data[2]))
	_log_stdout("    [*] %s: ↳ 📇 Discard forced! %s chose and recycled '%s' from card slot %d back into their combat deck." % [
		active_card_name, data[1], discarded_card_name, data[3]
	])
	_queue_console_line("%s ↳ %s %s %d" % [active_card_name, _icons["discard_icon"], discarded_card_name, data[3]])


func _on_extra_icons_logged(data: Array) -> void:
	_log_stdout("🎴 %s extra icons updated (%s) -> %d ⚔️ | %d 🛡️ | %d 🎖️" % [data[0], data[4], data[1], data[2], data[3]])
	var panel: CombatRoundPanel = _get_panel()
	if panel != null:
		panel.update_extra_icons(data[0] == "Attacker", data[1], data[2], data[3], data[4])


func _on_ability_triggered(data: Array) -> void:
	var card_name: String = _get_card_name(int(data[0]))
	var icon_bbcode: String = ""
	if data.size() > 2:
		var icon_key: String = str(data[2])
		if _icons.has(icon_key):
			icon_bbcode = _icons[icon_key] + " "

	_log_stdout("  [*] %s: %s" % [card_name, data[1]])
	_queue_console_line("%s, %s%s" % [card_name, icon_bbcode, str(data[1])])


func _on_tokens_updated(data: Array) -> void:
	var role_label: String = data[0]
	var offence: int = data[1]
	var defence: int = data[2]
	var phase_context: String = data[3] if data.size() > 3 else "damage_step"
	_log_stdout("🪙 %s tokens updated (%s) -> %d ⚔️ | %d 🛡️" % [role_label, phase_context, offence, defence])

	var panel: CombatRoundPanel = _get_panel()
	if panel != null:
		if phase_context == "round_start":
			panel.set_round_start_tokens(role_label, offence, defence)
		else:
			panel.set_assess_damage_step_tokens(role_label, offence, defence)

#endregion


#region Event Handlers — Damage Pipeline & Outcomes

func _on_damage_pre_calculated(data: Array) -> void:
	_log_stdout("\n--- [PRE-DAMAGE SNAPSHOT] ---")
	_log_stdout("%s %s -> ⚔️ %d | 🛡️ %d" % [_role_color(data[0]), data[0], data[1], data[2]])


func _on_damage_resolved(data: Array) -> void:
	_log_stdout("\n--- [DAMAGE RESOLVED] ---")
	_log_stdout("%s takes %d 💥" % [data[0], data[1]])

	var panel: CombatRoundPanel = _get_panel()
	if panel != null:
		panel.set_damage_assessment_pools(data[0], data[1])


func _on_unit_routed(data: Array) -> void:
	_log_stdout("🏳️ %s '%s' routed (took %d dmg)" % [data[0], data[1], data[2]])
	_queue_console_line("%s %d %s %s" % [str(data[1]), data[2], _icons["boom_icon"], _icons["routed_icon"]])


func _on_unit_destroyed(data: Array) -> void:
	var cond: String = "ROUTED" if data[3] else "HEALTHY"
	_log_stdout("💀 %s '%s' (%s) destroyed (%d dmg)" % [data[0], data[1], cond, data[2]])
	_queue_console_line("%s %d %s %s" % [str(data[1]), data[2], _icons["boom_icon"], _icons["skull_icon"]])


func _on_unit_retreated(data: Array) -> void:
	var cond: String = "ROUTED" if data[3] else "HEALTHY"
	_log_stdout("👣 %s '%s' (%s) retreated (%d dmg)" % [data[0], data[1], cond, data[2]])
	_queue_console_line("%s %d %s %s" % [str(data[1]), data[2], _icons["boom_icon"], _icons["retreat_icon"]])


func _on_damage_absorbed(data: Array) -> void:
	_log_stdout("🛡️ %s '%s' absorbed %d damage while routed" % [data[0], data[1], data[2]])
	_queue_console_line("%s %d %s" % [str(data[1]), data[2], _icons["shield_icon"]])


func _on_unit_rallied(data: Array) -> void:
	var card_name: String = _get_card_name(int(data[3]))
	_log_stdout("🤝 %s rallied '%s' (%d HP) via %s" % [data[0], data[1], data[2], card_name])
	_queue_console_line("%s %s %s %d health" % [card_name, _icons["rally_icon"], str(data[1]), data[2]])

#endregion


#region Event Handlers — Termination & Victory

func _on_early_termination(_data: Array) -> void:
	_log_stdout("⚠️ SUDDEN DEATH: one side eliminated")
	_queue_console_line("One side was completely wiped out %s" % _icons["warning_icon"], _get_clamped_panel_index())

	for i in range(active_round_index + 1, active_round_panels.size()):
		if active_round_panels[i] != null:
			active_round_panels[i].update_unit_displays(true, "Match Terminated", "")
			active_round_panels[i].update_unit_displays(false, "Match Terminated", "")


func _on_victory_by_wipeout(data: Array) -> void:
	_log_stdout("🏁 VICTORY BY WIPEOUT: %s" % data[0])
	_queue_console_line("%s wins %s" % [str(data[0]), _icons["flag_icon"]], _get_clamped_panel_index())


func _on_victory_mutual_annihilation(_data: Array) -> void:
	_log_stdout("💥 MUTUAL ANNIHILATION")
	_queue_console_line("Mutual Annihilation %s" % _icons["boom_icon"], _get_clamped_panel_index())


func _on_tiebreaker_morale(data: Array) -> void:
	_log_stdout("--- TIEBREAKER ---\nATK %d | DEF %d" % [data[0], data[1]])
	_queue_console_line("TIEBREAKER Morale ATK %d | DEF %d" % [data[0], data[1]], _get_clamped_panel_index())

#endregion
