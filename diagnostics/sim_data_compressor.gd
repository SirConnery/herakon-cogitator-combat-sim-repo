class_name SimDataCompressor
extends RefCounted

func _run() -> void:
	var source := "res://export/raw_data/simulation_ground_data.dat"
	var dest := "res://export/simulation_summary_data.dat"
	
	print("--- Starting Manual Compression ---")
	SimDataCompressor.compress_raw_log(source, dest)
	print("--- Manual Compression Finished ---")

## Processes raw entry logs and flushes a compact, highly dense statistics database file
static func compress_raw_log(source_path: String, destination_path: String) -> void:
	if not FileAccess.file_exists(source_path):
		push_error("Compression Failed: Source log tracking file missing at: " + source_path)
		return
		
	var read_file := FileAccess.open(source_path, FileAccess.READ)
	if not read_file:
		return
		
	print(">>> Starting high-fidelity data log compression layer...")
	
	# 1. INITIALIZE TRACKING DATA STRUCTURE FOR LEADERBOARDS (Systemic 8-Faction Array Bounds)
	var matrix_cache := {}
	var head_to_head_matrix := {}
	
	for stage_idx in [-1, 0, 1, 2]:
		matrix_cache[stage_idx] = {}
		head_to_head_matrix[stage_idx] = {}
		for f_id in range(8):
			matrix_cache[stage_idx][f_id] = {
				"atk_wins": 0, "atk_games": 0,
				"def_wins": 0, "def_games": 0
			}
			head_to_head_matrix[stage_idx][f_id] = {}
			for enemy_id in range(8):
				if f_id != enemy_id:
					head_to_head_matrix[stage_idx][f_id][enemy_id] = {
						"atk_wins": 0, "atk_games": 0,
						"def_wins": 0, "def_games": 0
					}

	var card_stats_cache := {} 
	card_stats_cache[-1] = {} 
	for f_id in range(8):
		card_stats_cache[f_id] = {}

	var card_matchup_cache := {} 
	for f_id in range(8):
		card_matchup_cache[f_id] = {}

	# 2. RUN CONSOLIDATED PROCESSING PASS
	var _count := 0
	while read_file.get_position() < read_file.get_length():
		var data = read_file.get_var()
		_count += 1
		
		if data is Array and data.size() >= 7:
			var stage_id: int = data[1]
			var atk_id: int = data[2]
			var def_id: int = data[3]
			var atk_won: bool = bool(data[4])
			var atk_deck: Array = data[5]
			var def_deck: Array = data[6]
			
			if matrix_cache[-1].has(atk_id) and matrix_cache[-1].has(def_id):
				# Leaderboard global matrix records
				matrix_cache[-1][atk_id]["atk_games"] += 1
				matrix_cache[-1][def_id]["def_games"] += 1
				if atk_won:
					matrix_cache[-1][atk_id]["atk_wins"] += 1
				else:
					matrix_cache[-1][def_id]["def_wins"] += 1
				
				# Head-to-Head Global Matchups Matrix (-1) updates
				head_to_head_matrix[-1][atk_id][def_id]["atk_games"] += 1
				head_to_head_matrix[-1][def_id][atk_id]["def_games"] += 1
				if atk_won:
					head_to_head_matrix[-1][atk_id][def_id]["atk_wins"] += 1
				else:
					head_to_head_matrix[-1][def_id][atk_id]["def_wins"] += 1
				
				# Stage-specific calculations
				if matrix_cache.has(stage_id):
					matrix_cache[stage_id][atk_id]["atk_games"] += 1
					matrix_cache[stage_id][def_id]["def_games"] += 1
					if atk_won:
						matrix_cache[stage_id][atk_id]["atk_wins"] += 1
					else:
						matrix_cache[stage_id][def_id]["def_wins"] += 1
						
					# Matchups Stage-Specific Matrix updates
					head_to_head_matrix[stage_id][atk_id][def_id]["atk_games"] += 1
					head_to_head_matrix[stage_id][def_id][atk_id]["def_games"] += 1
					if atk_won:
						head_to_head_matrix[stage_id][atk_id][def_id]["atk_wins"] += 1
					else:
						head_to_head_matrix[stage_id][def_id][atk_id]["def_wins"] += 1
						
			# IN-LINE DEDUPLICATION PASS
			var unique_atk_cards := {}
			var unique_def_cards := {}
			for card_id in atk_deck: unique_atk_cards[int(card_id)] = true
			for card_id in def_deck: unique_def_cards[int(card_id)] = true
			
			# Tabulate Attacker Lane Data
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
						
			# Tabulate Defender Lane Data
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
	
	# 3. WRITE CONSOLIDATED METRIC PACKAGE TO TARGET DESTINATION
	var write_file := FileAccess.open(destination_path, FileAccess.WRITE)
	if write_file:
		var summary_package := {
			"matrix_cache": matrix_cache,
			"head_to_head_matrix": head_to_head_matrix,
			"card_stats_cache": card_stats_cache,
			"card_matchup_cache": card_matchup_cache
		}
		write_file.store_var(summary_package)
		write_file.close()
		print(">>> Summary Compilation Complete! Encoded data package flushed down cleanly to -> " + destination_path)
