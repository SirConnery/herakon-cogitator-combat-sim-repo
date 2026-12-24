extends RefCounted
class_name UI_Utils

static var _faction_plate_cache: Dictionary = {} # "<faction_name>_hdr|_bar" -> StyleBoxFlat

## Safely and completely purges all child nodes from a target parent container
static func clear_children(container: Node) -> void:
	if container == null:
		return
		
	for child in container.get_children():
		if is_instance_valid(child):
			child.queue_free()

## Applies a cached faction-colored nameplate StyleBoxFlat to a Label if the label text matches a registered faction.
## Clears plate overrides for non-faction labels (e.g. combat card names).
static func apply_faction_plate(label: Label, display_name: String, is_header: bool = false) -> void:
	if label == null:
		return
	var colors: Dictionary = FactionRegistry.get_faction_colors_by_name(display_name)
	if colors.is_empty():
		label.remove_theme_stylebox_override("normal")
		label.remove_theme_color_override("font_color")
		return
	var cache_key: String = display_name + ("_hdr" if is_header else "_bar")
	var style: StyleBoxFlat = _faction_plate_cache.get(cache_key)
	if style == null:
		style = StyleBoxFlat.new()
		style.bg_color = colors["bg"]
		style.border_color = colors["border"]
		var bw: int = 2 if is_header else 1
		style.border_width_left = bw
		style.border_width_top = bw
		style.border_width_right = bw
		style.border_width_bottom = bw
		style.corner_radius_top_left = 4
		style.corner_radius_top_right = 4
		style.corner_radius_bottom_left = 4
		style.corner_radius_bottom_right = 4
		style.content_margin_left = 14.0 if is_header else 4.0
		style.content_margin_right = 14.0 if is_header else 4.0
		style.content_margin_top = 6.0 if is_header else 3.0
		style.content_margin_bottom = 6.0 if is_header else 3.0
		_faction_plate_cache[cache_key] = style
	label.add_theme_stylebox_override("normal", style)
	label.add_theme_color_override("font_color", Color.WHITE)
