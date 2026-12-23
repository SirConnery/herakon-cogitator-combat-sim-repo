class_name SimDataExporter
extends RefCounted

var _buffer: Array[Array] = []
var _buffer_limit := 10000
var _active_file: FileAccess = null

# Default fallback path, dynamically overwritten by the simulation controller
var file_path_binary := "res://export/raw_data/simulation_raw_data.dat"


## Opens the binary file once for streaming writes (eliminates hundreds of open/seek/close cycles).
func begin_session(path: String = "") -> void:
	close_session()
	if not path.is_empty():
		file_path_binary = path
	_buffer.clear()
	_active_file = FileAccess.open(file_path_binary, FileAccess.WRITE)


func close_session() -> void:
	flush_to_disk()
	if _active_file != null:
		_active_file.close()
		_active_file = null


func clear_previous_data() -> void:
	begin_session(file_path_binary)


## Buffers individual match details as compact primitive arrays containing faction identifiers
func log_match(match_index: int, stage: int, attacker_id: int, defender_id: int, attacker_won: bool, atk_deck: Array, def_deck: Array) -> void:
	_buffer.append([
		match_index,               # Index 0
		stage,                     # Index 1
		attacker_id,               # Index 2
		defender_id,               # Index 3
		1 if attacker_won else 0,  # Index 4
		atk_deck,                  # Index 5
		def_deck                   # Index 6
	])

	if _buffer.size() >= _buffer_limit:
		flush_to_disk()


## Flushes memory cache into the open binary stream (falling back to open-append if called standalone).
func flush_to_disk() -> void:
	if _buffer.is_empty():
		return

	if _active_file != null:
		for record in _buffer:
			_active_file.store_var(record)
		_buffer.clear()
		return

	var file: FileAccess
	if FileAccess.file_exists(file_path_binary):
		file = FileAccess.open(file_path_binary, FileAccess.READ_WRITE)
		file.seek_end()
	else:
		file = FileAccess.open(file_path_binary, FileAccess.WRITE)

	if file:
		for record in _buffer:
			file.store_var(record)
		file.close()
		_buffer.clear()


## Translates the multi-faction binary log cleanly into a massive tabular CSV spreadsheet
func export_current_to_csv(csv_destination_path: String) -> void:
	close_session()

	if not FileAccess.file_exists(file_path_binary):
		push_error("Export Failed: No source raw simulation data file found at: " + file_path_binary)
		return

	var read_file = FileAccess.open(file_path_binary, FileAccess.READ)
	var write_file = FileAccess.open(csv_destination_path, FileAccess.WRITE)

	if not read_file or not write_file:
		return

	write_file.store_line("MatchIndex,Stage,AttackerID,DefenderID,AttackerWon,AttackerDeck,DefenderDeck")
	print("Converting binary data stream [%s] to CSV..." % file_path_binary.get_file())

	while read_file.get_position() < read_file.get_length():
		var data = read_file.get_var()
		if data is Array and data.size() >= 7:
			var atk_string_array: PackedStringArray = []
			for card_id in data[5]:
				atk_string_array.append(str(card_id))

			var def_string_array: PackedStringArray = []
			for card_id in data[6]:
				def_string_array.append(str(card_id))

			var line := "%d,%d,%d,%d,%d,%s,%s" % [
				data[0],
				data[1],
				data[2],
				data[3],
				data[4],
				";".join(atk_string_array),
				";".join(def_string_array)
			]
			write_file.store_line(line)

	read_file.close()
	write_file.close()
	print("CSV Export Successful: Target matrix file saved to -> " + csv_destination_path)
