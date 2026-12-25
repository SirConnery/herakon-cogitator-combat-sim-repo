class_name SimDataCompressor
extends RefCounted

const BASELINES_DIR := "res://export/baselines"
const BASELINES_INDEX_PATH := "res://export/baselines/index.json"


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
		"meta": {},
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


static func load_summary_package(source_path: String) -> Dictionary:
	var file := FileAccess.open(source_path, FileAccess.READ)
	if file == null:
		return {}
	var data = file.get_var()
	file.close()
	if data is Dictionary:
		return data
	return {}


static func compute_total_matches(summary_package: Dictionary) -> int:
	var meta = summary_package.get("meta", {})
	if meta is Dictionary and int(meta.get("total_matches", 0)) > 0:
		return int(meta["total_matches"])
	var global_stage: Dictionary = summary_package.get("matrix_cache", {}).get(-1, {})
	var total_atk_games: int = 0
	for f_id in global_stage:
		total_atk_games += int(global_stage[f_id].get("atk_games", 0))
	return total_atk_games


static func format_int_commas(value: int) -> String:
	var neg: bool = value < 0
	var s: String = str(absi(value))
	var out: String = ""
	var cnt: int = 0
	for i in range(s.length() - 1, -1, -1):
		if cnt > 0 and cnt % 3 == 0:
			out = "," + out
		out = s[i] + out
		cnt += 1
	return ("-" + out) if neg else out


static func format_summary_meta(summary_package: Dictionary) -> String:
	if summary_package.is_empty():
		return "No data"
	var matches: int = compute_total_matches(summary_package)
	var factions: Array = summary_package.get("factions_simulated", [])
	var f_count: int = factions.size() if not factions.is_empty() else summary_package.get("matrix_cache", {}).get(-1, {}).size()
	var parts: PackedStringArray = PackedStringArray()
	parts.append("%s matches" % format_int_commas(matches))
	parts.append("%d factions" % f_count)
	var meta = summary_package.get("meta", {})
	if meta is Dictionary:
		var ai_lbl: String = str(meta.get("ai_label", ""))
		if not ai_lbl.is_empty():
			parts.append(ai_lbl)
		var ts: String = str(meta.get("timestamp", ""))
		if not ts.is_empty():
			parts.append(ts)
	return " • ".join(parts)


static func _sanitize_slug(raw_label: String) -> String:
	var trimmed: String = raw_label.strip_edges().to_lower()
	var out: String = ""
	var last_sep: bool = false
	for i in range(trimmed.length()):
		var ch: String = trimmed[i]
		var code: int = ch.unicode_at(0)
		var is_alnum: bool = (code >= 48 and code <= 57) or (code >= 97 and code <= 122)
		if is_alnum:
			out += ch
			last_sep = false
		elif (ch == " " or ch == "-" or ch == "_" or ch == ".") and not last_sep and not out.is_empty():
			out += "_"
			last_sep = true
	out = out.trim_suffix("_")
	if out.length() > 42:
		out = out.substr(0, 42).trim_suffix("_")
	return out if not out.is_empty() else "baseline"


static func save_baseline(summary_package: Dictionary, label: String) -> Dictionary:
	if summary_package.is_empty():
		return {"ok": false, "path": "", "error": "No current summary data loaded."}
	if OS.has_feature("web"):
		return {"ok": false, "path": "", "error": "Saving baselines is only supported on local desktop builds."}

	var copy_pkg: Dictionary = summary_package.duplicate(false)
	var existing_meta = summary_package.get("meta", {})
	var meta_copy: Dictionary = existing_meta.duplicate(true) if existing_meta is Dictionary else {}
	var clean_label: String = label.strip_edges()
	var ts_display: String = Time.get_datetime_string_from_system(false, true)
	if clean_label.is_empty():
		var ai_lbl: String = str(meta_copy.get("ai_label", "Sim"))
		clean_label = "%s (%s)" % [ai_lbl, ts_display]
	meta_copy["baseline_label"] = clean_label
	meta_copy["saved_at"] = ts_display
	if not meta_copy.has("total_matches"):
		meta_copy["total_matches"] = compute_total_matches(summary_package)
	copy_pkg["meta"] = meta_copy

	var ts_slug: String = ts_display.replace("-", "").replace(":", "").replace(" ", "_")
	var fname: String = "%s_%s.dat" % [ts_slug, _sanitize_slug(clean_label)]
	var dest_path: String = BASELINES_DIR + "/" + fname
	save_summary_package(copy_pkg, dest_path)

	if not FileAccess.file_exists(dest_path):
		return {"ok": false, "path": dest_path, "error": "Failed to write baseline file."}
	_write_baselines_index()
	return {"ok": true, "path": dest_path, "label": clean_label, "error": ""}


static func _write_baselines_index() -> void:
	if OS.has_feature("web"):
		return
	var dir := DirAccess.open(BASELINES_DIR)
	if dir == null:
		return
	var files: Array[String] = []
	dir.list_dir_begin()
	var fname: String = dir.get_next()
	while not fname.is_empty():
		if not dir.current_is_dir() and fname.ends_with(".dat"):
			files.append(fname)
		fname = dir.get_next()
	dir.list_dir_end()
	files.sort()
	files.reverse()

	var f := FileAccess.open(BASELINES_INDEX_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(files, "\t"))
		f.close()


static func _read_baselines_index() -> Array[String]:
	var files: Array[String] = []
	var f := FileAccess.open(BASELINES_INDEX_PATH, FileAccess.READ)
	if f == null:
		return files
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Array:
		for item in parsed:
			var s: String = str(item)
			if s.ends_with(".dat"):
				files.append(s)
	return files


static func list_baselines() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var seen_files: Dictionary = {}
	var filenames: Array[String] = []

	# 1. Enumerate res://export/baselines directly (avoid DirAccess.dir_exists_absolute, which returns false inside .pck Web bundles)
	var dir := DirAccess.open(BASELINES_DIR)
	if dir != null:
		dir.list_dir_begin()
		var fname: String = dir.get_next()
		while not fname.is_empty():
			if not dir.current_is_dir() and fname.ends_with(".dat"):
				seen_files[fname] = true
				filenames.append(fname)
			fname = dir.get_next()
		dir.list_dir_end()

	# 2. Fallback / Web .pck manifest: guarantees bundled baselines load via FileAccess.open() even if DirAccess cannot list virtual .pck subfolders
	for idx_fname in _read_baselines_index():
		if not seen_files.has(idx_fname):
			seen_files[idx_fname] = true
			filenames.append(idx_fname)

	for fname in filenames:
		var full_path: String = BASELINES_DIR + "/" + fname
		var pkg: Dictionary = load_summary_package(full_path)
		if pkg.is_empty():
			continue
		var meta = pkg.get("meta", {})
		var label: String = fname.get_basename()
		if meta is Dictionary and not str(meta.get("baseline_label", "")).is_empty():
			label = str(meta["baseline_label"])
		var mtime: int = 0 if OS.has_feature("web") else int(FileAccess.get_modified_time(full_path))
		entries.append({
			"label": label,
			"filename": fname,
			"path": full_path,
			"mtime": mtime,
			"meta_summary": format_summary_meta(pkg),
		})

	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["mtime"] != b["mtime"]:
			return a["mtime"] > b["mtime"]
		return str(a["filename"]) > str(b["filename"])
	)
	return entries


static func delete_baseline(baseline_path: String) -> bool:
	if OS.has_feature("web"):
		return false
	if not baseline_path.begins_with(BASELINES_DIR + "/") or not baseline_path.ends_with(".dat"):
		return false
	var abs_path: String = ProjectSettings.globalize_path(baseline_path)
	var ok: bool = DirAccess.remove_absolute(abs_path) == OK
	if ok:
		_write_baselines_index()
	return ok
