class_name SimDataCompressor
extends RefCounted

func _run() -> void:
	var source := "res://export/raw_data/simulation_ground_data.dat"
	var dest := "res://export/simulation_summary_data.dat"

	print("--- Starting Manual Compression ---")
	SimDataCompressor.compress_raw_log(source, dest)
	print("--- Manual Compression Finished ---")


## Single authoritative builder for the DiagnosticsView summary schema (scales dynamically to any faction count).
static func create_empty_summary_package(faction_ids: Array = []) -> Dictionary:
	var ids: Array = faction_ids if not faction_ids.is_empty() else FactionRegistry.FactionID.values()

	var matrix_cache: Dictionary = {}
	var head_to_head_matrix: Dictionary = {}

	for stage_idx in [-1, 0, 1, 2]:
		matrix_cache[stage_idx] = {}
		head_to_head_matrix[stage_idx] = {}
		for raw_f_id in ids:
			var f_id: int = int(raw_f_id)
			matrix_cache[stage_idx][f_id] = {
				"atk_wins": 0, "atk_games": 0,
				"def_wins": 0, "def_games": 0
			}
			head_to_head_matrix[stage_idx][f_id] = {}
			for raw_enemy_id in ids:
				var enemy_id: int = int(raw_enemy_id)
				if f_id != enemy_id:
					head_to_head_matrix[stage_idx][f_id][enemy_id] = {
						"atk_wins": 0, "atk_games": 0,
						"def_wins": 0, "def_games": 0
					}

	var card_stats_cache: Dictionary = {}
	card_stats_cache[-1] = {}
	var card_matchup_cache: Dictionary = {}

	for raw_f_id in ids:
		var f_id: int = int(raw_f_id)
		card_stats_cache[f_id] = {}
		card_matchup_cache[f_id] = {}

	return {
		"matrix_cache": matrix_cache,
		"head_to_head_matrix": head_to_head_matrix,
		"card_stats_cache": card_stats_cache,
		"card_matchup_cache": card_matchup_cache,
	}


## Merges one pre-aggregated worker chunk summary directly into the master summary package in O(cards).
## chunk layout: [stage_id, atk_id, def_id, total_games, atk_wins, atk_card_games, atk_card_wins, def_card_games, def_card_wins]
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
			def_m["def_games"] += games
			def_m["def_wins"] += def_wins

			var atk_vs_def: Dictionary = h2h[s_key][atk_id][def_id]
			var def_vs_atk: Dictionary = h2h[s_key][def_id][atk_id]
			atk_vs_def["atk_games"] += games
			atk_vs_def["atk_wins"] += atk_wins
			def_vs_atk["def_games"] += games
			def_vs_atk["def_wins"] += def_wins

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
	var write_file := FileAccess.open(destination_path, FileAccess.WRITE)
	if write_file:
		write_file.store_var(summary_package)
		write_file.close()
		print(">>> Summary Compilation Complete! Encoded data package flushed cleanly to -> " + destination_path)


## Processes raw entry logs and flushes a compact, highly dense statistics database file (supports any faction count).
static func compress_raw_log(source_path: String, destination_path: String) -> void:
	if not FileAccess.file_exists(source_path):
		push_error("Compression Failed: Source log tracking file missing at: " + source_path)
		return

	var read_file := FileAccess.open(source_path, FileAccess.READ)
	if not read_file:
		return

	print(">>> Starting high-fidelity data log compression layer...")

	var summary_package := create_empty_summary_package()
	var matrix_cache: Dictionary = summary_package["matrix_cache"]
	var head_to_head_matrix: Dictionary = summary_package["head_to_head_matrix"]
	var card_stats_cache: Dictionary = summary_package["card_stats_cache"]
	var card_matchup_cache: Dictionary = summary_package["card_matchup_cache"]

	while read_file.get_position() < read_file.get_length():
		var data = read_file.get_var()
		if data is Array and data.size() >= 7:
			var stage_id: int = data[1]
			var atk_id: int = data[2]
			var def_id: int = data[3]
			var atk_won: bool = bool(data[4])
			var atk_deck: Array = data[5]
			var def_deck: Array = data[6]

			if matrix_cache[-1].has(atk_id) and matrix_cache[-1].has(def_id):
				for s_key in [-1, stage_id]:
					if not matrix_cache.has(s_key):
						continue
					matrix_cache[s_key][atk_id]["atk_games"] += 1
					matrix_cache[s_key][def_id]["def_games"] += 1
					head_to_head_matrix[s_key][atk_id][def_id]["atk_games"] += 1
					head_to_head_matrix[s_key][def_id][atk_id]["def_games"] += 1
					if atk_won:
						matrix_cache[s_key][atk_id]["atk_wins"] += 1
						head_to_head_matrix[s_key][atk_id][def_id]["atk_wins"] += 1
					else:
						matrix_cache[s_key][def_id]["def_wins"] += 1
						head_to_head_matrix[s_key][def_id][atk_id]["def_wins"] += 1

			var unique_atk_cards := {}
			var unique_def_cards := {}
			for card_id in atk_deck: unique_atk_cards[int(card_id)] = true
			for card_id in def_deck: unique_def_cards[int(card_id)] = true

			for card_id in unique_atk_cards:
				for tracking_id in [-1, atk_id]:
					if not card_stats_cache[tracking_id].has(card_id):
						card_stats_cache[tracking_id][card_id] = {"atk_wins": 0, "atk_games": 0, "def_wins": 0, "def_games": 0}
					card_stats_cache[tracking_id][card_id]["atk_games"] += 1
					if atk_won:
						card_stats_cache[tracking_id][card_id]["atk_wins"] += 1

				if not card_matchup_cache[atk_id].has(card_id): card_matchup_cache[atk_id][card_id] = {}
				if not card_matchup_cache[atk_id][card_id].has(def_id):
					card_matchup_cache[atk_id][card_id][def_id] = {"atk_wins": 0, "atk_games": 0, "def_wins": 0, "def_games": 0}
				card_matchup_cache[atk_id][card_id][def_id]["atk_games"] += 1
				if atk_won: card_matchup_cache[atk_id][card_id][def_id]["atk_wins"] += 1

			for card_id in unique_def_cards:
				for tracking_id in [-1, def_id]:
					if not card_stats_cache[tracking_id].has(card_id):
						card_stats_cache[tracking_id][card_id] = {"atk_wins": 0, "atk_games": 0, "def_wins": 0, "def_games": 0}
					card_stats_cache[tracking_id][card_id]["def_games"] += 1
					if not atk_won:
						card_stats_cache[tracking_id][card_id]["def_wins"] += 1

				if not card_matchup_cache[def_id].has(card_id): card_matchup_cache[def_id][card_id] = {}
				if not card_matchup_cache[def_id][card_id].has(atk_id):
					card_matchup_cache[def_id][card_id][atk_id] = {"atk_wins": 0, "atk_games": 0, "def_wins": 0, "def_games": 0}
				card_matchup_cache[def_id][card_id][atk_id]["def_games"] += 1
				if not atk_won: card_matchup_cache[def_id][card_id][atk_id]["def_wins"] += 1

	read_file.close()
	save_summary_package(summary_package, destination_path)
