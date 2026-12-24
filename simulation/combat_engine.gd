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
	CardData.EffectType.PLAY_RANDOM_CARD_DO_NOT_RESOLVE_ABILITIES: _execute_play_random_card_do_not_resolve_abilities,
	CardData.EffectType.PLAY_TOP_CARD_OF_COMBAT_DECK_DO_NOT_RESOLVE_ABILITIES: CombatEffectsGeneric.execute_play_top_card_of_deck_do_not_resolve_abilities,
	CardData.EffectType.SWAP_WORST_FACEUP_CARD_WITH_HAND_CARD: _execute_swap_worst_faceup_card_with_hand_card,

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
	CardData.EffectType.DISCARD_HAND_CARD_GAIN_ICONS_THIS_ROUND: _execute_discard_hand_card_gain_icons_this_round,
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

const AI_MATERIEL_TRADE_WEIGHT: float = 0.01
const NASH_ITERATIONS: int = 32
const NASH_PROB_FLOOR: float = 0.05
const TIER3_WORLDS_MASS: int = 4
const TIER3_WORLDS_LOGGED: int = 8

enum CardAIMode {
	RANDOM = 0,
	TIER1_CRN = 1,
	TIER2_NASH = 2,
}

enum HandPlayAction {
	REPLACE_AND_RESOLVE = 0,
	APPEND_AND_RESOLVE = 1,
	CHANGE_OF_PLANS_DEFEND = 2,
	APPEND_ICONS_ONLY = 3,
	SWAP_FACEUP_ICONS_ONLY = 4,
	DISCARD_FOR_ICONS = 5,
}


static func run_full_match(state: Array, card_db: Dictionary, on_event: Callable = Callable(), atk_ai_worlds: int = 0, def_ai_worlds: int = 0, ai_scratch_rngs: Array = [], atk_ai_mode: int = CardAIMode.TIER1_CRN, def_ai_mode: int = CardAIMode.TIER1_CRN) -> bool:
	var atk: Array = state[M.ATTACKER]
	var def: Array = state[M.DEFENDER]
	var rng: RandomNumberGenerator = state[M.RNG]
	var has_log: bool = on_event.is_valid()

	var use_atk_ai: bool = (atk_ai_worlds > 0 and atk_ai_mode != CardAIMode.RANDOM)
	var use_def_ai: bool = (def_ai_worlds > 0 and def_ai_mode != CardAIMode.RANDOM)

	var ai_world_rng: RandomNumberGenerator = null
	var ai_rollout_rng: RandomNumberGenerator = null
	if use_atk_ai or use_def_ai:
		if ai_scratch_rngs.size() >= 2:
			ai_world_rng = ai_scratch_rngs[0]
			ai_rollout_rng = ai_scratch_rngs[1]
		else:
			ai_world_rng = RandomNumberGenerator.new()
			ai_rollout_rng = RandomNumberGenerator.new()

	state[M.IS_ROLLOUT] = false
	state[M.ATK_AI_WORLDS] = atk_ai_worlds if use_atk_ai else 0
	state[M.DEF_AI_WORLDS] = def_ai_worlds if use_def_ai else 0
	if use_atk_ai or use_def_ai:
		state[M.AI_SCRATCH_RNGS] = [ai_world_rng, ai_rollout_rng]
	else:
		state[M.AI_SCRATCH_RNGS] = null
	state[M.ACTIVE_RESOLVE_CTX] = null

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
		if not _prepare_round(state, card_db, round_index, token_pools, has_log, on_event):
			break

		# --- PLAY COMBAT CARDS (Simultaneous selection before either hand is modified) ---
		var atk_hand: Array = atk[S.HAND]
		var atk_idx: int = -1
		if not atk_hand.is_empty():
			var forced_atk_id: int = atk[S.FORCED_NEXT_CARD_ID]
			var forced_atk_idx: int = atk_hand.find(forced_atk_id) if forced_atk_id != 0 else -1
			if forced_atk_idx != -1:
				atk_idx = forced_atk_idx
			elif use_atk_ai:
				if atk_ai_mode == CardAIMode.TIER2_NASH:
					atk_idx = _select_card_via_nash(state, card_db, Side.ATTACKER, round_index, atk_ai_worlds, rng, ai_world_rng, ai_rollout_rng, on_event)
				else:
					atk_idx = _select_card_via_rollouts(state, card_db, Side.ATTACKER, round_index, atk_ai_worlds, rng, ai_world_rng, ai_rollout_rng, on_event)
			else:
				atk_idx = CombatSchema.rand_index(atk_hand.size(), rng)

		var def_hand: Array = def[S.HAND]
		var def_idx: int = -1
		if not def_hand.is_empty():
			var forced_def_id: int = def[S.FORCED_NEXT_CARD_ID]
			var forced_def_idx: int = def_hand.find(forced_def_id) if forced_def_id != 0 else -1
			if forced_def_idx != -1:
				def_idx = forced_def_idx
			elif use_def_ai:
				if def_ai_mode == CardAIMode.TIER2_NASH:
					def_idx = _select_card_via_nash(state, card_db, Side.DEFENDER, round_index, def_ai_worlds, rng, ai_world_rng, ai_rollout_rng, on_event)
				else:
					def_idx = _select_card_via_rollouts(state, card_db, Side.DEFENDER, round_index, def_ai_worlds, rng, ai_world_rng, ai_rollout_rng, on_event)
			else:
				def_idx = CombatSchema.rand_index(def_hand.size(), rng)

		atk[S.FORCED_NEXT_CARD_ID] = 0
		def[S.FORCED_NEXT_CARD_ID] = 0
		var atk_card_id: int = int(atk_hand.pop_at(atk_idx)) if atk_idx != -1 else 0
		var def_card_id: int = int(def_hand.pop_at(def_idx)) if def_idx != -1 else 0

		_execute_round_body(state, card_db, round_index, atk_card_id, def_card_id, token_pools, on_event)

	return _finalize_match(state, card_db, has_log, on_event)


static func _prepare_round(state: Array, card_db: Dictionary, round_index: int, token_pools: Array, has_log: bool, on_event: Callable) -> bool:
	var atk: Array = state[M.ATTACKER]
	var def: Array = state[M.DEFENDER]

	state[M.ROUND_INDEX] = round_index
	state[M.EXTRA_DAMAGE_STEPS] = 0
	state[M.ALL_DAMAGE_IMMUNE] = false
	state[M.UNITS_DESTROYED_THIS_ROUND] = 0
	state[M.IGNORE_OFFENCE_DICE] = false

	atk[S.ROUT_DESTRUCTION_FX] = null
	def[S.ROUT_DESTRUCTION_FX] = null
	atk[S.NO_DMG_RETREAT_FX] = null
	def[S.NO_DMG_RETREAT_FX] = null
	atk[S.SNAPSHOTS] = null
	def[S.SNAPSHOTS] = null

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
		return false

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

	return true


static func _execute_round_body(state: Array, card_db: Dictionary, round_index: int, atk_card_id: int, def_card_id: int, token_pools: Array, on_event: Callable) -> void:
	var atk: Array = state[M.ATTACKER]
	var def: Array = state[M.DEFENDER]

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
	var track_pre_tokens: bool = not state[M.IS_ROLLOUT]
	var pre_tokens: Array = []
	if track_pre_tokens:
		pre_tokens = [pre_atk_o, pre_atk_d, 0, 0]
		state[M.ROUND_PRE_TOKENS] = pre_tokens
	_resolve_instant_ability(atk_card_id, card_db, token_pools, Side.ATTACKER, state, on_event)
	CombatEffectsFaction.check_weirdboyz_after_attacker_resolves(state, round_index, token_pools, pre_atk_o, pre_atk_d, on_event)

	# Re-sync active card IDs in case Attacker replaced its own card or swapped Defender's facedown card
	atk_card_id = atk[S.PLAY_AREA][round_index]
	def_card_id = def[S.PLAY_AREA][round_index]

	var pre_def_o: int = token_pools[TokenSlot.DEF_OFF]
	var pre_def_d: int = token_pools[TokenSlot.DEF_DEF]
	if track_pre_tokens:
		pre_tokens[2] = pre_def_o
		pre_tokens[3] = pre_def_d
	_resolve_instant_ability(def_card_id, card_db, token_pools, Side.DEFENDER, state, on_event)
	CombatEffectsFaction.check_weirdboyz_after_defender_resolves(state, round_index, token_pools, pre_def_o, pre_def_d, on_event)

	_finish_round_from_gate2(state, card_db, round_index, token_pools, on_event)


static func _finish_round_from_gate2(state: Array, card_db: Dictionary, round_index: int, token_pools: Array, on_event: Callable) -> void:
	var atk: Array = state[M.ATTACKER]
	var def: Array = state[M.DEFENDER]
	var atk_card_id: int = atk[S.PLAY_AREA][round_index]
	var def_card_id: int = def[S.PLAY_AREA][round_index]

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


static func _finalize_match(state: Array, card_db: Dictionary, has_log: bool, on_event: Callable) -> bool:
	var atk: Array = state[M.ATTACKER]
	var def: Array = state[M.DEFENDER]

	# Break state <-> side cyclic references before returning
	atk[S.PARENT_STATE] = null
	def[S.PARENT_STATE] = null
	state[M.CARD_DB] = null
	state[M.AI_SCRATCH_RNGS] = null
	state[M.ACTIVE_RESOLVE_CTX] = null
	state[M.ROUND_PRE_TOKENS] = null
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


## Silent forward-simulation completion from an already-prepared start_round state.
static func _run_rollout_from_round(state: Array, card_db: Dictionary, start_round: int, forced_atk_idx: int, forced_def_idx: int, token_pools: Array) -> bool:
	var atk: Array = state[M.ATTACKER]
	var def: Array = state[M.DEFENDER]
	var empty_cb := Callable()

	atk[S.FORCED_NEXT_CARD_ID] = 0
	def[S.FORCED_NEXT_CARD_ID] = 0
	var atk_card_id: int = int(atk[S.HAND].pop_at(forced_atk_idx)) if (forced_atk_idx != -1 and forced_atk_idx < atk[S.HAND].size()) else 0
	var def_card_id: int = int(def[S.HAND].pop_at(forced_def_idx)) if (forced_def_idx != -1 and forced_def_idx < def[S.HAND].size()) else 0
	_execute_round_body(state, card_db, start_round, atk_card_id, def_card_id, token_pools, empty_cb)

	return _finish_remaining_rounds_rollout(state, card_db, start_round, token_pools)


## Completes Rounds (completed_round + 1 .. 2) and finalizes a silent rollout match.
static func _finish_remaining_rounds_rollout(state: Array, card_db: Dictionary, completed_round: int, token_pools: Array) -> bool:
	var atk: Array = state[M.ATTACKER]
	var def: Array = state[M.DEFENDER]
	var rng: RandomNumberGenerator = state[M.RNG]
	var empty_cb := Callable()

	for r in range(completed_round + 1, 3):
		if not _prepare_round(state, card_db, r, token_pools, false, empty_cb):
			break

		var a_hand: Array = atk[S.HAND]
		var a_cid: int = 0
		if not a_hand.is_empty():
			var fa_id: int = atk[S.FORCED_NEXT_CARD_ID]
			atk[S.FORCED_NEXT_CARD_ID] = 0
			var fa_idx: int = a_hand.find(fa_id) if fa_id != 0 else -1
			a_cid = int(a_hand.pop_at(fa_idx if fa_idx != -1 else CombatSchema.rand_index(a_hand.size(), rng)))
		else:
			atk[S.FORCED_NEXT_CARD_ID] = 0

		var d_hand: Array = def[S.HAND]
		var d_cid: int = 0
		if not d_hand.is_empty():
			var fd_id: int = def[S.FORCED_NEXT_CARD_ID]
			def[S.FORCED_NEXT_CARD_ID] = 0
			var fd_idx: int = d_hand.find(fd_id) if fd_id != 0 else -1
			d_cid = int(d_hand.pop_at(fd_idx if fd_idx != -1 else CombatSchema.rand_index(d_hand.size(), rng)))
		else:
			def[S.FORCED_NEXT_CARD_ID] = 0

		_execute_round_body(state, card_db, r, a_cid, d_cid, token_pools, empty_cb)

	return _finalize_match(state, card_db, false, empty_cb)


## Resumes a cloned Tier 3 rollout from mid-Gate-1 right after a candidate choice/card executes.
static func _finish_mid_round_rollout(clone: Array, card_db: Dictionary, side_id: int, round_index: int, rollout_token_pools: Array, ctx: Array) -> bool:
	var empty_cb := Callable()
	var clone_side: Array = clone[side_id]

	# 1. Unwind current and enclosing Gate 1 continuation frames (trailing C.when effects + remaining card effects)
	var cur_ctx = ctx
	while cur_ctx != null:
		var sub_frames: Array = cur_ctx[10]
		for sf_i in range(sub_frames.size() - 1, -1, -1):
			var sf: Array = sub_frames[sf_i]
			var sf_list: Array = sf[0]
			var sf_start: int = int(sf[1])
			var sf_cid: int = int(sf[2])
			var sf_uv: bool = bool(sf[3])
			for j in range(sf_start, sf_list.size()):
				var s_fx: Array = sf_list[j]
				var s_type: int = s_fx[Fx.TYPE]
				if EFFECT_RESOLVERS.has(s_type):
					EFFECT_RESOLVERS[s_type].call(s_fx, rollout_token_pools, clone_side, side_id, sf_cid, sf_uv, empty_cb)

		var c_cid: int = int(cur_ctx[1])
		var ordered_fx: Array = cur_ctx[2]
		var next_idx: int = int(cur_ctx[3])
		var has_valid_units: bool = bool(cur_ctx[4])
		var unit_req_types: Array = cur_ctx[5]
		var unit_prereq_rechecked: bool = bool(cur_ctx[6])
		var block_general: bool = bool(cur_ctx[7])
		var resolve_unit_first: bool = bool(cur_ctx[9])

		for j in range(next_idx, ordered_fx.size()):
			var rem_fx: Array = ordered_fx[j]
			var is_unit_fx: bool = (rem_fx[Fx.ABILITY_BLOCK] == AbilityBlock.UNIT)
			if not resolve_unit_first:
				if not is_unit_fx and block_general:
					continue
				if is_unit_fx:
					if not unit_prereq_rechecked:
						unit_prereq_rechecked = true
						if not has_valid_units and not unit_req_types.is_empty():
							has_valid_units = CombatUnitOps.has_active_unit_type(clone_side, unit_req_types)
					if not has_valid_units or clone_side[S.SKIP_UNIT_ABILITY]:
						continue
			var r_type: int = rem_fx[Fx.TYPE]
			if EFFECT_RESOLVERS.has(r_type):
				EFFECT_RESOLVERS[r_type].call(rem_fx, rollout_token_pools, clone_side, side_id, c_cid, has_valid_units, empty_cb)

		cur_ctx = cur_ctx[11]

	# 2. Finish Gate 1 Weirdboyz checks and (if Attacker was resolving) Defender's sampled card
	var pre_tok = clone[M.ROUND_PRE_TOKENS]
	var pre_atk_o: int = int(pre_tok[0]) if pre_tok != null else 0
	var pre_atk_d: int = int(pre_tok[1]) if pre_tok != null else 0
	var pre_def_o: int = int(pre_tok[2]) if pre_tok != null else 0
	var pre_def_d: int = int(pre_tok[3]) if pre_tok != null else 0

	if side_id == Side.ATTACKER:
		CombatEffectsFaction.check_weirdboyz_after_attacker_resolves(clone, round_index, rollout_token_pools, pre_atk_o, pre_atk_d, empty_cb)
		var def_cid: int = int(clone[Side.DEFENDER][S.PLAY_AREA][round_index])
		var p_def_o: int = rollout_token_pools[TokenSlot.DEF_OFF]
		var p_def_d: int = rollout_token_pools[TokenSlot.DEF_DEF]
		_resolve_instant_ability(def_cid, card_db, rollout_token_pools, Side.DEFENDER, clone, empty_cb)
		CombatEffectsFaction.check_weirdboyz_after_defender_resolves(clone, round_index, rollout_token_pools, p_def_o, p_def_d, empty_cb)
	else:
		CombatEffectsFaction.check_weirdboyz_after_defender_resolves(clone, round_index, rollout_token_pools, pre_def_o, pre_def_d, empty_cb)

	# 3. Finish Gate 2 + Remaining Rounds
	_finish_round_from_gate2(clone, card_db, round_index, rollout_token_pools, empty_cb)
	return _finish_remaining_rounds_rollout(clone, card_db, round_index, rollout_token_pools)


## Prepares one CRN determinization for a Tier 3 mid-round rollout with strict hidden-info isolation.
## When Attacker decides (and can_peek_opp_card is false), Defender's facedown PLAY_AREA[round_index]
## is merged back into Defender's unseen pool and resampled so Attacker never peeks.
static func _build_tier3_world(
	state: Array,
	side_id: int,
	round_index: int,
	can_peek_opp_card: bool,
	world_rng: RandomNumberGenerator
) -> Array:
	var opp_id: int = 1 - side_id
	var my_side: Array = state[side_id]
	var opp_side: Array = state[opp_id]

	var sampled_my_deck: Array = my_side[S.DECK].duplicate()
	if sampled_my_deck.size() > 1:
		CombatSchema.shuffle_array(sampled_my_deck, world_rng)

	var opp_hand_size: int = opp_side[S.HAND].size()
	var sampled_opp_hand: Array = []
	var sampled_opp_deck: Array = []
	var sampled_def_play_cid: int = -1 # -1 means keep existing PLAY_AREA[round_index]

	if side_id == Side.ATTACKER and not can_peek_opp_card:
		var def_facedown_cid: int = int(opp_side[S.PLAY_AREA][round_index])
		var pool: Array = []
		if def_facedown_cid != 0:
			pool.append(def_facedown_cid)
		pool.append_array(opp_side[S.HAND])
		pool.append_array(opp_side[S.DECK])
		CombatSchema.shuffle_array(pool, world_rng)

		if def_facedown_cid != 0 and not pool.is_empty():
			sampled_def_play_cid = int(pool.pop_at(0))
		else:
			sampled_def_play_cid = 0

		var actual_h: int = mini(opp_hand_size, pool.size())
		for j in range(actual_h):
			sampled_opp_hand.append(pool[j])
		for j in range(actual_h, pool.size()):
			sampled_opp_deck.append(pool[j])
	else:
		var pool: Array = []
		pool.append_array(opp_side[S.HAND])
		pool.append_array(opp_side[S.DECK])
		if pool.size() > 1:
			CombatSchema.shuffle_array(pool, world_rng)
		var actual_h: int = mini(opp_hand_size, pool.size())
		for j in range(actual_h):
			sampled_opp_hand.append(pool[j])
		for j in range(actual_h, pool.size()):
			sampled_opp_deck.append(pool[j])

	var sim_seed: int = world_rng.randi()
	return [sampled_my_deck, sampled_opp_hand, sampled_opp_deck, sampled_def_play_cid, sim_seed]


static func _describe_sub_fx(sub_fx: Array) -> String:
	if sub_fx.is_empty():
		return "Pass"
	var t: int = int(sub_fx[Fx.TYPE])
	match t:
		CardData.EffectType.NONE:
			return "Pass"
		CardData.EffectType.CONDITIONAL:
			var inner = sub_fx[Fx.VALUE]
			if inner is Array and not inner.is_empty():
				for item in inner:
					if item is Array and int(item[Fx.TYPE]) == CardData.EffectType.ALL_UNITS_GAIN_DAMAGE_IMMUNITY_THIS_ROUND:
						return "Activate (0 Dmg)"
			return "Activate"
		CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS:
			var lbl: String = "DefTok" if int(sub_fx[Fx.POOL]) == CardData.CombatTokenType.DEFENSE else "OffTok"
			return "+%d %s" % [int(sub_fx[Fx.VALUE]), lbl]
		CardData.EffectType.GAIN_SPECIFIC_DICE:
			return "+%d %sDie" % [int(sub_fx[Fx.VALUE]), CombatSchema.POOL_LABELS.get(int(sub_fx[Fx.POOL]), "")]
		CardData.EffectType.GAIN_DICE:
			return "+%d Die" % int(sub_fx[Fx.VALUE])
		CardData.EffectType.RALLY:
			return "Rally %d" % int(sub_fx[Fx.VALUE])
		CardData.EffectType.SPAWN_REINFORCEMENT_TOKEN:
			return "Reinforce"
		CardData.EffectType.CONVERT_DICE_TO_SPECIFIC_DICE:
			return "Conv->%s" % CombatSchema.POOL_LABELS.get(int(sub_fx[Fx.GAIN_DICE_TYPE]), "")
		CardData.EffectType.LOSE_SPECIFIC_DICE:
			return "Strip %s" % CombatSchema.POOL_LABELS.get(int(sub_fx[Fx.POOL]), "")
		CardData.EffectType.REROLL:
			return "Reroll"
		_:
			var k = CardData.EffectType.find_key(t)
			return str(k) if k != null else str(t)


## Runs 1 shared CRN world across the currently active candidate cards.
static func _eval_crn_world(
	state: Array,
	card_db: Dictionary,
	side_id: int,
	opp_id: int,
	round_index: int,
	my_hand: Array,
	my_deck: Array,
	opp_unseen_pool: Array,
	opp_hand_size: int,
	opp_forced_id: int,
	unique_indices: Array[int],
	active_candidates: Array[int],
	world_rng: RandomNumberGenerator,
	rollout_rng: RandomNumberGenerator,
	rollout_token_pools: Array,
	totals: PackedFloat32Array,
	wins: PackedInt32Array,
	eval_counts: PackedInt32Array
) -> void:
	var sampled_opp_pool: Array = opp_unseen_pool.duplicate()
	CombatSchema.shuffle_array(sampled_opp_pool, world_rng)

	var actual_opp_hand_size: int = mini(opp_hand_size, sampled_opp_pool.size())
	var sampled_opp_hand: Array = []
	var sampled_opp_deck: Array = []

	if opp_forced_id != 0 and actual_opp_hand_size > 0:
		var f_pos: int = sampled_opp_pool.find(opp_forced_id)
		if f_pos != -1:
			sampled_opp_hand.append(sampled_opp_pool.pop_at(f_pos))
			for j in range(actual_opp_hand_size - 1):
				sampled_opp_hand.append(sampled_opp_pool[j])
			for j in range(actual_opp_hand_size - 1, sampled_opp_pool.size()):
				sampled_opp_deck.append(sampled_opp_pool[j])
		else:
			for j in range(actual_opp_hand_size):
				sampled_opp_hand.append(sampled_opp_pool[j])
			for j in range(actual_opp_hand_size, sampled_opp_pool.size()):
				sampled_opp_deck.append(sampled_opp_pool[j])
	else:
		for j in range(actual_opp_hand_size):
			sampled_opp_hand.append(sampled_opp_pool[j])
		for j in range(actual_opp_hand_size, sampled_opp_pool.size()):
			sampled_opp_deck.append(sampled_opp_pool[j])

	var sampled_my_deck: Array = my_deck.duplicate()
	if sampled_my_deck.size() > 1:
		CombatSchema.shuffle_array(sampled_my_deck, world_rng)

	var sim_seed: int = world_rng.randi()
	var opp_play_idx: int = 0 if not sampled_opp_hand.is_empty() else -1
	var is_atk: bool = (side_id == Side.ATTACKER)

	for c_idx in active_candidates:
		var my_hand_idx: int = unique_indices[c_idx]
		rollout_rng.seed = sim_seed
		rollout_token_pools[0] = 0
		rollout_token_pools[1] = 0
		rollout_token_pools[2] = 0
		rollout_token_pools[3] = 0

		var clone: Array
		if is_atk:
			clone = CombatSchema.clone_state_round_start(
				state, rollout_rng, rollout_token_pools,
				my_hand.duplicate(), sampled_my_deck.duplicate(),
				sampled_opp_hand.duplicate(), sampled_opp_deck.duplicate()
			)
		else:
			clone = CombatSchema.clone_state_round_start(
				state, rollout_rng, rollout_token_pools,
				sampled_opp_hand.duplicate(), sampled_opp_deck.duplicate(),
				my_hand.duplicate(), sampled_my_deck.duplicate()
			)

		var atk_play_idx: int = my_hand_idx if is_atk else opp_play_idx
		var def_play_idx: int = opp_play_idx if is_atk else my_hand_idx

		var atk_won: bool = _run_rollout_from_round(clone, card_db, round_index, atk_play_idx, def_play_idx, rollout_token_pools)
		var won: bool = atk_won if is_atk else (not atk_won)
		var my_mat_lost: int = CombatUnitOps.calculate_destroyed_materiel(clone[side_id])
		var opp_mat_lost: int = CombatUnitOps.calculate_destroyed_materiel(clone[opp_id])
		if won:
			wins[c_idx] += 1
		eval_counts[c_idx] += 1
		totals[c_idx] += (1.0 if won else 0.0) + AI_MATERIEL_TRADE_WEIGHT * float(opp_mat_lost - my_mat_lost)


## Tier 1 Determinized CRN Rollout card selector (round-weighted + adaptive 2-stage pruning).
## Uses reusable thread-local RNGs (zero ObjectDB mutex contention) and samples opponent hands
## purely from public unseen cards (opp hand + opp deck merged).
static func _select_card_via_rollouts(state: Array, card_db: Dictionary, side_id: int, round_index: int, worlds: int, parent_rng: RandomNumberGenerator, world_rng: RandomNumberGenerator, rollout_rng: RandomNumberGenerator, on_event: Callable) -> int:
	var my_side: Array = state[side_id]
	var my_hand: Array = my_side[S.HAND]
	var hand_size: int = my_hand.size()
	if hand_size <= 1:
		return 0

	# Deduplicate identical cards in hand so duplicate starter copies are only simulated once
	var unique_indices: Array[int] = []
	var seen_ids: Dictionary = {}
	for i in range(hand_size):
		var cid: int = int(my_hand[i])
		if not seen_ids.has(cid):
			seen_ids[cid] = true
			unique_indices.append(i)

	var candidate_count: int = unique_indices.size()
	if candidate_count <= 1:
		return unique_indices[0]

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var opp_hand_size: int = opp_side[S.HAND].size()
	var opp_forced_id: int = opp_side[S.FORCED_NEXT_CARD_ID]

	# Merge opponent's unseen cards (current hand + remaining deck) — zero hidden-hand peeking
	var opp_unseen_pool: Array = []
	opp_unseen_pool.append_array(opp_side[S.HAND])
	opp_unseen_pool.append_array(opp_side[S.DECK])
	var my_deck: Array = my_side[S.DECK]

	# Round-weighted budget: fewer worlds on expensive 3-round R1, full budget on deterministic 1-round R3
	var worlds_for_round: int = worlds
	var min_round_worlds: int = mini(worlds, 4)
	if round_index == 0:
		worlds_for_round = maxi(min_round_worlds, worlds >> 1)
	elif round_index == 1:
		worlds_for_round = maxi(min_round_worlds, (worlds * 3) >> 2)

	world_rng.seed = CombatSchema.rand_seed(parent_rng)

	var totals := PackedFloat32Array()
	totals.resize(candidate_count)
	totals.fill(0.0)
	var wins := PackedInt32Array()
	wins.resize(candidate_count)
	wins.fill(0)
	var eval_counts := PackedInt32Array()
	eval_counts.resize(candidate_count)
	eval_counts.fill(0)

	var active_candidates: Array[int] = []
	for c_idx in range(candidate_count):
		active_candidates.append(c_idx)

	var rollout_token_pools: Array = [0, 0, 0, 0]

	# Stage 1: Probe all unique cards for 2 CRN worlds
	var probe_worlds: int = mini(2, worlds_for_round)
	for _w in range(probe_worlds):
		_eval_crn_world(
			state, card_db, side_id, opp_id, round_index,
			my_hand, my_deck, opp_unseen_pool, opp_hand_size, opp_forced_id,
			unique_indices, active_candidates, world_rng, rollout_rng, rollout_token_pools,
			totals, wins, eval_counts
		)
	var worlds_done: int = probe_worlds

	# Stage 2: Early-stop on clear winner / unanimous blowout, or prune to top 2 finalists for remaining worlds
	if worlds_done < worlds_for_round:
		var best_w: int = -1
		var second_w: int = -1
		var min_w: int = 9999
		for c_idx in active_candidates:
			var cw: int = wins[c_idx]
			if cw > best_w:
				second_w = best_w
				best_w = cw
			elif cw > second_w:
				second_w = cw
			if cw < min_w:
				min_w = cw

		var stop_early: bool = false
		if best_w >= second_w + 2:
			# Single card already dominates every other candidate by >= 2 shared CRN worlds
			var dominant: Array[int] = []
			for c_idx in active_candidates:
				if wins[c_idx] == best_w:
					dominant.append(c_idx)
			active_candidates = dominant
			stop_early = true
		elif min_w == worlds_done or best_w == 0:
			# Potential blowout (every card won 2/2 or lost 0/2): run 1 confirmation world before stopping
			_eval_crn_world(
				state, card_db, side_id, opp_id, round_index,
				my_hand, my_deck, opp_unseen_pool, opp_hand_size, opp_forced_id,
				unique_indices, active_candidates, world_rng, rollout_rng, rollout_token_pools,
				totals, wins, eval_counts
			)
			worlds_done += 1
			best_w = -1
			second_w = -1
			min_w = 9999
			for c_idx in active_candidates:
				var cw: int = wins[c_idx]
				if cw > best_w:
					second_w = best_w
					best_w = cw
				elif cw > second_w:
					second_w = cw
				if cw < min_w:
					min_w = cw
			if min_w == worlds_done or best_w == 0:
				stop_early = true
			elif best_w >= second_w + 2:
				var dominant2: Array[int] = []
				for c_idx in active_candidates:
					if wins[c_idx] == best_w:
						dominant2.append(c_idx)
				active_candidates = dominant2
				stop_early = true

		if not stop_early and worlds_done < worlds_for_round:
			# Prune to at most top 2 contenders within 1 win of the leader
			var finalists: Array[int] = []
			for c_idx in active_candidates:
				if wins[c_idx] >= best_w - 1:
					finalists.append(c_idx)
			if finalists.size() > 2:
				finalists.sort_custom(func(a: int, b: int) -> bool: return totals[a] > totals[b])
				var top2: Array[int] = []
				top2.append(finalists[0])
				top2.append(finalists[1])
				finalists = top2
			active_candidates = finalists

			var remaining: int = worlds_for_round - worlds_done
			for _w in range(remaining):
				_eval_crn_world(
					state, card_db, side_id, opp_id, round_index,
					my_hand, my_deck, opp_unseen_pool, opp_hand_size, opp_forced_id,
					unique_indices, active_candidates, world_rng, rollout_rng, rollout_token_pools,
					totals, wins, eval_counts
				)

	var best_score: float = -999999.0
	var tied_best: Array[int] = []
	for c_idx in active_candidates:
		var s_val: float = totals[c_idx]
		if s_val > best_score + 0.0001:
			best_score = s_val
			tied_best.clear()
			tied_best.append(c_idx)
		elif abs(s_val - best_score) <= 0.0001:
			tied_best.append(c_idx)

	var chosen_c_idx: int = tied_best[0] if tied_best.size() == 1 else tied_best[CombatSchema.rand_index(tied_best.size(), world_rng)]
	var chosen_hand_idx: int = unique_indices[chosen_c_idx]

	if on_event.is_valid():
		var raw_db: Dictionary = CardRegistry.get_database()
		var ranked: Array[Array] = []
		for c_idx in range(candidate_count):
			var cid: int = int(my_hand[unique_indices[c_idx]])
			var cname: String = str(raw_db[cid].card_name) if raw_db.has(cid) else str(cid)
			var cnt: int = eval_counts[c_idx]
			var avg_s: float = totals[c_idx] / float(maxi(1, cnt))
			ranked.append([avg_s, cnt, cname])
		ranked.sort_custom(func(a: Array, b: Array) -> bool:
			if a[1] != b[1]:
				return a[1] > b[1]
			return a[0] > b[0]
		)
		var parts: PackedStringArray = PackedStringArray()
		for entry in ranked:
			parts.append("%s (%.2f/%dw)" % [entry[2], entry[0], entry[1]])
		var chosen_cid: int = int(my_hand[chosen_hand_idx])
		on_event.call("ability_triggered", [chosen_cid, " [AI %s] %s" % [CombatSchema.ROLE_NAMES[side_id], " vs ".join(parts)], "zap_icon"])

	return chosen_hand_idx


## Tier 2 Simultaneous-Move Bayesian Nash (CFR+ Regret Matching) card selector.
## Samples opponent hands purely from public unseen cards (opp hand + opp deck merged),
## evaluates the full K x M_w simultaneous payoff matrix per CRN world, and solves for a single
## imperfect-information mixed strategy pi against world-specific opponent best responses sigma^(w).
static func _select_card_via_nash(state: Array, card_db: Dictionary, side_id: int, round_index: int, worlds: int, parent_rng: RandomNumberGenerator, world_rng: RandomNumberGenerator, rollout_rng: RandomNumberGenerator, on_event: Callable) -> int:
	var my_side: Array = state[side_id]
	var my_hand: Array = my_side[S.HAND]
	var hand_size: int = my_hand.size()
	if hand_size <= 1:
		return 0

	var unique_indices: Array[int] = []
	for i in range(hand_size):
		var cid: int = int(my_hand[i])
		var dup: bool = false
		for prev_idx in unique_indices:
			if int(my_hand[prev_idx]) == cid:
				dup = true
				break
		if not dup:
			unique_indices.append(i)

	var k_count: int = unique_indices.size()
	if k_count <= 1:
		return unique_indices[0]

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var opp_hand_size: int = opp_side[S.HAND].size()
	var opp_forced_id: int = opp_side[S.FORCED_NEXT_CARD_ID]

	# Merge opponent's public unseen pool (current hand + remaining deck) — zero hidden-hand peeking
	var opp_unseen_pool: Array = []
	opp_unseen_pool.append_array(opp_side[S.HAND])
	opp_unseen_pool.append_array(opp_side[S.DECK])
	var my_deck: Array = my_side[S.DECK]

	# Round-weighted matrix worlds: R1 (2/4w), R2 (3/5w), R3 (5/8w) for worlds=5 / worlds=8
	var worlds_for_round: int = maxi(1, worlds)
	if round_index == 0:
		worlds_for_round = maxi(2, mini(worlds, roundi(float(worlds) * 0.45)))
	elif round_index == 1:
		worlds_for_round = maxi(2, mini(worlds, roundi(float(worlds) * 0.65)))

	world_rng.seed = CombatSchema.rand_seed(parent_rng)

	var active_rows: Array[int] = []
	for i in range(k_count):
		active_rows.append(i)

	var world_payoffs: Array[PackedFloat32Array] = []
	var world_m_counts: PackedInt32Array = PackedInt32Array()
	var rollout_token_pools: Array = [0, 0, 0, 0]
	var is_atk: bool = (side_id == Side.ATTACKER)

	var all_worlds_all_won: bool = true
	var all_worlds_all_lost: bool = true
	var cached_nash: Array = []

	for w in range(worlds_for_round):
		var sampled_opp_pool: Array = opp_unseen_pool.duplicate()
		CombatSchema.shuffle_array(sampled_opp_pool, world_rng)

		var actual_opp_hand_size: int = mini(opp_hand_size, sampled_opp_pool.size())
		var sampled_opp_hand: Array = []
		var sampled_opp_deck: Array = []
		var opp_forced_present: bool = false

		if opp_forced_id != 0 and actual_opp_hand_size > 0:
			var f_pos: int = sampled_opp_pool.find(opp_forced_id)
			if f_pos != -1:
				opp_forced_present = true
				sampled_opp_hand.append(sampled_opp_pool.pop_at(f_pos))
				for j in range(actual_opp_hand_size - 1):
					sampled_opp_hand.append(sampled_opp_pool[j])
				for j in range(actual_opp_hand_size - 1, sampled_opp_pool.size()):
					sampled_opp_deck.append(sampled_opp_pool[j])
			else:
				for j in range(actual_opp_hand_size):
					sampled_opp_hand.append(sampled_opp_pool[j])
				for j in range(actual_opp_hand_size, sampled_opp_pool.size()):
					sampled_opp_deck.append(sampled_opp_pool[j])
		else:
			for j in range(actual_opp_hand_size):
				sampled_opp_hand.append(sampled_opp_pool[j])
			for j in range(actual_opp_hand_size, sampled_opp_pool.size()):
				sampled_opp_deck.append(sampled_opp_pool[j])

		# Deduplicate opponent's strategic options in this sampled hand (small-array scan avoids Dict alloc)
		var opp_unique_indices: Array[int] = []
		if sampled_opp_hand.is_empty():
			opp_unique_indices.append(-1)
		elif opp_forced_present:
			opp_unique_indices.append(0)
		else:
			for j in range(sampled_opp_hand.size()):
				var ocid: int = int(sampled_opp_hand[j])
				var odup: bool = false
				for prev_j in opp_unique_indices:
					if int(sampled_opp_hand[prev_j]) == ocid:
						odup = true
						break
				if not odup:
					opp_unique_indices.append(j)

		var m_w: int = opp_unique_indices.size()
		var sampled_my_deck: Array = my_deck.duplicate()
		if sampled_my_deck.size() > 1:
			CombatSchema.shuffle_array(sampled_my_deck, world_rng)

		var sim_seed: int = world_rng.randi()
		var pay := PackedFloat32Array()
		pay.resize(k_count * m_w)

		var a_count: int = active_rows.size()
		var row_wins := PackedInt32Array()
		if w == 0 and worlds_for_round >= 2 and a_count >= 3 and m_w >= 3:
			row_wins.resize(a_count)
			row_wins.fill(0)

		for a_i in range(a_count):
			var orig_i: int = active_rows[a_i]
			var my_hand_idx: int = unique_indices[orig_i]
			var row_offset: int = orig_i * m_w
			for j in range(m_w):
				var opp_play_idx: int = opp_unique_indices[j]
				rollout_rng.seed = sim_seed
				rollout_token_pools[0] = 0
				rollout_token_pools[1] = 0
				rollout_token_pools[2] = 0
				rollout_token_pools[3] = 0

				var clone: Array
				if is_atk:
					clone = CombatSchema.clone_state_round_start(
						state, rollout_rng, rollout_token_pools,
						my_hand.duplicate(), sampled_my_deck.duplicate(),
						sampled_opp_hand.duplicate(), sampled_opp_deck.duplicate()
					)
				else:
					clone = CombatSchema.clone_state_round_start(
						state, rollout_rng, rollout_token_pools,
						sampled_opp_hand.duplicate(), sampled_opp_deck.duplicate(),
						my_hand.duplicate(), sampled_my_deck.duplicate()
					)

				var atk_play_idx: int = my_hand_idx if is_atk else opp_play_idx
				var def_play_idx: int = opp_play_idx if is_atk else my_hand_idx

				var atk_won: bool = _run_rollout_from_round(clone, card_db, round_index, atk_play_idx, def_play_idx, rollout_token_pools)
				var won: bool = atk_won if is_atk else (not atk_won)
				if won:
					all_worlds_all_lost = false
					if not row_wins.is_empty():
						row_wins[a_i] += 1
				else:
					all_worlds_all_won = false
				var my_mat_lost: int = CombatUnitOps.calculate_destroyed_materiel(clone[side_id])
				var opp_mat_lost: int = CombatUnitOps.calculate_destroyed_materiel(clone[opp_id])
				pay[row_offset + j] = (1.0 if won else 0.0) + AI_MATERIEL_TRADE_WEIGHT * float(opp_mat_lost - my_mat_lost)

		world_payoffs.append(pay)
		world_m_counts.append(m_w)

		# Lossless Blowout Early-Stop: if every cell in World 0 (>= 4 matchups) won 100% or lost 0%
		if (all_worlds_all_won or all_worlds_all_lost) and (w >= 1 or a_count * m_w >= 4):
			break

		# Progressive Pruning after World 0: drop strictly 0%-win dead cards when another card wins >= 60%
		if w == 0 and worlds_for_round >= 2 and not row_wins.is_empty():
			var max_rw: int = 0
			for a_i in range(a_count):
				if row_wins[a_i] > max_rw:
					max_rw = row_wins[a_i]
			if max_rw >= ceili(float(m_w) * 0.6):
				var kept: Array[int] = []
				for a_i in range(a_count):
					if row_wins[a_i] > 0:
						kept.append(active_rows[a_i])
				if kept.size() >= 2 and kept.size() < a_count:
					active_rows = kept

		# Progressive CFR+ Check after World 1 (2 full matrix worlds) on multi-world rounds (R2/R3)
		elif w == 1 and worlds_for_round >= 3:
			var mid_nash: Array = _solve_bayesian_cfr_plus(active_rows, world_payoffs, world_m_counts)
			var mid_probs: PackedFloat32Array = mid_nash[0]
			var mid_evs: PackedFloat32Array = mid_nash[1]
			var mid_val: float = float(mid_nash[2])
			var mid_a: int = active_rows.size()

			var top_p: float = -1.0
			var best_ev: float = -999999.0
			var second_ev: float = -999999.0
			for a_i in range(mid_a):
				if mid_probs[a_i] > top_p:
					top_p = mid_probs[a_i]
				var ev_i: float = mid_evs[a_i]
				if ev_i > best_ev:
					second_ev = best_ev
					best_ev = ev_i
				elif ev_i > second_ev:
					second_ev = ev_i

			# Clear dominant pure strategy across 2 full opponent hands (>= 25% EV gap) -> stop early!
			if top_p >= 0.98 and (best_ev - second_ev) >= 0.25:
				cached_nash = mid_nash
				break

			# Prune strictly dominated cards (< 1% Nash weight and >= 20% EV below Nash value) before Worlds 2..W-1
			if mid_a >= 3:
				var survivors: Array[int] = []
				for a_i in range(mid_a):
					if mid_probs[a_i] >= 0.01 or mid_evs[a_i] >= mid_val - 0.20:
						survivors.append(active_rows[a_i])
				if survivors.size() >= 2 and survivors.size() < mid_a:
					active_rows = survivors

	# --- FINAL BAYESIAN CFR+ SOLVE OVER ACTIVE ROWS ---
	var w_done: int = world_payoffs.size()
	var final_nash: Array = cached_nash if not cached_nash.is_empty() else _solve_bayesian_cfr_plus(active_rows, world_payoffs, world_m_counts)
	var raw_probs: PackedFloat32Array = final_nash[0]
	var my_ev: PackedFloat32Array = final_nash[1]
	var a_final: int = active_rows.size()

	# Prune tiny convergence dust (< 5%) and sample mixed strategy
	var probs := PackedFloat32Array()
	probs.resize(a_final)
	var clean_sum: float = 0.0
	var fallback_best: int = 0
	var fallback_best_p: float = -1.0
	for a_i in range(a_final):
		var p: float = raw_probs[a_i]
		if p > fallback_best_p:
			fallback_best_p = p
			fallback_best = a_i
		if p >= NASH_PROB_FLOOR:
			probs[a_i] = p
			clean_sum += p
		else:
			probs[a_i] = 0.0

	var chosen_a_idx: int = fallback_best
	if clean_sum > 0.000001:
		var inv_clean: float = 1.0 / clean_sum
		for a_i in range(a_final):
			probs[a_i] *= inv_clean
		var roll: float = world_rng.randf()
		var acc: float = 0.0
		for a_i in range(a_final):
			acc += probs[a_i]
			if roll <= acc:
				chosen_a_idx = a_i
				break

	var chosen_hand_idx: int = unique_indices[active_rows[chosen_a_idx]]

	if on_event.is_valid():
		var raw_db: Dictionary = CardRegistry.get_database()
		var ranked: Array[Array] = []
		for a_i in range(a_final):
			var orig_i: int = active_rows[a_i]
			var cid: int = int(my_hand[unique_indices[orig_i]])
			var cname: String = str(raw_db[cid].card_name) if raw_db.has(cid) else str(cid)
			ranked.append([probs[a_i], my_ev[a_i], cname])
		ranked.sort_custom(func(a: Array, b: Array) -> bool:
			if abs(a[0] - b[0]) > 0.001:
				return a[0] > b[0]
			return a[1] > b[1]
		)
		var parts: PackedStringArray = PackedStringArray()
		for entry in ranked:
			parts.append("%s (%d%%, ev=%.2f)" % [entry[2], roundi(entry[0] * 100.0), entry[1]])
		var pruned_count: int = k_count - a_final
		var pruned_tag: String = " | -%d pruned" % pruned_count if pruned_count > 0 else ""
		var chosen_cid: int = int(my_hand[chosen_hand_idx])
		on_event.call("ability_triggered", [chosen_cid, " [Nash %s | %dw%s] %s" % [CombatSchema.ROLE_NAMES[side_id], w_done, pruned_tag, " vs ".join(parts)], "zap_icon"])

	return chosen_hand_idx


## Solves the sampled Bayesian normal-form game over `active_rows` using 32 iterations of linearly weighted CFR+.
## Returns [probs: PackedFloat32Array, my_ev: PackedFloat32Array, nash_val: float].
static func _solve_bayesian_cfr_plus(active_rows: Array[int], world_payoffs: Array[PackedFloat32Array], world_m_counts: PackedInt32Array) -> Array:
	var a_count: int = active_rows.size()
	var w_done: int = world_payoffs.size()
	var inv_w: float = 1.0 / float(w_done)
	var uniform_my: float = 1.0 / float(a_count)

	var my_regret := PackedFloat32Array()
	my_regret.resize(a_count)
	my_regret.fill(0.0)
	var my_strat := PackedFloat32Array()
	my_strat.resize(a_count)
	var my_strat_sum := PackedFloat32Array()
	my_strat_sum.resize(a_count)
	my_strat_sum.fill(0.0)
	var my_ev := PackedFloat32Array()
	my_ev.resize(a_count)

	var world_offsets := PackedInt32Array()
	world_offsets.resize(w_done)
	var total_opp_actions: int = 0
	var max_m: int = 1
	for w in range(w_done):
		world_offsets[w] = total_opp_actions
		var m_w: int = world_m_counts[w]
		total_opp_actions += m_w
		if m_w > max_m:
			max_m = m_w

	var opp_regrets := PackedFloat32Array()
	opp_regrets.resize(total_opp_actions)
	opp_regrets.fill(0.0)
	var o_str := PackedFloat32Array()
	o_str.resize(max_m)
	var o_ev := PackedFloat32Array()
	o_ev.resize(max_m)

	var my_v: float = 0.0
	for iter in range(NASH_ITERATIONS):
		var my_pos_sum: float = 0.0
		for a_i in range(a_count):
			my_pos_sum += my_regret[a_i]
		if my_pos_sum > 0.000001:
			var inv_pos: float = 1.0 / my_pos_sum
			for a_i in range(a_count):
				my_strat[a_i] = my_regret[a_i] * inv_pos
		else:
			for a_i in range(a_count):
				my_strat[a_i] = uniform_my

		var iter_weight: float = float(iter + 1)
		for a_i in range(a_count):
			my_strat_sum[a_i] += my_strat[a_i] * iter_weight
			my_ev[a_i] = 0.0

		for w in range(w_done):
			var m_w: int = world_m_counts[w]
			var pay: PackedFloat32Array = world_payoffs[w]

			if m_w == 1:
				for a_i in range(a_count):
					my_ev[a_i] += inv_w * pay[active_rows[a_i]]
			else:
				var o_off: int = world_offsets[w]
				var o_pos_sum: float = 0.0
				for j in range(m_w):
					o_pos_sum += opp_regrets[o_off + j]
				if o_pos_sum > 0.000001:
					var inv_opos: float = 1.0 / o_pos_sum
					for j in range(m_w):
						o_str[j] = opp_regrets[o_off + j] * inv_opos
				else:
					var u_opp: float = 1.0 / float(m_w)
					for j in range(m_w):
						o_str[j] = u_opp

				for j in range(m_w):
					o_ev[j] = 0.0

				for a_i in range(a_count):
					var row_offset: int = active_rows[a_i] * m_w
					var row_val: float = 0.0
					var my_p: float = my_strat[a_i]
					for j in range(m_w):
						var cell: float = pay[row_offset + j]
						row_val += o_str[j] * cell
						o_ev[j] -= my_p * cell
					my_ev[a_i] += inv_w * row_val

				var opp_v: float = 0.0
				for j in range(m_w):
					opp_v += o_str[j] * o_ev[j]
				for j in range(m_w):
					var next_r: float = opp_regrets[o_off + j] + (o_ev[j] - opp_v)
					opp_regrets[o_off + j] = next_r if next_r > 0.0 else 0.0

		my_v = 0.0
		for a_i in range(a_count):
			my_v += my_strat[a_i] * my_ev[a_i]
		for a_i in range(a_count):
			var next_mr: float = my_regret[a_i] + (my_ev[a_i] - my_v)
			my_regret[a_i] = next_mr if next_mr > 0.0 else 0.0

	var total_sum: float = 0.0
	for a_i in range(a_count):
		total_sum += my_strat_sum[a_i]

	var probs := PackedFloat32Array()
	probs.resize(a_count)
	for a_i in range(a_count):
		probs[a_i] = (my_strat_sum[a_i] / total_sum) if total_sum > 0.000001 else uniform_my

	return [probs, my_ev, my_v]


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
	var newly_routed_units: Array[Array] = []
	var has_log: bool = on_event.is_valid()
	if total_damage <= 0 and not has_log:
		return newly_routed_units

	var units: Array = side[S.UNITS]
	var side_name: String = side[S.NAME]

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

	var track_ctx: bool = (not state[M.IS_ROLLOUT]) and (state[M.ATK_AI_WORLDS] > 0 or state[M.DEF_AI_WORLDS] > 0)
	var prev_ctx = state[M.ACTIVE_RESOLVE_CTX] if track_ctx else null
	var live_ctx: Array = []

	# When a card raises the dice cap in its Unit block (e.g. Praise to the Emperor!),
	# resolve Unit before General so General dice gains benefit from the raised cap
	# (rules allow resolving General and Unit abilities in either order).
	if resolve_unit_first and has_valid_units:
		var ordered_first: Array = []
		for fx in effects_list:
			if fx[Fx.ABILITY_BLOCK] == AbilityBlock.UNIT:
				ordered_first.append(fx)
		if not block_general:
			for fx in effects_list:
				if fx[Fx.ABILITY_BLOCK] == AbilityBlock.GENERAL:
					ordered_first.append(fx)

		if track_ctx:
			live_ctx = [side_id, active_card_id, ordered_first, 0, has_valid_units, unit_req_types, true, block_general, block_unit, true, [], prev_ctx]
			state[M.ACTIVE_RESOLVE_CTX] = live_ctx

		for i in range(ordered_first.size()):
			var fx: Array = ordered_first[i]
			var is_unit_fx: bool = (fx[Fx.ABILITY_BLOCK] == AbilityBlock.UNIT)
			if is_unit_fx and not unit_phase_started:
				unit_phase_started = true
				if has_log: on_event.call("ability_block_started", [role_label, "Unit"])
			elif not is_unit_fx and not general_phase_started:
				general_phase_started = true
				if has_log: on_event.call("ability_block_started", [role_label, "General"])

			if track_ctx:
				live_ctx[3] = i + 1

			var effect_type: int = fx[Fx.TYPE]
			if EFFECT_RESOLVERS.has(effect_type):
				EFFECT_RESOLVERS[effect_type].call(fx, token_pools, side, side_id, active_card_id, has_valid_units, on_event)
			elif effect_type != CardData.EffectType.MIRROR_OPPONENT_TOKEN_GAINS:
				print("    -> ⚠️ Engine skipped non-instant or unresolved effect archetype: %d" % effect_type)

		if track_ctx:
			state[M.ACTIVE_RESOLVE_CTX] = prev_ctx
		side[S.SKIP_UNIT_ABILITY] = prev_skip_unit
		return

	if track_ctx:
		live_ctx = [side_id, active_card_id, effects_list, 0, has_valid_units, unit_req_types, unit_prereq_rechecked, block_general, block_unit, false, [], prev_ctx]
		state[M.ACTIVE_RESOLVE_CTX] = live_ctx

	for i in range(effects_list.size()):
		var fx: Array = effects_list[i]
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

		if track_ctx:
			live_ctx[3] = i + 1
			live_ctx[4] = has_valid_units
			live_ctx[6] = unit_prereq_rechecked

		if EFFECT_RESOLVERS.has(effect_type):
			EFFECT_RESOLVERS[effect_type].call(fx, token_pools, side, side_id, active_card_id, has_valid_units, on_event)
		else:
			if effect_type != CardData.EffectType.MIRROR_OPPONENT_TOKEN_GAINS:
				print("    -> ⚠️ Engine skipped non-instant or unresolved effect archetype: %d" % effect_type)

	if track_ctx:
		state[M.ACTIVE_RESOLVE_CTX] = prev_ctx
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
	var chosen_sub_fx = null
	var parent_state = side[S.PARENT_STATE]

	if final_pool.size() == 1:
		chosen_sub_fx = final_pool[0]
	elif parent_state != null and not parent_state[M.IS_ROLLOUT]:
		var my_ai_worlds: int = int(parent_state[M.ATK_AI_WORLDS]) if side_id == Side.ATTACKER else int(parent_state[M.DEF_AI_WORLDS])
		var active_ctx = parent_state[M.ACTIVE_RESOLVE_CTX]
		if my_ai_worlds > 0 and active_ctx != null:
			chosen_sub_fx = _select_choice_via_tier3(parent_state, token_pools, side_id, card_id, units_valid, final_pool, active_ctx, on_event)
	elif parent_state != null and parent_state[M.IS_ROLLOUT] and final_pool.size() == 2:
		# Fast non-recursive pre-reveal rollout heuristic for optional damage-immunity (e.g. Spiritseer's Guidance)
		var pass_idx: int = -1
		var dmg_imm_idx: int = -1
		for opt_i in range(2):
			var opt = final_pool[opt_i]
			if not opt is Array or opt.is_empty():
				continue
			var o_type: int = int(opt[Fx.TYPE])
			if o_type == CardData.EffectType.NONE:
				pass_idx = opt_i
			elif o_type == CardData.EffectType.CONDITIONAL:
				var inner = opt[Fx.VALUE]
				if inner is Array:
					for inner_fx in inner:
						if inner_fx is Array and int(inner_fx[Fx.TYPE]) == CardData.EffectType.ALL_UNITS_GAIN_DAMAGE_IMMUNITY_THIS_ROUND:
							dmg_imm_idx = opt_i
							break
		if pass_idx != -1 and dmg_imm_idx != -1:
			var r_idx: int = int(parent_state[M.ROUND_INDEX])
			var c_db: Dictionary = parent_state[M.CARD_DB]
			var my_icons: Array = CombatUnitOps.get_live_card_icons(side, c_db, r_idx)
			var opp_icons: Array = CombatUnitOps.get_live_card_icons(opp_side, c_db, r_idx)
			var my_off: int = side[S.OFFENCE] + my_icons[IconSlot.OFFENCE] + token_pools[side_id * 2]
			var my_def: int = side[S.DEFENCE] + my_icons[IconSlot.DEFENCE] + token_pools[side_id * 2 + 1]
			var opp_off: int = opp_side[S.OFFENCE] + opp_icons[IconSlot.OFFENCE] + token_pools[(1 - side_id) * 2]
			var opp_def: int = opp_side[S.DEFENCE] + opp_icons[IconSlot.DEFENCE] + token_pools[(1 - side_id) * 2 + 1]
			var est_dmg_to_me: int = maxi(0, opp_off - my_def)
			var est_dmg_to_opp: int = maxi(0, my_off - opp_def)
			var should_activate: bool = (est_dmg_to_me > est_dmg_to_opp)
			if not should_activate and r_idx == 2 and est_dmg_to_me > 0:
				var my_mor: int = CombatUnitOps.calculate_current_morale_from_units(side) + side[S.MORALE] + my_icons[IconSlot.MORALE]
				var opp_mor: int = CombatUnitOps.calculate_current_morale_from_units(opp_side) + opp_side[S.MORALE] + opp_icons[IconSlot.MORALE]
				should_activate = (my_mor >= opp_mor + 1)
			chosen_sub_fx = final_pool[dmg_imm_idx] if should_activate else final_pool[pass_idx]

	if chosen_sub_fx == null:
		chosen_sub_fx = final_pool[CombatSchema.rand_index(final_pool.size(), rng)]

	if not chosen_sub_fx is Array or chosen_sub_fx.is_empty():
		return

	var sub_effect_type: int = chosen_sub_fx[Fx.TYPE]
	if sub_effect_type == CardData.EffectType.NONE:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Tactical Choice: %s elected to pass on their optional action." % CombatSchema.ROLE_NAMES[side_id], "brain_icon"])
		return

	if EFFECT_RESOLVERS.has(sub_effect_type):
		EFFECT_RESOLVERS[sub_effect_type].call(chosen_sub_fx, token_pools, side, side_id, card_id, units_valid, on_event)


## Tier 3 CRN selector for C.choice / C.optional options during live Gate 1 resolution.
static func _select_choice_via_tier3(state: Array, token_pools: Array, side_id: int, card_id: int, units_valid: bool, options: Array, ctx: Array, on_event: Callable) -> Array:
	var opt_count: int = options.size()
	var round_index: int = int(state[M.ROUND_INDEX])
	var card_db: Dictionary = state[M.CARD_DB]
	var opp_id: int = 1 - side_id
	var is_atk: bool = (side_id == Side.ATTACKER)

	var scratch = state[M.AI_SCRATCH_RNGS]
	var world_rng: RandomNumberGenerator = scratch[0]
	var rollout_rng: RandomNumberGenerator = scratch[1]
	world_rng.seed = CombatSchema.rand_seed(state[M.RNG])

	var worlds: int = TIER3_WORLDS_LOGGED if on_event.is_valid() else TIER3_WORLDS_MASS
	if not is_atk and round_index == 2:
		var any_stochastic: bool = false
		for opt in options:
			var ot: int = int(opt[Fx.TYPE])
			if ot == CardData.EffectType.REROLL or ot == CardData.EffectType.GAIN_DICE or ot == CardData.EffectType.CONVERT_DICE_TO_RANDOM_DIFFERENT_DICE or ot == CardData.EffectType.PLAY_RANDOM_CARD_AND_RESOLVE_ABILITIES:
				any_stochastic = true
				break
		worlds = 2 if any_stochastic else 1

	var totals := PackedFloat32Array()
	totals.resize(opt_count)
	totals.fill(0.0)
	var opt_wins := PackedInt32Array()
	opt_wins.resize(opt_count)
	opt_wins.fill(0)
	var rollout_token_pools: Array = [0, 0, 0, 0]
	var empty_cb := Callable()
	var worlds_done: int = 0

	for w in range(worlds):
		var world_cfg: Array = _build_tier3_world(state, side_id, round_index, false, world_rng)
		var sampled_my_deck: Array = world_cfg[0]
		var sampled_opp_hand: Array = world_cfg[1]
		var sampled_opp_deck: Array = world_cfg[2]
		var sampled_def_play_cid: int = int(world_cfg[3])
		var sim_seed: int = int(world_cfg[4])

		for opt_i in range(opt_count):
			var cand_fx: Array = options[opt_i]
			rollout_rng.seed = sim_seed
			rollout_token_pools[0] = token_pools[0]
			rollout_token_pools[1] = token_pools[1]
			rollout_token_pools[2] = token_pools[2]
			rollout_token_pools[3] = token_pools[3]

			var clone: Array = CombatSchema.clone_state(state, rollout_rng, rollout_token_pools)
			clone[side_id][S.DECK] = sampled_my_deck.duplicate()
			clone[opp_id][S.HAND] = sampled_opp_hand.duplicate()
			clone[opp_id][S.DECK] = sampled_opp_deck.duplicate()
			if sampled_def_play_cid != -1:
				clone[Side.DEFENDER][S.PLAY_AREA][round_index] = sampled_def_play_cid
				clone[Side.DEFENDER][S.UNIT_ABILITIES_UNLOCKED][round_index] = CombatUnitOps.check_card_unit_reqs_met(sampled_def_play_cid, card_db, clone[Side.DEFENDER]) if sampled_def_play_cid != 0 else false

			var cand_type: int = int(cand_fx[Fx.TYPE])
			if cand_type != CardData.EffectType.NONE and EFFECT_RESOLVERS.has(cand_type):
				EFFECT_RESOLVERS[cand_type].call(cand_fx, rollout_token_pools, clone[side_id], side_id, card_id, units_valid, empty_cb)

			var atk_won: bool = _finish_mid_round_rollout(clone, card_db, side_id, round_index, rollout_token_pools, ctx)
			var won: bool = atk_won if is_atk else (not atk_won)
			if won:
				opt_wins[opt_i] += 1
			var my_mat_lost: int = CombatUnitOps.calculate_destroyed_materiel(clone[side_id])
			var opp_mat_lost: int = CombatUnitOps.calculate_destroyed_materiel(clone[opp_id])
			totals[opt_i] += (1.0 if won else 0.0) + AI_MATERIEL_TRADE_WEIGHT * float(opp_mat_lost - my_mat_lost)

		worlds_done = w + 1
		if w == 1 and worlds >= 3:
			var bw: int = -1
			var sw: int = -1
			var mw: int = 999
			for opt_i in range(opt_count):
				var ow: int = opt_wins[opt_i]
				if ow > bw:
					sw = bw
					bw = ow
				elif ow > sw:
					sw = ow
				if ow < mw:
					mw = ow
			if mw == 2 or bw == 0 or (bw == 2 and sw == 0):
				break

	var best_score: float = -999999.0
	var tied_best: Array[int] = []
	for opt_i in range(opt_count):
		var s_val: float = totals[opt_i]
		if s_val > best_score + 0.0001:
			best_score = s_val
			tied_best.clear()
			tied_best.append(opt_i)
		elif abs(s_val - best_score) <= 0.0001:
			tied_best.append(opt_i)

	var chosen_idx: int = tied_best[0] if tied_best.size() == 1 else tied_best[CombatSchema.rand_index(tied_best.size(), world_rng)]

	if on_event.is_valid():
		var inv_w: float = 1.0 / float(maxi(1, worlds_done))
		var ranked: Array[Array] = []
		for opt_i in range(opt_count):
			ranked.append([totals[opt_i] * inv_w, _describe_sub_fx(options[opt_i])])
		ranked.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
		var parts: PackedStringArray = PackedStringArray()
		for entry in ranked:
			parts.append("%s (%.2f)" % [entry[1], entry[0]])
		on_event.call("ability_triggered", [card_id, " [AI Choice %s | %dw] %s" % [CombatSchema.ROLE_NAMES[side_id], worlds_done, " vs ".join(parts)], "zap_icon"])

	return options[chosen_idx]


## Unified Tier 3 CRN selector for all play/swap/discard-from-hand effects:
## Guided Retribution, Pathfinder Teams (with attack-peek), The Emperor's Spear,
## Change of Plans (defend), Winged Strike, Command of the Autarch, Holofield Emitter,
## Burrowing Organisms, Votann faceup swap, and Inquisition Unquestionable Wisdom.
## Returns chosen hand index (>= 0), -2 if allow_pass won, or -1 if no eligible cards exist.
static func _select_hand_card_via_tier3(
	state: Array,
	token_pools: Array,
	side_id: int,
	card_id: int,
	action_mode: int,
	target_slot: int,
	ctx: Array,
	on_event: Callable,
	allow_pass: bool = false,
	exclude_card_id: int = 0
) -> int:
	var my_side: Array = state[side_id]
	var my_hand: Array = my_side[S.HAND]
	var hand_size: int = my_hand.size()

	var candidates: Array[int] = []
	for i in range(hand_size):
		var cid: int = int(my_hand[i])
		if exclude_card_id != 0 and cid == exclude_card_id:
			continue
		var dup: bool = false
		for prev_idx in candidates:
			if int(my_hand[prev_idx]) == cid:
				dup = true
				break
		if not dup:
			candidates.append(i)

	if allow_pass:
		candidates.append(-2)

	var cand_count: int = candidates.size()
	if cand_count == 0:
		return -1
	if cand_count == 1:
		return candidates[0]

	var round_index: int = int(state[M.ROUND_INDEX])
	var card_db: Dictionary = state[M.CARD_DB]
	var opp_id: int = 1 - side_id
	var is_atk: bool = (side_id == Side.ATTACKER)
	var can_peek_opp: bool = (is_atk and action_mode == HandPlayAction.REPLACE_AND_RESOLVE and card_id == CardBuilder.CardID.TAU_PATHFINDER_TEAMS)

	var scratch = state[M.AI_SCRATCH_RNGS]
	var world_rng: RandomNumberGenerator = scratch[0]
	var rollout_rng: RandomNumberGenerator = scratch[1]
	world_rng.seed = CombatSchema.rand_seed(state[M.RNG])

	var worlds: int = TIER3_WORLDS_LOGGED if on_event.is_valid() else TIER3_WORLDS_MASS
	if not is_atk and round_index == 2:
		if action_mode == HandPlayAction.APPEND_ICONS_ONLY or action_mode == HandPlayAction.SWAP_FACEUP_ICONS_ONLY or action_mode == HandPlayAction.DISCARD_FOR_ICONS:
			worlds = 1
		else:
			worlds = mini(worlds, 2)

	var totals := PackedFloat32Array()
	totals.resize(cand_count)
	totals.fill(0.0)
	var cand_wins := PackedInt32Array()
	cand_wins.resize(cand_count)
	cand_wins.fill(0)
	var rollout_token_pools: Array = [0, 0, 0, 0]
	var empty_cb := Callable()
	var worlds_done: int = 0

	for w in range(worlds):
		var world_cfg: Array = _build_tier3_world(state, side_id, round_index, can_peek_opp, world_rng)
		var sampled_my_deck: Array = world_cfg[0]
		var sampled_opp_hand: Array = world_cfg[1]
		var sampled_opp_deck: Array = world_cfg[2]
		var sampled_def_play_cid: int = int(world_cfg[3])
		var sim_seed: int = int(world_cfg[4])

		for c_i in range(cand_count):
			var h_idx: int = candidates[c_i]
			rollout_rng.seed = sim_seed
			rollout_token_pools[0] = token_pools[0]
			rollout_token_pools[1] = token_pools[1]
			rollout_token_pools[2] = token_pools[2]
			rollout_token_pools[3] = token_pools[3]

			var clone: Array = CombatSchema.clone_state(state, rollout_rng, rollout_token_pools)
			var clone_side: Array = clone[side_id]
			clone_side[S.DECK] = sampled_my_deck.duplicate()
			clone[opp_id][S.HAND] = sampled_opp_hand.duplicate()
			clone[opp_id][S.DECK] = sampled_opp_deck.duplicate()
			if sampled_def_play_cid != -1:
				clone[Side.DEFENDER][S.PLAY_AREA][round_index] = sampled_def_play_cid
				clone[Side.DEFENDER][S.UNIT_ABILITIES_UNLOCKED][round_index] = CombatUnitOps.check_card_unit_reqs_met(sampled_def_play_cid, card_db, clone[Side.DEFENDER]) if sampled_def_play_cid != 0 else false

			if h_idx != -2:
				var cand_cid: int = int(clone_side[S.HAND].pop_at(h_idx))
				match action_mode:
					HandPlayAction.REPLACE_AND_RESOLVE:
						if target_slot != -1:
							clone_side[S.PLAY_AREA][target_slot] = cand_cid
							CombatUnitOps.add_specific_card_to_combat_deck(clone_side, card_id, rollout_rng)
							if target_slot == round_index:
								clone_side[S.UNIT_ABILITIES_UNLOCKED][round_index] = CombatUnitOps.check_card_unit_reqs_met(cand_cid, card_db, clone_side)
						else:
							CombatUnitOps.add_card_to_play_area(clone_side, cand_cid, -1)
						_resolve_instant_ability(cand_cid, card_db, rollout_token_pools, side_id, clone, empty_cb)
					HandPlayAction.APPEND_AND_RESOLVE:
						CombatUnitOps.add_card_to_play_area(clone_side, cand_cid, -1)
						_resolve_instant_ability(cand_cid, card_db, rollout_token_pools, side_id, clone, empty_cb)
					HandPlayAction.CHANGE_OF_PLANS_DEFEND:
						CombatUnitOps.add_card_to_play_area(clone_side, cand_cid, -1)
						clone_side[S.SKIP_UNIT_ABILITY] = true
						_resolve_instant_ability(cand_cid, card_db, rollout_token_pools, side_id, clone, empty_cb)
					HandPlayAction.APPEND_ICONS_ONLY:
						CombatUnitOps.add_card_to_play_area(clone_side, cand_cid, -1)
					HandPlayAction.SWAP_FACEUP_ICONS_ONLY:
						var drawn_cid: int = int(clone_side[S.PLAY_AREA][target_slot])
						clone_side[S.PLAY_AREA][target_slot] = cand_cid
						clone_side[S.HAND].append(drawn_cid)
					HandPlayAction.DISCARD_FOR_ICONS:
						CombatUnitOps.add_specific_card_to_combat_deck(clone_side, cand_cid, rollout_rng)
						var fc = card_db.get(cand_cid)
						if fc != null:
							CombatUnitOps.add_extra_icons(clone_side, int(fc[CardField.OFFENCE]), int(fc[CardField.DEFENCE]), int(fc[CardField.MORALE]))

			var atk_won: bool = _finish_mid_round_rollout(clone, card_db, side_id, round_index, rollout_token_pools, ctx)
			var won: bool = atk_won if is_atk else (not atk_won)
			if won:
				cand_wins[c_i] += 1
			var my_mat_lost: int = CombatUnitOps.calculate_destroyed_materiel(clone[side_id])
			var opp_mat_lost: int = CombatUnitOps.calculate_destroyed_materiel(clone[opp_id])
			totals[c_i] += (1.0 if won else 0.0) + AI_MATERIEL_TRADE_WEIGHT * float(opp_mat_lost - my_mat_lost)

		worlds_done = w + 1
		if w == 1 and worlds >= 3:
			var bw: int = -1
			var sw: int = -1
			var mw: int = 999
			for c_i in range(cand_count):
				var cw: int = cand_wins[c_i]
				if cw > bw:
					sw = bw
					bw = cw
				elif cw > sw:
					sw = cw
				if cw < mw:
					mw = cw
			if mw == 2 or bw == 0 or (bw == 2 and sw == 0):
				break

	var best_score: float = -999999.0
	var tied_best: Array[int] = []
	for c_i in range(cand_count):
		var s_val: float = totals[c_i]
		if s_val > best_score + 0.0001:
			best_score = s_val
			tied_best.clear()
			tied_best.append(c_i)
		elif abs(s_val - best_score) <= 0.0001:
			tied_best.append(c_i)

	var chosen_c_i: int = tied_best[0] if tied_best.size() == 1 else tied_best[CombatSchema.rand_index(tied_best.size(), world_rng)]
	var chosen_h_idx: int = candidates[chosen_c_i]

	if on_event.is_valid():
		var raw_db: Dictionary = CardRegistry.get_database()
		var inv_w: float = 1.0 / float(maxi(1, worlds_done))
		var ranked: Array[Array] = []
		for c_i in range(cand_count):
			var c_h: int = candidates[c_i]
			var cname: String = "Keep Unit Ability"
			if c_h != -2:
				var cid: int = int(my_hand[c_h])
				cname = str(raw_db[cid].card_name) if raw_db.has(cid) else str(cid)
			ranked.append([totals[c_i] * inv_w, cname])
		ranked.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
		var parts: PackedStringArray = PackedStringArray()
		for entry in ranked:
			parts.append("%s (%.2f)" % [entry[1], entry[0]])
		var peek_tag: String = " | Peek" if can_peek_opp else ""
		var action_lbl: String = "AI Discard" if action_mode == HandPlayAction.DISCARD_FOR_ICONS else ("AI Swap" if action_mode == HandPlayAction.SWAP_FACEUP_ICONS_ONLY else "AI Play")
		on_event.call("ability_triggered", [card_id, " [%s %s%s | %dw] %s" % [action_lbl, CombatSchema.ROLE_NAMES[side_id], peek_tag, worlds_done, " vs ".join(parts)], "zap_icon"])

	return chosen_h_idx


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

	var active_ctx = parent_state[M.ACTIVE_RESOLVE_CTX] if (not parent_state[M.IS_ROLLOUT]) else null

	if condition_passed:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Executing inner abilities.", "inner_ability_icon"])
		var sub_frame: Array = []
		if active_ctx != null and sub_effects.size() > 1:
			sub_frame = [sub_effects, 0, card_id, units_valid]
			active_ctx[10].append(sub_frame)
		for s_i in range(sub_effects.size()):
			if not sub_frame.is_empty():
				sub_frame[1] = s_i + 1
			var sub_fx: Array = sub_effects[s_i]
			var sub_effect_type: int = sub_fx[Fx.TYPE]
			if EFFECT_RESOLVERS.has(sub_effect_type):
				EFFECT_RESOLVERS[sub_effect_type].call(sub_fx, token_pools, side, side_id, card_id, units_valid, on_event)
		if not sub_frame.is_empty():
			active_ctx[10].pop_back()
	else:
		if not else_effects.is_empty():
			if on_event.is_valid():
				on_event.call("ability_triggered", [card_id, " Checking fallback conditions.", "fallback_condition_icon"])
			var else_frame: Array = []
			if active_ctx != null and else_effects.size() > 1:
				else_frame = [else_effects, 0, card_id, units_valid]
				active_ctx[10].append(else_frame)
			for e_i in range(else_effects.size()):
				if not else_frame.is_empty():
					else_frame[1] = e_i + 1
				var else_fx: Array = else_effects[e_i]
				var else_effect_type: int = else_fx[Fx.TYPE]
				if EFFECT_RESOLVERS.has(else_effect_type):
					EFFECT_RESOLVERS[else_effect_type].call(else_fx, token_pools, side, side_id, card_id, units_valid, on_event)
			if not else_frame.is_empty():
				active_ctx[10].pop_back()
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

	var pick_idx: int = -1
	if hand.size() == 1:
		pick_idx = 0
	elif not parent_state[M.IS_ROLLOUT]:
		var my_ai_worlds: int = int(parent_state[M.ATK_AI_WORLDS]) if side_id == Side.ATTACKER else int(parent_state[M.DEF_AI_WORLDS])
		var active_ctx = parent_state[M.ACTIVE_RESOLVE_CTX]
		if my_ai_worlds > 0 and active_ctx != null:
			pick_idx = _select_hand_card_via_tier3(parent_state, token_pools, side_id, card_id, HandPlayAction.REPLACE_AND_RESOLVE, self_slot, active_ctx, on_event)

	if pick_idx == -1:
		pick_idx = CombatSchema.rand_index(hand.size(), rng)
	var chosen_card_id: int = int(hand.pop_at(pick_idx))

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

	var pick_idx: int = -1
	if eligible_indices.size() == 1:
		pick_idx = eligible_indices[0]
	elif not parent_state[M.IS_ROLLOUT]:
		var my_ai_worlds: int = int(parent_state[M.ATK_AI_WORLDS]) if side_id == Side.ATTACKER else int(parent_state[M.DEF_AI_WORLDS])
		var active_ctx = parent_state[M.ACTIVE_RESOLVE_CTX]
		if my_ai_worlds > 0 and active_ctx != null:
			pick_idx = _select_hand_card_via_tier3(parent_state, token_pools, side_id, card_id, HandPlayAction.APPEND_AND_RESOLVE, -1, active_ctx, on_event, false, card_id)

	if pick_idx == -1:
		pick_idx = eligible_indices[CombatSchema.rand_index(eligible_indices.size(), parent_state[M.RNG])]
	var chosen_card_id: int = int(hand.pop_at(pick_idx))
	CombatUnitOps.add_card_to_play_area(side, chosen_card_id, -1)

	if has_log:
		on_event.call("ability_triggered", [chosen_card_id, " Played from hand via The Emperor's Spear! Triggering card actions...", "cards_played_icon"])

	var card_db: Dictionary = parent_state[M.CARD_DB]
	_resolve_instant_ability(chosen_card_id, card_db, token_pools, side_id, parent_state, on_event)


static func _execute_change_of_plans_defend_play_card(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var parent_state = side[S.PARENT_STATE]
	if parent_state == null: return

	var has_log: bool = on_event.is_valid()
	var hand: Array = side[S.HAND]

	if hand.is_empty():
		if has_log:
			on_event.call("ability_triggered", [card_id, " Change of Plans: No cards remaining in hand to play.", "skip_icon"])
		return

	var pick_idx: int = -1
	var used_tier3: bool = false
	if not parent_state[M.IS_ROLLOUT]:
		var my_ai_worlds: int = int(parent_state[M.ATK_AI_WORLDS]) if side_id == Side.ATTACKER else int(parent_state[M.DEF_AI_WORLDS])
		var active_ctx = parent_state[M.ACTIVE_RESOLVE_CTX]
		if my_ai_worlds > 0 and active_ctx != null:
			pick_idx = _select_hand_card_via_tier3(parent_state, token_pools, side_id, card_id, HandPlayAction.CHANGE_OF_PLANS_DEFEND, -1, active_ctx, on_event, units_valid)
			used_tier3 = true

	if used_tier3:
		if pick_idx == -2:
			if has_log:
				on_event.call("ability_triggered", [card_id, " Change of Plans: Keeping Unit ability instead of playing another card.", "brain_icon"])
			return
	else:
		# Fast fallback (Random mode & inside rollouts): if at full dice and Unit ability is available, keep Unit ability
		if units_valid and CombatUnitOps.has_reached_max_dice(side):
			if has_log:
				on_event.call("ability_triggered", [card_id, " Change of Plans: At full dice cap — keeping Unit ability instead of playing another card.", "brain_icon"])
			return
		pick_idx = CombatSchema.rand_index(hand.size(), parent_state[M.RNG])

	if pick_idx < 0:
		return

	# Play any card from hand (including another Change of Plans), resolve its abilities normally,
	# and suppress THIS Change of Plans's Unit ability.
	var chosen_card_id: int = int(hand.pop_at(pick_idx))
	CombatUnitOps.add_card_to_play_area(side, chosen_card_id, -1)
	side[S.SKIP_UNIT_ABILITY] = true

	if has_log:
		on_event.call("ability_triggered", [chosen_card_id, " Change of Plans: Played extra card from hand (skipping Change of Plans Unit ability)!", "cards_played_icon"])

	var card_db: Dictionary = parent_state[M.CARD_DB]
	_resolve_instant_ability(chosen_card_id, card_db, token_pools, side_id, parent_state, on_event)


static func _execute_play_random_card_do_not_resolve_abilities(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state = side[S.PARENT_STATE]
	if parent_state == null: return

	var hand: Array = side[S.HAND]
	if hand.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Play failed: No cards remaining in hand.", "x_icon"])
		return

	var pick_idx: int = -1
	if hand.size() == 1:
		pick_idx = 0
	elif not parent_state[M.IS_ROLLOUT]:
		var my_ai_worlds: int = int(parent_state[M.ATK_AI_WORLDS]) if side_id == Side.ATTACKER else int(parent_state[M.DEF_AI_WORLDS])
		var active_ctx = parent_state[M.ACTIVE_RESOLVE_CTX]
		if my_ai_worlds > 0 and active_ctx != null:
			pick_idx = _select_hand_card_via_tier3(parent_state, token_pools, side_id, card_id, HandPlayAction.APPEND_ICONS_ONLY, -1, active_ctx, on_event)

	if pick_idx == -1:
		pick_idx = CombatSchema.rand_index(hand.size(), parent_state[M.RNG])

	var chosen_card_id: int = int(hand.pop_at(pick_idx))
	CombatUnitOps.add_card_to_play_area(side, chosen_card_id, -1)

	if on_event.is_valid():
		on_event.call("ability_triggered", [chosen_card_id, " Played from hand via ability. No abilities resolved for this card.", "cards_played_icon"])


static func _execute_swap_worst_faceup_card_with_hand_card(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state = side[S.PARENT_STATE]
	if parent_state == null: return

	var hand: Array = side[S.HAND]
	if hand.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Swap skipped: No cards remaining in hand.", "skip_icon"])
		return

	var current_round: int = int(parent_state[M.ROUND_INDEX])
	var card_db: Dictionary = parent_state[M.CARD_DB]
	var rng: RandomNumberGenerator = parent_state[M.RNG]

	var slot_idx: int = CombatUnitOps.find_faceup_card_with_least_icons(side, card_db, current_round, rng)
	if slot_idx == -1:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Swap skipped: No previous faceup combat cards available to draw.", "skip_icon"])
		return

	var hand_pick_idx: int = -1
	if hand.size() == 1:
		hand_pick_idx = 0
	elif not parent_state[M.IS_ROLLOUT]:
		var my_ai_worlds: int = int(parent_state[M.ATK_AI_WORLDS]) if side_id == Side.ATTACKER else int(parent_state[M.DEF_AI_WORLDS])
		var active_ctx = parent_state[M.ACTIVE_RESOLVE_CTX]
		if my_ai_worlds > 0 and active_ctx != null:
			hand_pick_idx = _select_hand_card_via_tier3(parent_state, token_pools, side_id, card_id, HandPlayAction.SWAP_FACEUP_ICONS_ONLY, slot_idx, active_ctx, on_event)

	if hand_pick_idx == -1:
		var best_hand_indices: Array[int] = []
		var max_hand_icons: int = -1
		for i in range(hand.size()):
			var cid: int = int(hand[i])
			var card_entry = card_db.get(cid, [0, 0, 0])
			var total_icons: int = int(card_entry[CardField.OFFENCE]) + int(card_entry[CardField.DEFENCE]) + int(card_entry[CardField.MORALE])
			if total_icons > max_hand_icons:
				max_hand_icons = total_icons
				best_hand_indices.clear()
				best_hand_indices.append(i)
			elif total_icons == max_hand_icons:
				best_hand_indices.append(i)
		hand_pick_idx = best_hand_indices[0] if best_hand_indices.size() == 1 else best_hand_indices[CombatSchema.rand_index(best_hand_indices.size(), rng)]

	var played_card_id: int = int(hand.pop_at(hand_pick_idx))
	var play_area: Array = side[S.PLAY_AREA]
	var drawn_card_id: int = int(play_area[slot_idx])
	play_area[slot_idx] = played_card_id
	hand.append(drawn_card_id)

	if on_event.is_valid():
		on_event.call("ability_triggered", [played_card_id, " %s drew a previous faceup card to hand and played this card faceup (icons only)." % CombatSchema.ROLE_NAMES[side_id], "cards_played_icon"])


static func _execute_discard_hand_card_gain_icons_this_round(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state = side[S.PARENT_STATE]
	if parent_state == null: return

	var hand: Array = side[S.HAND]
	if hand.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Discard skipped: No cards remaining in hand.", "skip_icon"])
		return

	var card_db: Dictionary = parent_state[M.CARD_DB]
	var rng: RandomNumberGenerator = parent_state[M.RNG]
	var round_index: int = int(parent_state[M.ROUND_INDEX])
	var pick_idx: int = -1

	if hand.size() == 1:
		pick_idx = 0
	elif not parent_state[M.IS_ROLLOUT]:
		var my_ai_worlds: int = int(parent_state[M.ATK_AI_WORLDS]) if side_id == Side.ATTACKER else int(parent_state[M.DEF_AI_WORLDS])
		var active_ctx = parent_state[M.ACTIVE_RESOLVE_CTX]
		if my_ai_worlds > 0 and active_ctx != null:
			pick_idx = _select_hand_card_via_tier3(parent_state, token_pools, side_id, card_id, HandPlayAction.DISCARD_FOR_ICONS, -1, active_ctx, on_event)

	if pick_idx == -1:
		if round_index == 2:
			var max_icons: int = -1
			var best_indices: Array[int] = []
			for i in range(hand.size()):
				var cid: int = int(hand[i])
				var c_data = card_db.get(cid)
				var total_icons: int = (int(c_data[CardField.OFFENCE]) + int(c_data[CardField.DEFENCE]) + int(c_data[CardField.MORALE])) if c_data != null else 0
				if total_icons > max_icons:
					max_icons = total_icons
					best_indices.clear()
					best_indices.append(i)
				elif total_icons == max_icons:
					best_indices.append(i)
			pick_idx = best_indices[0] if best_indices.size() == 1 else best_indices[CombatSchema.rand_index(best_indices.size(), rng)]
		else:
			pick_idx = CombatSchema.rand_index(hand.size(), rng)

	var discarded_id: int = int(hand.pop_at(pick_idx))
	CombatUnitOps.add_specific_card_to_combat_deck(side, discarded_id, rng)

	var flat_card = card_db.get(discarded_id)
	if flat_card == null:
		return

	var c_off: int = int(flat_card[CardField.OFFENCE])
	var c_def: int = int(flat_card[CardField.DEFENCE])
	var c_mor: int = int(flat_card[CardField.MORALE])
	CombatUnitOps.add_extra_icons(side, c_off, c_def, c_mor)

	if on_event.is_valid():
		on_event.call("ability_triggered", [card_id, " Unquestionable Wisdom: %s discarded card #%d -> gained +%d⚔️/+%d🛡️/+%d🎖️ icons this round!" % [CombatSchema.ROLE_NAMES[side_id], discarded_id, c_off, c_def, c_mor], "discard_harvest_icon"])
		CombatTelemetry.log_current_extra_icons(on_event, parent_state[M.ATTACKER][S.EXTRA_ICONS], parent_state[M.DEFENDER][S.EXTRA_ICONS], "damage_step")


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
