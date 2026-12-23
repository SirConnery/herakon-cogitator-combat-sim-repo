class_name FactionRegistry
extends RefCounted

static var _cached_db: Dictionary = {}
static var _unit_by_type_cache: Dictionary = {} # faction_id -> { unit_type -> unit_dict }
static var _tier_0_cache: Dictionary = {}       # faction_id -> { is_ship (bool) -> unit_dict }

static func get_faction_count() -> int:
	return FactionID.size()

## Pre-builds and caches the read-only faction database and O(1) unit lookup tables.
## Call once on the main thread before spawning WorkerThreadPool tasks.
static func warm_cache() -> Dictionary:
	if _cached_db.is_empty():
		_cached_db = get_database()
		_unit_by_type_cache.clear()
		_tier_0_cache.clear()
		for faction_id in _cached_db:
			var by_type := {}
			var tier_0 := {}
			for unit_cfg in _cached_db[faction_id].get("units", []):
				by_type[unit_cfg["unit_type"]] = unit_cfg
				if unit_cfg["tier"] == 0:
					tier_0[unit_cfg["is_ship"]] = unit_cfg
			_unit_by_type_cache[faction_id] = by_type
			_tier_0_cache[faction_id] = tier_0
	return _cached_db

static func get_cached_database() -> Dictionary:
	if _cached_db.is_empty():
		return warm_cache()
	return _cached_db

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

enum FactionID {
	SPACE_MARINES,
	CHAOS_SPACE_MARINES,
	ORKS,
	ELDAR,
	IMPERIAL_GUARD,
	TYRANIDS,
	NECRONS,
	TAU_EMPIRE,
}

static func _starter_deck(base_id: int) -> Array[int]:
	var deck: Array[int] = []
	for offset in range(1, 6):
		deck.append(base_id + offset)
		deck.append(base_id + offset)
	return deck

static func _upgrade_deck(base_id: int) -> Array[int]:
	var deck: Array[int] = []
	for offset in range(6, 15):
		deck.append(base_id + offset)
	return deck

static func get_database() -> Dictionary:
	var db: Dictionary = {}
	
	# =========================================================================
	# --- SPACE MARINES (SM) ---
	# =========================================================================
	db[FactionID.SPACE_MARINES] = {
		"name": "Space Marines",
		"debug_deck": [], # place card number here. That card becomes your combat_deck with 10 copies. 
		"upgrade_deck": _upgrade_deck(1000),
		"starting_combat_deck": _starter_deck(1000),
		"combat_deck": [],
		"units": [
			# Ground Units
			{"unit_type": CardData.UnitType.SCOUTS, "unit_name": "Scouts", "tier": 0, "is_ship": false, "unit_count": 6, "combat_value": 1, "health_value": 2, "morale_value": 2},
			{"unit_type": CardData.UnitType.SPACE_MARINES, "unit_name": "Space Marines", "tier": 1, "is_ship": false, "unit_count": 6, "combat_value": 2, "health_value": 3, "morale_value": 3},
			{"unit_type": CardData.UnitType.LAND_RAIDERS, "unit_name": "Land Raiders", "tier": 2, "is_ship": false, "unit_count": 6, "combat_value": 3, "health_value": 4, "morale_value": 3},
			{"unit_type": CardData.UnitType.WARLORD_TITANS, "unit_name": "Warlord Titans", "tier": 3, "is_ship": false, "unit_count": 3, "combat_value": 3, "health_value": 5, "morale_value": 4},
			# Ships
			{"unit_type": CardData.UnitType.STRIKE_CRUISERS, "unit_name": "Strike Cruisers", "tier": 0, "is_ship": true, "unit_count": 3, "combat_value": 2, "health_value": 2, "morale_value": 2},
			{"unit_type": CardData.UnitType.BATTLE_BARGES, "unit_name": "Battle Barges", "tier": 2, "is_ship": true, "unit_count": 3, "combat_value": 4, "health_value": 5, "morale_value": 4},
		]
	}
	
	# =========================================================================
	# --- CHAOS SPACE MARINES (CSM) ---
	# =========================================================================
	db[FactionID.CHAOS_SPACE_MARINES] = {
		"name": "Chaos",
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(2000),
		"starting_combat_deck": _starter_deck(2000),
		"combat_deck": [],
		"units": [
			# Ground Units
			{"unit_type": CardData.UnitType.CULTISTS, "unit_name": "Cultists", "tier": 0, "is_ship": false, "unit_count": 9, "combat_value": 1, "health_value": 2, "morale_value": 2},
			{"unit_type": CardData.UnitType.CHAOS_SPACE_MARINES, "unit_name": "Chaos Marines", "tier": 1, "is_ship": false, "unit_count": 6, "combat_value": 3, "health_value": 3, "morale_value": 2},
			{"unit_type": CardData.UnitType.HELBRUTES, "unit_name": "Helbrutes", "tier": 2, "is_ship": false, "unit_count": 3, "combat_value": 3, "health_value": 4, "morale_value": 3},
			{"unit_type": CardData.UnitType.CHAOS_REAVER_TITANS, "unit_name": "Chaos Reaver Titans", "tier": 3, "is_ship": false, "unit_count": 3, "combat_value": 4, "health_value": 5, "morale_value": 3},
			# Ships
			{"unit_type": CardData.UnitType.ICONOCLAST_DESTROYERS, "unit_name": "Iconoclasts", "tier": 0, "is_ship": true, "unit_count": 3, "combat_value": 2, "health_value": 2, "morale_value": 2},
			{"unit_type": CardData.UnitType.REPULSIVE_GRAND_CRUISERS, "unit_name": "Grand Cruisers", "tier": 2, "is_ship": true, "unit_count": 3, "combat_value": 4, "health_value": 5, "morale_value": 4}
		]
	}
	
	# =========================================================================
	# --- ORKS ---
	# =========================================================================
	db[FactionID.ORKS] = {
		"name": "Orks",
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(3000),
		"starting_combat_deck": _starter_deck(3000),
		"combat_deck": [],
		"units": [
			# Ground Units
			{"unit_type": CardData.UnitType.ORK_BOYZ, "unit_name": "Ork Boyz", "tier": 0, "is_ship": false, "unit_count": 9, "combat_value": 2, "health_value": 2, "morale_value": 1},
			{"unit_type": CardData.UnitType.NOBZ, "unit_name": "Nobz", "tier": 1, "is_ship": false, "unit_count": 6, "combat_value": 2, "health_value": 4, "morale_value": 2},
			{"unit_type": CardData.UnitType.BATTLE_WAGONS, "unit_name": "Battle Wagons", "tier": 2, "is_ship": false, "unit_count": 3, "combat_value": 3, "health_value": 5, "morale_value": 2},
			{"unit_type": CardData.UnitType.GARGANTS, "unit_name": "Gargants", "tier": 3, "is_ship": false, "unit_count": 3, "combat_value": 3, "health_value": 6, "morale_value": 3},
			# Ships
			{"unit_type": CardData.UnitType.ONSLAUGHTS, "unit_name": "Onslaughts", "tier": 0, "is_ship": true, "unit_count": 3, "combat_value": 1, "health_value": 3, "morale_value": 2},
			{"unit_type": CardData.UnitType.KILL_KROOZERS, "unit_name": "Kill Kroozers", "tier": 2, "is_ship": true, "unit_count": 3, "combat_value": 3, "health_value": 6, "morale_value": 4}
		]
	}

	# =========================================================================
	# --- ELDAR ---
	# =========================================================================
	db[FactionID.ELDAR] = {
		"name": "Eldar",
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(4000),
		"starting_combat_deck": _starter_deck(4000),
		"combat_deck": [],
		"units": [
			# Ground Units
			{"unit_type": CardData.UnitType.ASPECT_WARRIORS, "unit_name": "Aspect Warriors", "tier": 0, "is_ship": false, "unit_count": 6, "combat_value": 2, "health_value": 1, "morale_value": 2},
			{"unit_type": CardData.UnitType.WRAITHGUARDS, "unit_name": "Wraithguards", "tier": 1, "is_ship": false, "unit_count": 3, "combat_value": 2, "health_value": 4, "morale_value": 2},
			{"unit_type": CardData.UnitType.FALCONS, "unit_name": "Falcons", "tier": 2, "is_ship": false, "unit_count": 3, "combat_value": 3, "health_value": 4, "morale_value": 3},
			{"unit_type": CardData.UnitType.WARLOCK_TITANS, "unit_name": "Warlock Titans", "tier": 3, "is_ship": false, "unit_count": 3, "combat_value": 4, "health_value": 5, "morale_value": 3},
			# Ships
			{"unit_type": CardData.UnitType.HELLEBORE_FRIGATES, "unit_name": "Hellebore Frigates", "tier": 0, "is_ship": true, "unit_count": 6, "combat_value": 3, "health_value": 2, "morale_value": 1},
			{"unit_type": CardData.UnitType.VOID_STALKERS, "unit_name": "Void Stalkers", "tier": 2, "is_ship": true, "unit_count": 3, "combat_value": 4, "health_value": 5, "morale_value": 4}
		]
	}
	
	# =========================================================================
	# --- IMPERIAL GUARD ---
	# =========================================================================
	db[FactionID.IMPERIAL_GUARD] = {
		"name": "Imperial Guard",
		"post_generation_injection": [0], # Data-Driven Rule: Automatically injects 1x Tier 0 unit
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(5000),
		"starting_combat_deck": _starter_deck(5000),
		"combat_deck": [],
		"units": [
			# Ground Units 
			{"unit_type": CardData.UnitType.GUARDSMEN, "unit_name": "Guardsmen", "tier": 0, "is_ship": false, "unit_count": 12, "combat_value": 1, "health_value": 1, "morale_value": 2},
			{"unit_type": CardData.UnitType.OGRYNS, "unit_name": "Ogryns", "tier": 1, "is_ship": false, "unit_count": 6, "combat_value": 2, "health_value": 4, "morale_value": 2},
			{"unit_type": CardData.UnitType.LEMAN_RUSS_BATTLE_TANKS, "unit_name": "Leman Russ Tanks", "tier": 2, "is_ship": false, "unit_count": 6, "combat_value": 3, "health_value": 4, "morale_value": 3},
			{"unit_type": CardData.UnitType.WARHOUND_TITANS, "unit_name": "Warhound Titans", "tier": 3, "is_ship": false, "unit_count": 3, "combat_value": 3, "health_value": 5, "morale_value": 4},
			# Ships
			{"unit_type": CardData.UnitType.LUNAR_CLASS_CRUISERS, "unit_name": "Lunar Cruisers", "tier": 0, "is_ship": true, "unit_count": 3, "combat_value": 2, "health_value": 2, "morale_value": 2},
			{"unit_type": CardData.UnitType.EMPEROR_CLASS_BATTLESHIPS, "unit_name": "Emperor Battleships", "tier": 2, "is_ship": true, "unit_count": 3, "combat_value": 4, "health_value": 6, "morale_value": 3}
		]
	}
	
	# =========================================================================
	# --- TYRANIDS ---
	# =========================================================================
	db[FactionID.TYRANIDS] = {
		"name": "Tyranids",
		"post_generation_injection": [0], # Data-Driven Rule: Automatically injects 1x Tier 0 unit
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(6000),
		"starting_combat_deck": _starter_deck(6000),
		"combat_deck": [],
		"units": [
			# Ground Units
			{"unit_type": CardData.UnitType.GAUNTS, "unit_name": "Gaunts", "tier": 0, "is_ship": false, "unit_count": 9, "combat_value": 1, "health_value": 1, "morale_value": 3},
			{"unit_type": CardData.UnitType.TYRANID_WARRIORS, "unit_name": "Tyrannid Warriors", "tier": 1, "is_ship": false, "unit_count": 6, "combat_value": 3, "health_value": 2, "morale_value": 3},
			{"unit_type": CardData.UnitType.CARNIFEXES, "unit_name": "Carnifexes", "tier": 2, "is_ship": false, "unit_count": 3, "combat_value": 4, "health_value": 3, "morale_value": 3},
			{"unit_type": CardData.UnitType.HIEROPHANT_BIO_TITANS, "unit_name": "Bio Titans", "tier": 3, "is_ship": false, "unit_count": 3, "combat_value": 5, "health_value": 4, "morale_value": 3},
			# Ships
			{"unit_type": CardData.UnitType.DEVOURER_BIO_SHIPS, "unit_name": "Devourers", "tier": 0, "is_ship": true, "unit_count": 6, "combat_value": 1, "health_value": 2, "morale_value": 3},
			{"unit_type": CardData.UnitType.LEVIATHAN_HIVE_SHIPS, "unit_name": "Hive Ships", "tier": 2, "is_ship": true, "unit_count": 3, "combat_value": 3, "health_value": 6, "morale_value": 4}
		]
	}
	
	# =========================================================================
	# --- NECRONS ---
	# =========================================================================
	db[FactionID.NECRONS] = {
		"name": "Necrons",
		"max_deployment_units": 3, # Data-Driven Rule: Hard limits deployment sizing ceilings to 3 units max
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(7000),
		"starting_combat_deck": _starter_deck(7000),
		"combat_deck": [],
		"units": [
			# Ground Units
			{"unit_type": CardData.UnitType.NECRON_WARRIORS, "unit_name": "Necron Warriors", "tier": 0, "is_ship": false, "unit_count": 4, "combat_value": 2, "health_value": 3, "morale_value": 0},
			{"unit_type": CardData.UnitType.IMMORTALS, "unit_name": "Immortals", "tier": 1, "is_ship": false, "unit_count": 3, "combat_value": 3, "health_value": 4, "morale_value": 1},
			{"unit_type": CardData.UnitType.MONOLITHS, "unit_name": "Monoliths", "tier": 2, "is_ship": false, "unit_count": 2, "combat_value": 3, "health_value": 5, "morale_value": 2},
			{"unit_type": CardData.UnitType.CTAN_SHARDS, "unit_name": "C'tan Shards", "tier": 3, "is_ship": false, "unit_count": 1, "combat_value": 3, "health_value": 6, "morale_value": 3},
			# Ships
			{"unit_type": CardData.UnitType.HARVEST_SHIPS, "unit_name": "Harvest Ships", "tier": 0, "is_ship": true, "unit_count": 3, "combat_value": 2, "health_value": 3, "morale_value": 1},
			{"unit_type": CardData.UnitType.CAIRN_TOMB_SHIPS, "unit_name": "Cairn Tomb Ships", "tier": 2, "is_ship": true, "unit_count": 2, "combat_value": 3, "health_value": 6, "morale_value": 4}
		]
	}
	
	# =========================================================================
	# --- T'AU EMPIRE ---
	# =========================================================================
	db[FactionID.TAU_EMPIRE] = {
		"name": "Tau",
		"debug_deck": [],
		"upgrade_deck": _upgrade_deck(8000),
		"starting_combat_deck": _starter_deck(8000),
		"combat_deck": [],
		"units": [
			# Ground Units
			{"unit_type": CardData.UnitType.FIRE_WARRIORS, "unit_name": "Fire Warriors", "tier": 0, "is_ship": false, "unit_count": 6, "combat_value": 2, "health_value": 1, "morale_value": 2},
			{"unit_type": CardData.UnitType.CRISIS_BATTLE_SUITS, "unit_name": "Crisis Battlesuits", "tier": 1, "is_ship": false, "unit_count": 6, "combat_value": 3, "health_value": 3, "morale_value": 2},
			{"unit_type": CardData.UnitType.HAMMERHEAD_GUNSHIPS, "unit_name": "Hammerhead Gunships", "tier": 2, "is_ship": false, "unit_count": 3, "combat_value": 4, "health_value": 4, "morale_value": 2},
			{"unit_type": CardData.UnitType.SUPREMACY_ARMOURS, "unit_name": "Supremacy Armours", "tier": 3, "is_ship": false, "unit_count": 3, "combat_value": 4, "health_value": 5, "morale_value": 3},
			# Ships
			{"unit_type": CardData.UnitType.PROTECTOR_CRUISERS, "unit_name": "Protector Cruisers", "tier": 0, "is_ship": true, "unit_count": 2, "combat_value": 3, "health_value": 1, "morale_value": 2},
			{"unit_type": CardData.UnitType.CUSTODIAN_CARRIERS, "unit_name": "Custodian Carriers", "tier": 2, "is_ship": true, "unit_count": 2, "combat_value": 5, "health_value": 4, "morale_value": 4}
		]
	}
	
	return db


static func fake_db () -> Dictionary:
	var db: Dictionary = {}
	
	# =========================================================================
	# --- T'AU EMPIRE ---
	# =========================================================================
	var _tau = {
		"name": "T'au Empire",
		"debug_deck": [],
		"upgrade_deck": [],
		"combat_deck": [],
		"units": [
			# Ground Units
			{"unit_type": CardData.UnitType.FIRE_WARRIORS, "unit_name": "Fire Warriors", "tier": 0, "is_ship": false, "unit_count": 6, "combat_value": 2, "health_value": 1, "morale_value": 2},
			{"unit_type": CardData.UnitType.CRISIS_BATTLE_SUITS, "unit_name": "Crisis Battlesuits", "tier": 1, "is_ship": false, "unit_count": 6, "combat_value": 3, "health_value": 3, "morale_value": 2},
			{"unit_type": CardData.UnitType.HAMMERHEAD_GUNSHIPS, "unit_name": "Hammerhead Gunships", "tier": 2, "is_ship": false, "unit_count": 3, "combat_value": 4, "health_value": 4, "morale_value": 2},
			{"unit_type": CardData.UnitType.SUPREMACY_ARMOURS, "unit_name": "Supremacy Armours", "tier": 3, "is_ship": false, "unit_count": 3, "combat_value": 4, "health_value": 5, "morale_value": 3},
			# Ships
			{"unit_type": CardData.UnitType.PROTECTOR_CRUISERS, "unit_name": "Protector Cruisers", "tier": 0, "is_ship": true, "unit_count": 2, "combat_value": 3, "health_value": 1, "morale_value": 2},
			{"unit_type": CardData.UnitType.CUSTODIAN_CARRIERS, "unit_name": "Custodian Carriers", "tier": 2, "is_ship": true, "unit_count": 2, "combat_value": 5, "health_value": 4, "morale_value": 4}
		]
	}
	
	
	return db
