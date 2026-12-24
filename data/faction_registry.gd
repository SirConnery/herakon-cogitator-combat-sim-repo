class_name FactionRegistry
extends RefCounted

static var _cached_db: Dictionary = {}
static var _unit_by_type_cache: Dictionary = {} # faction_id -> { unit_type -> unit_dict }
static var _tier_0_cache: Dictionary = {}       # faction_id -> { is_ship (bool) -> unit_dict }
static var _unit_by_tier_cache: Dictionary = {} # faction_id -> { is_ship (bool) -> { tier_slot (int) -> unit_dict } }
static var _bonus_starting_dice_cache: PackedInt32Array = PackedInt32Array()
static var _color_by_name_cache: Dictionary = {} # faction_name -> { "bg": Color, "border": Color }

static func get_faction_count() -> int:
	return FactionID.size()

## Pre-builds and caches the read-only faction database and O(1) unit lookup tables.
## Call once on the main thread before spawning WorkerThreadPool tasks.
static func warm_cache() -> Dictionary:
	if _cached_db.is_empty():
		_cached_db = get_database()
		_unit_by_type_cache.clear()
		_tier_0_cache.clear()
		_unit_by_tier_cache.clear()
		_color_by_name_cache.clear()
		var max_fid: int = 0
		for fid in FactionID.values():
			if int(fid) > max_fid:
				max_fid = int(fid)
		_bonus_starting_dice_cache.resize(max_fid + 1)
		_bonus_starting_dice_cache.fill(0)
		for faction_id in _cached_db:
			var by_type := {}
			var tier_0 := {}
			var by_tier := {false: {}, true: {}}
			var base_tier: int = _cached_db[faction_id].get("tier_offset", 0)
			var profile_name: String = _cached_db[faction_id].get("name", "")
			if not profile_name.is_empty() and _cached_db[faction_id].has("color"):
				var bg_col: Color = _cached_db[faction_id]["color"]
				var border_col: Color = _cached_db[faction_id].get("accent_color", bg_col.lightened(0.35))
				_color_by_name_cache[profile_name] = {"bg": bg_col, "border": border_col}
			if faction_id >= 0 and faction_id < _bonus_starting_dice_cache.size():
				_bonus_starting_dice_cache[faction_id] = int(_cached_db[faction_id].get("bonus_starting_dice", 0))
			for unit_cfg in _cached_db[faction_id].get("units", []):
				by_type[unit_cfg["unit_type"]] = unit_cfg
				var is_ship_flag: bool = unit_cfg["is_ship"]
				var tier_slot: int = int(unit_cfg["tier"]) - base_tier
				by_tier[is_ship_flag][tier_slot] = unit_cfg
				if unit_cfg["tier"] == base_tier:
					tier_0[is_ship_flag] = unit_cfg
			_unit_by_type_cache[faction_id] = by_type
			_tier_0_cache[faction_id] = tier_0
			_unit_by_tier_cache[faction_id] = by_tier
	return _cached_db

static func get_cached_database() -> Dictionary:
	if _cached_db.is_empty():
		return warm_cache()
	return _cached_db

static func get_bonus_starting_dice(faction_id: int) -> int:
	if _cached_db.is_empty():
		warm_cache()
	if faction_id >= 0 and faction_id < _bonus_starting_dice_cache.size():
		return _bonus_starting_dice_cache[faction_id]
	return 0

## Safe faction display-name lookup that works with sparse FactionID enum values.
static func get_faction_name(faction_id: int) -> String:
	var db: Dictionary = get_cached_database()
	var profile = db.get(faction_id)
	if profile != null and profile.has("name"):
		return profile["name"]
	var enum_idx: int = FactionID.values().find(faction_id)
	if enum_idx != -1:
		return FactionID.keys()[enum_idx]
	return "Faction #%d" % faction_id

static func get_faction_colors_by_name(faction_name: String) -> Dictionary:
	if _cached_db.is_empty():
		warm_cache()
	return _color_by_name_cache.get(faction_name, {})

static func get_faction_colors(faction_id: int) -> Dictionary:
	var db: Dictionary = get_cached_database()
	var profile = db.get(faction_id)
	if profile != null and profile.has("color"):
		var bg_col: Color = profile["color"]
		var border_col: Color = profile.get("accent_color", bg_col.lightened(0.35))
		return {"bg": bg_col, "border": border_col}
	return {}

static func get_unit_blueprint(faction_id: int, unit_type: int) -> Dictionary:
	if _cached_db.is_empty():
		warm_cache()
	var faction_map: Dictionary = _unit_by_type_cache.get(faction_id, {})
	return faction_map.get(unit_type, {})

static func get_tier_0_blueprint(faction_id: int, is_ship: bool) -> Dictionary:
	if _cached_db.is_empty():
		warm_cache()
	var faction_map: Dictionary = _tier_0_cache.get(faction_id, {})
	return faction_map.get(is_ship, {})

## Returns the unit blueprint matching the relative tier slot (0 = base/reinforcement tier, 1 = CL1, etc.).
static func get_unit_by_tier_blueprint(faction_id: int, tier_slot: int, is_ship: bool) -> Dictionary:
	if _cached_db.is_empty():
		warm_cache()
	var faction_map: Dictionary = _unit_by_tier_cache.get(faction_id, {})
	var domain_map: Dictionary = faction_map.get(is_ship, {})
	return domain_map.get(tier_slot, {})

enum FactionID {
	# Base Game (CardIDs 1000-4000)
	SPACE_MARINES = 0,
	CHAOS_SPACE_MARINES = 1,
	ORKS = 2,
	ELDAR = 3,
	# Galaxy in Flames (CardIDs 5000-8000)
	IMPERIAL_GUARD = 4,
	TYRANIDS = 5,
	NECRONS = 6,
	TAU_EMPIRE = 7,
	# Shadow of War (CardIDs 9000-12000)
	SISTERS_OF_BATTLE = 8,
	ADEPTUS_MECHANICUS = 9,
	DARK_ELDAR = 10,
	INQUISITION = 11,
	# The Dying Light (CardIDs 13000-16000)
	ADEPTUS_CUSTODES = 12,
	GENESTEALER_CULTS = 13,
	THOUSAND_SONS = 14,
	LEAGUES_OF_VOTANN = 15,
}

static func _starter_deck(base_id: int) -> Array[int]:
	var deck: Array[int] = []
	for offset in range(1, 6):
		deck.append(base_id + offset)
		deck.append(base_id + offset)
	return deck

static func _upgrade_deck(base_id: int, count: int = 9) -> Array[int]:
	var deck: Array[int] = []
	for offset in range(6, 6 + count):
		deck.append(base_id + offset)
	return deck

static func get_database() -> Dictionary:
	var db: Dictionary = {}
	
	# =========================================================================
	# --- SPACE MARINES (SM) ---
	# =========================================================================
	db[FactionID.SPACE_MARINES] = {
		"name": "Space Marines",
		"color": Color("#1D428A"),
		"accent_color": Color("#4D7FE0"),
		"debug_deck": [], # place card number here. That card becomes your combat_deck with 10 copies. 
		"upgrade_deck": _upgrade_deck(1000),
		"starting_combat_deck": _starter_deck(1000),
		"combat_deck": [],
		"units": [
			# Ground Units
			{"unit_type": CardData.UnitType.SCOUTS, "unit_name": "Scouts", "tier": 0, "is_ship": false, "unit_count": 6, "materiel_cost": 2, "combat_value": 1, "health_value": 2, "morale_value": 2},
			{"unit_type": CardData.UnitType.SPACE_MARINES, "unit_name": "Space Marines", "tier": 1, "is_ship": false, "unit_count": 6, "materiel_cost": 3, "combat_value": 2, "health_value": 3, "morale_value": 3},
			{"unit_type": CardData.UnitType.LAND_RAIDERS, "unit_name": "Land Raiders", "tier": 2, "is_ship": false, "unit_count": 6, "materiel_cost": 4, "combat_value": 3, "health_value": 4, "morale_value": 3},
			{"unit_type": CardData.UnitType.WARLORD_TITANS, "unit_name": "Warlord Titans", "tier": 3, "is_ship": false, "unit_count": 3, "materiel_cost": 5, "combat_value": 3, "health_value": 5, "morale_value": 4},
			# Ships
			{"unit_type": CardData.UnitType.STRIKE_CRUISERS, "unit_name": "Strike Cruisers", "tier": 0, "is_ship": true, "unit_count": 3, "materiel_cost": 2, "combat_value": 2, "health_value": 2, "morale_value": 2},
			{"unit_type": CardData.UnitType.BATTLE_BARGES, "unit_name": "Battle Barges", "tier": 2, "is_ship": true, "unit_count": 3, "materiel_cost": 5, "combat_value": 4, "health_value": 5, "morale_value": 4},
		]
	}
	
	# =========================================================================
	# --- CHAOS SPACE MARINES (CSM) ---
	# =========================================================================
	db[FactionID.CHAOS_SPACE_MARINES] = {
		"name": "Chaos",
		"color": Color("#7A1616"),
		"accent_color": Color("#D93838"),
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(2000),
		"starting_combat_deck": _starter_deck(2000),
		"combat_deck": [],
		"units": [
			# Ground Units
			{"unit_type": CardData.UnitType.CULTISTS, "unit_name": "Cultists", "tier": 0, "is_ship": false, "unit_count": 9, "materiel_cost": 2, "combat_value": 1, "health_value": 2, "morale_value": 2},
			{"unit_type": CardData.UnitType.CHAOS_SPACE_MARINES, "unit_name": "Chaos Marines", "tier": 1, "is_ship": false, "unit_count": 6, "materiel_cost": 3, "combat_value": 3, "health_value": 3, "morale_value": 2},
			{"unit_type": CardData.UnitType.HELBRUTES, "unit_name": "Helbrutes", "tier": 2, "is_ship": false, "unit_count": 3, "materiel_cost": 4, "combat_value": 3, "health_value": 4, "morale_value": 3},
			{"unit_type": CardData.UnitType.CHAOS_REAVER_TITANS, "unit_name": "Chaos Reaver Titans", "tier": 3, "is_ship": false, "unit_count": 3, "materiel_cost": 5, "combat_value": 4, "health_value": 5, "morale_value": 3},
			# Ships
			{"unit_type": CardData.UnitType.ICONOCLAST_DESTROYERS, "unit_name": "Iconoclasts", "tier": 0, "is_ship": true, "unit_count": 3, "materiel_cost": 2, "combat_value": 2, "health_value": 2, "morale_value": 2},
			{"unit_type": CardData.UnitType.REPULSIVE_GRAND_CRUISERS, "unit_name": "Grand Cruisers", "tier": 2, "is_ship": true, "unit_count": 3, "materiel_cost": 5, "combat_value": 4, "health_value": 5, "morale_value": 4}
		]
	}
	
	# =========================================================================
	# --- ORKS ---
	# =========================================================================
	db[FactionID.ORKS] = {
		"name": "Orks",
		"color": Color("#2D6E1E"),
		"accent_color": Color("#63B848"),
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(3000),
		"starting_combat_deck": _starter_deck(3000),
		"combat_deck": [],
		"units": [
			# Ground Units
			{"unit_type": CardData.UnitType.ORK_BOYZ, "unit_name": "Ork Boyz", "tier": 0, "is_ship": false, "unit_count": 9, "materiel_cost": 2, "combat_value": 2, "health_value": 2, "morale_value": 1},
			{"unit_type": CardData.UnitType.NOBZ, "unit_name": "Nobz", "tier": 1, "is_ship": false, "unit_count": 6, "materiel_cost": 3, "combat_value": 2, "health_value": 4, "morale_value": 2},
			{"unit_type": CardData.UnitType.BATTLE_WAGONS, "unit_name": "Battle Wagons", "tier": 2, "is_ship": false, "unit_count": 3, "materiel_cost": 4, "combat_value": 3, "health_value": 5, "morale_value": 2},
			{"unit_type": CardData.UnitType.GARGANTS, "unit_name": "Gargants", "tier": 3, "is_ship": false, "unit_count": 3, "materiel_cost": 5, "combat_value": 3, "health_value": 6, "morale_value": 3},
			# Ships
			{"unit_type": CardData.UnitType.ONSLAUGHTS, "unit_name": "Onslaughts", "tier": 0, "is_ship": true, "unit_count": 3, "materiel_cost": 2, "combat_value": 1, "health_value": 3, "morale_value": 2},
			{"unit_type": CardData.UnitType.KILL_KROOZERS, "unit_name": "Kill Kroozers", "tier": 2, "is_ship": true, "unit_count": 3, "materiel_cost": 5, "combat_value": 3, "health_value": 6, "morale_value": 4}
		]
	}

	# =========================================================================
	# --- ELDAR ---
	# =========================================================================
	db[FactionID.ELDAR] = {
		"name": "Eldar",
		"color": Color("#A89C24"),
		"accent_color": Color("#EDE059"),
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(4000),
		"starting_combat_deck": _starter_deck(4000),
		"combat_deck": [],
		"units": [
			# Ground Units
			{"unit_type": CardData.UnitType.ASPECT_WARRIORS, "unit_name": "Aspect Warriors", "tier": 0, "is_ship": false, "unit_count": 6, "materiel_cost": 2, "combat_value": 2, "health_value": 1, "morale_value": 2},
			{"unit_type": CardData.UnitType.WRAITHGUARDS, "unit_name": "Wraithguards", "tier": 1, "is_ship": false, "unit_count": 3, "materiel_cost": 3, "combat_value": 2, "health_value": 4, "morale_value": 2},
			{"unit_type": CardData.UnitType.FALCONS, "unit_name": "Falcons", "tier": 2, "is_ship": false, "unit_count": 3, "materiel_cost": 4, "combat_value": 3, "health_value": 4, "morale_value": 3},
			{"unit_type": CardData.UnitType.WARLOCK_TITANS, "unit_name": "Warlock Titans", "tier": 3, "is_ship": false, "unit_count": 3, "materiel_cost": 5, "combat_value": 4, "health_value": 5, "morale_value": 3},
			# Ships
			{"unit_type": CardData.UnitType.HELLEBORE_FRIGATES, "unit_name": "Hellebore Frigates", "tier": 0, "is_ship": true, "unit_count": 6, "materiel_cost": 2, "combat_value": 3, "health_value": 2, "morale_value": 1},
			{"unit_type": CardData.UnitType.VOID_STALKERS, "unit_name": "Void Stalkers", "tier": 2, "is_ship": true, "unit_count": 3, "materiel_cost": 5, "combat_value": 4, "health_value": 5, "morale_value": 4}
		]
	}
	
	# =========================================================================
	# --- IMPERIAL GUARD ---
	# =========================================================================
	db[FactionID.IMPERIAL_GUARD] = {
		"name": "Imperial Guard",
		"color": Color("#55613B"),
		"accent_color": Color("#94A66A"),
		"post_generation_injection": [0], # Data-Driven Rule: Automatically injects 1x Tier 0 unit
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(5000),
		"starting_combat_deck": _starter_deck(5000),
		"combat_deck": [],
		"units": [
			# Ground Units 
			{"unit_type": CardData.UnitType.GUARDSMEN, "unit_name": "Guardsmen", "tier": 0, "is_ship": false, "unit_count": 12, "materiel_cost": 2, "combat_value": 1, "health_value": 1, "morale_value": 2},
			{"unit_type": CardData.UnitType.OGRYNS, "unit_name": "Ogryns", "tier": 1, "is_ship": false, "unit_count": 6, "materiel_cost": 3, "combat_value": 2, "health_value": 4, "morale_value": 2},
			{"unit_type": CardData.UnitType.LEMAN_RUSS_BATTLE_TANKS, "unit_name": "Leman Russ Tanks", "tier": 2, "is_ship": false, "unit_count": 6, "materiel_cost": 4, "combat_value": 3, "health_value": 4, "morale_value": 3},
			{"unit_type": CardData.UnitType.WARHOUND_TITANS, "unit_name": "Warhound Titans", "tier": 3, "is_ship": false, "unit_count": 3, "materiel_cost": 5, "combat_value": 3, "health_value": 5, "morale_value": 4},
			# Ships
			{"unit_type": CardData.UnitType.LUNAR_CLASS_CRUISERS, "unit_name": "Lunar Cruisers", "tier": 0, "is_ship": true, "unit_count": 3, "materiel_cost": 2, "combat_value": 2, "health_value": 2, "morale_value": 2},
			{"unit_type": CardData.UnitType.EMPEROR_CLASS_BATTLESHIPS, "unit_name": "Emperor Battleships", "tier": 2, "is_ship": true, "unit_count": 3, "materiel_cost": 5, "combat_value": 4, "health_value": 6, "morale_value": 3}
		]
	}
	
	# =========================================================================
	# --- TYRANIDS ---
	# =========================================================================
	db[FactionID.TYRANIDS] = {
		"name": "Tyranids",
		"color": Color("#8F2462"),
		"accent_color": Color("#DF63AB"),
		"post_generation_injection": [0], # Data-Driven Rule: Automatically injects 1x Tier 0 unit
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(6000),
		"starting_combat_deck": _starter_deck(6000),
		"combat_deck": [],
		"units": [
			# Ground Units
			{"unit_type": CardData.UnitType.GAUNTS, "unit_name": "Gaunts", "tier": 0, "is_ship": false, "unit_count": 6, "materiel_cost": 2, "combat_value": 1, "health_value": 1, "morale_value": 3},
			{"unit_type": CardData.UnitType.TYRANID_WARRIORS, "unit_name": "Tyranid Warriors", "tier": 1, "is_ship": false, "unit_count": 6, "materiel_cost": 3, "combat_value": 3, "health_value": 2, "morale_value": 3},
			{"unit_type": CardData.UnitType.CARNIFEXES, "unit_name": "Carnifexes", "tier": 2, "is_ship": false, "unit_count": 3, "materiel_cost": 4, "combat_value": 4, "health_value": 3, "morale_value": 3},
			{"unit_type": CardData.UnitType.HIEROPHANT_BIO_TITANS, "unit_name": "Bio Titans", "tier": 3, "is_ship": false, "unit_count": 3, "materiel_cost": 5, "combat_value": 5, "health_value": 4, "morale_value": 3},
			# Ships
			{"unit_type": CardData.UnitType.DEVOURER_BIO_SHIPS, "unit_name": "Devourers", "tier": 0, "is_ship": true, "unit_count": 6, "materiel_cost": 2, "combat_value": 1, "health_value": 2, "morale_value": 3},
			{"unit_type": CardData.UnitType.LEVIATHAN_HIVE_SHIPS, "unit_name": "Hive Ships", "tier": 2, "is_ship": true, "unit_count": 3, "materiel_cost": 5, "combat_value": 3, "health_value": 6, "morale_value": 4}
		]
	}
	
	# =========================================================================
	# --- NECRONS ---
	# =========================================================================
	db[FactionID.NECRONS] = {
		"name": "Necrons",
		"color": Color("#0E4F3D"),
		"accent_color": Color("#33D674"),
		"max_deployment_units": 3, # Data-Driven Rule: Hard limits deployment sizing ceilings to 3 units max
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(7000),
		"starting_combat_deck": _starter_deck(7000),
		"combat_deck": [],
		"units": [
			# Ground Units
			{"unit_type": CardData.UnitType.NECRON_WARRIORS, "unit_name": "Necron Warriors", "tier": 0, "is_ship": false, "unit_count": 4, "materiel_cost": 2, "combat_value": 2, "health_value": 3, "morale_value": 0},
			{"unit_type": CardData.UnitType.IMMORTALS, "unit_name": "Immortals", "tier": 1, "is_ship": false, "unit_count": 3, "materiel_cost": 3, "combat_value": 3, "health_value": 4, "morale_value": 1},
			{"unit_type": CardData.UnitType.MONOLITHS, "unit_name": "Monoliths", "tier": 2, "is_ship": false, "unit_count": 2, "materiel_cost": 4, "combat_value": 3, "health_value": 5, "morale_value": 2},
			{"unit_type": CardData.UnitType.CTAN_SHARDS, "unit_name": "C'tan Shards", "tier": 3, "is_ship": false, "unit_count": 1, "materiel_cost": 5, "combat_value": 3, "health_value": 6, "morale_value": 3},
			# Ships
			{"unit_type": CardData.UnitType.HARVEST_SHIPS, "unit_name": "Harvest Ships", "tier": 0, "is_ship": true, "unit_count": 3, "materiel_cost": 2, "combat_value": 2, "health_value": 3, "morale_value": 1},
			{"unit_type": CardData.UnitType.CAIRN_TOMB_SHIPS, "unit_name": "Cairn Tomb Ships", "tier": 2, "is_ship": true, "unit_count": 2, "materiel_cost": 5, "combat_value": 3, "health_value": 6, "morale_value": 4}
		]
	}
	
	# =========================================================================
	# --- T'AU EMPIRE ---
	# =========================================================================
	db[FactionID.TAU_EMPIRE] = {
		"name": "Tau",
		"color": Color("#BA6118"),
		"accent_color": Color("#F29D4B"),
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(8000),
		"starting_combat_deck": _starter_deck(8000),
		"combat_deck": [],
		"units": [
			# Ground Units
			{"unit_type": CardData.UnitType.FIRE_WARRIORS, "unit_name": "Fire Warriors", "tier": 0, "is_ship": false, "unit_count": 6, "materiel_cost": 2, "combat_value": 2, "health_value": 1, "morale_value": 2},
			{"unit_type": CardData.UnitType.CRISIS_BATTLE_SUITS, "unit_name": "Crisis Battlesuits", "tier": 1, "is_ship": false, "unit_count": 6, "materiel_cost": 3, "combat_value": 3, "health_value": 3, "morale_value": 2},
			{"unit_type": CardData.UnitType.HAMMERHEAD_GUNSHIPS, "unit_name": "Hammerhead Gunships", "tier": 2, "is_ship": false, "unit_count": 3, "materiel_cost": 4, "combat_value": 4, "health_value": 4, "morale_value": 2},
			{"unit_type": CardData.UnitType.SUPREMACY_ARMOURS, "unit_name": "Supremacy Armours", "tier": 3, "is_ship": false, "unit_count": 3, "materiel_cost": 5, "combat_value": 4, "health_value": 5, "morale_value": 3},
			# Ships
			{"unit_type": CardData.UnitType.PROTECTOR_CRUISERS, "unit_name": "Protector Cruisers", "tier": 0, "is_ship": true, "unit_count": 2, "materiel_cost": 2, "combat_value": 3, "health_value": 1, "morale_value": 2},
			{"unit_type": CardData.UnitType.CUSTODIAN_CARRIERS, "unit_name": "Custodian Carriers", "tier": 2, "is_ship": true, "unit_count": 2, "materiel_cost": 5, "combat_value": 5, "health_value": 4, "morale_value": 4}
		]
	}

	# =========================================================================
	# --- SHADOW OF WAR (9-12): SISTERS, ADMECH, DARK ELDAR, INQUISITION ---
	# =========================================================================

	# --- 9: SISTERS OF BATTLE ---
	db[FactionID.SISTERS_OF_BATTLE] = {
		"name": "Sisters of Battle",
		"color": Color("#696E78"),
		"accent_color": Color("#D44A68"),
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(9000),
		"starting_combat_deck": _starter_deck(9000),
		"combat_deck": [],
		"units": [
			# Ground Units
			{"unit_type": CardData.UnitType.SISTERS_REPENTIA, "unit_name": "Sisters Repentia", "tier": 0, "is_ship": false, "unit_count": 6, "materiel_cost": 2, "combat_value": 0, "health_value": 2, "morale_value": 3},
			{"unit_type": CardData.UnitType.BATTLE_SISTERS, "unit_name": "Battle Sisters", "tier": 1, "is_ship": false, "unit_count": 6, "materiel_cost": 3, "combat_value": 2, "health_value": 3, "morale_value": 3},
			{"unit_type": CardData.UnitType.EXORCIST_TANKS, "unit_name": "Exorcist Tanks", "tier": 2, "is_ship": false, "unit_count": 3, "materiel_cost": 4, "combat_value": 4, "health_value": 4, "morale_value": 2},
			{"unit_type": CardData.UnitType.LIVING_SAINT, "unit_name": "Living Saint", "tier": 3, "is_ship": false, "unit_count": 1, "materiel_cost": 5, "combat_value": 4, "health_value": 4, "morale_value": 4},
			# Ships
			{"unit_type": CardData.UnitType.SOB_ENDURANCE_LIGHT_CRUISERS, "unit_name": "Endurance Light Cruisers", "tier": 0, "is_ship": true, "unit_count": 3, "materiel_cost": 2, "combat_value": 1, "health_value": 3, "morale_value": 2},
			{"unit_type": CardData.UnitType.APOCALYPSE_CLASS_BATTLESHIPS, "unit_name": "Apocalypse-Class Battleships", "tier": 2, "is_ship": true, "unit_count": 3, "materiel_cost": 5, "combat_value": 6, "health_value": 5, "morale_value": 2},
		]
	}

	# --- 10: ADEPTUS MECHANICUS ---
	db[FactionID.ADEPTUS_MECHANICUS] = {
		"name": "Adeptus Mechanicus",
		"color": Color("#9E3418"),
		"accent_color": Color("#E66E45"),
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(10000),
		"starting_combat_deck": _starter_deck(10000),
		"combat_deck": [],
		"units": [
			# Ground Units
			{"unit_type": CardData.UnitType.SKITARII, "unit_name": "Skitarii", "tier": 0, "is_ship": false, "unit_count": 8, "materiel_cost": 2, "combat_value": 2, "health_value": 1, "morale_value": 2},
			{"unit_type": CardData.UnitType.KATAPHRON_BATTLE_SERVITORS, "unit_name": "Kataphron Battle Servitors", "tier": 1, "is_ship": false, "unit_count": 3, "materiel_cost": 3, "combat_value": 2, "health_value": 4, "morale_value": 2},
			{"unit_type": CardData.UnitType.ONAGER_DUNECRAWLERS, "unit_name": "Onager Dunecrawlers", "tier": 2, "is_ship": false, "unit_count": 3, "materiel_cost": 4, "combat_value": 3, "health_value": 4, "morale_value": 3},
			{"unit_type": CardData.UnitType.WARLORD_BATTLE_TITANS, "unit_name": "Warlord Battle Titans", "tier": 3, "is_ship": false, "unit_count": 3, "materiel_cost": 5, "combat_value": 3, "health_value": 5, "morale_value": 4},
			# Ships
			{"unit_type": CardData.UnitType.ADMECH_ENDURANCE_LIGHT_CRUISERS, "unit_name": "Endurance Light Cruisers", "tier": 0, "is_ship": true, "unit_count": 3, "materiel_cost": 2, "combat_value": 2, "health_value": 3, "morale_value": 1},
			{"unit_type": CardData.UnitType.ARK_MECHANICUS_BATTLESHIPS, "unit_name": "Ark Mechanicus Battleships", "tier": 2, "is_ship": true, "unit_count": 3, "materiel_cost": 5, "combat_value": 4, "health_value": 4, "morale_value": 5},
		]
	}

	# --- 11: DARK ELDAR ---
	db[FactionID.DARK_ELDAR] = {
		"name": "Dark Eldar",
		"color": Color("#115A66"),
		"accent_color": Color("#3DC4D6"),
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(11000),
		"starting_combat_deck": _starter_deck(11000),
		"combat_deck": [],
		"units": [
			# Ground Units (Tiers 0, 1, 2 only — no Tier 3 unit)
			{"unit_type": CardData.UnitType.KABALITE_WARRIORS, "unit_name": "Kabalite Warriors", "tier": 0, "is_ship": false, "unit_count": 6, "materiel_cost": 2, "combat_value": 2, "health_value": 1, "morale_value": 2},
			{"unit_type": CardData.UnitType.WYCHES, "unit_name": "Wyches", "tier": 1, "is_ship": false, "unit_count": 4, "materiel_cost": 3, "combat_value": 3, "health_value": 3, "morale_value": 2},
			{"unit_type": CardData.UnitType.RAVAGERS, "unit_name": "Ravagers", "tier": 2, "is_ship": false, "unit_count": 4, "materiel_cost": 4, "combat_value": 3, "health_value": 5, "morale_value": 2},
			# Ships
			{"unit_type": CardData.UnitType.VENOM_BLADE_FRIGATES, "unit_name": "Venom Blade Frigates", "tier": 0, "is_ship": true, "unit_count": 6, "materiel_cost": 2, "combat_value": 3, "health_value": 2, "morale_value": 1},
			{"unit_type": CardData.UnitType.DYING_SUNS_BATTLESHIPS, "unit_name": "Dying Suns Battleships", "tier": 2, "is_ship": true, "unit_count": 3, "materiel_cost": 5, "combat_value": 5, "health_value": 4, "morale_value": 4},
		]
	}

	# --- 12: INQUISITION ---
	db[FactionID.INQUISITION] = {
		"name": "Inquisition",
		"color": Color("#2E2A33"),
		"accent_color": Color("#CC2936"),
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(12000),
		"starting_combat_deck": _starter_deck(12000),
		"combat_deck": [],
		"units": [
			# Ground Units
			{"unit_type": CardData.UnitType.STORMTROOPERS, "unit_name": "Stormtroopers", "tier": 0, "is_ship": false, "unit_count": 6, "materiel_cost": 2, "combat_value": 2, "health_value": 2, "morale_value": 1},
			{"unit_type": CardData.UnitType.DEATHWATCH, "unit_name": "Deathwatch", "tier": 1, "is_ship": false, "unit_count": 3, "materiel_cost": 3, "combat_value": 3, "health_value": 3, "morale_value": 2},
			{"unit_type": CardData.UnitType.VALKYRIES, "unit_name": "Valkyries", "tier": 2, "is_ship": false, "unit_count": 3, "materiel_cost": 4, "combat_value": 4, "health_value": 3, "morale_value": 3},
			{"unit_type": CardData.UnitType.GREY_KNIGHTS, "unit_name": "Grey Knights", "tier": 3, "is_ship": false, "unit_count": 3, "materiel_cost": 5, "combat_value": 3, "health_value": 6, "morale_value": 3},
			# Ships
			{"unit_type": CardData.UnitType.ROGUE_TRADERS, "unit_name": "Rogue Traders", "tier": 0, "is_ship": true, "unit_count": 3, "materiel_cost": 2, "combat_value": 2, "health_value": 2, "morale_value": 2},
			{"unit_type": CardData.UnitType.BLACK_SHIPS, "unit_name": "Black Ships", "tier": 2, "is_ship": true, "unit_count": 3, "materiel_cost": 5, "combat_value": 4, "health_value": 5, "morale_value": 4},
		]
	}

	# =========================================================================
	# --- THE DYING LIGHT (13-16): CUSTODES, GSC, THOUSAND SONS, VOTANN ---
	# =========================================================================

	# --- 13: ADEPTUS CUSTODES (CUSTODES) ---
	db[FactionID.ADEPTUS_CUSTODES] = {
		"name": "Custodes",
		"color": Color("#8C6514"),
		"accent_color": Color("#F5CE42"),
		"max_deployment_units": 2, # Data-Driven Rule: Hard limits deployment sizing ceiling to 2 units max
		"tier_offset": 1,          # Custodes units start at Command Level 1 (Ground: 1-4, Ships: 1 & 3)
		"bonus_starting_dice": 1,  # Starts combat with +1 bonus die (respects starting dice cap)
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(13000),
		"starting_combat_deck": _starter_deck(13000),
		"combat_deck": [],
		"units": [
			# Ground Units (Command Levels 1, 2, 3, 4)
			{"unit_type": CardData.UnitType.CUSTODIAN_GUARDS, "unit_name": "Custodian Guards", "tier": 1, "is_ship": false, "unit_count": 3, "materiel_cost": 3, "combat_value": 2, "health_value": 4, "morale_value": 2},
			{"unit_type": CardData.UnitType.BLADE_CHAMPIONS, "unit_name": "Blade Champions", "tier": 2, "is_ship": false, "unit_count": 2, "materiel_cost": 4, "combat_value": 4, "health_value": 4, "morale_value": 3},
			{"unit_type": CardData.UnitType.CONTEMPTOR_GALATUS_DREADNOUGHTS, "unit_name": "Contemptor Galatus Dreadnoughts", "tier": 3, "is_ship": false, "unit_count": 2, "materiel_cost": 5, "combat_value": 4, "health_value": 5, "morale_value": 4},
			{"unit_type": CardData.UnitType.TRAJANN_VALORIS, "unit_name": "Trajann Valoris", "tier": 4, "is_ship": false, "unit_count": 1, "materiel_cost": 6, "combat_value": 5, "health_value": 7, "morale_value": 3},
			# Ships (Command Levels 1, 3)
			{"unit_type": CardData.UnitType.CLASSIFIED_CRUISERS, "unit_name": "Classified Cruisers", "tier": 1, "is_ship": true, "unit_count": 2, "materiel_cost": 3, "combat_value": 3, "health_value": 4, "morale_value": 2},
			{"unit_type": CardData.UnitType.MOIRAIDEIS, "unit_name": "Moiraideis", "tier": 3, "is_ship": true, "unit_count": 3, "materiel_cost": 6, "combat_value": 6, "health_value": 6, "morale_value": 4},
		]
	}

	# --- 14: GENESTEALER CULTS (GSC) ---
	db[FactionID.GENESTEALER_CULTS] = {
		"name": "GSC",
		"color": Color("#572A85"),
		"accent_color": Color("#A56CE0"),
		"post_generation_injection": [0], # Data-Driven Rule: Automatically injects 1x Tier 0 unit (ground only)
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(14000),
		"starting_combat_deck": _starter_deck(14000),
		"combat_deck": [],
		"units": [
			# Ground Units
			{"unit_type": CardData.UnitType.NEOPHYTE_HYBRIDS, "unit_name": "Neophyte Hybrids", "tier": 0, "is_ship": false, "unit_count": 10, "materiel_cost": 2, "combat_value": 1, "health_value": 2, "morale_value": 1},
			{"unit_type": CardData.UnitType.HYBRID_METAMORPHS, "unit_name": "Hybrid Metamorphs", "tier": 1, "is_ship": false, "unit_count": 6, "materiel_cost": 3, "combat_value": 2, "health_value": 3, "morale_value": 2},
			{"unit_type": CardData.UnitType.PURESTRAIN_GENESTEALERS, "unit_name": "Purestrain Genestealers", "tier": 2, "is_ship": false, "unit_count": 5, "materiel_cost": 4, "combat_value": 2, "health_value": 4, "morale_value": 3},
			{"unit_type": CardData.UnitType.THE_PATRIARCH, "unit_name": "The Patriarch", "tier": 3, "is_ship": false, "unit_count": 1, "materiel_cost": 5, "combat_value": 3, "health_value": 4, "morale_value": 4},
			# Ships
			{"unit_type": CardData.UnitType.STOLEN_FREIGHTERS, "unit_name": "Stolen Freighters", "tier": 0, "is_ship": true, "unit_count": 3, "materiel_cost": 2, "combat_value": 1, "health_value": 2, "morale_value": 3},
			{"unit_type": CardData.UnitType.STOLEN_BATTLESHIPS, "unit_name": "Stolen Battleships", "tier": 2, "is_ship": true, "unit_count": 2, "materiel_cost": 5, "combat_value": 3, "health_value": 4, "morale_value": 6},
		]
	}

	# --- 15: THOUSAND SONS (TS) ---
	db[FactionID.THOUSAND_SONS] = {
		"name": "TS",
		"color": Color("#1374A8"),
		"accent_color": Color("#4CC2F0"),
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(15000),
		"starting_combat_deck": _starter_deck(15000),
		"combat_deck": [],
		"units": [
			# Ground Units
			{"unit_type": CardData.UnitType.TZAANGORS, "unit_name": "Tzaangors", "tier": 0, "is_ship": false, "unit_count": 9, "materiel_cost": 2, "combat_value": 2, "health_value": 1, "morale_value": 2},
			{"unit_type": CardData.UnitType.RUBRIC_MARINES, "unit_name": "Rubric Marines", "tier": 1, "is_ship": false, "unit_count": 6, "materiel_cost": 3, "combat_value": 2, "health_value": 3, "morale_value": 3},
			{"unit_type": CardData.UnitType.EXALTED_SORCERERS, "unit_name": "Exalted Sorcerers", "tier": 2, "is_ship": false, "unit_count": 2, "materiel_cost": 4, "combat_value": 4, "health_value": 4, "morale_value": 2},
			{"unit_type": CardData.UnitType.LORDS_OF_CHANGE, "unit_name": "Lords of Change", "tier": 3, "is_ship": false, "unit_count": 3, "materiel_cost": 5, "combat_value": 4, "health_value": 6, "morale_value": 2},
			# Ships
			{"unit_type": CardData.UnitType.RUBRICIAN_FRIGATES, "unit_name": "Rubrician Frigates", "tier": 0, "is_ship": true, "unit_count": 3, "materiel_cost": 2, "combat_value": 2, "health_value": 2, "morale_value": 2},
			{"unit_type": CardData.UnitType.SILVER_TOWERS, "unit_name": "Silver Towers", "tier": 2, "is_ship": true, "unit_count": 2, "materiel_cost": 5, "combat_value": 5, "health_value": 5, "morale_value": 3},
		]
	}

	# --- 16: LEAGUES OF VOTANN (VOTANN) ---
	db[FactionID.LEAGUES_OF_VOTANN] = {
		"name": "Votann",
		"color": Color("#733F24"),
		"accent_color": Color("#C77D52"),
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(16000, 12),
		"starting_combat_deck": _starter_deck(16000),
		"combat_deck": [],
		"units": [
			# Ground Units
			{"unit_type": CardData.UnitType.HEARTHKYN_WARRIORS, "unit_name": "Hearthkyn Warriors", "tier": 0, "is_ship": false, "unit_count": 6, "materiel_cost": 2, "combat_value": 2, "health_value": 2, "morale_value": 1},
			{"unit_type": CardData.UnitType.EINHYR_HEARTHGUARDS, "unit_name": "Einhyr Hearthguards", "tier": 1, "is_ship": false, "unit_count": 6, "materiel_cost": 3, "combat_value": 2, "health_value": 3, "morale_value": 3},
			{"unit_type": CardData.UnitType.HERNKYN_PIONEERS, "unit_name": "Hernkyn Pioneers", "tier": 2, "is_ship": false, "unit_count": 3, "materiel_cost": 4, "combat_value": 3, "health_value": 5, "morale_value": 2},
			{"unit_type": CardData.UnitType.HEKATON_LAND_FORTRESSES, "unit_name": "Hekaton Land Fortresses", "tier": 3, "is_ship": false, "unit_count": 3, "materiel_cost": 5, "combat_value": 3, "health_value": 3, "morale_value": 6},
			# Ships
			{"unit_type": CardData.UnitType.BASTION_COMMERCE_VESSELS, "unit_name": "Bastion Commerce Vessels", "tier": 0, "is_ship": true, "unit_count": 5, "materiel_cost": 2, "combat_value": 2, "health_value": 3, "morale_value": 1},
			{"unit_type": CardData.UnitType.STRONGHOLD_COMMERCE_VESSELS, "unit_name": "Stronghold Commerce Vessels", "tier": 2, "is_ship": true, "unit_count": 3, "materiel_cost": 5, "combat_value": 4, "health_value": 5, "morale_value": 4},
		]
	}
	
	return db
