extends Container
class_name FactionBar

var faction_name: Label
var win_rate_bar: ProgressBar
var win_count_label: Label
var match_count_label: Label

#  UPDATED: Added total_matches as a 4th parameter and optional avg_materiel_lost for tooltip
func populate_bar(faction_name_label: String, rate: float, total_wins: int, total_matches: int, avg_materiel_lost: float = -1.0) -> void:
	faction_name.text = faction_name_label
	win_count_label.text = "(%d Wins)" % total_wins
	
	match_count_label.text = "/ %d Games" % total_matches
	win_rate_bar.show_percentage = true
	win_rate_bar.min_value = 0.0
	win_rate_bar.max_value = 100.0
	win_rate_bar.value = rate
	var tip: String = "%s\nWin Rate: %.1f%%\nWins: %d / %d Games" % [faction_name_label, rate, total_wins, total_matches]
	if avg_materiel_lost >= 0.0:
		tip += "\nAvg Materiel Lost: %.2f / combat" % avg_materiel_lost
	tooltip_text = tip
	win_rate_bar.tooltip_text = tip
	
	# 🎨 THEME VARIATION LOGIC
	if rate < 40.0:
		win_rate_bar.theme_type_variation = "ProgressBarKhorneRed"
	elif rate < 60.0:
		win_rate_bar.theme_type_variation = "ProgressBarMacraggeBlue"
	else:
		win_rate_bar.theme_type_variation = "ProgressBarCalibanGreen"


## Populates this bar as an average-materiel-per-combat meter, scaled to max_scale and color-coded relative to field_avg.
## Set higher_is_better = true for Opponent Materiel Destroyed (high = green, low = red) and false for Materiel Lost.
func populate_materiel_bar(faction_name_label: String, avg_materiel: float, max_scale: float, field_avg: float, total_materiel: int, total_matches: int, higher_is_better: bool = false, metric_label: String = "Avg Materiel Lost") -> void:
	faction_name.text = faction_name_label
	win_count_label.text = "%.2f Mat" % avg_materiel
	match_count_label.text = "/ %d Games" % total_matches
	win_rate_bar.show_percentage = false
	win_rate_bar.min_value = 0.0
	win_rate_bar.max_value = maxf(0.1, max_scale)
	win_rate_bar.value = avg_materiel

	var tip: String = "%s\n%s: %.2f / combat (Field Avg: %.2f)\nTotal: %d across %d Games" % [
		faction_name_label,
		metric_label,
		avg_materiel,
		field_avg,
		total_materiel,
		total_matches,
	]
	tooltip_text = tip
	win_rate_bar.tooltip_text = tip

	if field_avg > 0.0:
		if higher_is_better:
			if avg_materiel >= field_avg * 1.15:
				win_rate_bar.theme_type_variation = "ProgressBarCalibanGreen"
			elif avg_materiel <= field_avg * 0.85:
				win_rate_bar.theme_type_variation = "ProgressBarKhorneRed"
			else:
				win_rate_bar.theme_type_variation = "ProgressBarMacraggeBlue"
		else:
			if avg_materiel <= field_avg * 0.85:
				win_rate_bar.theme_type_variation = "ProgressBarCalibanGreen"
			elif avg_materiel >= field_avg * 1.15:
				win_rate_bar.theme_type_variation = "ProgressBarKhorneRed"
			else:
				win_rate_bar.theme_type_variation = "ProgressBarMacraggeBlue"
	else:
		win_rate_bar.theme_type_variation = "ProgressBarMacraggeBlue"
