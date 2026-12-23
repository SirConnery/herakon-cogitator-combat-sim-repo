extends Object
class_name CombatTelemetry

const Side = CombatSchema.Side
const Stat = CombatSchema.Stat
const U = CombatSchema.U
const TokenSlot = CombatSchema.TokenSlot
const IconSlot = CombatSchema.IconSlot


## Centralized bottleneck for all engine logging phases ("round_start" or "damage_step")
static func log_phase_telemetry(phase: String, state: Dictionary, card_db: Dictionary, round_index: int, on_event: Callable, token_pools: Array = [], atk_icons: Array = [], def_icons: Array = []) -> void:
	var atk: Dictionary = state[Side.ATTACKER]
	var def: Dictionary = state[Side.DEFENDER]

	if atk_icons.is_empty() or def_icons.is_empty():
		atk_icons = CombatUnitOps.get_live_card_icons(atk, card_db, round_index)
		def_icons = CombatUnitOps.get_live_card_icons(def, card_db, round_index)

	match phase:
		"round_start":
			on_event.call("round_start", [round_index])
			log_current_army_statuses(state, on_event)
			log_current_dice_pools(on_event, atk, def, "round_start")
			log_current_extra_icons(on_event, atk["extra_icons"], def["extra_icons"], "round_start")
			log_current_unit_morale(on_event, atk, def, "round_start")
			log_current_card_icons(on_event, atk_icons, def_icons, "round_start")

			if not token_pools.is_empty():
				log_current_token_pools(on_event, token_pools, "round_start")

		"damage_step":
			on_event.call("assess_damage_step_start", [])
			log_current_army_statuses(state, on_event, "damage_step")
			log_current_dice_pools(on_event, atk, def, "damage_step")
			log_current_unit_morale(on_event, atk, def, "damage_step")
			log_current_extra_icons(on_event, atk["extra_icons"], def["extra_icons"], "damage_step")
			log_current_card_icons(on_event, atk_icons, def_icons, "damage_step")

			if not token_pools.is_empty():
				log_current_token_pools(on_event, token_pools, "damage_step")


static func log_current_army_statuses(state: Dictionary, on_event: Callable, phase_context: String = "all") -> void:
	if not on_event.is_valid():
		return

	var sides: Array = [state[Side.ATTACKER], state[Side.DEFENDER]]
	for side in sides:
		var side_name: String = side["name"]
		var unrouted_list: Array[String] = []
		var routed_list: Array[String] = []

		for unit in side["units"]:
			if unit[U.HP] > 0:
				if unit[U.ROUTED]:
					routed_list.append(unit[U.NAME])
				else:
					unrouted_list.append(unit[U.NAME])

		var unrouted_str: String = ", ".join(unrouted_list) if not unrouted_list.is_empty() else "None"
		var routed_str: String = ", ".join(routed_list) if not routed_list.is_empty() else "None"

		on_event.call("unit_status_logged", [side_name, unrouted_str, routed_str, phase_context])


static func log_current_unit_morale(on_event: Callable, atk_side: Dictionary, def_side: Dictionary, phase_context: String = "all") -> void:
	if not on_event.is_valid():
		return

	var atk_morale: int = CombatUnitOps.calculate_current_morale_from_units(atk_side)
	var def_morale: int = CombatUnitOps.calculate_current_morale_from_units(def_side)

	on_event.call("unit_morale_status_logged", ["Attacker", atk_morale, phase_context])
	on_event.call("unit_morale_status_logged", ["Defender", def_morale, phase_context])


static func log_current_dice_pools(on_event: Callable, atk_side: Dictionary, def_side: Dictionary, phase_context: String = "all") -> void:
	if not on_event.is_valid():
		return

	var atk_o: int = atk_side.get(Stat.OFFENCE, 0)
	var atk_d: int = atk_side.get(Stat.DEFENCE, 0)
	var atk_m: int = atk_side.get(Stat.MORALE, 0)

	var def_o: int = def_side.get(Stat.OFFENCE, 0)
	var def_d: int = def_side.get(Stat.DEFENCE, 0)
	var def_m: int = def_side.get(Stat.MORALE, 0)

	on_event.call("dice_pool_status_logged", ["Attacker", atk_o, atk_d, atk_m, phase_context])
	on_event.call("dice_pool_status_logged", ["Defender", def_o, def_d, def_m, phase_context])


static func log_current_card_icons(on_event: Callable, atk_icons: Array, def_icons: Array, phase_context: String = "all") -> void:
	if not on_event.is_valid():
		return

	var a: Array = atk_icons if atk_icons.size() == 3 else [0, 0, 0]
	var d: Array = def_icons if def_icons.size() == 3 else [0, 0, 0]

	on_event.call("card_icons_logged", ["Attacker", a[IconSlot.OFFENCE], a[IconSlot.DEFENCE], a[IconSlot.MORALE], phase_context])
	on_event.call("card_icons_logged", ["Defender", d[IconSlot.OFFENCE], d[IconSlot.DEFENCE], d[IconSlot.MORALE], phase_context])


static func log_current_extra_icons(on_event: Callable, atk_icons: Array, def_icons: Array, phase_context: String = "all") -> void:
	var a: Array = atk_icons if atk_icons.size() == 3 else [0, 0, 0]
	var d: Array = def_icons if def_icons.size() == 3 else [0, 0, 0]

	on_event.call("extra_icons_logged", ["Attacker", a[IconSlot.OFFENCE], a[IconSlot.DEFENCE], a[IconSlot.MORALE], phase_context])
	on_event.call("extra_icons_logged", ["Defender", d[IconSlot.OFFENCE], d[IconSlot.DEFENCE], d[IconSlot.MORALE], phase_context])


static func log_current_token_pools(on_event: Callable, token_pools: Array, phase_context: String) -> void:
	if token_pools.size() < 4:
		return

	on_event.call("tokens_updated", ["Attacker", token_pools[TokenSlot.ATK_OFF], token_pools[TokenSlot.ATK_DEF], phase_context])
	on_event.call("tokens_updated", ["Defender", token_pools[TokenSlot.DEF_OFF], token_pools[TokenSlot.DEF_DEF], phase_context])
