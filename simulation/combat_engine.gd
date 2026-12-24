extends Object
class_name SimCombatEngine

# ==============================================================================
# PUBLIC SCHEMA ALIASES (Preserves SimCombatEngine.Side.* etc. compatibility)
# ==============================================================================
const Side = CombatSchema.Side
const Stat = CombatSchema.Stat
const PoolType = CombatSchema.PoolType
const AbilityBlock = CombatSchema.AbilityBlock
const U = CombatSchema.U
const S = CombatSchema.S
const M = CombatSchema.M
const Fx = CombatSchema.Fx
const CardField = CombatSchema.CardField
const TokenSlot = CombatSchema.TokenSlot
const DmgCtx = CombatSchema.DmgCtx
const IconSlot = CombatSchema.IconSlot
const DelayedItem = CombatSchema.DelayedItem


# ==============================================================================
# EFFECT RESOLVER DISPATCH TABLE
# ==============================================================================
static var EFFECT_RESOLVERS: Dictionary = {
	# Meta / Dispatch
	CardData.EffectType.CHOICE: _execute_choice_selection,
	CardData.EffectType.CONDITIONAL: _execute_generic_conditional,
	CardData.EffectType.PLAY_RANDOM_CARD_AND_RESOLVE_ABILITIES: _execute_play_random_card_and_resolve_abilities,
	CardData.EffectType.THE_EMPERORS_SPEAR_UNIT_ABILITY: _execute_the_emperors_spear_unit_ability,
	CardData.EffectType.CHANGE_OF_PLANS_DEFEND_PLAY_CARD: _execute_change_of_plans_defend_play_card,

	# Generic Dice
	CardData.EffectType.GAIN_DICE: CombatEffectsGeneric.execute_gain_dice,
	CardData.EffectType.GAIN_SPECIFIC_DICE: CombatEffectsGeneric.execute_gain_specific_dice,
	CardData.EffectType.LOSE_DICE: CombatEffectsGeneric.execute_lose_dice,
	CardData.EffectType.LOSE_SPECIFIC_DICE: CombatEffectsGeneric.execute_lose_specific_dice,
	CardData.EffectType.CONVERT_DICE_TO_SPECIFIC_DICE: CombatEffectsGeneric.execute_convert_dice_to_specific_dice,
	CardData.EffectType.CONVERT_DICE_TO_RANDOM_DIFFERENT_DICE: CombatEffectsGeneric.execute_convert_dice_to_random_different_dice,
	CardData.EffectType.REROLL: CombatEffectsGeneric.execute_reroll,
	CardData.EffectType.REROLL_ALL_SPECIFIC_DICE: CombatEffectsGeneric.execute_reroll_all_specific_dice,
	CardData.EffectType.REROLL_ANY_DICE_FOR_EACH_UNIT: CombatEffectsGeneric.execute_reroll_any_dice_for_each_unit,
	CardData.EffectType.REROLL_SPECIFIC_DICE_FOR_EACH_UNIT: CombatEffectsGeneric.execute_reroll_specific_dice_for_each_unit,
	CardData.EffectType.SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS: CombatEffectsGeneric.execute_spend_specific_dice_to_gain_tokens,
	CardData.EffectType.SPEND_TOKEN_TO_GAIN_SPECIFIC_DICE: CombatEffectsGeneric.execute_spend_token_to_gain_specific_dice,
	CardData.EffectType.GAIN_DICE_PER_SPECIFIC_DICE: CombatEffectsGeneric.execute_gain_dice_per_specific_dice,
	CardData.EffectType.GAIN_DICE_PER_DIFFERENT_TIER_UNIT: CombatEffectsGeneric.execute_gain_dice_per_different_tier_unit,
	CardData.EffectType.GAIN_DICE_PER_SPECIFIC_UNROUTED_UNITS: CombatEffectsGeneric.execute_gain_dice_per_specific_unrouted_units,
	CardData.EffectType.REROLL_PER_DIFFERENT_TIER_UNROUTED_UNITS: CombatEffectsGeneric.execute_reroll_per_different_unrouted_tier_units,

	# Generic Tokens
	CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS: CombatEffectsGeneric.execute_gain_or_lose_combat_tokens,
	CardData.EffectType.GAIN_TOKEN_PER_SPECIFIC_DICE: CombatEffectsGeneric.execute_gain_token_per_specific_dice,
	CardData.EffectType.GAIN_TOKEN_PER_UNROUTED_UNIT: CombatEffectsGeneric.execute_gain_token_per_unrouted_unit,
	CardData.EffectType.GAIN_TOKEN_PER_SPECIFIC_UNROUTED_UNITS: CombatEffectsGeneric.execute_gain_token_per_specific_unrouted_units,
	CardData.EffectType.GAIN_TOKEN_PER_DIFFERENT_TIER_UNROUTED_UNITS: CombatEffectsGeneric.execute_gain_token_per_different_unrouted_tier_units,
	CardData.EffectType.GAIN_TOKENS_FOR_UNROUTED_UNITS_IN_EXCESS_TO_OPPONENT: CombatEffectsGeneric.execute_gain_tokens_for_unrouted_units_in_excess_to_opponent,
	CardData.EffectType.GAIN_TOKENS_FOR_OPPONENT_UNROUTED_UNITS_IN_EXCESS: CombatEffectsGeneric.execute_gain_tokens_for_opponent_unrouted_units_in_excess,
	CardData.EffectType.GAIN_TOKENS_FOR_SPECIFIC_DICE_IN_EXCESS_TO_OPPONENT: CombatEffectsGeneric.execute_gain_tokens_for_specific_dice_in_excess_to_opponent,
	CardData.EffectType.GAIN_TOKENS_EQUAL_TO_HIGHEST_UNIT_MORALE: CombatEffectsGeneric.execute_gain_tokens_equal_to_highest_unit_morale,

	# Generic Extra Icons & Damage Modifiers
	CardData.EffectType.GAIN_EXTRA_ICONS_FOR_THIS_ROUND: CombatEffectsGeneric.execute_gain_extra_icons_for_this_round,
	CardData.EffectType.GAIN_EXTRA_ICONS_FOR_NEXT_ROUND: CombatEffectsGeneric.execute_gain_extra_icons_for_next_round,
	CardData.EffectType.ADD_ADDITIONAL_DAMAGE_INCREASE_FOR_THIS_ROUND: CombatEffectsGeneric.execute_add_additional_damage_increase_for_this_round,
	CardData.EffectType.ADD_ADDITIONAL_DAMAGE_REDUCTION_FOR_THIS_ROUND: CombatEffectsGeneric.execute_add_additional_damage_reduction_for_this_round,
	CardData.EffectType.ADD_ADDITIONAL_DAMAGE_INCREASE_FOR_NEXT_ROUND: CombatEffectsGeneric.execute_add_additional_damage_increase_for_next_round,
	CardData.EffectType.ADD_ADDITIONAL_DAMAGE_REDUCTION_FOR_NEXT_ROUND: CombatEffectsGeneric.execute_add_additional_damage_reduction_for_next_round,
	CardData.EffectType.ADD_ADDITIONAL_DAMAGE_ON_SUFFERING_DAMAGE: CombatEffectsGeneric.execute_add_additional_damage_on_suffering_damage,
	CardData.EffectType.ACTIVATE_MAXIMIZED_CASUALTIES_TARGETING: CombatEffectsGeneric.execute_activate_maximized_casualties_targeting,

	# Generic Rally & Rout
	CardData.EffectType.RALLY: CombatEffectsGeneric.execute_rally,
	CardData.EffectType.RALLY_SPECIFIC_UNIT_TYPE: CombatEffectsGeneric.execute_rally_specific_unit_type,
	CardData.EffectType.RALLY_ALL_FRIENDLY_UNITS: CombatEffectsGeneric.execute_rally_all_friendly_units,
	CardData.EffectType.ROUT_LOWEST_TIER: CombatEffectsGeneric.execute_rout_lowest_tier,
	CardData.EffectType.ROUT_LOWEST_TIER_OR_SPEND_DICE: CombatEffectsGeneric.execute_rout_lowest_tier_or_spend_dice_unconditional,
	CardData.EffectType.ROUT_HIGHEST_TIER: CombatEffectsGeneric.execute_rout_highest_tier,
	CardData.EffectType.ROUT_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS: CombatEffectsGeneric.execute_rout_specific_tier_unit_to_gain_tokens,
	CardData.EffectType.ROUT_UNIT_TO_RALLY_HIGHER_TIER: CombatEffectsGeneric.execute_rout_unit_to_rally_higher_tier,

	# Generic Cards
	CardData.EffectType.DRAW_COMBAT_CARDS: CombatEffectsGeneric.execute_draw_combat_cards,
	CardData.EffectType.DISCARD_RANDOM_CARD_FROM_HAND: CombatEffectsGeneric.execute_discard_random_card_from_hand,
	CardData.EffectType.DISCARD_OPPONENT_TOP_DECK_CARD_AND_GAIN_ICON_AS_DICE: CombatEffectsGeneric.execute_discard_opponent_top_deck_card_and_gain_icon_as_dice,
	CardData.EffectType.DISCARD_WORST_FACEUP_CARD: CombatEffectsGeneric.execute_discard_worst_faceup_card,
	CardData.EffectType.DISCARD_BEST_FACEUP_CARD: CombatEffectsGeneric.execute_discard_best_faceup_card,
	CardData.EffectType.DISCARD_STEAL_ICONS: CombatEffectsGeneric.execute_discard_steal_icons,
	CardData.EffectType.PLAY_RANDOM_CARD_DO_NOT_RESOLVE_ABILITIES: CombatEffectsGeneric.execute_play_random_card_do_not_resolve_abilities,
	CardData.EffectType.PLAY_TOP_CARD_OF_COMBAT_DECK_DO_NOT_RESOLVE_ABILITIES: CombatEffectsGeneric.execute_play_top_card_of_deck_do_not_resolve_abilities,
	CardData.EffectType.SWAP_WORST_FACEUP_CARD_WITH_HAND_CARD: CombatEffectsGeneric.execute_swap_worst_faceup_card_with_hand_card,

	# Generic Spawn, Destroy, Retreat, Delay
	CardData.EffectType.SPAWN_UNIT: CombatEffectsGeneric.execute_spawn_unit,
	CardData.EffectType.SPAWN_REINFORCEMENT_TOKEN: CombatEffectsGeneric.execute_spawn_reinforcement_token,
	CardData.EffectType.DESTROY_ON_ROUT_OR_SPEND: CombatEffectsGeneric.execute_destroy_on_rout_or_spend,
	CardData.EffectType.DESTROY_LOWEST_TIER: CombatEffectsGeneric.execute_destroy_lowest_tier,
	CardData.EffectType.DESTROY_HIGHEST_TIER: CombatEffectsGeneric.execute_destroy_highest_tier,
	CardData.EffectType.DESTROY_SPECIFIC_TIER_PRIORITIZE_UNROUTED_FIRST: CombatEffectsGeneric.execute_destroy_specific_tier_prioritize_unrouted_first,
	CardData.EffectType.DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS: CombatEffectsGeneric.execute_destroy_specific_tier_unit_to_gain_tokens,
	CardData.EffectType.RETREAT_LOWEST_TIER: CombatEffectsGeneric.execute_retreat_lowest_tier,
	CardData.EffectType.DELAY_UNTIL_START_OF_DAMAGE_STEP: CombatEffectsGeneric.execute_delay_until_damage_step,
	CardData.EffectType.DELAY_UNTIL_END_OF_DAMAGE_STEP: CombatEffectsGeneric.execute_delay_until_end_of_damage_step,
	CardData.EffectType.DELAY_UNTIL_START_OF_NEXT_ROUND: CombatEffectsGeneric.execute_delay_until_start_of_next_round,
	CardData.EffectType.PRIME_NO_DAMAGE_TAKEN_RETREAT_UNIT: CombatEffectsGeneric.execute_prime_no_damage_taken_retreat,

	# Space Marines
	CardData.EffectType.PREVENT_ROUTING_THIS_ROUND: CombatEffectsFaction.execute_prevent_routing_this_round,
	CardData.EffectType.ADDITIONAL_ASSESS_DAMAGE_STEP_THIS_ROUND: CombatEffectsFaction.execute_additional_assess_damage_step_this_round,
	CardData.EffectType.CONVERT_SAFE_DICE_TO_MORALE: CombatEffectsFaction.execute_convert_safe_dice_to_morale,

	# Chaos Space Marines
	CardData.EffectType.CHAOS_UNITED_UNIT_ABILITY: CombatEffectsFaction.execute_chaos_united_unit_ability,
	CardData.EffectType.DEATH_AND_DESPAIR_GENERAL_ABILITY_2: CombatEffectsFaction.execute_death_and_despair_general_ability_2,
	CardData.EffectType.ROUT_ALL_COMMAND_LEVEL_0_UNITS: CombatEffectsFaction.execute_rout_all_command_level_0_units,

	# Orks
	CardData.EffectType.DESTROY_OR_SPEND_DICE_BASED_ON_TIER: CombatEffectsFaction.execute_destroy_or_spend_dice_based_on_tier,

	# Eldar
	CardData.EffectType.PREVENT_OPPONENT_GAINING_DEFENSE_TOKENS_THIS_ROUND: CombatEffectsFaction.execute_prevent_opponent_gaining_defense_tokens_this_round,
	CardData.EffectType.ALL_UNITS_GAIN_DAMAGE_IMMUNITY_THIS_ROUND: CombatEffectsFaction.execute_all_units_gain_damage_immunity_this_round,

	# Imperial Guard
	CardData.EffectType.OPPONENT_LOSES_TOKENS_PER_SPECIFIC_UNIT_PAIR: CombatEffectsFaction.execute_opponent_loses_tokens_per_specific_unit_pair,
	CardData.EffectType.ARMOURED_SPEARHEAD_GENERAL_ABILITY_GROUND: CombatEffectsFaction.execute_armoured_spearhead_general_ability_ground,
	CardData.EffectType.ARMOURED_SPEARHEAD_GENERAL_ABILITY_VOID: CombatEffectsFaction.execute_armoured_spearhead_general_ability_void,

	# Tyranids
	CardData.EffectType.STEAL_HIGHEST_DICE_TYPE: CombatEffectsFaction.execute_steal_highest_dice_type,
	CardData.EffectType.TAKE_TERMAGANT_BROOD_ABILITY_2_SNAPSHOT: CombatEffectsFaction.execute_take_termagant_brood_ability_2_snapshot,
	CardData.EffectType.RESOLVE_TERMAGANT_BROOD_ABILITY_2: CombatEffectsFaction.execute_resolve_termagant_brood_ability_2,

	# T'au Empire
	CardData.EffectType.TAKE_TAU_EVASION_SNAPSHOT: CombatEffectsFaction.execute_take_tau_evasion_snapshot,
	CardData.EffectType.RESOLVE_TAU_EVASION: CombatEffectsFaction.execute_resolve_tau_evasion,
	CardData.EffectType.CHANGE_ALL_OPPONENTS_HEALTH_VALUE_FOR_THIS_ROUND: CombatEffectsFaction.execute_change_all_opponent_health_values_for_this_round,
	CardData.EffectType.RESTORE_ALL_OPPONENTS_HEALTH_VALUES_TO_ORIGINAL: CombatEffectsFaction.execute_restore_all_opponent_health_values_to_original,
	CardData.EffectType.FOR_THE_GREATER_GOOD_UNIT_ABILITY: CombatEffectsFaction.execute_for_the_greater_good_unit_ability,

	# Generic Health Modifiers (Leagues of Votann, etc.)
	CardData.EffectType.INCREASE_UNITS_HEALTH_FOR_THIS_ROUND: CombatEffectsGeneric.execute_increase_units_health_for_this_round,
	CardData.EffectType.RESTORE_UNITS_HEALTH_MODIFIER: CombatEffectsGeneric.execute_restore_units_health_modifier,

	# Generic Unit Protection & Custodes
	CardData.EffectType.PROTECT_UNIT_FROM_ROUT_AND_RETREAT: CombatEffectsGeneric.execute_protect_unit_from_rout_and_retreat,
	CardData.EffectType.PROTECT_UNIT_FROM_ABILITY_DESTRUCTION: CombatEffectsGeneric.execute_protect_unit_from_ability_destruction,
	CardData.EffectType.PREVENT_ROUTING_EXACT_TIER_THIS_ROUND: CombatEffectsGeneric.execute_prevent_routing_exact_tier_this_round,
	CardData.EffectType.PROTECT_ALL_UNITS_FROM_ABILITY_DESTRUCTION: CombatEffectsGeneric.execute_protect_all_units_from_ability_destruction,
	CardData.EffectType.PURGE_THE_WEAK_GENERAL_ABILITY: CombatEffectsFaction.execute_purge_the_weak_general_ability,
	CardData.EffectType.PRIME_PURGE_THE_WEAK_FIRST_ROUT: CombatEffectsFaction.execute_prime_purge_the_weak_first_rout,
	CardData.EffectType.SET_DICE_LIMIT_FOR_COMBAT: CombatEffectsGeneric.execute_set_dice_limit_for_combat,

	# GSC / Generic Rout, Retreat & Dice Trade
	CardData.EffectType.PRIME_SPEND_DICE_TO_DESTROY_ROUTED: CombatEffectsGeneric.execute_prime_spend_dice_to_destroy_routed,
	CardData.EffectType.SPEND_DICE_TO_ROUT_ENEMY_MAX_TIER: CombatEffectsGeneric.execute_spend_dice_to_rout_enemy_max_tier,
	CardData.EffectType.SPEND_DICE_TO_RETREAT_ENEMY_SPECIFIC_TIER: CombatEffectsGeneric.execute_spend_dice_to_retreat_enemy_specific_tier,
	CardData.EffectType.SPEND_ANY_DICE_TO_REMOVE_OPPONENT_DICE: CombatEffectsGeneric.execute_spend_any_dice_to_remove_opponent_dice,
	CardData.EffectType.PRIME_REINFORCEMENT_ON_GROUND_UNIT_DESTROYED: CombatEffectsGeneric.execute_prime_reinforcement_on_ground_unit_destroyed,

	# Thousand Sons
	CardData.EffectType.SWAP_OPPONENT_FACEDOWN_CARD: CombatEffectsFaction.execute_swap_opponent_facedown_card,
	CardData.EffectType.RETURN_CARD_TO_HAND: CombatEffectsGeneric.execute_return_card_to_hand,
	CardData.EffectType.EMBRACE_THE_CHAOS_UNIT_ABILITY: CombatEffectsFaction.execute_embrace_the_chaos_unit_ability,
	CardData.EffectType.PRIME_REPLACE_CASUALTIES: CombatEffectsGeneric.execute_prime_replace_casualties,
	CardData.EffectType.RIDDLED_BY_DUST_GENERAL_ABILITY: CombatEffectsFaction.execute_riddled_by_dust_general_ability,
	CardData.EffectType.PRIME_REVIVE_UNIT_TYPE_ROUTED_ON_DESTROY: CombatEffectsGeneric.execute_prime_revive_unit_type_routed_on_destroy,
	CardData.EffectType.PRIME_GAIN_TOKENS_NEXT_ROUND_PER_DAMAGE_SUFFERED: CombatEffectsGeneric.execute_prime_gain_tokens_next_round_per_damage_suffered,
	CardData.EffectType.PRIME_SPEND_DIE_TO_REVIVE_ROUTED_ON_DESTROY: CombatEffectsGeneric.execute_prime_spend_die_to_revive_routed_on_destroy,
	CardData.EffectType.SPEND_OPPONENT_DICE_TO_DESTROY_SPECIFIC_TIER: CombatEffectsGeneric.execute_spend_opponent_dice_to_destroy_specific_tier,
	CardData.EffectType.PRIME_DESTROY_ENEMY_ON_UNIT_TYPE_DESTROYED: CombatEffectsGeneric.execute_prime_destroy_enemy_on_unit_type_destroyed,
	CardData.EffectType.REROLL_ALL_DICE_AND_GAIN_MATCHING_TOKENS: CombatEffectsGeneric.execute_reroll_all_dice_and_gain_matching_tokens,

	# Sisters of Battle / Generic Unit Replace
	CardData.EffectType.REPLACE_UNIT_TYPE_WITH_UNIT_TYPE: CombatEffectsGeneric.execute_replace_unit_type_with_unit_type,
	CardData.EffectType.HOLY_TRINITY_GENERAL_ABILITY: CombatEffectsFaction.execute_holy_trinity_general_ability,
	CardData.EffectType.HOLY_TRINITY_UNIT_ABILITY: CombatEffectsFaction.execute_holy_trinity_unit_ability,
	CardData.EffectType.SANCTIFIED_CHARGE_GENERAL_ABILITY: CombatEffectsFaction.execute_sanctified_charge_general_ability,
	CardData.EffectType.SANCTIFIED_CHARGE_UNIT_ABILITY: CombatEffectsFaction.execute_sanctified_charge_unit_ability,
	CardData.EffectType.PREVENT_OPPONENT_RALLY_AND_REINFORCEMENTS_THIS_ROUND: CombatEffectsGeneric.execute_prevent_opponent_rally_and_reinforcements_this_round,
	CardData.EffectType.PRIME_MARTYRDOM_EXCESS_DAMAGE_STOP: CombatEffectsGeneric.execute_prime_martyrdom_excess_damage_stop,
	CardData.EffectType.FORCE_OPPONENT_ASSIGN_DAMAGE_ONE_AT_A_TIME: CombatEffectsGeneric.execute_force_opponent_assign_damage_one_at_a_time,
	CardData.EffectType.GAIN_TOKEN_PER_LIVING_UNIT: CombatEffectsGeneric.execute_gain_token_per_living_unit,
	CardData.EffectType.MARTYRS_IMMOLATION_GENERAL_ABILITY: CombatEffectsFaction.execute_martyrs_immolation_general_ability,
	CardData.EffectType.MARTYRS_IMMOLATION_UNIT_ABILITY: CombatEffectsFaction.execute_martyrs_immolation_unit_ability,
	CardData.EffectType.ARMOURED_IN_FAITH_UNIT_ABILITY: CombatEffectsFaction.execute_armoured_in_faith_unit_ability,
	CardData.EffectType.SPEND_DEF_OR_MORALE_TO_REMOVE_OPP_OFFENCE: CombatEffectsGeneric.execute_spend_def_or_morale_to_remove_opp_offence,
	CardData.EffectType.IGNORE_ALL_OFFENCE_DICE_THIS_ROUND: CombatEffectsGeneric.execute_ignore_all_offence_dice_this_round,

	# Adeptus Mechanicus
	CardData.EffectType.SKITARII_RANGERS_GENERAL_ABILITY: _execute_skitarii_rangers_general_ability,
	CardData.EffectType.TECH_PRIEST_ENGINEER_GENERAL_ABILITY: CombatEffectsFaction.execute_tech_priest_engineer_general_ability,
	CardData.EffectType.ALLOW_ASSIGN_DAMAGE_TO_ROUTED_THIS_ROUND: CombatEffectsGeneric.execute_allow_assign_damage_to_routed_this_round,
	CardData.EffectType.SICARIAN_RUSTSTALKERS_UNIT_ABILITY: CombatEffectsFaction.execute_sicarian_ruststalkers_unit_ability,
	CardData.EffectType.STEAL_RANDOM_DICE: CombatEffectsGeneric.execute_steal_random_dice,
	CardData.EffectType.GAIN_TOKENS_UNLESS_OPPONENT_SPENDS_DICE: CombatEffectsGeneric.execute_gain_tokens_unless_opponent_spends_dice,
	CardData.EffectType.SIPHONED_VIGOUR_RALLY_OR_CONVERT_MORALE: CombatEffectsFaction.execute_siphoned_vigour_rally_or_convert_morale,
	CardData.EffectType.SIPHONED_VIGOUR_COPY_UNIT_OR_GAIN_DICE: _execute_siphoned_vigour_copy_unit_or_gain_dice,
	CardData.EffectType.CONVERT_OPPONENT_LARGEST_COMBAT_DICE_TO_MORALE: CombatEffectsGeneric.execute_convert_opponent_largest_combat_dice_to_morale,
	CardData.EffectType.RETAIN_TOKENS_AT_END_OF_ROUND: CombatEffectsGeneric.execute_retain_tokens_at_end_of_round,
	CardData.EffectType.ROUT_HIGHEST_TIER_UP_TO_OWN_MAX_UNROUTED_TIER: CombatEffectsGeneric.execute_rout_highest_tier_up_to_own_max_unrouted_tier,
	CardData.EffectType.PRIME_NO_DAMAGE_TAKEN_ROUT_OPPONENT: CombatEffectsGeneric.execute_prime_no_damage_taken_rout_opponent,
	CardData.EffectType.SPEND_ANY_DICE_TO_DESTROY_SPECIFIC_TIER: CombatEffectsGeneric.execute_spend_any_dice_to_destroy_specific_tier,

	# Dark Eldar
	CardData.EffectType.PREY_ON_THE_WEAK_GENERAL_ABILITY: CombatEffectsFaction.execute_prey_on_the_weak_general_ability,
	CardData.EffectType.WINGED_STRIKE_GENERAL_ABILITY: CombatEffectsFaction.execute_winged_strike_general_ability,
	CardData.EffectType.PREVENT_OPPONENT_GAINING_OFFENSE_TOKENS_THIS_ROUND: CombatEffectsGeneric.execute_prevent_opponent_gaining_offense_tokens_this_round,
	CardData.EffectType.SPEND_SPECIFIC_DICE_TO_SPAWN_REINFORCEMENT: CombatEffectsGeneric.execute_spend_specific_dice_to_spawn_reinforcement,
	CardData.EffectType.ECSTATIC_CARNAGE_UNIT_ABILITY: CombatEffectsFaction.execute_ecstatic_carnage_unit_ability,
	CardData.EffectType.PREVENT_OPPONENT_GAIN_OR_SPEND_MORALE_FOR_COMBAT: CombatEffectsGeneric.execute_prevent_opponent_gain_or_spend_morale_for_combat,
	CardData.EffectType.HARROWING_EMBRACE_UNIT_ABILITY: CombatEffectsFaction.execute_harrowing_embrace_unit_ability,
	CardData.EffectType.MALICIOUS_FRENZY_GENERAL_ABILITY: CombatEffectsFaction.execute_malicious_frenzy_general_ability,

	# Inquisition / Generic
	CardData.EffectType.BLOCK_OPPONENT_NEXT_CARD_ABILITY_BLOCK: CombatEffectsGeneric.execute_block_opponent_next_card_ability_block,
	CardData.EffectType.SPEND_TOKENS_TO_SPAWN_REINFORCEMENT: CombatEffectsGeneric.execute_spend_tokens_to_spawn_reinforcement,
	CardData.EffectType.DISCARD_HAND_CARD_GAIN_ICONS_THIS_ROUND: CombatEffectsGeneric.execute_discard_hand_card_gain_icons_this_round,
	CardData.EffectType.SPEND_TOKENS_TO_CONVERT_ALL_DICE: CombatEffectsGeneric.execute_spend_tokens_to_convert_all_dice,
	CardData.EffectType.SANCTIONED_PSYKER_GENERAL_ABILITY: CombatEffectsFaction.execute_sanctioned_psyker_general_ability,
	CardData.EffectType.SANCTIONED_PSYKER_UNIT_ABILITY: CombatEffectsFaction.execute_sanctioned_psyker_unit_ability,
	CardData.EffectType.UNFLINCHING_CRUSADERS_UNIT_ABILITY: CombatEffectsFaction.execute_unflinching_crusaders_unit_ability,
	CardData.EffectType.LOSE_DICE_MORALE_FIRST: CombatEffectsGeneric.execute_lose_dice_morale_first,
	CardData.EffectType.REROLL_PREFERRED_POOL_TO_REMOVE_OPP_DIE: CombatEffectsGeneric.execute_reroll_preferred_pool_to_remove_opp_die,
	CardData.EffectType.INCREASE_UNITS_HEALTH_FOR_COMBAT: CombatEffectsGeneric.execute_increase_units_health_for_combat,
	CardData.EffectType.DEEP_STRIKE_GENERAL_ABILITY: CombatEffectsFaction.execute_deep_strike_general_ability,
	CardData.EffectType.PRIME_ANY_DAMAGE_DESTROYS_OPPONENT_UNITS: CombatEffectsGeneric.execute_prime_any_damage_destroys_opponent_units,
	CardData.EffectType.PRIME_RESCUE_DESTROYED_UNITS_THIS_ROUND: CombatEffectsGeneric.execute_prime_rescue_destroyed_units_this_round,
}


# ==============================================================================
# MAIN MATCH LOOP
# ==============================================================================

static func run_full_match(state: Array, card_db: Dictionary, on_event: Callable = Callable()) -> bool:
	var atk: Array = state[M.ATTACKER]
	var def: Array = state[M.DEFENDER]
	var rng: RandomNumberGenerator = state[M.RNG]
	var has_log: bool = on_event.is_valid()

	atk[S.UNIT_ABILITIES_UNLOCKED] = [false, false, false]
	def[S.UNIT_ABILITIES_UNLOCKED] = [false, false, false]

	atk[S.NEXT_ROUND_ADD_DMG_RED] = 0
	def[S.NEXT_ROUND_ADD_DMG_RED] = 0
	atk[S.NEXT_ROUND_ADD_DMG_INC] = 0
	def[S.NEXT_ROUND_ADD_DMG_INC] = 0

	var atk_dice_offence: int = 0
	var atk_dice_defence: int = 0
	var atk_dice_morale: int = 0
	var def_dice_offence: int = 0
	var def_dice_defence: int = 0
	var def_dice_morale: int = 0
	var atk_dice_to_roll: int = 0
	var def_dice_to_roll: int = 0

	var atk_idx: int = 0
	var def_idx: int = 0
	var atk_card_id: int = 0
	var def_card_id: int = 0
	var token_pools: Array = [0, 0, 0, 0]

	if has_log:
		on_event.call("combat_start", [{"name": atk[S.NAME]}, {"name": def[S.NAME]}])

	# --- PHASE 1: ROLL DICE PHASE ---
	atk_dice_to_roll = FactionRegistry.get_bonus_starting_dice(atk[S.FACTION_ID])
	def_dice_to_roll = FactionRegistry.get_bonus_starting_dice(def[S.FACTION_ID])
	for unit in atk[S.UNITS]:
		atk_dice_to_roll += unit[U.COMBAT]
	for unit in def[S.UNITS]:
		def_dice_to_roll += unit[U.COMBAT]

	atk_dice_to_roll = min(atk[S.MAX_DICE_CAP], atk_dice_to_roll)
	def_dice_to_roll = min(def[S.MAX_DICE_CAP], def_dice_to_roll)

	for i in range(atk_dice_to_roll):
		match CombatSchema.roll_custom_die_index(rng):
			0: atk_dice_offence += 1
			1: atk_dice_defence += 1
			2: atk_dice_morale += 1

	for i in range(def_dice_to_roll):
		match CombatSchema.roll_custom_die_index(rng):
			0: def_dice_offence += 1
			1: def_dice_defence += 1
			2: def_dice_morale += 1

	atk[S.OFFENCE] = atk_dice_offence
	atk[S.DEFENCE] = atk_dice_defence
	atk[S.MORALE] = atk_dice_morale

	def[S.OFFENCE] = def_dice_offence
	def[S.DEFENCE] = def_dice_defence
	def[S.MORALE] = def_dice_morale

	if has_log:
		on_event.call("roll_dice_phase", [])
		CombatTelemetry.log_current_dice_pools(on_event, atk, def, "round_start")
		CombatTelemetry.log_current_unit_morale(on_event, atk, def, "round_start")

	# Attach shared match references once for the entire 3-round loop (cleared immediately after to break cycles)
	state[M.CARD_DB] = card_db
	atk[S.PARENT_STATE] = state
	def[S.PARENT_STATE] = state

	# --- PHASE 2: THREE-ROUND COMBAT LOOP ---
	for round_index in range(3):
		state[M.ROUND_INDEX] = round_index
		state[M.EXTRA_DAMAGE_STEPS] = 0
		state[M.ALL_DAMAGE_IMMUNE] = false
		state[M.UNITS_DESTROYED_THIS_ROUND] = 0
		state[M.IGNORE_OFFENCE_DICE] = false

		atk[S.ROUT_DESTRUCTION_FX] = null
		def[S.ROUT_DESTRUCTION_FX] = null
		atk[S.NO_DMG_RETREAT_FX] = null
		def[S.NO_DMG_RETREAT_FX] = null

		atk[S.ADD_DMG_RED] = atk[S.NEXT_ROUND_ADD_DMG_RED]
		def[S.ADD_DMG_RED] = def[S.NEXT_ROUND_ADD_DMG_RED]
		atk[S.ADD_DMG_INC] = atk[S.NEXT_ROUND_ADD_DMG_INC]
		def[S.ADD_DMG_INC] = def[S.NEXT_ROUND_ADD_DMG_INC]

		atk[S.NEXT_ROUND_ADD_DMG_RED] = 0
		def[S.NEXT_ROUND_ADD_DMG_RED] = 0
		atk[S.NEXT_ROUND_ADD_DMG_INC] = 0
		def[S.NEXT_ROUND_ADD_DMG_INC] = 0

		atk[S.ADD_DMG_ON_SUFFERING] = 0
		def[S.ADD_DMG_ON_SUFFERING] = 0

		atk[S.MAXIMIZE_CASUALTIES] = false
		def[S.MAXIMIZE_CASUALTIES] = false

		if CombatUnitOps.count_living_units(atk) == 0 or CombatUnitOps.count_living_units(def) == 0:
			if has_log:
				on_event.call("early_termination", [])
			break

		var atk_next_ex = atk[S.NEXT_ROUND_EXTRA_ICONS]
		if atk_next_ex != null:
			atk[S.EXTRA_ICONS] = atk_next_ex
			atk[S.NEXT_ROUND_EXTRA_ICONS] = null
		else:
			var atk_ex_vec: Array = atk[S.EXTRA_ICONS]
			atk_ex_vec[0] = 0
			atk_ex_vec[1] = 0
			atk_ex_vec[2] = 0

		var def_next_ex = def[S.NEXT_ROUND_EXTRA_ICONS]
		if def_next_ex != null:
			def[S.EXTRA_ICONS] = def_next_ex
			def[S.NEXT_ROUND_EXTRA_ICONS] = null
		else:
			var def_ex_vec: Array = def[S.EXTRA_ICONS]
			def_ex_vec[0] = 0
			def_ex_vec[1] = 0
			def_ex_vec[2] = 0

		atk[S.CANNOT_ROUT_MAX_TIER] = -1
		def[S.CANNOT_ROUT_MAX_TIER] = -1
		atk[S.CANNOT_GAIN_DEF_TOKENS] = false
		def[S.CANNOT_GAIN_DEF_TOKENS] = false
		atk[S.NO_ROUT_OR_RETREAT_UNIT] = null
		def[S.NO_ROUT_OR_RETREAT_UNIT] = null
		atk[S.NO_ABILITY_DESTROY_UNIT] = null
		def[S.NO_ABILITY_DESTROY_UNIT] = null
		atk[S.PURGE_THE_WEAK_ACTIVE] = false
		def[S.PURGE_THE_WEAK_ACTIVE] = false
		atk[S.NO_ROUT_EXACT_TIER] = -1
		def[S.NO_ROUT_EXACT_TIER] = -1
		atk[S.ALL_UNITS_NO_ABILITY_DESTROY] = false
		def[S.ALL_UNITS_NO_ABILITY_DESTROY] = false
		atk[S.SPEND_DICE_TO_DESTROY_ROUTED_FX] = null
		def[S.SPEND_DICE_TO_DESTROY_ROUTED_FX] = null
		atk[S.REINFORCE_ON_GROUND_DESTROY_FX] = null
		def[S.REINFORCE_ON_GROUND_DESTROY_FX] = null
		atk[S.SKIP_UNIT_ABILITY] = false
		def[S.SKIP_UNIT_ABILITY] = false
		atk[S.REPLACE_CASUALTIES_FX] = null
		def[S.REPLACE_CASUALTIES_FX] = null
		atk[S.REVIVE_UNIT_ROUTED_FX] = null
		def[S.REVIVE_UNIT_ROUTED_FX] = null
		atk[S.NEXT_ROUND_TOKENS_ON_DMG_FX] = null
		def[S.NEXT_ROUND_TOKENS_ON_DMG_FX] = null
		atk[S.SPEND_DIE_REVIVE_ROUTED_FX] = null
		def[S.SPEND_DIE_REVIVE_ROUTED_FX] = null
		atk[S.DESTROY_ENEMY_ON_UNIT_DESTROYED_FX] = null
		def[S.DESTROY_ENEMY_ON_UNIT_DESTROYED_FX] = null
		atk[S.CANNOT_RALLY_OR_REINFORCE] = false
		def[S.CANNOT_RALLY_OR_REINFORCE] = false
		atk[S.MARTYRDOM_FX] = null
		def[S.MARTYRDOM_FX] = null
		atk[S.ASSIGN_DAMAGE_ONE_AT_A_TIME] = false
		def[S.ASSIGN_DAMAGE_ONE_AT_A_TIME] = false
		atk[S.KEEP_OFF_TOKENS_ON_DESTROY_CARD] = 0
		def[S.KEEP_OFF_TOKENS_ON_DESTROY_CARD] = 0
		atk[S.CAN_ASSIGN_DAMAGE_TO_ROUTED] = false
		def[S.CAN_ASSIGN_DAMAGE_TO_ROUTED] = false
		atk[S.RETAIN_DEF_TOKENS_CARD] = 0
		def[S.RETAIN_DEF_TOKENS_CARD] = 0
		atk[S.RETAIN_OFF_TOKENS_CARD] = 0
		def[S.RETAIN_OFF_TOKENS_CARD] = 0
		atk[S.NO_DMG_ROUT_CARD] = 0
		def[S.NO_DMG_ROUT_CARD] = 0
		atk[S.CANNOT_GAIN_OFF_TOKENS] = false
		def[S.CANNOT_GAIN_OFF_TOKENS] = false
		atk[S.ANY_DAMAGE_DESTROYS] = false
		def[S.ANY_DAMAGE_DESTROYS] = false
		atk[S.RESCUE_DESTROYED_THIS_ROUND] = false
		def[S.RESCUE_DESTROYED_THIS_ROUND] = false

		for unit in atk[S.UNITS]:
			if unit[U.HP] > 0:
				unit[U.HP] = unit[U.MAX_HP]
		for unit in def[S.UNITS]:
			if unit[U.HP] > 0:
				unit[U.HP] = unit[U.MAX_HP]

		if has_log:
			CombatTelemetry.log_phase_telemetry("round_start", state, card_db, round_index, on_event, token_pools)

		# --- PLAY COMBAT CARDS ---
		var atk_hand: Array = atk[S.HAND]
		if not atk_hand.is_empty():
			var forced_atk_id: int = atk[S.FORCED_NEXT_CARD_ID]
			atk[S.FORCED_NEXT_CARD_ID] = 0
			var forced_atk_idx: int = atk_hand.find(forced_atk_id) if forced_atk_id != 0 else -1
			atk_idx = forced_atk_idx if forced_atk_idx != -1 else CombatSchema.rand_index(atk_hand.size(), rng)
			atk_card_id = atk_hand.pop_at(atk_idx)
		else:
			atk[S.FORCED_NEXT_CARD_ID] = 0
			atk_card_id = 0

		var def_hand: Array = def[S.HAND]
		if not def_hand.is_empty():
			var forced_def_id: int = def[S.FORCED_NEXT_CARD_ID]
			def[S.FORCED_NEXT_CARD_ID] = 0
			var forced_def_idx: int = def_hand.find(forced_def_id) if forced_def_id != 0 else -1
			def_idx = forced_def_idx if forced_def_idx != -1 else CombatSchema.rand_index(def_hand.size(), rng)
			def_card_id = def_hand.pop_at(def_idx)
		else:
			def[S.FORCED_NEXT_CARD_ID] = 0
			def_card_id = 0

		atk[S.PLAY_AREA][round_index] = atk_card_id
		def[S.PLAY_AREA][round_index] = def_card_id

		atk[S.UNIT_ABILITIES_UNLOCKED][round_index] = CombatUnitOps.check_card_unit_reqs_met(atk_card_id, card_db, atk) if atk_card_id != 0 else false
		def[S.UNIT_ABILITIES_UNLOCKED][round_index] = CombatUnitOps.check_card_unit_reqs_met(def_card_id, card_db, def) if def_card_id != 0 else false

		token_pools[TokenSlot.ATK_OFF] = 0
		token_pools[TokenSlot.ATK_DEF] = 0
		token_pools[TokenSlot.DEF_OFF] = 0
		token_pools[TokenSlot.DEF_DEF] = 0

		# Resolve any effects scheduled from the previous round for the start of this execution round
		_process_delayed_effects_next_round(state)

		# --- GATE 1: CARD PLAY PHASE ---
		var pre_atk_o: int = token_pools[TokenSlot.ATK_OFF]
		var pre_atk_d: int = token_pools[TokenSlot.ATK_DEF]
		_resolve_instant_ability(atk_card_id, card_db, token_pools, Side.ATTACKER, state, on_event)
		CombatEffectsFaction.check_weirdboyz_after_attacker_resolves(state, round_index, token_pools, pre_atk_o, pre_atk_d, on_event)

		# Re-sync active card IDs in case Attacker replaced its own card or swapped Defender's facedown card
		atk_card_id = atk[S.PLAY_AREA][round_index]
		def_card_id = def[S.PLAY_AREA][round_index]

		var pre_def_o: int = token_pools[TokenSlot.DEF_OFF]
		var pre_def_d: int = token_pools[TokenSlot.DEF_DEF]
		_resolve_instant_ability(def_card_id, card_db, token_pools, Side.DEFENDER, state, on_event)
		CombatEffectsFaction.check_weirdboyz_after_defender_resolves(state, round_index, token_pools, pre_def_o, pre_def_d, on_event)
		def_card_id = def[S.PLAY_AREA][round_index]

		# --- GATE 2: COMBAT DAMAGE LOOP PHASE ---
		var extra_steps: int = state[M.EXTRA_DAMAGE_STEPS]
		for pass_index in range(1 + extra_steps):
			if pass_index > 0 and (CombatUnitOps.count_living_units(atk) == 0 or CombatUnitOps.count_living_units(def) == 0):
				break
			_assess_damage_step(state, card_db, round_index, pass_index, token_pools, atk_card_id, def_card_id, on_event)

		# Schedule any next-round tokens earned from damage suffered this execution round (e.g. TS Return to Dust)
		if round_index < 2:
			for s_id in range(2):
				var side_dmg: Array = state[s_id]
				var dmg_fx = side_dmg[S.NEXT_ROUND_TOKENS_ON_DMG_FX]
				if dmg_fx != null and int(dmg_fx[4]) > 0:
					var tok_gain: int = int(dmg_fx[4]) * int(dmg_fx[0])
					var cap: int = int(dmg_fx[2])
					if cap > 0 and tok_gain > cap:
						tok_gain = cap
					if tok_gain > 0:
						var delayed_tok_fx: Array = [
							CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS,
							CardData.TargetType.SELF,
							tok_gain,
							int(dmg_fx[1]),
						]
						CombatEffectsGeneric.queue_delayed_effect_until_start_of_next_round(state, delayed_tok_fx, token_pools, side_dmg, s_id, int(dmg_fx[3]), true, on_event)

				# Retain Defense tokens at end of round (e.g. AdMech Manoeuvrable Craft)
				var retain_def_card: int = side_dmg[S.RETAIN_DEF_TOKENS_CARD]
				if retain_def_card != 0 and token_pools[s_id * 2 + 1] > 0:
					var delayed_def_keep: Array = [
						CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS,
						CardData.TargetType.SELF,
						token_pools[s_id * 2 + 1],
						CardData.CombatTokenType.DEFENSE,
					]
					CombatEffectsGeneric.queue_delayed_effect_until_start_of_next_round(state, delayed_def_keep, token_pools, side_dmg, s_id, retain_def_card, true, on_event)

				# Retain Offense tokens at end of round (full retain e.g. AdMech Rage of the Machine, or per-kill e.g. SoB Martyr's Immolation)
				var retain_off_card: int = side_dmg[S.RETAIN_OFF_TOKENS_CARD]
				if retain_off_card != 0 and token_pools[s_id * 2] > 0:
					var delayed_off_keep: Array = [
						CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS,
						CardData.TargetType.SELF,
						token_pools[s_id * 2],
						CardData.CombatTokenType.OFFENSE,
					]
					CombatEffectsGeneric.queue_delayed_effect_until_start_of_next_round(state, delayed_off_keep, token_pools, side_dmg, s_id, retain_off_card, true, on_event)
				else:
					var keep_card_id: int = side_dmg[S.KEEP_OFF_TOKENS_ON_DESTROY_CARD]
					if keep_card_id != 0 and state[M.UNITS_DESTROYED_THIS_ROUND] > 0:
						var kept_off_tokens: int = mini(state[M.UNITS_DESTROYED_THIS_ROUND], token_pools[s_id * 2])
						if kept_off_tokens > 0:
							var delayed_keep_fx: Array = [
								CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS,
								CardData.TargetType.SELF,
								kept_off_tokens,
								CardData.CombatTokenType.OFFENSE,
							]
							CombatEffectsGeneric.queue_delayed_effect_until_start_of_next_round(state, delayed_keep_fx, token_pools, side_dmg, s_id, keep_card_id, true, on_event)

	# Break state <-> side cyclic references before returning
	atk[S.PARENT_STATE] = null
	def[S.PARENT_STATE] = null
	state[M.CARD_DB] = null
	state[M.DELAYED_NEXT_ROUND].clear()

	# --- FINAL WIN CONDITION EVALUATION ---
	var atk_survivors: int = CombatUnitOps.count_living_units(atk)
	var def_survivors: int = CombatUnitOps.count_living_units(def)

	if atk_survivors == 0 and def_survivors == 0:
		if has_log: on_event.call("victory_mutual_annihilation", [])
		return false

	if def_survivors == 0:
		if has_log: on_event.call("victory_by_wipeout", ["Attacker"])
		return true

	if atk_survivors == 0:
		if has_log: on_event.call("victory_by_wipeout", ["Defender"])
		return false

	var final_round_idx: int = state[M.ROUND_INDEX]
	var final_atk_card_icons: Array = CombatUnitOps.get_live_card_icons(atk, card_db, final_round_idx)
	var final_def_card_icons: Array = CombatUnitOps.get_live_card_icons(def, card_db, final_round_idx)

	var final_atk_morale: int = CombatUnitOps.calculate_current_morale_from_units(atk) + atk[S.MORALE] + final_atk_card_icons[IconSlot.MORALE]
	var final_def_morale: int = CombatUnitOps.calculate_current_morale_from_units(def) + def[S.MORALE] + final_def_card_icons[IconSlot.MORALE]

	if has_log:
		on_event.call("tiebreaker_morale", [final_atk_morale, final_def_morale])

	return final_atk_morale >= final_def_morale


# ==============================================================================
# ASSESS DAMAGE STEP & DAMAGE ALLOCATION
# ==============================================================================

static func _assess_damage_step(state: Array, card_db: Dictionary, round_index: int, pass_index: int, token_pools: Array, atk_card_id: int, def_card_id: int, on_event: Callable) -> void:
	var atk: Array = state[M.ATTACKER]
	var def: Array = state[M.DEFENDER]
	var has_log: bool = on_event.is_valid()

	var atk_card_icons: Array = CombatUnitOps.get_live_card_icons(atk, card_db, round_index)
	var def_card_icons: Array = CombatUnitOps.get_live_card_icons(def, card_db, round_index)

	if has_log:
		if pass_index > 0:
			on_event.call("ability_triggered", [atk_card_id, "--- BONUS DAMAGE STEP (Pass %d) ---" % pass_index, "zap_icon"])
		CombatTelemetry.log_phase_telemetry("damage_step", state, card_db, round_index, on_event, token_pools, atk_card_icons, def_card_icons)

	if pass_index == 0:
		_process_delayed_effects_start_of_damage_step(state)

	var atk_ex: Array = atk[S.EXTRA_ICONS]
	var def_ex: Array = def[S.EXTRA_ICONS]

	var context: Array = [0, 0, 0, 0, 0, 0]
	var atk_off_dice: int = 0 if state[M.IGNORE_OFFENCE_DICE] else atk[S.OFFENCE]
	var def_off_dice: int = 0 if state[M.IGNORE_OFFENCE_DICE] else def[S.OFFENCE]
	context[DmgCtx.ATK_OFF] = atk_off_dice + atk_card_icons[IconSlot.OFFENCE] + token_pools[TokenSlot.ATK_OFF] + atk_ex[IconSlot.OFFENCE]
	context[DmgCtx.ATK_DEF] = atk[S.DEFENCE] + atk_card_icons[IconSlot.DEFENCE] + token_pools[TokenSlot.ATK_DEF] + atk_ex[IconSlot.DEFENCE]
	context[DmgCtx.DEF_OFF] = def_off_dice + def_card_icons[IconSlot.OFFENCE] + token_pools[TokenSlot.DEF_OFF] + def_ex[IconSlot.OFFENCE]
	context[DmgCtx.DEF_DEF] = def[S.DEFENCE] + def_card_icons[IconSlot.DEFENCE] + token_pools[TokenSlot.DEF_DEF] + def_ex[IconSlot.DEFENCE]

	_execute_timing_hook(CardData.TimingWindow.BEFORE_DAMAGE, state, context, round_index, card_db, on_event)

	if has_log:
		on_event.call("damage_pre_calculated", ["Attacker", context[DmgCtx.ATK_OFF], context[DmgCtx.ATK_DEF]])
		on_event.call("damage_pre_calculated", ["Defender", context[DmgCtx.DEF_OFF], context[DmgCtx.DEF_DEF]])

	context[DmgCtx.DMG_TO_DEF] = max(0, context[DmgCtx.ATK_OFF] - context[DmgCtx.DEF_DEF])
	context[DmgCtx.DMG_TO_ATK] = max(0, context[DmgCtx.DEF_OFF] - context[DmgCtx.ATK_DEF])

	_execute_timing_hook(CardData.TimingWindow.DURING_DAMAGE, state, context, round_index, card_db, on_event)

	var atk_di: int = atk[S.ADD_DMG_INC]
	var atk_dr: int = atk[S.ADD_DMG_RED]
	var def_di: int = def[S.ADD_DMG_INC]
	var def_dr: int = def[S.ADD_DMG_RED]

	# 1. Attacker hitting Defender
	if atk_di > 0 or def_dr > 0:
		var unblockable_damage: int = max(0, atk_di - def_dr)
		var remaining_reduction: int = max(0, def_dr - atk_di)
		var base_damage: int = context[DmgCtx.DMG_TO_DEF]
		var reduced_base_damage: int = max(0, base_damage - remaining_reduction)
		context[DmgCtx.DMG_TO_DEF] = reduced_base_damage + unblockable_damage

		if has_log:
			if unblockable_damage > 0:
				on_event.call("ability_triggered", [atk_card_id, " Piercing: Dealt +%d unblockable damage!" % unblockable_damage, "sword_icon"])
			var absorbed: int = base_damage - reduced_base_damage
			if absorbed > 0:
				on_event.call("ability_triggered", [def_card_id, " Armor: Blocked %d normal damage!" % absorbed, "shield_icon"])

	# 2. Defender hitting Attacker
	if def_di > 0 or atk_dr > 0:
		var unblockable_damage: int = max(0, def_di - atk_dr)
		var remaining_reduction: int = max(0, atk_dr - def_di)
		var base_damage: int = context[DmgCtx.DMG_TO_ATK]
		var reduced_base_damage: int = max(0, base_damage - remaining_reduction)
		context[DmgCtx.DMG_TO_ATK] = reduced_base_damage + unblockable_damage

		if has_log:
			if unblockable_damage > 0:
				on_event.call("ability_triggered", [def_card_id, " Piercing: Dealt +%d unblockable damage!" % unblockable_damage, "sword_icon"])
			var absorbed: int = base_damage - reduced_base_damage
			if absorbed > 0:
				on_event.call("ability_triggered", [atk_card_id, " Armor: Blocked %d normal damage!" % absorbed, "shield_icon"])

	if has_log:
		on_event.call("damage_resolved", ["Attacker", context[DmgCtx.DMG_TO_ATK]])
		on_event.call("damage_resolved", ["Defender", context[DmgCtx.DMG_TO_DEF]])

	var def_routing_lethal: bool = CombatUnitOps.is_routing_lethal(def, atk)
	var atk_routing_lethal: bool = CombatUnitOps.is_routing_lethal(atk, def)

	state[M.DEF_NEWLY_ROUTED] = apply_damage(def, context[DmgCtx.DMG_TO_DEF], round_index, def_routing_lethal, atk_card_id, on_event)
	state[M.ATK_NEWLY_ROUTED] = apply_damage(atk, context[DmgCtx.DMG_TO_ATK], round_index, atk_routing_lethal, def_card_id, on_event)

	_execute_timing_hook(CardData.TimingWindow.AFTER_DAMAGE, state, context, round_index, card_db, on_event)
	_process_delayed_effects_end_of_damage_step(state)


static func apply_damage(side: Array, total_damage: int, round_index: int, is_routing_lethal: bool, hostile_card_id: int, on_event: Callable) -> Array[Array]:
	var units: Array = side[S.UNITS]
	var side_name: String = side[S.NAME]
	var newly_routed_units: Array[Array] = []
	var has_log: bool = on_event.is_valid()

	if CombatUnitOps.is_damage_immunity_active(side):
		if has_log:
			on_event.call("ability_triggered", [
				hostile_card_id,
				" Damage Immunity Active! All units on both sides are immune to damage this round.",
				"shield_icon"
			])
		return newly_routed_units

	var extra_dmg: int = side[S.ADD_DMG_ON_SUFFERING]
	if total_damage > 0 and extra_dmg > 0:
		total_damage += extra_dmg
		if has_log:
			on_event.call("ability_triggered", [hostile_card_id, " Vulnerability: %s suffers +%d additional damage!" % [side_name, extra_dmg], "sword_icon"])

	var dmg_tracker = side[S.NEXT_ROUND_TOKENS_ON_DMG_FX]
	if dmg_tracker != null and total_damage > 0:
		dmg_tracker[4] = int(dmg_tracker[4]) + total_damage

	var max_protected_tier: int = side[S.CANNOT_ROUT_MAX_TIER]

	if side[S.ASSIGN_DAMAGE_ONE_AT_A_TIME]:
		return _apply_one_at_a_time_damage(side, total_damage, round_index, is_routing_lethal, hostile_card_id, on_event)

	if side[S.MAXIMIZE_CASUALTIES]:
		return _apply_maximized_casualties_targeting(side, total_damage, max_protected_tier, hostile_card_id, on_event)

	var track_destroyed: bool = _should_track_destroyed(side)
	var destroyed_this_step: Array[Array] = []
	var any_dmg_destroys: bool = side[S.ANY_DAMAGE_DESTROYS] and not side[S.ALL_UNITS_NO_ABILITY_DESTROY]

	while total_damage > 0:
		var has_unrouted_units: bool = false
		var has_any_living_units: bool = false

		for unit in units:
			if unit[U.HP] > 0:
				has_any_living_units = true
				if not unit[U.ROUTED]:
					has_unrouted_units = true

		if not has_any_living_units:
			break

		# STEP 1: PERFECT ABSORPTION (0 DEATHS STRATEGY)
		var can_assign_routed: bool = side[S.CAN_ASSIGN_DAMAGE_TO_ROUTED]
		var effective_restrict: bool = has_unrouted_units and not can_assign_routed
		var perfect_target: Array = []
		if any_dmg_destroys:
			# Only a unit protected from card-ability destruction (e.g. Custodes) can survive taking non-lethal damage under Deep Strike
			var prot_unit = side[S.NO_ABILITY_DESTROY_UNIT]
			if prot_unit != null and prot_unit[U.HP] > total_damage:
				var eligible_prot: bool = (not effective_restrict or not prot_unit[U.ROUTED]) and not (is_routing_lethal and not prot_unit[U.ROUTED])
				if eligible_prot:
					perfect_target = prot_unit
		else:
			if can_assign_routed:
				perfect_target = CombatUnitOps.find_perfect_routed_absorption_target(units, total_damage)
			if perfect_target.is_empty():
				perfect_target = CombatUnitOps.find_perfect_absorption_target(units, total_damage, effective_restrict, is_routing_lethal)
		if not perfect_target.is_empty():
			if perfect_target[U.ROUTED]:
				if has_log:
					on_event.call("damage_absorbed", [side_name, perfect_target[U.NAME], total_damage, true])
			else:
				var target_routing_prevented: bool = CombatUnitOps.is_unit_rout_protected(side, perfect_target)
				if target_routing_prevented:
					if has_log:
						on_event.call("ability_triggered", [hostile_card_id, " Routing prevented! %s absorbs %d damage without routing." % [perfect_target[U.NAME], total_damage], "shield_icon"])
				else:
					CombatUnitOps.rout_unit(perfect_target, side_name, total_damage, newly_routed_units, on_event)

			perfect_target[U.HP] -= total_damage
			break

		# STEP 2: LETHAL DAMAGE FALLBACKS
		var has_martyrdom: bool = side[S.MARTYRDOM_FX] != null
		var sacrifice_target: Array = CombatUnitOps.find_lowest_tier_living_unit(units, effective_restrict) if (has_martyrdom or any_dmg_destroys) else CombatUnitOps.find_lethal_sacrifice_target(units, total_damage, round_index, effective_restrict, is_routing_lethal)
		if sacrifice_target.is_empty():
			break

		var final_was_routed: bool = sacrifice_target[U.ROUTED]
		var is_deep_strike_kill: bool = any_dmg_destroys and not CombatUnitOps.is_unit_ability_destroy_protected(side, sacrifice_target)
		var hp_to_kill: int = 1 if is_deep_strike_kill else sacrifice_target[U.HP]
		var final_routing_prevented: bool = CombatUnitOps.is_unit_rout_protected(side, sacrifice_target)

		if not final_was_routed and not final_routing_prevented:
			newly_routed_units.append(sacrifice_target)

		if hp_to_kill > total_damage and is_routing_lethal and not final_was_routed:
			if has_log:
				on_event.call("ability_triggered", [hostile_card_id, "    AI executes healthy %s: Forced overkill because Routing is Lethal!" % sacrifice_target[U.NAME], "axe_icon"])

		var excess_damage: int = maxi(0, total_damage - hp_to_kill)
		total_damage -= hp_to_kill
		CombatUnitOps.destroy_unit(sacrifice_target, side_name, on_event)
		if track_destroyed:
			destroyed_this_step.append(sacrifice_target)
		if has_martyrdom:
			_trigger_martyrdom_on_kill(side, sacrifice_target, excess_damage, on_event)
			total_damage = 0
			break

	if track_destroyed and not destroyed_this_step.is_empty():
		var parent_state = side[S.PARENT_STATE]
		if parent_state != null:
			if destroyed_this_step.size() > 1:
				destroyed_this_step.sort_custom(func(a: Array, b: Array) -> bool:
					if a[U.TIER] != b[U.TIER]:
						return a[U.TIER] > b[U.TIER]
					return a[U.MATERIEL_COST] > b[U.MATERIEL_COST]
				)
			for dead_unit in destroyed_this_step:
				CombatEffectsGeneric.check_on_unit_destroyed_triggers(side, dead_unit, parent_state, on_event, true)

	return newly_routed_units


static func _should_track_destroyed(side: Array) -> bool:
	if side[S.REINFORCE_ON_GROUND_DESTROY_FX] != null or side[S.REPLACE_CASUALTIES_FX] != null or side[S.REVIVE_UNIT_ROUTED_FX] != null or side[S.SPEND_DIE_REVIVE_ROUTED_FX] != null or side[S.DESTROY_ENEMY_ON_UNIT_DESTROYED_FX] != null or side[S.RESCUE_DESTROYED_THIS_ROUND]:
		return true
	var parent_state = side[S.PARENT_STATE]
	if parent_state != null:
		return parent_state[M.ATTACKER][S.KEEP_OFF_TOKENS_ON_DESTROY_CARD] != 0 or parent_state[M.DEFENDER][S.KEEP_OFF_TOKENS_ON_DESTROY_CARD] != 0
	return false


static func _trigger_martyrdom_on_kill(side: Array, destroyed_unit: Array, excess_lost: int, on_event: Callable) -> void:
	var mart_fx = side[S.MARTYRDOM_FX]
	if mart_fx == null:
		return
	side[S.MARTYRDOM_FX] = null

	var parent_state = side[S.PARENT_STATE]
	if parent_state == null:
		return

	var side_id: int = Side.ATTACKER if is_same(side, parent_state[M.ATTACKER]) else Side.DEFENDER
	var dice_gain: int = int(mart_fx[0])
	var pool_type: int = int(mart_fx[1])
	var mart_card_id: int = int(mart_fx[2])

	if on_event.is_valid():
		on_event.call("ability_triggered", [mart_card_id, " Martyrdom: %s fell! %d excess damage lost; gaining +%d Defense die!" % [destroyed_unit[U.NAME], excess_lost, dice_gain], "shield_icon"])

	CombatEffectsGeneric.add_dice_to_pool(side, side_id, dice_gain, pool_type, mart_card_id, side, on_event)


static func _apply_one_at_a_time_damage(side: Array, total_damage: int, round_index: int, is_routing_lethal: bool, hostile_card_id: int, on_event: Callable) -> Array[Array]:
	var units: Array = side[S.UNITS]
	var side_name: String = side[S.NAME]
	var newly_routed_units: Array[Array] = []
	var has_log: bool = on_event.is_valid()
	var maximize: bool = side[S.MAXIMIZE_CASUALTIES]
	var track_destroyed: bool = _should_track_destroyed(side)
	var destroyed_this_step: Array[Array] = []

	for pt_idx in range(total_damage):
		var has_unrouted_units: bool = false
		var has_any_living_units: bool = false
		for unit in units:
			if unit[U.HP] > 0:
				has_any_living_units = true
				if not unit[U.ROUTED]:
					has_unrouted_units = true
		if not has_any_living_units:
			break

		var has_martyrdom: bool = side[S.MARTYRDOM_FX] != null

		if maximize:
			# Priority 1: Destroy any 1-HP living unit
			var kill_target: Array = []
			for unit in units:
				if unit[U.HP] > 0 and unit[U.HP] <= 1:
					kill_target = unit
					break
			if not kill_target.is_empty():
				var kill_rout_prot: bool = CombatUnitOps.is_unit_rout_protected(side, kill_target)
				if not kill_target[U.ROUTED] and not kill_rout_prot:
					newly_routed_units.append(kill_target)
				CombatUnitOps.destroy_unit(kill_target, side_name, on_event)
				if track_destroyed:
					destroyed_this_step.append(kill_target)
				if has_martyrdom:
					_trigger_martyrdom_on_kill(side, kill_target, maxi(0, total_damage - 1 - pt_idx), on_event)
					break
				continue

			# Priority 2: Rout highest-tier unrouted routable 2+ HP unit (no HP accumulation)
			var rout_target: Array = CombatUnitOps.find_highest_tier_routable_unit(side)
			if not rout_target.is_empty():
				CombatUnitOps.rout_unit(rout_target, side_name, 1, newly_routed_units, on_event)
				continue
			# All remaining living units are either already routed or rout-protected with 2+ HP
			break

		# Standard 1-at-a-time targeting: unrouted first (unless Vanguard allows routed), no HP accumulation across assignments
		var can_assign_routed: bool = side[S.CAN_ASSIGN_DAMAGE_TO_ROUTED]
		var effective_restrict: bool = has_unrouted_units and not can_assign_routed
		var perfect_target: Array = []
		if can_assign_routed:
			perfect_target = CombatUnitOps.find_perfect_routed_absorption_target(units, 1)
		if perfect_target.is_empty():
			perfect_target = CombatUnitOps.find_perfect_absorption_target(units, 1, effective_restrict, is_routing_lethal)
		if not perfect_target.is_empty():
			var remaining_pts: int = total_damage - pt_idx
			if perfect_target[U.ROUTED]:
				if has_log:
					on_event.call("damage_absorbed", [side_name, perfect_target[U.NAME], remaining_pts, true])
				break
			var target_routing_prevented: bool = CombatUnitOps.is_unit_rout_protected(side, perfect_target)
			if target_routing_prevented:
				if has_log:
					on_event.call("ability_triggered", [hostile_card_id, " Routing prevented! %s absorbs %d non-accumulating damage without routing." % [perfect_target[U.NAME], remaining_pts], "shield_icon"])
				break
			CombatUnitOps.rout_unit(perfect_target, side_name, 1, newly_routed_units, on_event)
			continue

		# Lethal 1-damage assignment (all eligible units have 1 HP, or routing is lethal)
		var sacrifice_target: Array = CombatUnitOps.find_lowest_tier_living_unit(units, effective_restrict) if has_martyrdom else CombatUnitOps.find_lethal_sacrifice_target(units, 1, round_index, effective_restrict, is_routing_lethal)
		if sacrifice_target.is_empty():
			break

		var final_was_routed: bool = sacrifice_target[U.ROUTED]
		var final_routing_prevented: bool = CombatUnitOps.is_unit_rout_protected(side, sacrifice_target)
		if not final_was_routed and not final_routing_prevented:
			newly_routed_units.append(sacrifice_target)

		CombatUnitOps.destroy_unit(sacrifice_target, side_name, on_event)
		if track_destroyed:
			destroyed_this_step.append(sacrifice_target)
		if has_martyrdom:
			_trigger_martyrdom_on_kill(side, sacrifice_target, maxi(0, total_damage - 1 - pt_idx), on_event)
			break

	if track_destroyed and not destroyed_this_step.is_empty():
		var parent_state = side[S.PARENT_STATE]
		if parent_state != null:
			if destroyed_this_step.size() > 1:
				destroyed_this_step.sort_custom(func(a: Array, b: Array) -> bool:
					if a[U.TIER] != b[U.TIER]:
						return a[U.TIER] > b[U.TIER]
					return a[U.MATERIEL_COST] > b[U.MATERIEL_COST]
				)
			for dead_unit in destroyed_this_step:
				CombatEffectsGeneric.check_on_unit_destroyed_triggers(side, dead_unit, parent_state, on_event, true)

	return newly_routed_units


@warning_ignore("unused_parameter")
static func _apply_maximized_casualties_targeting(side: Array, total_damage: int, max_protected_tier: int, hostile_card_id: int, on_event: Callable) -> Array[Array]:
	var units: Array = side[S.UNITS]
	var side_name: String = side[S.NAME]
	var newly_routed_units: Array[Array] = []
	var track_destroyed: bool = _should_track_destroyed(side)
	var destroyed_this_step: Array[Array] = []

	while total_damage > 0:
		var has_any_living_units: bool = false
		for unit in units:
			if unit[U.HP] > 0:
				has_any_living_units = true
				break
		if not has_any_living_units:
			break

		# Priority 1: Destroy the lowest-health target within kill threshold
		var best_kill_target: Array = []
		var min_hp_to_kill: int = 999999
		var any_dmg_kills: bool = side[S.ANY_DAMAGE_DESTROYS] and not side[S.ALL_UNITS_NO_ABILITY_DESTROY]

		for unit in units:
			var raw_hp: int = unit[U.HP]
			if raw_hp <= 0:
				continue
			var eff_hp: int = 1 if (any_dmg_kills and not CombatUnitOps.is_unit_ability_destroy_protected(side, unit)) else raw_hp
			if eff_hp <= total_damage and eff_hp < min_hp_to_kill:
				min_hp_to_kill = eff_hp
				best_kill_target = unit

		if not best_kill_target.is_empty():
			var hp_to_kill: int = min_hp_to_kill
			var target_routing_prevented: bool = CombatUnitOps.is_unit_rout_protected(side, best_kill_target)
			if not best_kill_target[U.ROUTED] and not target_routing_prevented:
				newly_routed_units.append(best_kill_target)

			var excess_damage: int = maxi(0, total_damage - hp_to_kill)
			total_damage -= hp_to_kill
			CombatUnitOps.destroy_unit(best_kill_target, side_name, on_event)
			if track_destroyed:
				destroyed_this_step.append(best_kill_target)
			if side[S.MARTYRDOM_FX] != null:
				_trigger_martyrdom_on_kill(side, best_kill_target, excess_damage, on_event)
				total_damage = 0
				break
			continue

		# Priority 2: Dump leftover non-lethal damage into highest-tier living unit
		var highest_tier_target: Array = []
		var max_tier: int = -1
		for unit in units:
			if unit[U.HP] > 0 and unit[U.TIER] > max_tier:
				max_tier = unit[U.TIER]
				highest_tier_target = unit

		if not highest_tier_target.is_empty():
			var target_routing_prevented: bool = CombatUnitOps.is_unit_rout_protected(side, highest_tier_target)
			if not highest_tier_target[U.ROUTED] and not target_routing_prevented:
				CombatUnitOps.rout_unit(highest_tier_target, side_name, total_damage, newly_routed_units, on_event)
			highest_tier_target[U.HP] -= total_damage
		break

	if track_destroyed and not destroyed_this_step.is_empty():
		var parent_state = side[S.PARENT_STATE]
		if parent_state != null:
			if destroyed_this_step.size() > 1:
				destroyed_this_step.sort_custom(func(a: Array, b: Array) -> bool:
					if a[U.TIER] != b[U.TIER]:
						return a[U.TIER] > b[U.TIER]
					return a[U.MATERIEL_COST] > b[U.MATERIEL_COST]
				)
			for dead_unit in destroyed_this_step:
				CombatEffectsGeneric.check_on_unit_destroyed_triggers(side, dead_unit, parent_state, on_event, true)

	return newly_routed_units


# ==============================================================================
# TIMING HOOKS & DELAYED QUEUES
# ==============================================================================

@warning_ignore("unused_parameter")
static func _execute_timing_hook(window: int, state: Array, context: Array, round_index: int, card_db: Dictionary, on_event: Callable) -> void:
	match window:
		CardData.TimingWindow.AFTER_DAMAGE:
			var has_log: bool = on_event.is_valid()

			for s_id in range(2):
				var opp_id: int = 1 - s_id
				var player_side: Array = state[s_id]
				var active_card_id: int = player_side[S.PLAY_AREA][round_index]

				# 1. Passive: No Damage Taken Retaliation
				var damage_taken: int = context[DmgCtx.DMG_TO_ATK] if s_id == Side.ATTACKER else context[DmgCtx.DMG_TO_DEF]
				if damage_taken == 0:
					var no_dmg_fx = player_side[S.NO_DMG_RETREAT_FX]
					if no_dmg_fx != null:
						player_side[S.NO_DMG_RETREAT_FX] = null

						if has_log:
							on_event.call("ability_triggered", [active_card_id, " %s took 0 damage and opponent must retreat a unit." % CombatSchema.ROLE_NAMES[s_id], "zap_icon"])

						var strike_cmd: Array = no_dmg_fx.duplicate()
						strike_cmd[Fx.TYPE] = CardData.EffectType.RETREAT_LOWEST_TIER
						strike_cmd[Fx.TARGET] = 1

						var eff_type: int = strike_cmd[Fx.TYPE]
						if EFFECT_RESOLVERS.has(eff_type):
							EFFECT_RESOLVERS[eff_type].call(strike_cmd, [], player_side, s_id, active_card_id, true, on_event)

					var no_dmg_rout_card: int = player_side[S.NO_DMG_ROUT_CARD]
					if no_dmg_rout_card != 0:
						player_side[S.NO_DMG_ROUT_CARD] = 0
						if has_log:
							on_event.call("ability_triggered", [no_dmg_rout_card, " %s took 0 damage! Routing opponent's highest-tier unit." % CombatSchema.ROLE_NAMES[s_id], "zap_icon"])
						CombatEffectsGeneric.execute_rout_highest_tier([], [], player_side, s_id, no_dmg_rout_card, true, on_event)

				# 2. Passive: Custodes Purge the Weak (first routed enemy unit destroyed unless opponent routs another unit)
				if player_side[S.PURGE_THE_WEAK_ACTIVE]:
					var ptw_routed: Array = state[M.DEF_NEWLY_ROUTED] if s_id == Side.ATTACKER else state[M.ATK_NEWLY_ROUTED]
					if not ptw_routed.is_empty():
						var ptw_opp: Array = state[opp_id]
						var ptw_opp_role: String = CombatSchema.ROLE_NAMES[opp_id]
						for unit in ptw_routed:
							if unit[U.HP] <= 0:
								continue
							player_side[S.PURGE_THE_WEAK_ACTIVE] = false
							var backup_unit: Array = CombatUnitOps.find_lowest_tier_routable_unit(ptw_opp)
							if not backup_unit.is_empty():
								backup_unit[U.ROUTED] = true
								if has_log:
									on_event.call("ability_triggered", [active_card_id, " Purge the Weak: %s routed %s to save %s from destruction!" % [ptw_opp_role, backup_unit[U.NAME], unit[U.NAME]], "routed_icon"])
									on_event.call("unit_routed", [ptw_opp_role, backup_unit[U.NAME], 0])
								CombatEffectsGeneric.check_spend_dice_to_destroy_routed(ptw_opp, opp_id, backup_unit, state, on_event)
							elif CombatUnitOps.is_unit_ability_destroy_protected(ptw_opp, unit):
								if has_log:
									on_event.call("ability_triggered", [active_card_id, " %s is immune to card-ability destruction this round!" % unit[U.NAME], "shield_icon"])
							else:
								if has_log:
									on_event.call("ability_triggered", [active_card_id, " Purge the Weak: No unit available to rout! %s destroyed." % unit[U.NAME], "skull_icon"])
								CombatUnitOps.destroy_unit(unit, ptw_opp_role, on_event)
								CombatEffectsGeneric.check_on_unit_destroyed_triggers(ptw_opp, unit, state, on_event)
							break

				# 3. Passive: Spend Dice to Destroy Newly Routed Enemy Units (e.g. GSC Purestrain Stalker)
				if player_side[S.SPEND_DICE_TO_DESTROY_ROUTED_FX] != null:
					var stalker_routed: Array = state[M.DEF_NEWLY_ROUTED] if s_id == Side.ATTACKER else state[M.ATK_NEWLY_ROUTED]
					if not stalker_routed.is_empty():
						var stalker_opp: Array = state[opp_id]
						for unit in stalker_routed:
							CombatEffectsGeneric.check_spend_dice_to_destroy_routed(stalker_opp, opp_id, unit, state, on_event)

				# 4. Passive: Rout / Ransom Destruction
				var fx = player_side[S.ROUT_DESTRUCTION_FX]
				if fx == null:
					continue

				var newly_routed: Array = state[M.DEF_NEWLY_ROUTED] if s_id == Side.ATTACKER else state[M.ATK_NEWLY_ROUTED]
				if newly_routed.is_empty():
					continue

				var ransom_cost: int = int(fx[Fx.VALUE])
				var source_pool_type: int = fx[Fx.POOL]
				var target_stat_key: int = CombatSchema.STAT_BY_POOL.get(source_pool_type, -1)
				if target_stat_key == -1:
					continue

				var pool_name: String = CombatSchema.POOL_LABELS_UK.get(source_pool_type, "")
				var master_header_logged: bool = false
				var opp_side: Array = state[opp_id]
				var opp_role: String = CombatSchema.ROLE_NAMES[opp_id]

				for unit in newly_routed:
					if unit[U.HP] <= 0:
						continue
					if CombatUnitOps.is_unit_ability_destroy_protected(opp_side, unit):
						if has_log:
							on_event.call("ability_triggered", [active_card_id, " %s is immune to card-ability destruction this round!" % unit[U.NAME], "shield_icon"])
						continue

					if not master_header_logged and has_log:
						on_event.call("ability_triggered", [active_card_id, "Passive Threat Snapped: Ambush conditions met! Demanding survival ransoms.", "boom_icon"])
						master_header_logged = true

					if opp_side[target_stat_key] >= ransom_cost and not (target_stat_key == Stat.MORALE and opp_side[S.CANNOT_GAIN_OR_SPEND_MORALE]):
						opp_side[target_stat_key] -= ransom_cost
						if has_log:
							on_event.call("ability_triggered", [active_card_id, " Opponent spends %d %s die ransom! %s unit survives." % [ransom_cost, pool_name, unit[U.NAME]], "rally_icon"])
					else:
						if has_log:
							on_event.call("ability_triggered", [active_card_id, " Ransom unpaid! Instant execution resolved on %s." % unit[U.NAME], "axe_icon"])
						CombatUnitOps.destroy_unit(unit, opp_role, on_event)
						CombatEffectsGeneric.check_on_unit_destroyed_triggers(opp_side, unit, state, on_event)

			# 5. End of Assess Damage Step: Replace Casualties (spawn 1 free CL0 unit if any friendly unit died this round)
			for s_id in range(2):
				var side_rc: Array = state[s_id]
				var rc_fx = side_rc[S.REPLACE_CASUALTIES_FX]
				if rc_fx != null and rc_fx[2]:
					side_rc[S.REPLACE_CASUALTIES_FX] = null
					var rc_card_id: int = int(rc_fx[1])
					if side_rc[S.CANNOT_RALLY_OR_REINFORCE]:
						if has_log:
							on_event.call("ability_triggered", [rc_card_id, " Replace Casualties blocked: Cannot place reinforcement tokens this round.", "x_icon"])
						continue
					var spawn_tier: int = int(rc_fx[0])
					var bp: Dictionary = FactionRegistry.get_unit_by_tier_blueprint(side_rc[S.FACTION_ID], spawn_tier, not state[M.IS_GROUND])
					if not bp.is_empty():
						CombatUnitOps.spawn_unit_from_blueprint(side_rc, bp)
						if has_log:
							on_event.call("ability_triggered", [rc_card_id, " Replace Casualties: Placed 1 free unrouted %s at end of Assess Damage Step!" % bp.get("unit_name", ""), "guard_icon"])
							CombatTelemetry.log_current_army_statuses(state, on_event, "damage_step")


static func _process_delayed_effects_start_of_damage_step(state: Array) -> void:
	var queue: Array = state[M.DELAYED_START]
	if queue.is_empty():
		return

	var execution_queue: Array = queue.duplicate()
	queue.clear()

	for item in execution_queue:
		var fx: Array = item[DelayedItem.FX]
		var effect_type: int = fx[Fx.TYPE]
		if EFFECT_RESOLVERS.has(effect_type):
			EFFECT_RESOLVERS[effect_type].call(
				fx,
				item[DelayedItem.TOKEN_POOLS],
				item[DelayedItem.SIDE],
				item[DelayedItem.SIDE_ID],
				item[DelayedItem.CARD_ID],
				item[DelayedItem.UNITS_VALID],
				item[DelayedItem.ON_EVENT]
			)


static func _process_delayed_effects_end_of_damage_step(state: Array) -> void:
	var queue: Array = state[M.DELAYED_END]
	if queue.is_empty():
		return

	var execution_queue: Array = queue.duplicate()
	queue.clear()

	for item in execution_queue:
		var fx: Array = item[DelayedItem.FX]
		var effect_type: int = fx[Fx.TYPE]
		if EFFECT_RESOLVERS.has(effect_type):
			EFFECT_RESOLVERS[effect_type].call(
				fx,
				item[DelayedItem.TOKEN_POOLS],
				item[DelayedItem.SIDE],
				item[DelayedItem.SIDE_ID],
				item[DelayedItem.CARD_ID],
				item[DelayedItem.UNITS_VALID],
				item[DelayedItem.ON_EVENT]
			)


static func _process_delayed_effects_next_round(state: Array) -> void:
	var queue: Array = state[M.DELAYED_NEXT_ROUND]
	if queue.is_empty():
		return

	var execution_queue: Array = queue.duplicate()
	queue.clear()

	for item in execution_queue:
		var fx: Array = item[DelayedItem.FX]
		var effect_type: int = fx[Fx.TYPE]
		if EFFECT_RESOLVERS.has(effect_type):
			EFFECT_RESOLVERS[effect_type].call(
				fx,
				item[DelayedItem.TOKEN_POOLS],
				item[DelayedItem.SIDE],
				item[DelayedItem.SIDE_ID],
				item[DelayedItem.CARD_ID],
				item[DelayedItem.UNITS_VALID],
				item[DelayedItem.ON_EVENT]
			)


# ==============================================================================
# ABILITY RESOLUTION & META-DISPATCHERS
# ==============================================================================

static func _resolve_instant_ability(active_card_id: int, card_db: Dictionary, token_pools: Array, side_id: int, state: Array, on_event: Callable) -> void:
	if active_card_id == 0 or not card_db.has(active_card_id):
		return

	var has_log: bool = on_event.is_valid()
	var role_label: String = CombatSchema.ROLE_NAMES[side_id] if has_log else ""
	var side: Array = state[side_id]

	# Consume one-shot suppression from Inquisition Blinding Salvo / Faith Guidance on this revealed card
	var block_general: bool = side[S.BLOCK_NEXT_CARD_GENERAL]
	var block_unit: bool = side[S.BLOCK_NEXT_CARD_UNIT]
	side[S.BLOCK_NEXT_CARD_GENERAL] = false
	side[S.BLOCK_NEXT_CARD_UNIT] = false
	if block_general and has_log:
		on_event.call("ability_triggered", [active_card_id, " Blinding Salvo: %s's General abilities on this card are blocked!" % role_label, "x_icon"])
	if block_unit:
		var r_idx: int = state[M.ROUND_INDEX]
		if r_idx >= 0 and r_idx < side[S.UNIT_ABILITIES_UNLOCKED].size():
			side[S.UNIT_ABILITIES_UNLOCKED][r_idx] = false
		if has_log:
			on_event.call("ability_triggered", [active_card_id, " Faith Guidance: %s's Unit abilities on this card are blocked!" % role_label, "x_icon"])

	var card_data: Array = card_db[active_card_id]
	var effects_list: Array = card_data[CardField.EFFECTS]
	if effects_list.is_empty():
		return

	var has_valid_units: bool = not block_unit
	var resolve_unit_first: bool = false
	var unit_req_types: Array = []
	if has_valid_units:
		for fx in effects_list:
			if fx[Fx.ABILITY_BLOCK] == AbilityBlock.UNIT:
				var req_types: Array = fx[Fx.REQ_UNIT_TYPES]
				if not req_types.is_empty():
					unit_req_types = req_types
					if not CombatUnitOps.has_active_unit_type(side, req_types):
						has_valid_units = false
						break
				if fx[Fx.TYPE] == CardData.EffectType.SET_DICE_LIMIT_FOR_COMBAT:
					resolve_unit_first = true

	var general_phase_started: bool = false
	var unit_phase_started: bool = false
	var unit_prereq_rechecked: bool = block_unit
	var prev_skip_unit: bool = side[S.SKIP_UNIT_ABILITY]
	side[S.SKIP_UNIT_ABILITY] = false

	# When a card raises the dice cap in its Unit block (e.g. Praise to the Emperor!),
	# resolve Unit before General so General dice gains benefit from the raised cap
	# (rules allow resolving General and Unit abilities in either order).
	if resolve_unit_first and has_valid_units:
		for fx in effects_list:
			if fx[Fx.ABILITY_BLOCK] != AbilityBlock.UNIT:
				continue
			if not unit_phase_started:
				unit_phase_started = true
				if has_log: on_event.call("ability_block_started", [role_label, "Unit"])
			var effect_type: int = fx[Fx.TYPE]
			if EFFECT_RESOLVERS.has(effect_type):
				EFFECT_RESOLVERS[effect_type].call(fx, token_pools, side, side_id, active_card_id, has_valid_units, on_event)
			elif effect_type != CardData.EffectType.MIRROR_OPPONENT_TOKEN_GAINS:
				print("    -> ⚠️ Engine skipped non-instant or unresolved effect archetype: %d" % effect_type)

		if not block_general:
			for fx in effects_list:
				if fx[Fx.ABILITY_BLOCK] != AbilityBlock.GENERAL:
					continue
				if not general_phase_started:
					general_phase_started = true
					if has_log: on_event.call("ability_block_started", [role_label, "General"])
				var effect_type: int = fx[Fx.TYPE]
				if EFFECT_RESOLVERS.has(effect_type):
					EFFECT_RESOLVERS[effect_type].call(fx, token_pools, side, side_id, active_card_id, has_valid_units, on_event)
				elif effect_type != CardData.EffectType.MIRROR_OPPONENT_TOKEN_GAINS:
					print("    -> ⚠️ Engine skipped non-instant or unresolved effect archetype: %d" % effect_type)
		side[S.SKIP_UNIT_ABILITY] = prev_skip_unit
		return

	for fx in effects_list:
		var is_unit_fx: bool = (fx[Fx.ABILITY_BLOCK] == AbilityBlock.UNIT)
		if not is_unit_fx and block_general:
			continue
		if is_unit_fx:
			if not unit_prereq_rechecked:
				unit_prereq_rechecked = true
				# Re-check in case General spawned a required unit (e.g. Rain of Cruelty / Drop Pod Assault)
				if not has_valid_units and not unit_req_types.is_empty():
					has_valid_units = CombatUnitOps.has_active_unit_type(side, unit_req_types)
				if not has_valid_units and has_log:
					on_event.call("unit_ability_not_resolved", [role_label, active_card_id, unit_req_types])
			if not has_valid_units or side[S.SKIP_UNIT_ABILITY]:
				continue

		var effect_type: int = fx[Fx.TYPE]

		if not is_unit_fx and not general_phase_started:
			general_phase_started = true
			if has_log: on_event.call("ability_block_started", [role_label, "General"])
		elif is_unit_fx and not unit_phase_started:
			unit_phase_started = true
			if has_log: on_event.call("ability_block_started", [role_label, "Unit"])

		if EFFECT_RESOLVERS.has(effect_type):
			EFFECT_RESOLVERS[effect_type].call(fx, token_pools, side, side_id, active_card_id, has_valid_units, on_event)
		else:
			if effect_type != CardData.EffectType.MIRROR_OPPONENT_TOKEN_GAINS:
				print("    -> ⚠️ Engine skipped non-instant or unresolved effect archetype: %d" % effect_type)

	side[S.SKIP_UNIT_ABILITY] = prev_skip_unit


static func _execute_choice_selection(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var options = fx[Fx.VALUE]
	if not options is Array or options.is_empty():
		return

	var opp_side: Array = CombatSchema.get_opponent_side(side, side_id)
	var valid_options: Array = []

	for sub_fx in options:
		if not sub_fx is Array:
			continue
		var effect_type: int = sub_fx[Fx.TYPE]
		var target_type: int = sub_fx[Fx.TARGET]

		match effect_type:
			CardData.EffectType.RALLY:
				if not side[S.CANNOT_RALLY_OR_REINFORCE] and CombatUnitOps.has_any_routed_units(side):
					valid_options.append(sub_fx)
			CardData.EffectType.SPAWN_REINFORCEMENT_TOKEN:
				if not side[S.CANNOT_RALLY_OR_REINFORCE]:
					valid_options.append(sub_fx)
			CardData.EffectType.GAIN_DICE:
				if CombatUnitOps.get_dice_headroom(side) > 0:
					valid_options.append(sub_fx)
			CardData.EffectType.GAIN_SPECIFIC_DICE:
				var gain_pool_chk: int = sub_fx[Fx.POOL] if sub_fx.size() > Fx.POOL else 0
				if CombatUnitOps.get_dice_headroom(side) > 0 and not (gain_pool_chk == CardData.DicePoolType.MORALE and side[S.CANNOT_GAIN_OR_SPEND_MORALE]):
					valid_options.append(sub_fx)
			CardData.EffectType.LOSE_SPECIFIC_DICE:
				var lose_ctx: Array = opp_side if target_type == 1 else side
				var lose_stat: int = CombatSchema.STAT_BY_POOL.get(sub_fx[Fx.POOL], -1)
				if lose_stat != -1 and not lose_ctx.is_empty() and lose_ctx[lose_stat] > 0:
					valid_options.append(sub_fx)
			CardData.EffectType.REROLL:
				var target_ctx: Array = opp_side if target_type == 1 else side
				var pool_to_check: int = sub_fx[Fx.POOL]
				if pool_to_check == 2 and not target_ctx.is_empty() and target_ctx[S.DEFENCE] > 0:
					valid_options.append(sub_fx)
				elif pool_to_check != 2 and not target_ctx.is_empty():
					valid_options.append(sub_fx)
			CardData.EffectType.CONVERT_DICE_TO_SPECIFIC_DICE:
				var target_ctx: Array = opp_side if target_type == 1 else side
				var src_pool: int = sub_fx[Fx.POOL]
				var src_stat: int = CombatSchema.STAT_BY_POOL.get(src_pool, -1)
				if src_stat == -1:
					if not target_ctx.is_empty():
						var gain_pool: int = sub_fx[Fx.GAIN_DICE_TYPE] if sub_fx.size() > Fx.GAIN_DICE_TYPE else -1
						var gain_stat: int = CombatSchema.STAT_BY_POOL.get(gain_pool, -1)
						var convertible: int = target_ctx[S.OFFENCE] + target_ctx[S.DEFENCE] + target_ctx[S.MORALE]
						if gain_stat != -1:
							convertible -= target_ctx[gain_stat]
						if convertible > 0:
							valid_options.append(sub_fx)
				elif not target_ctx.is_empty() and target_ctx[src_stat] > 0:
					valid_options.append(sub_fx)
			_:
				valid_options.append(sub_fx)

	var final_pool: Array = valid_options if not valid_options.is_empty() else options
	var rng: RandomNumberGenerator = CombatSchema.get_rng(side)
	var chosen_sub_fx = final_pool[CombatSchema.rand_index(final_pool.size(), rng)]

	if not chosen_sub_fx is Array or chosen_sub_fx.is_empty():
		return

	var sub_effect_type: int = chosen_sub_fx[Fx.TYPE]
	if sub_effect_type == CardData.EffectType.NONE:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Tactical Choice: %s elected to pass on their optional action." % CombatSchema.ROLE_NAMES[side_id], "brain_icon"])
		return

	if EFFECT_RESOLVERS.has(sub_effect_type):
		EFFECT_RESOLVERS[sub_effect_type].call(chosen_sub_fx, token_pools, side, side_id, card_id, units_valid, on_event)


static func _execute_generic_conditional(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var sub_effects: Array = fx[Fx.VALUE]
	var condition_rule: int = fx[Fx.CONDITION] if fx.size() > Fx.CONDITION else 0
	var else_effects: Array = fx[Fx.ELSE_CHOICES] if fx.size() > Fx.ELSE_CHOICES else []

	var parent_state = side[S.PARENT_STATE]
	if parent_state == null: return

	var opp_side: Array = parent_state[1 - side_id]
	var condition_passed: bool = CombatConditions.evaluate(condition_rule, token_pools, side, opp_side, side_id)

	# Crucible of Malediction: block conditional branches whose cost is spending Morale dice
	if condition_passed and not sub_effects.is_empty():
		var first_fx: Array = sub_effects[0]
		var first_type: int = first_fx[Fx.TYPE]
		var first_pool: int = first_fx[Fx.POOL] if first_fx.size() > Fx.POOL else 0
		if side[S.CANNOT_GAIN_OR_SPEND_MORALE] and first_pool == CardData.DicePoolType.MORALE:
			if (first_type == CardData.EffectType.LOSE_SPECIFIC_DICE and first_fx[Fx.TARGET] == CardData.TargetType.SELF) or first_type == CardData.EffectType.SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS:
				condition_passed = false
		elif opp_side[S.CANNOT_GAIN_OR_SPEND_MORALE] and not else_effects.is_empty() and condition_rule == CardData.ConditionType.OPPONENT_HAS_MORALE_DICE:
			if first_type == CardData.EffectType.LOSE_SPECIFIC_DICE and first_fx[Fx.TARGET] == CardData.TargetType.OPPONENT and first_pool == CardData.DicePoolType.MORALE:
				condition_passed = false

	if condition_passed:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Executing inner abilities.", "inner_ability_icon"])
		for sub_fx in sub_effects:
			var sub_effect_type: int = sub_fx[Fx.TYPE]
			if EFFECT_RESOLVERS.has(sub_effect_type):
				EFFECT_RESOLVERS[sub_effect_type].call(sub_fx, token_pools, side, side_id, card_id, units_valid, on_event)
	else:
		if not else_effects.is_empty():
			if on_event.is_valid():
				on_event.call("ability_triggered", [card_id, " Checking fallback conditions.", "fallback_condition_icon"])
			for else_fx in else_effects:
				var else_effect_type: int = else_fx[Fx.TYPE]
				if EFFECT_RESOLVERS.has(else_effect_type):
					EFFECT_RESOLVERS[else_effect_type].call(else_fx, token_pools, side, side_id, card_id, units_valid, on_event)
		else:
			if on_event.is_valid():
				on_event.call("ability_triggered", [card_id, " Conditions not fulfilled. Ability skipped.", "x_icon"])


static func _execute_play_random_card_and_resolve_abilities(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state = side[S.PARENT_STATE]
	if parent_state == null: return

	var rng: RandomNumberGenerator = parent_state[M.RNG]
	var play_area: Array = side[S.PLAY_AREA]
	var round_index: int = parent_state[M.ROUND_INDEX]
	var card_db: Dictionary = parent_state[M.CARD_DB]
	var has_log: bool = on_event.is_valid()

	# Locate this card's slot in PLAY_AREA so it is discarded back into the combat deck
	var self_slot: int = -1
	if round_index >= 0 and round_index < play_area.size() and play_area[round_index] == card_id:
		self_slot = round_index
	else:
		for i in range(play_area.size() - 1, -1, -1):
			if play_area[i] == card_id:
				self_slot = i
				break

	var hand: Array = side[S.HAND]
	if hand.is_empty():
		if self_slot != -1:
			CombatUnitOps.discard_and_recycle_faceup_card(side, self_slot, rng)
			if self_slot == round_index:
				side[S.UNIT_ABILITIES_UNLOCKED][round_index] = false
		if has_log:
			on_event.call("ability_triggered", [card_id, " Play failed: No cards remaining in hand. Card discarded back into combat deck.", "x_icon"])
		return

	var rand_idx: int = CombatSchema.rand_index(hand.size(), rng)
	var chosen_card_id: int = int(hand.pop_at(rand_idx))

	if self_slot != -1:
		play_area[self_slot] = chosen_card_id
		CombatUnitOps.add_specific_card_to_combat_deck(side, card_id, rng)
		if self_slot == round_index:
			side[S.UNIT_ABILITIES_UNLOCKED][round_index] = CombatUnitOps.check_card_unit_reqs_met(chosen_card_id, card_db, side)
	else:
		CombatUnitOps.add_card_to_play_area(side, chosen_card_id, -1)

	if has_log:
		on_event.call("ability_triggered", [card_id, " Discarded back into combat deck.", "discard_icon"])
		on_event.call("ability_triggered", [chosen_card_id, " Played from hand via ability! Triggering card actions...", "cards_played_icon"])

	_resolve_instant_ability(chosen_card_id, card_db, token_pools, side_id, parent_state, on_event)


static func _execute_the_emperors_spear_unit_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state = side[S.PARENT_STATE]
	if parent_state == null: return

	var has_log: bool = on_event.is_valid()
	var self_role: String = CombatSchema.ROLE_NAMES[side_id] if has_log else ""

	# 1. Retreat all living friendly units that are not Trajann Valoris
	var retreated_names: Array[String] = []
	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and unit[U.TYPE] != CardData.UnitType.TRAJANN_VALORIS:
			if has_log:
				retreated_names.append(unit[U.NAME])
			CombatUnitOps.retreat_unit(unit, self_role, on_event)

	if has_log and not retreated_names.is_empty():
		on_event.call("ability_triggered", [card_id, " Trajann Valoris steps forward! Retreated: [%s]" % ", ".join(retreated_names), "retreat_icon"])

	# 2. Play any combat card from hand that is not The Emperor's Spear (13014) and resolve its abilities
	var hand: Array = side[S.HAND]
	var eligible_indices: Array[int] = []
	for i in range(hand.size()):
		if hand[i] != card_id:
			eligible_indices.append(i)

	if eligible_indices.is_empty():
		if has_log:
			on_event.call("ability_triggered", [card_id, " No other combat cards in hand to play.", "skip_icon"])
		return

	var pick_idx: int = eligible_indices[CombatSchema.rand_index(eligible_indices.size(), parent_state[M.RNG])]
	var chosen_card_id: int = hand.pop_at(pick_idx)
	CombatUnitOps.add_card_to_play_area(side, chosen_card_id, -1)

	if has_log:
		on_event.call("ability_triggered", [chosen_card_id, " Played from hand via The Emperor's Spear! Triggering card actions...", "cards_played_icon"])

	var card_db: Dictionary = parent_state[M.CARD_DB]
	_resolve_instant_ability(chosen_card_id, card_db, token_pools, side_id, parent_state, on_event)


static func _execute_change_of_plans_defend_play_card(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var parent_state = side[S.PARENT_STATE]
	if parent_state == null: return

	var has_log: bool = on_event.is_valid()

	# If at full dice and Unit ability is available, resolve Unit ability instead of playing another card
	if units_valid and CombatUnitOps.has_reached_max_dice(side):
		if has_log:
			on_event.call("ability_triggered", [card_id, " Change of Plans: At full dice cap — keeping Unit ability instead of playing another card.", "brain_icon"])
		return

	var hand: Array = side[S.HAND]
	if hand.is_empty():
		if has_log:
			on_event.call("ability_triggered", [card_id, " Change of Plans: No cards remaining in hand to play.", "skip_icon"])
		return

	# Play any card from hand (including another Change of Plans), resolve its abilities normally,
	# and suppress THIS Change of Plans's Unit ability.
	var pick_idx: int = CombatSchema.rand_index(hand.size(), parent_state[M.RNG])
	var chosen_card_id: int = int(hand.pop_at(pick_idx))
	CombatUnitOps.add_card_to_play_area(side, chosen_card_id, -1)
	side[S.SKIP_UNIT_ABILITY] = true

	if has_log:
		on_event.call("ability_triggered", [chosen_card_id, " Change of Plans: Played extra card from hand (skipping Change of Plans Unit ability)!", "cards_played_icon"])

	var card_db: Dictionary = parent_state[M.CARD_DB]
	_resolve_instant_ability(chosen_card_id, card_db, token_pools, side_id, parent_state, on_event)


static func _resolve_card_ability_block(target_card_id: int, target_block: int, card_db: Dictionary, token_pools: Array, side: Array, side_id: int, on_event: Callable) -> bool:
	if target_card_id == 0 or not card_db.has(target_card_id):
		return false

	var card_data: Array = card_db[target_card_id]
	var effects_list: Array = card_data[CardField.EFFECTS]
	var resolved_any: bool = false

	for fx in effects_list:
		if fx[Fx.ABILITY_BLOCK] != target_block:
			continue
		var effect_type: int = fx[Fx.TYPE]
		if EFFECT_RESOLVERS.has(effect_type):
			resolved_any = true
			EFFECT_RESOLVERS[effect_type].call(fx, token_pools, side, side_id, target_card_id, true, on_event)

	return resolved_any


static func _execute_skitarii_rangers_general_ability(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state = side[S.PARENT_STATE]
	if parent_state == null: return

	var round_index: int = parent_state[M.ROUND_INDEX]
	if round_index >= 1:
		var prev_card_id: int = side[S.PLAY_AREA][round_index - 1]
		if prev_card_id != 0 and prev_card_id != card_id:
			var card_db: Dictionary = parent_state[M.CARD_DB]
			if on_event.is_valid() and card_db.has(prev_card_id):
				# Only log copy header if previous card actually has a General effect
				var prev_effects: Array = card_db[prev_card_id][CardField.EFFECTS]
				var has_gen: bool = false
				for pfx in prev_effects:
					if pfx[Fx.ABILITY_BLOCK] == AbilityBlock.GENERAL and EFFECT_RESOLVERS.has(pfx[Fx.TYPE]):
						has_gen = true
						break
				if has_gen:
					on_event.call("ability_triggered", [card_id, " Skitarii Rangers: Copying General abilities from previous round's card (#%d)!" % prev_card_id, "cards_played_icon"])
			if _resolve_card_ability_block(prev_card_id, AbilityBlock.GENERAL, card_db, token_pools, side, side_id, on_event):
				return

	# Fallback (Round 1, previous card discarded / Skitarii Rangers / no General ability): gain 1 die
	CombatEffectsGeneric.add_dice_to_pool(side, side_id, 1, 0, card_id, side, on_event)


static func _execute_siphoned_vigour_copy_unit_or_gain_dice(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state = side[S.PARENT_STATE]
	if parent_state == null: return

	var round_index: int = parent_state[M.ROUND_INDEX]
	if round_index >= 1:
		var prev_card_id: int = side[S.PLAY_AREA][round_index - 1]
		var card_db: Dictionary = parent_state[M.CARD_DB]
		if prev_card_id != 0 and card_db.has(prev_card_id):
			var prev_card_data: Array = card_db[prev_card_id]
			if int(prev_card_data[CardField.TIER]) <= CardData.CardTier.TIER_2:
				if on_event.is_valid():
					var prev_effects: Array = prev_card_data[CardField.EFFECTS]
					var has_unit: bool = false
					for pfx in prev_effects:
						if pfx[Fx.ABILITY_BLOCK] == AbilityBlock.UNIT and EFFECT_RESOLVERS.has(pfx[Fx.TYPE]):
							has_unit = true
							break
					if has_unit:
						on_event.call("ability_triggered", [card_id, " Siphoned Vigour: Copying Unit abilities from previous round's card (#%d), ignoring requisites!" % prev_card_id, "cards_played_icon"])
				if _resolve_card_ability_block(prev_card_id, AbilityBlock.UNIT, card_db, token_pools, side, side_id, on_event):
					return

	# Fallback (Round 1, previous card CL3 / discarded / no Unit ability): gain 1 die
	CombatEffectsGeneric.add_dice_to_pool(side, side_id, 1, 0, card_id, side, on_event)
