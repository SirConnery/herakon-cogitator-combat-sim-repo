class_name SimDataCompressor
extends RefCounted


## Single authoritative builder for the DiagnosticsView summary schema (scales dynamically to any faction count).
static func create_empty_summary_package(faction_ids: Array = []) -> Dictionary:
	var raw_ids: Array = faction_ids if not faction_ids.is_empty() else FactionRegistry.FactionID.values()
	var ids: Array[int] = []
	for raw_f_id in raw_ids:
		ids.append(int(raw_f_id))

	var matrix_cache: Dictionary = {}
	var head_to_head_matrix: Dictionary = {}

	for stage_idx in [-1, 0, 1, 2]:
		matrix_cache[stage_idx] = {}
		head_to_head_matrix[stage_idx] = {}
		for f_id in ids:
			matrix_cache[stage_idx][f_id] = {
				"atk_wins": 0, "atk_games": 0,
				"def_wins": 0, "def_games": 0,
				"atk_materiel_lost": 0, "def_materiel_lost": 0
			}
			head_to_head_matrix[stage_idx][f_id] = {}
			for enemy_id in ids:
				if f_id != enemy_id:
					head_to_head_matrix[stage_idx][f_id][enemy_id] = {
						"atk_wins": 0, "atk_games": 0,
						"def_wins": 0, "def_games": 0,
						"atk_materiel_lost": 0, "def_materiel_lost": 0
					}

	var card_stats_cache: Dictionary = {}
	card_stats_cache[-1] = {}
	var card_matchup_cache: Dictionary = {}

	for f_id in ids:
		card_stats_cache[f_id] = {}
		card_matchup_cache[f_id] = {}

	return {
		"factions_simulated": ids,
		"matrix_cache": matrix_cache,
		"head_to_head_matrix": head_to_head_matrix,
		"card_stats_cache": card_stats_cache,
		"card_matchup_cache": card_matchup_cache,
	}


## Merges one pre-aggregated worker chunk summary directly into the master summary package in O(cards).
## chunk layout: [stage_id, atk_id, def_id, total_games, atk_wins, atk_card_games, atk_card_wins, def_card_games, def_card_wins, atk_materiel_lost, def_materiel_lost]
static func merge_chunk_summary(summary_package: Dictionary, chunk: Array) -> void:
	var stage_id: int = chunk[0]
	var atk_id: int = chunk[1]
	var def_id: int = chunk[2]
	var games: int = chunk[3]
	var atk_wins: int = chunk[4]
	var def_wins: int = games - atk_wins
	var atk_card_games: Dictionary = chunk[5]
	var atk_card_wins: Dictionary = chunk[6]
	var def_card_games: Dictionary = chunk[7]
	var def_card_wins: Dictionary = chunk[8]
	var atk_materiel_lost: int = int(chunk[9]) if chunk.size() > 9 else 0
	var def_materiel_lost: int = int(chunk[10]) if chunk.size() > 10 else 0

	var matrix_cache: Dictionary = summary_package["matrix_cache"]
	var h2h: Dictionary = summary_package["head_to_head_matrix"]
	var card_stats: Dictionary = summary_package["card_stats_cache"]
	var card_matchups: Dictionary = summary_package["card_matchup_cache"]

	for s_key in [-1, stage_id]:
		if not matrix_cache.has(s_key):
			continue
		if matrix_cache[s_key].has(atk_id) and matrix_cache[s_key].has(def_id):
			var atk_m: Dictionary = matrix_cache[s_key][atk_id]
			var def_m: Dictionary = matrix_cache[s_key][def_id]
			atk_m["atk_games"] += games
			atk_m["atk_wins"] += atk_wins
			atk_m["atk_materiel_lost"] = atk_m.get("atk_materiel_lost", 0) + atk_materiel_lost
			def_m["def_games"] += games
			def_m["def_wins"] += def_wins
			def_m["def_materiel_lost"] = def_m.get("def_materiel_lost", 0) + def_materiel_lost

			var atk_vs_def: Dictionary = h2h[s_key][atk_id][def_id]
			var def_vs_atk: Dictionary = h2h[s_key][def_id][atk_id]
			atk_vs_def["atk_games"] += games
			atk_vs_def["atk_wins"] += atk_wins
			atk_vs_def["atk_materiel_lost"] = atk_vs_def.get("atk_materiel_lost", 0) + atk_materiel_lost
			def_vs_atk["def_games"] += games
			def_vs_atk["def_wins"] += def_wins
			def_vs_atk["def_materiel_lost"] = def_vs_atk.get("def_materiel_lost", 0) + def_materiel_lost

	# Merge Attacker card stats
	for card_id in atk_card_games:
		var c_games: int = atk_card_games[card_id]
		if c_games <= 0:
			continue
		var c_wins: int = atk_card_wins.get(card_id, 0)

		for tracking_id in [-1, atk_id]:
			var lane: Dictionary = card_stats[tracking_id]
			if not lane.has(card_id):
				lane[card_id] = {"atk_wins": 0, "atk_games": 0, "def_wins": 0, "def_games": 0}
			lane[card_id]["atk_games"] += c_games
			lane[card_id]["atk_wins"] += c_wins

		var atk_cm: Dictionary = card_matchups[atk_id]
		if not atk_cm.has(card_id):
			atk_cm[card_id] = {}
		if not atk_cm[card_id].has(def_id):
			atk_cm[card_id][def_id] = {"atk_wins": 0, "atk_games": 0, "def_wins": 0, "def_games": 0}
		atk_cm[card_id][def_id]["atk_games"] += c_games
		atk_cm[card_id][def_id]["atk_wins"] += c_wins

	# Merge Defender card stats
	for card_id in def_card_games:
		var c_games: int = def_card_games[card_id]
		if c_games <= 0:
			continue
		var c_wins: int = def_card_wins.get(card_id, 0)

		for tracking_id in [-1, def_id]:
			var lane: Dictionary = card_stats[tracking_id]
			if not lane.has(card_id):
				lane[card_id] = {"atk_wins": 0, "atk_games": 0, "def_wins": 0, "def_games": 0}
			lane[card_id]["def_games"] += c_games
			lane[card_id]["def_wins"] += c_wins

		var def_cm: Dictionary = card_matchups[def_id]
		if not def_cm.has(card_id):
			def_cm[card_id] = {}
		if not def_cm[card_id].has(atk_id):
			def_cm[card_id][atk_id] = {"atk_wins": 0, "atk_games": 0, "def_wins": 0, "def_games": 0}
		def_cm[card_id][atk_id]["def_games"] += c_games
		def_cm[card_id][atk_id]["def_wins"] += c_wins


static func save_summary_package(summary_package: Dictionary, destination_path: String) -> void:
	var dir_path: String = ProjectSettings.globalize_path(destination_path.get_base_dir())
	var mkdir_err: Error = DirAccess.make_dir_recursive_absolute(dir_path)
	if mkdir_err != OK:
		push_error("Summary Export Failed: Could not create directory '%s' (err %d)" % [dir_path, mkdir_err])
		return

	var write_file := FileAccess.open(destination_path, FileAccess.WRITE)
	if write_file == null:
		push_error("Summary Export Failed: Could not open '%s' for writing (err %d)" % [destination_path, FileAccess.get_open_error()])
		return

	write_file.store_var(summary_package)
	var byte_size: int = write_file.get_position()
	write_file.close()
	print(">>> Summary Compilation Complete! Saved %.1f KB -> %s" % [float(byte_size) / 1024.0, destination_path])
