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
const ScratchSlot = CombatSchema.ScratchSlot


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
	CardData.EffectType.DISCARD_OPPONENT_TOP_DECK_CARD_AND_GAIN_ICON_AS_DICE: _execute_discard_opponent_top_deck_card_and_gain_icon_as_dice,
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

	# Base faction audit / generic fixes
	CardData.EffectType.SPAWN_FREE_TIER_0_UNIT: CombatEffectsGeneric.execute_spawn_free_tier_0_unit,
	CardData.EffectType.IMPURE_ZEAL_UNIT_ABILITY: CombatEffectsFaction.execute_impure_zeal_unit_ability,
	CardData.EffectType.GAIN_TOKENS_UNLESS_OPPONENT_DISCARDS_FACEUP: CombatEffectsGeneric.execute_gain_tokens_unless_opponent_discards_faceup,

	# GiF faction audit / generic fixes
	CardData.EffectType.REROLL_SPLIT_TWO_POOLS: CombatEffectsGeneric.execute_reroll_split_two_pools,
	CardData.EffectType.DESTROY_UNROUTED_UNIT_FOR_WARRIOR_BROOD: CombatEffectsFaction.execute_destroy_unrouted_unit_for_warrior_brood,
	CardData.EffectType.WINGED_HORROR_UNIT_ABILITY: CombatEffectsFaction.execute_winged_horror_unit_ability,
	CardData.EffectType.OVERWHELMING_PRESENCE_UNIT_ABILITY: CombatEffectsFaction.execute_overwhelming_presence_unit_ability,
	CardData.EffectType.TRIARCH_PRAETORIANS_UNIT_ABILITY: CombatEffectsFaction.execute_triarch_praetorians_unit_ability,
	CardData.EffectType.SPEND_ANY_DICE_FOR_TOKENS: CombatEffectsGeneric.execute_spend_any_dice_for_tokens,
	CardData.EffectType.KAUYON_END_OF_ROUND_REINFORCE: CombatEffectsFaction.execute_kauyon_end_of_round_reinforce,
	CardData.EffectType.TAU_REGROUP_SPEND_TO_RALLY: CombatEffectsFaction.execute_tau_regroup_spend_to_rally,
	CardData.EffectType.PRIME_RETREAT_ON_DAMAGE_DESTROY: CombatEffectsGeneric.execute_prime_retreat_on_damage_destroy,
	CardData.EffectType.FORCE_OPPONENT_UNIT_DAMAGE_FIRST: _execute_force_opponent_unit_damage_first,

	# SoW faction audit / generic fixes
	CardData.EffectType.STEAL_SPECIFIC_DICE: CombatEffectsGeneric.execute_steal_specific_dice,
	CardData.EffectType.GAIN_OFFENSE_EQUAL_TO_MAX_UNROUTED_TIER: CombatEffectsFaction.execute_gain_offense_equal_to_max_unrouted_tier,
	CardData.EffectType.SPEND_ANY_DIE_TO_RALLY: CombatEffectsGeneric.execute_spend_any_die_to_rally,
	CardData.EffectType.ECSTATIC_CARNAGE_SPEND_FOR_DIE_AND_TOKEN: CombatEffectsFaction.execute_ecstatic_carnage_spend_for_die_and_token,
	CardData.EffectType.SANCTIFIED_CHARGE_STEP: CombatEffectsFaction.execute_sanctified_charge_step,
	CardData.EffectType.ROUT_OR_SPEND_EITHER_CHOICE: CombatEffectsGeneric.execute_rout_or_spend_either_choice,
	CardData.EffectType.GAIN_OFF_AND_DEF_TOKENS: CombatEffectsGeneric.execute_gain_off_and_def_tokens,

	# Dying Light faction audit / generic fixes
	CardData.EffectType.EMBRACE_THE_CHAOS_SELF_RETREAT: CombatEffectsFaction.execute_embrace_the_chaos_self_retreat,
	CardData.EffectType.EMBRACE_THE_CHAOS_OPP_PENALTY: CombatEffectsFaction.execute_embrace_the_chaos_opp_penalty,
	CardData.EffectType.UNDIVIDED_DEVOTION_SPEND_TWO: CombatEffectsGeneric.execute_undivided_devotion_spend_two,
	CardData.EffectType.SPEND_MORALE_TO_REINFORCE_UNLESS_OPP_SPENDS: CombatEffectsGeneric.execute_spend_morale_to_reinforce_unless_opp_spends,
	CardData.EffectType.FIGHT_THROUGH_FIRE_NEXT_ROUND_CONVERT: CombatEffectsFaction.execute_fight_through_fire_next_round_convert,
	CardData.EffectType.SWIFT_APPROACH_ABILITY: CombatEffectsGeneric.execute_swift_approach_ability,
	CardData.EffectType.ANCESTORS_ARE_WATCHING_SPAWN: CombatEffectsGeneric.execute_ancestors_are_watching_spawn,
	CardData.EffectType.PRIME_START_OF_DAMAGE_STEP_DEF_PER_MORALE: CombatEffectsGeneric.execute_prime_start_of_damage_step_def_per_morale,
	CardData.EffectType.PRIME_MATERIEL_REFUND_MINUS_ONE: CombatEffectsGeneric.execute_prime_materiel_refund_minus_one,
	CardData.EffectType.DISCARD_HAND_CARD_FOR_TOKENS: _execute_discard_hand_card_for_tokens,
	CardData.EffectType.REROLL_ALL_TWO_POOLS: CombatEffectsGeneric.execute_reroll_all_two_pools,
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
	EMPERORS_SPEAR_PLAY = 6,
	DISCARD_FOR_TOKENS = 7,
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
	var ai_rollout_scratch: Array = []
	if use_atk_ai or use_def_ai:
		if ai_scratch_rngs.size() >= 2:
			ai_world_rng = ai_scratch_rngs[0]
			ai_rollout_rng = ai_scratch_rngs[1]
		else:
			ai_world_rng = RandomNumberGenerator.new()
			ai_rollout_rng = RandomNumberGenerator.new()
		if ai_scratch_rngs.size() >= 3:
			ai_rollout_scratch = ai_scratch_rngs[2]
		else:
			ai_rollout_scratch = CombatSchema.create_rollout_scratch()

	state[M.IS_ROLLOUT] = false
	state[M.ATK_AI_WORLDS] = atk_ai_worlds if use_atk_ai else 0
	state[M.DEF_AI_WORLDS] = def_ai_worlds if use_def_ai else 0
	if use_atk_ai or use_def_ai:
		if ai_scratch_rngs.size() >= 3:
			state[M.AI_SCRATCH_RNGS] = ai_scratch_rngs
		else:
			state[M.AI_SCRATCH_RNGS] = [ai_world_rng, ai_rollout_rng, ai_rollout_scratch]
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
					atk_idx = _select_card_via_nash(state, card_db, Side.ATTACKER, round_index, atk_ai_worlds, rng, ai_world_rng, ai_rollout_rng, ai_rollout_scratch, on_event)
				else:
					atk_idx = _select_card_via_rollouts(state, card_db, Side.ATTACKER, round_index, atk_ai_worlds, rng, ai_world_rng, ai_rollout_rng, ai_rollout_scratch, on_event)
			else:
				atk_idx = CombatSchema.rand_index(atk_hand.size(), rng)

		var def_hand: Array = def[S.HAND]
		var def_idx: int = -1
		if not def_hand.is_empty():
			var forced_def_id: int = def[S.FORCED_NEXT_CARD_ID]
			var forced_def_idx: int = def_hand.find(forced_def_id) if forced_def_id != 0 else -1
			if forced_def_idx != -1:
				def_idx = forced_def_idx
				# Riddled by Dust revealed Defender's forced card publicly, so Attacker knows it during Gate 1 choices
				atk[S.CAN_PEEK_OPP_FACEDOWN] = true
			elif use_def_ai:
				if def_ai_mode == CardAIMode.TIER2_NASH:
					def_idx = _select_card_via_nash(state, card_db, Side.DEFENDER, round_index, def_ai_worlds, rng, ai_world_rng, ai_rollout_rng, ai_rollout_scratch, on_event)
				else:
					def_idx = _select_card_via_rollouts(state, card_db, Side.DEFENDER, round_index, def_ai_worlds, rng, ai_world_rng, ai_rollout_rng, ai_rollout_scratch, on_event)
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
	atk[S.ROUND_HP_CAP] = 0
	def[S.ROUND_HP_CAP] = 0
	atk[S.RETREAT_DESTROYED_IN_DAMAGE_STEP] = 0
	def[S.RETREAT_DESTROYED_IN_DAMAGE_STEP] = 0
	atk[S.UNITS_RETREATED_THIS_ROUND] = false
	def[S.UNITS_RETREATED_THIS_ROUND] = false
	atk[S.TOOK_DAMAGE_THIS_ROUND] = false
	def[S.TOOK_DAMAGE_THIS_ROUND] = false
	atk[S.FORCED_FIRST_TARGET_UNIT] = null
	def[S.FORCED_FIRST_TARGET_UNIT] = null
	atk[S.FORCED_FIRST_TARGET_LOSE_EXCESS] = false
	def[S.FORCED_FIRST_TARGET_LOSE_EXCESS] = false
	atk[S.CAN_PEEK_OPP_FACEDOWN] = false
	def[S.CAN_PEEK_OPP_FACEDOWN] = false
	atk[S.NO_ROUT_UNIT_BLOCKS_RETREAT] = false
	def[S.NO_ROUT_UNIT_BLOCKS_RETREAT] = false
	atk[S.START_OF_DAMAGE_STEP_DEF_PER_MORALE_CARD] = 0
	def[S.START_OF_DAMAGE_STEP_DEF_PER_MORALE_CARD] = 0
	atk[S.UNITS_DESTROYED_THIS_ROUND] = 0
	def[S.UNITS_DESTROYED_THIS_ROUND] = 0
	atk[S.ROUND_DESTROYED_MATERIEL] = 0
	def[S.ROUND_DESTROYED_MATERIEL] = 0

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

	# Populated by _resolve_instant_ability once each card is actually revealed (prevents facedown / stale Weirdboyz activation)
	atk[S.UNIT_ABILITIES_UNLOCKED][round_index] = false
	def[S.UNIT_ABILITIES_UNLOCKED][round_index] = false

	token_pools[TokenSlot.ATK_OFF] = 0
	token_pools[TokenSlot.ATK_DEF] = 0
	token_pools[TokenSlot.DEF_OFF] = 0
	token_pools[TokenSlot.DEF_DEF] = 0

	# Resolve any effects scheduled from the previous round for the start of this execution round
	_process_delayed_effects_next_round(state)

	# Snapshot round-start Gaunt/Devourer state before Attacker resolves for Termagant Brood (6008)
	if atk_card_id == CardBuilder.CardID.TYRANID_TERMAGANT_BROOD:
		CombatEffectsFaction.take_termagant_brood_round_start_snapshot(state, atk)
	if def_card_id == CardBuilder.CardID.TYRANID_TERMAGANT_BROOD:
		CombatEffectsFaction.take_termagant_brood_round_start_snapshot(state, def)

	# --- GATE 1: CARD PLAY PHASE ---
	_resolve_instant_ability(atk_card_id, card_db, token_pools, Side.ATTACKER, state, on_event)

	# Re-sync active card IDs in case Attacker replaced its own card or swapped Defender's facedown card
	atk_card_id = atk[S.PLAY_AREA][round_index]
	def_card_id = def[S.PLAY_AREA][round_index]

	_resolve_instant_ability(def_card_id, card_db, token_pools, Side.DEFENDER, state, on_event)

	_finish_round_from_gate2(state, card_db, round_index, token_pools, on_event)


static func _finish_round_from_gate2(state: Array, card_db: Dictionary, round_index: int, token_pools: Array, on_event: Callable) -> void:
	var atk: Array = state[M.ATTACKER]
	var def: Array = state[M.DEFENDER]
	var atk_card_id: int = atk[S.PLAY_AREA][round_index]
	var def_card_id: int = def[S.PLAY_AREA][round_index]

	# --- GATE 2: COMBAT DAMAGE LOOP PHASE ---
	var extra_steps: int = state[M.EXTRA_DAMAGE_STEPS]
	for pass_index in range(1 + extra_steps):
		if pass_index > 0:
			if CombatUnitOps.count_living_units(atk) == 0 or CombatUnitOps.count_living_units(def) == 0:
				break
			# Reset surviving units' HP between separate Assess Damage Steps (damage does not accumulate across steps)
			for unit in atk[S.UNITS]:
				if unit[U.HP] > 0:
					unit[U.HP] = unit[U.MAX_HP]
			for unit in def[S.UNITS]:
				if unit[U.HP] > 0:
					unit[U.HP] = unit[U.MAX_HP]
		_assess_damage_step(state, card_db, round_index, pass_index, token_pools, atk_card_id, def_card_id, on_event)

	# End-of-round "took 0 damage this execution round" retaliations (e.g. Necron Monolith Phalanx, AdMech Machine Spirit's Revenge)
	var has_log: bool = on_event.is_valid()
	for s_id in range(2):
		var player_side: Array = state[s_id]
		if not player_side[S.TOOK_DAMAGE_THIS_ROUND]:
			var active_card_id: int = player_side[S.PLAY_AREA][round_index]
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

	# End-of-round/damage-step delayed cleanup runs once AFTER all Assess Damage passes finish
	_process_delayed_effects_end_of_damage_step(state)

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

			# Retain Defense tokens at end of round (5th slot -999 marks retention so Weirdboyz does not mirror)
			var retain_def_card: int = side_dmg[S.RETAIN_DEF_TOKENS_CARD]
			if retain_def_card != 0 and token_pools[s_id * 2 + 1] > 0:
				var delayed_def_keep: Array = [
					CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS,
					CardData.TargetType.SELF,
					token_pools[s_id * 2 + 1],
					CardData.CombatTokenType.DEFENSE,
					-999,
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
					-999,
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
							-999,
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
						if not unit_req_types.is_empty():
							has_valid_units = CombatUnitOps.has_active_unit_type(clone_side, unit_req_types)
					if not has_valid_units or clone_side[S.SKIP_UNIT_ABILITY]:
						continue
			var r_type: int = rem_fx[Fx.TYPE]
			if EFFECT_RESOLVERS.has(r_type):
				EFFECT_RESOLVERS[r_type].call(rem_fx, rollout_token_pools, clone_side, side_id, c_cid, has_valid_units, empty_cb)

		cur_ctx = cur_ctx[11]

	# 2. If Attacker was resolving, now reveal & resolve Defender's sampled card
	if side_id == Side.ATTACKER:
		var def_cid: int = int(clone[Side.DEFENDER][S.PLAY_AREA][round_index])
		_resolve_instant_ability(def_cid, card_db, rollout_token_pools, Side.DEFENDER, clone, empty_cb)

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
			var cv_src: String = CombatSchema.POOL_LABELS.get(int(sub_fx[Fx.POOL]), "Any").left(3)
			var cv_dst: String = CombatSchema.POOL_LABELS.get(int(sub_fx[Fx.GAIN_DICE_TYPE]), "").left(3)
			return "Conv%d %s->%s" % [int(sub_fx[Fx.VALUE]), cv_src, cv_dst]
		CardData.EffectType.LOSE_SPECIFIC_DICE:
			return "Strip %s" % CombatSchema.POOL_LABELS.get(int(sub_fx[Fx.POOL]), "")
		CardData.EffectType.REROLL:
			return "Reroll %s" % CombatSchema.POOL_LABELS.get(int(sub_fx[Fx.POOL]), "Dice")
		CardData.EffectType.REROLL_ALL_SPECIFIC_DICE:
			return "RerollAll %s" % CombatSchema.POOL_LABELS.get(int(sub_fx[Fx.POOL]), "")
		CardData.EffectType.REROLL_ALL_TWO_POOLS:
			return "RerollAll %s+%s" % [CombatSchema.POOL_LABELS.get(int(sub_fx[Fx.POOL]), "").left(3), CombatSchema.POOL_LABELS.get(int(sub_fx[Fx.GAIN_DICE_TYPE]), "").left(3)]
		CardData.EffectType.REROLL_SPLIT_TWO_POOLS:
			var r1: int = int(sub_fx[Fx.VALUE])
			var r2: int = int(sub_fx[Fx.MAX_VALUE]) if sub_fx.size() > Fx.MAX_VALUE else 0
			var l1: String = CombatSchema.POOL_LABELS.get(int(sub_fx[Fx.POOL]), "")
			var l2: String = CombatSchema.POOL_LABELS.get(int(sub_fx[Fx.GAIN_DICE_TYPE]), "")
			if r1 > 0 and r2 > 0:
				return "Reroll %d%s+%d%s" % [r1, l1.left(3), r2, l2.left(3)]
			elif r1 > 0:
				return "Reroll %d%s" % [r1, l1.left(3)]
			return "Reroll %d%s" % [r2, l2.left(3)]
		CardData.EffectType.ARMOURED_SPEARHEAD_GENERAL_ABILITY_GROUND:
			return "Sac %d Guards" % maxi(1, int(sub_fx[Fx.VALUE]))
		CardData.EffectType.ARMOURED_SPEARHEAD_GENERAL_ABILITY_VOID:
			return "Sac Cruiser"
		CardData.EffectType.SPEND_ANY_DICE_FOR_TOKENS:
			return "Spend %d->+%d" % [int(sub_fx[Fx.MAX_SPEND]), int(sub_fx[Fx.MAX_SPEND]) * int(sub_fx[Fx.VALUE])]
		CardData.EffectType.TRIARCH_PRAETORIANS_UNIT_ABILITY:
			return "Triarch->%s" % CombatSchema.POOL_LABELS.get(int(sub_fx[Fx.GAIN_DICE_TYPE]), "")
		CardData.EffectType.TAU_REGROUP_SPEND_TO_RALLY:
			return "Rally All" if int(sub_fx[Fx.VALUE]) > 1 else "Rally 1"
		CardData.EffectType.DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS:
			return "Sac->+%d %s" % [int(sub_fx[Fx.VALUE]), "Def" if int(sub_fx[Fx.GAIN_TOKEN_TYPE]) == CardData.CombatTokenType.DEFENSE else "Off"]
		CardData.EffectType.DESTROY_UNROUTED_UNIT_FOR_WARRIOR_BROOD:
			return "Sac->+2Def/+2DR"
		CardData.EffectType.DESTROY_SPECIFIC_TIER_PRIORITIZE_UNROUTED_FIRST:
			return "Kill CL%d" % int(sub_fx[Fx.SPECIFIC_UNIT_TIER])
		CardData.EffectType.GAIN_TOKEN_PER_DIFFERENT_TIER_UNROUTED_UNITS, CardData.EffectType.GAIN_TOKENS_FOR_UNROUTED_UNITS_IN_EXCESS_TO_OPPONENT:
			var pt: int = int(sub_fx[Fx.POOL])
			return "Split O/D" if pt <= 0 else ("All Def" if pt == CardData.CombatTokenType.DEFENSE else "All Off")
		CardData.EffectType.GAIN_TOKEN_PER_SPECIFIC_DICE:
			var gtd: int = int(sub_fx[Fx.MAX_SPEND]) if sub_fx.size() > Fx.MAX_SPEND else 0
			return "Split O/D" if gtd <= 0 else ("All Def" if gtd == CardData.CombatTokenType.DEFENSE else "All Off")
		CardData.EffectType.GAIN_TOKENS_FOR_SPECIFIC_DICE_IN_EXCESS_TO_OPPONENT:
			var gte: int = int(sub_fx[Fx.GAIN_TOKEN_TYPE]) if sub_fx.size() > Fx.GAIN_TOKEN_TYPE else 0
			return "Split O/D" if gte <= 0 else ("All Def" if gte == CardData.CombatTokenType.DEFENSE else "All Off")
		CardData.EffectType.GAIN_TOKENS_EQUAL_TO_HIGHEST_UNIT_MORALE:
			return "+Mor DefTok" if int(sub_fx[Fx.POOL]) == CardData.CombatTokenType.DEFENSE else "+Mor OffTok"
		CardData.EffectType.SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS:
			var sp_p: String = CombatSchema.POOL_LABELS.get(int(sub_fx[Fx.POOL]), "").left(3)
			var sp_t: String = "Def" if (sub_fx.size() > Fx.GAIN_TOKEN_TYPE and int(sub_fx[Fx.GAIN_TOKEN_TYPE]) == CardData.CombatTokenType.DEFENSE) else "Off"
			var sp_m: int = int(sub_fx[Fx.MAX_SPEND]) if sub_fx.size() > Fx.MAX_SPEND else 1
			return "Spend%d %s->%s" % [sp_m, sp_p, sp_t]
		CardData.EffectType.SPEND_SPECIFIC_DICE_TO_SPAWN_REINFORCEMENT:
			return "Spend %s->Reinf" % CombatSchema.POOL_LABELS.get(int(sub_fx[Fx.POOL]), "").left(3)
		CardData.EffectType.ROUT_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS:
			return "Rout CL%d->+%d" % [int(sub_fx[Fx.SPECIFIC_UNIT_TIER]), int(sub_fx[Fx.VALUE])]
		CardData.EffectType.ROUT_UNIT_TO_RALLY_HIGHER_TIER:
			return "Rout->Rally"
		CardData.EffectType.SPEND_DICE_TO_ROUT_ENEMY_MAX_TIER:
			return "Spend->Rout"
		CardData.EffectType.SPEND_DICE_TO_RETREAT_ENEMY_SPECIFIC_TIER:
			return "Spend->Retreat CL%d" % int(sub_fx[Fx.SPECIFIC_UNIT_TIER])
		CardData.EffectType.SPEND_ANY_DICE_TO_REMOVE_OPPONENT_DICE:
			var sr_v: int = int(sub_fx[Fx.VALUE])
			return "Spend %s->Strip" % ("All" if sr_v <= 0 or sr_v >= 99 else str(sr_v))
		CardData.EffectType.UNDIVIDED_DEVOTION_SPEND_TWO:
			return "Spend 2->+2O/+2D"
		CardData.EffectType.SPEND_MORALE_TO_REINFORCE_UNLESS_OPP_SPENDS:
			return "Spend M->Reinf"
		CardData.EffectType.EMBRACE_THE_CHAOS_SELF_RETREAT:
			return "Retreat->+1 Die"
		CardData.EffectType.SWIFT_APPROACH_ABILITY:
			return "+3 Def (Tax)" if int(sub_fx[Fx.POOL]) == CardData.CombatTokenType.DEFENSE else "+3 Off (Tax)"
		CardData.EffectType.ANCESTORS_ARE_WATCHING_SPAWN:
			return "Move->+3 Def" if int(sub_fx[Fx.POOL]) == CardData.CombatTokenType.DEFENSE else "Move->+3 Off"
		CardData.EffectType.DELAY_UNTIL_END_OF_DAMAGE_STEP:
			var d_in = sub_fx[Fx.VALUE]
			if d_in is Array and not d_in.is_empty() and d_in[0] is Array:
				return "EndRnd: %s" % _describe_sub_fx(d_in[0])
			return "EndRnd"
		CardData.EffectType.GAIN_DICE_PER_SPECIFIC_DICE:
			var gd: int = int(sub_fx[Fx.GAIN_DICE_TYPE])
			return "Split O/D" if gd <= 0 else ("All %s" % CombatSchema.POOL_LABELS.get(gd, ""))
		CardData.EffectType.STEAL_SPECIFIC_DICE:
			return "Steal %s" % CombatSchema.POOL_LABELS.get(int(sub_fx[Fx.POOL]), "")
		CardData.EffectType.GAIN_OFFENSE_EQUAL_TO_MAX_UNROUTED_TIER:
			return "+CL OffTok"
		CardData.EffectType.GAIN_OFF_AND_DEF_TOKENS:
			return "+1 Off/+1 Def"
		CardData.EffectType.SPEND_ANY_DIE_TO_RALLY:
			return "Spend->Rally"
		CardData.EffectType.ECSTATIC_CARNAGE_SPEND_FOR_DIE_AND_TOKEN:
			return "+1%sDie/+1%sTok" % [CombatSchema.POOL_LABELS.get(int(sub_fx[Fx.GAIN_DICE_TYPE]), "").left(3), "Def" if int(sub_fx[Fx.GAIN_TOKEN_TYPE]) == CardData.CombatTokenType.DEFENSE else "Off"]
		CardData.EffectType.SANCTIFIED_CHARGE_STEP:
			var sc_p: int = int(sub_fx[Fx.POOL])
			return "+1 Die" if sc_p <= 0 else ("Reroll %s" % CombatSchema.POOL_LABELS.get(sc_p, ""))
		CardData.EffectType.HOLY_TRINITY_GENERAL_ABILITY:
			return "Reroll Opp Off"
		CardData.EffectType.SPEND_DEF_OR_MORALE_TO_REMOVE_OPP_OFFENCE:
			var dm_p: int = int(sub_fx[Fx.POOL])
			var dm_v: int = int(sub_fx[Fx.VALUE])
			var p_lbl: String = "Def" if dm_p == 2 else ("Mor" if dm_p == 3 else "M+D")
			return "Spend %s %s" % ["All" if dm_v > 1 else "1", p_lbl]
		CardData.EffectType.ARMOURED_IN_FAITH_UNIT_ABILITY:
			return "Rout Opp"
		CardData.EffectType.SPEND_ANY_DICE_TO_DESTROY_SPECIFIC_TIER:
			return "Spend2->Kill CL%d" % int(sub_fx[Fx.SPECIFIC_UNIT_TIER])
		CardData.EffectType.DRAW_COMBAT_CARDS:
			return "Draw %d" % maxi(1, int(sub_fx[Fx.VALUE]))
		CardData.EffectType.PLAY_RANDOM_CARD_DO_NOT_RESOLVE_ABILITIES:
			return "Play Card"
		CardData.EffectType.SKITARII_RANGERS_GENERAL_ABILITY:
			return "Copy Prev Gen"
		CardData.EffectType.SIPHONED_VIGOUR_COPY_UNIT_OR_GAIN_DICE:
			return "Copy Prev Unit"
		CardData.EffectType.SPAWN_UNIT:
			var uk = CardData.UnitType.find_key(int(sub_fx[Fx.POOL]))
			return "Spawn %s" % (str(uk) if uk != null else str(sub_fx[Fx.POOL]))
		_:
			var k = CardData.EffectType.find_key(t)
			return str(k) if k != null else str(t)


## Runs 1 shared CRN world across the currently active candidate cards using zero-alloc scratch state.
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
	rollout_scratch: Array,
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
	var rollout_token_pools: Array = rollout_scratch[ScratchSlot.TOKEN_POOLS]

	for c_idx in active_candidates:
		var my_hand_idx: int = unique_indices[c_idx]
		rollout_rng.seed = sim_seed

		var clone: Array
		if is_atk:
			clone = CombatSchema.copy_state_round_start_into(
				rollout_scratch, state, rollout_rng,
				my_hand, sampled_my_deck,
				sampled_opp_hand, sampled_opp_deck
			)
		else:
			clone = CombatSchema.copy_state_round_start_into(
				rollout_scratch, state, rollout_rng,
				sampled_opp_hand, sampled_opp_deck,
				my_hand, sampled_my_deck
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
## Uses reusable thread-local RNGs and scratch state (zero ObjectDB mutex contention / rollout allocs)
## and samples opponent hands purely from public unseen cards (opp hand + opp deck merged).
static func _select_card_via_rollouts(state: Array, card_db: Dictionary, side_id: int, round_index: int, worlds: int, parent_rng: RandomNumberGenerator, world_rng: RandomNumberGenerator, rollout_rng: RandomNumberGenerator, rollout_scratch: Array, on_event: Callable) -> int:
	var my_side: Array = state[side_id]
	var my_hand: Array = my_side[S.HAND]
	var hand_size: int = my_hand.size()
	if hand_size <= 1:
		return 0

	# Deduplicate identical cards in hand so duplicate starter copies are only simulated once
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

	# Stage 1: Probe all unique cards for 2 CRN worlds
	var probe_worlds: int = mini(2, worlds_for_round)
	for _w in range(probe_worlds):
		_eval_crn_world(
			state, card_db, side_id, opp_id, round_index,
			my_hand, my_deck, opp_unseen_pool, opp_hand_size, opp_forced_id,
			unique_indices, active_candidates, world_rng, rollout_rng, rollout_scratch,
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
				unique_indices, active_candidates, world_rng, rollout_rng, rollout_scratch,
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
					unique_indices, active_candidates, world_rng, rollout_rng, rollout_scratch,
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


## Helper: executes one (my_hand_idx, opp_play_idx) cell into scratch state and returns [won: bool, score: float].
static func _eval_nash_cell(
	state: Array,
	card_db: Dictionary,
	side_id: int,
	opp_id: int,
	round_index: int,
	is_atk: bool,
	my_hand: Array,
	sampled_my_deck: Array,
	sampled_opp_hand: Array,
	sampled_opp_deck: Array,
	my_hand_idx: int,
	opp_play_idx: int,
	sim_seed: int,
	rollout_rng: RandomNumberGenerator,
	rollout_scratch: Array,
	rollout_token_pools: Array
) -> float:
	rollout_rng.seed = sim_seed
	var clone: Array
	if is_atk:
		clone = CombatSchema.copy_state_round_start_into(
			rollout_scratch, state, rollout_rng,
			my_hand, sampled_my_deck,
			sampled_opp_hand, sampled_opp_deck
		)
	else:
		clone = CombatSchema.copy_state_round_start_into(
			rollout_scratch, state, rollout_rng,
			sampled_opp_hand, sampled_opp_deck,
			my_hand, sampled_my_deck
		)

	var atk_play_idx: int = my_hand_idx if is_atk else opp_play_idx
	var def_play_idx: int = opp_play_idx if is_atk else my_hand_idx

	var atk_won: bool = _run_rollout_from_round(clone, card_db, round_index, atk_play_idx, def_play_idx, rollout_token_pools)
	var won: bool = atk_won if is_atk else (not atk_won)
	var my_mat_lost: int = CombatUnitOps.calculate_destroyed_materiel(clone[side_id])
	var opp_mat_lost: int = CombatUnitOps.calculate_destroyed_materiel(clone[opp_id])
	return (1.0 if won else 0.0) + AI_MATERIEL_TRADE_WEIGHT * float(opp_mat_lost - my_mat_lost)


## Tier 2 Simultaneous-Move Bayesian Nash (CFR+ Regret Matching) card selector.
## Includes Round-1 CRN Top-3 screening, World-0 diagonal blowout fast-exit,
## zero-allocation scratch state reuse, and progressive CFR+ early-stopping.
static func _select_card_via_nash(state: Array, card_db: Dictionary, side_id: int, round_index: int, worlds: int, parent_rng: RandomNumberGenerator, world_rng: RandomNumberGenerator, rollout_rng: RandomNumberGenerator, rollout_scratch: Array, on_event: Callable) -> int:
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

	# --- STAGE 0: HYBRID ROUND-1 CRN SCREENING (k_count >= 4) ---
	# Catches Round-1 blowouts & clear dominators in 8-15 rollouts and narrows contested R1 hands to top 3 before Nash.
	if round_index == 0 and k_count >= 4:
		var scr_totals := PackedFloat32Array()
		scr_totals.resize(k_count)
		scr_totals.fill(0.0)
		var scr_wins := PackedInt32Array()
		scr_wins.resize(k_count)
		scr_wins.fill(0)
		var scr_counts := PackedInt32Array()
		scr_counts.resize(k_count)
		scr_counts.fill(0)

		for _sw in range(2):
			_eval_crn_world(
				state, card_db, side_id, opp_id, round_index,
				my_hand, my_deck, opp_unseen_pool, opp_hand_size, opp_forced_id,
				unique_indices, active_rows, world_rng, rollout_rng, rollout_scratch,
				scr_totals, scr_wins, scr_counts
			)

		var scr_best_w: int = -1
		var scr_second_w: int = -1
		var scr_min_w: int = 999
		for c_idx in range(k_count):
			var cw: int = scr_wins[c_idx]
			if cw > scr_best_w:
				scr_second_w = scr_best_w
				scr_best_w = cw
			elif cw > scr_second_w:
				scr_second_w = cw
			if cw < scr_min_w:
				scr_min_w = cw

		var screen_decided: bool = false
		var screen_tag: String = "R1 screen"
		if scr_best_w == 2 and scr_second_w == 0:
			screen_decided = true
			screen_tag = "R1 dom 2w"
		elif scr_min_w == 2 or scr_best_w == 0:
			# Potential Round 1 blowout: confirm with 1 more CRN world before exiting
			_eval_crn_world(
				state, card_db, side_id, opp_id, round_index,
				my_hand, my_deck, opp_unseen_pool, opp_hand_size, opp_forced_id,
				unique_indices, active_rows, world_rng, rollout_rng, rollout_scratch,
				scr_totals, scr_wins, scr_counts
			)
			scr_best_w = -1
			scr_second_w = -1
			scr_min_w = 999
			for c_idx in range(k_count):
				var cw: int = scr_wins[c_idx]
				if cw > scr_best_w:
					scr_second_w = scr_best_w
					scr_best_w = cw
				elif cw > scr_second_w:
					scr_second_w = cw
				if cw < scr_min_w:
					scr_min_w = cw
			if scr_min_w == 3 or scr_best_w == 0:
				screen_decided = true
				screen_tag = "R1 blowout 3w"
			elif scr_best_w >= scr_second_w + 2:
				screen_decided = true
				screen_tag = "R1 dom 3w"

		if screen_decided:
			var best_sc: float = -999999.0
			var best_ties: Array[int] = []
			for c_idx in range(k_count):
				var sv: float = scr_totals[c_idx]
				if sv > best_sc + 0.0001:
					best_sc = sv
					best_ties.clear()
					best_ties.append(c_idx)
				elif abs(sv - best_sc) <= 0.0001:
					best_ties.append(c_idx)
			var pick_c: int = best_ties[0] if best_ties.size() == 1 else best_ties[CombatSchema.rand_index(best_ties.size(), world_rng)]
			var pick_h: int = unique_indices[pick_c]
			if on_event.is_valid():
				var raw_db_scr: Dictionary = CardRegistry.get_database()
				var scr_ranked: Array[Array] = []
				for c_idx in range(k_count):
					var scid: int = int(my_hand[unique_indices[c_idx]])
					var sname: String = str(raw_db_scr[scid].card_name) if raw_db_scr.has(scid) else str(scid)
					scr_ranked.append([scr_totals[c_idx] / float(maxi(1, scr_counts[c_idx])), sname])
				scr_ranked.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
				var sparts: PackedStringArray = PackedStringArray()
				for entry in scr_ranked:
					sparts.append("%s (%.2f)" % [entry[1], entry[0]])
				on_event.call("ability_triggered", [int(my_hand[pick_h]), " [Nash %s | %s] %s" % [CombatSchema.ROLE_NAMES[side_id], screen_tag, " vs ".join(sparts)], "zap_icon"])
			return pick_h

		# Contested Round 1: trim to Top 3 cards by CRN screen score before building Bayesian Nash matrices
		active_rows.sort_custom(func(a: int, b: int) -> bool: return scr_totals[a] > scr_totals[b])
		var top3: Array[int] = []
		top3.append(active_rows[0])
		top3.append(active_rows[1])
		top3.append(active_rows[2])
		active_rows = top3

	var world_payoffs: Array[PackedFloat32Array] = []
	var world_m_counts: PackedInt32Array = PackedInt32Array()
	var rollout_token_pools: Array = rollout_scratch[ScratchSlot.TOKEN_POOLS]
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

		# World 0 Fast Diagonal Blowout Pre-Check: probe 2 distinct opponent columns per row first.
		# On lopsided fights where all 2*a_count pairings are unanimous wins or losses, exit immediately (~2x faster).
		# On contested fights, fill only the remaining columns (zero wasted rollouts).
		if w == 0 and a_count >= 2 and m_w >= 3:
			var diag_all_won: bool = true
			var diag_all_lost: bool = true
			var diag_row_sum := PackedFloat32Array()
			diag_row_sum.resize(a_count)

			for a_i in range(a_count):
				var orig_i: int = active_rows[a_i]
				var my_hand_idx: int = unique_indices[orig_i]
				var row_offset: int = orig_i * m_w
				var j_a: int = a_i % m_w
				var j_b: int = (a_i + 1) % m_w

				var sc_a: float = _eval_nash_cell(
					state, card_db, side_id, opp_id, round_index, is_atk,
					my_hand, sampled_my_deck, sampled_opp_hand, sampled_opp_deck,
					my_hand_idx, opp_unique_indices[j_a], sim_seed, rollout_rng, rollout_scratch, rollout_token_pools
				)
				pay[row_offset + j_a] = sc_a
				if sc_a >= 0.5:
					diag_all_lost = false
					if not row_wins.is_empty():
						row_wins[a_i] += 1
				else:
					diag_all_won = false

				var sc_b: float = _eval_nash_cell(
					state, card_db, side_id, opp_id, round_index, is_atk,
					my_hand, sampled_my_deck, sampled_opp_hand, sampled_opp_deck,
					my_hand_idx, opp_unique_indices[j_b], sim_seed, rollout_rng, rollout_scratch, rollout_token_pools
				)
				pay[row_offset + j_b] = sc_b
				if sc_b >= 0.5:
					diag_all_lost = false
					if not row_wins.is_empty():
						row_wins[a_i] += 1
				else:
					diag_all_won = false

				diag_row_sum[a_i] = sc_a + sc_b

			if diag_all_won or diag_all_lost:
				var best_ds: float = -999999.0
				var best_dties: Array[int] = []
				for a_i in range(a_count):
					var ds: float = diag_row_sum[a_i]
					if ds > best_ds + 0.0001:
						best_ds = ds
						best_dties.clear()
						best_dties.append(a_i)
					elif abs(ds - best_ds) <= 0.0001:
						best_dties.append(a_i)
				var pick_da: int = best_dties[0] if best_dties.size() == 1 else best_dties[CombatSchema.rand_index(best_dties.size(), world_rng)]
				var pick_dh: int = unique_indices[active_rows[pick_da]]
				if on_event.is_valid():
					var raw_db_d: Dictionary = CardRegistry.get_database()
					var d_ranked: Array[Array] = []
					for a_i in range(a_count):
						var dcid: int = int(my_hand[unique_indices[active_rows[a_i]]])
						var dname: String = str(raw_db_d[dcid].card_name) if raw_db_d.has(dcid) else str(dcid)
						d_ranked.append([diag_row_sum[a_i] * 0.5, dname])
					d_ranked.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
					var dparts: PackedStringArray = PackedStringArray()
					for entry in d_ranked:
						dparts.append("%s (ev=%.2f)" % [entry[1], entry[0]])
					on_event.call("ability_triggered", [int(my_hand[pick_dh]), " [Nash %s | 1w blowout] %s" % [CombatSchema.ROLE_NAMES[side_id], " vs ".join(dparts)], "zap_icon"])
				return pick_dh

			# Contested World 0: complete only the remaining unevaluated columns
			all_worlds_all_won = false
			all_worlds_all_lost = false
			for a_i in range(a_count):
				var orig_i: int = active_rows[a_i]
				var my_hand_idx: int = unique_indices[orig_i]
				var row_offset: int = orig_i * m_w
				var j_a: int = a_i % m_w
				var j_b: int = (a_i + 1) % m_w
				for j in range(m_w):
					if j == j_a or j == j_b:
						continue
					var sc_rem: float = _eval_nash_cell(
						state, card_db, side_id, opp_id, round_index, is_atk,
						my_hand, sampled_my_deck, sampled_opp_hand, sampled_opp_deck,
						my_hand_idx, opp_unique_indices[j], sim_seed, rollout_rng, rollout_scratch, rollout_token_pools
					)
					pay[row_offset + j] = sc_rem
					if sc_rem >= 0.5 and not row_wins.is_empty():
						row_wins[a_i] += 1
		else:
			for a_i in range(a_count):
				var orig_i: int = active_rows[a_i]
				var my_hand_idx: int = unique_indices[orig_i]
				var row_offset: int = orig_i * m_w
				for j in range(m_w):
					var sc: float = _eval_nash_cell(
						state, card_db, side_id, opp_id, round_index, is_atk,
						my_hand, sampled_my_deck, sampled_opp_hand, sampled_opp_deck,
						my_hand_idx, opp_unique_indices[j], sim_seed, rollout_rng, rollout_scratch, rollout_token_pools
					)
					pay[row_offset + j] = sc
					if sc >= 0.5:
						all_worlds_all_lost = false
						if not row_wins.is_empty():
							row_wins[a_i] += 1
					else:
						all_worlds_all_won = false

		world_payoffs.append(pay)
		world_m_counts.append(m_w)

		# Lossless Blowout Early-Stop: if every cell so far won 100% or lost 0%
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

		# Progressive CFR+ Check after World 1 (2 full worlds) or World 2 (3 full worlds)
		elif (w == 1 and worlds_for_round >= 3) or (w == 2 and worlds_for_round >= 4):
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

			var stop_prob_thresh: float = 0.95 if w == 1 else 0.92
			var stop_ev_thresh: float = 0.20 if w == 1 else 0.12
			if top_p >= stop_prob_thresh and (best_ev - second_ev) >= stop_ev_thresh:
				cached_nash = mid_nash
				break

			# Prune strictly dominated cards (< 1% Nash weight and >= 20% EV below Nash value)
			if w == 1 and mid_a >= 3:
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

	# Repeatable per-pass start-of-damage-step passive (e.g. GSC Beauty of the Patriarch across Armoured Advance passes)
	for s_bp in range(2):
		var bp_side: Array = state[s_bp]
		var bp_card_id: int = int(bp_side[S.START_OF_DAMAGE_STEP_DEF_PER_MORALE_CARD])
		if bp_card_id != 0 and bp_side[S.MORALE] > 0:
			var bp_idx: int = s_bp * 2 + 1
			var before_bp: int = int(token_pools[bp_idx])
			CombatUnitOps.gain_or_lose_tokens(token_pools, s_bp, CardData.CombatTokenType.DEFENSE, int(bp_side[S.MORALE]), false, state, true, on_event)
			if has_log:
				var gained_bp: int = int(token_pools[bp_idx]) - before_bp
				var bp_role: String = CombatSchema.ROLE_NAMES[s_bp]
				if gained_bp > 0:
					on_event.call("ability_triggered", [bp_card_id, " Beauty of the Patriarch: %s gained +%d Defense token(s) from %d Morale dice!" % [bp_role, gained_bp, int(bp_side[S.MORALE])], "token_icon"])
				else:
					on_event.call("ability_triggered", [bp_card_id, " Beauty of the Patriarch: Defense token gain suppressed this round.", "x_icon"])
				on_event.call("tokens_updated", [bp_role, token_pools[s_bp * 2], token_pools[bp_idx]])

	# Apply non-destructive round HP cap (e.g. Tau Supremacy) before damage calculation/assignment
	var atk_hp_cap: int = atk[S.ROUND_HP_CAP]
	if atk_hp_cap > 0:
		for unit in atk[S.UNITS]:
			if unit[U.HP] > atk_hp_cap:
				unit[U.HP] = atk_hp_cap
	var def_hp_cap: int = def[S.ROUND_HP_CAP]
	if def_hp_cap > 0:
		for unit in def[S.UNITS]:
			if unit[U.HP] > def_hp_cap:
				unit[U.HP] = def_hp_cap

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

	if state[M.ALL_DAMAGE_IMMUNE]:
		if has_log and (context[DmgCtx.DMG_TO_DEF] > 0 or context[DmgCtx.DMG_TO_ATK] > 0):
			on_event.call("ability_triggered", [atk_card_id, " Damage Immunity Active! All units on both sides are immune to damage this round.", "shield_icon"])
		context[DmgCtx.DMG_TO_DEF] = 0
		context[DmgCtx.DMG_TO_ATK] = 0

	if context[DmgCtx.DMG_TO_DEF] > 0:
		def[S.TOOK_DAMAGE_THIS_ROUND] = true
	if context[DmgCtx.DMG_TO_ATK] > 0:
		atk[S.TOOK_DAMAGE_THIS_ROUND] = true

	if has_log:
		on_event.call("damage_resolved", ["Attacker", context[DmgCtx.DMG_TO_ATK]])
		on_event.call("damage_resolved", ["Defender", context[DmgCtx.DMG_TO_DEF]])

	if context[DmgCtx.DMG_TO_DEF] > 0 or has_log:
		var def_routing_lethal: bool = CombatUnitOps.is_routing_lethal(def, atk)
		state[M.DEF_NEWLY_ROUTED] = apply_damage(def, context[DmgCtx.DMG_TO_DEF], round_index, def_routing_lethal, atk_card_id, on_event)
	else:
		state[M.DEF_NEWLY_ROUTED].clear()

	if context[DmgCtx.DMG_TO_ATK] > 0 or has_log:
		var atk_routing_lethal: bool = CombatUnitOps.is_routing_lethal(atk, def)
		state[M.ATK_NEWLY_ROUTED] = apply_damage(atk, context[DmgCtx.DMG_TO_ATK], round_index, atk_routing_lethal, def_card_id, on_event)
	else:
		state[M.ATK_NEWLY_ROUTED].clear()

	_execute_timing_hook(CardData.TimingWindow.AFTER_DAMAGE, state, context, round_index, card_db, on_event)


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
	var track_destroyed: bool = _should_track_destroyed(side)
	var destroyed_records: Array[Array] = []

	if total_damage > 0 and side[S.FORCED_FIRST_TARGET_UNIT] != null:
		total_damage = _apply_forced_first_target_damage(side, total_damage, hostile_card_id, newly_routed_units, destroyed_records, track_destroyed, on_event)

	if side[S.ASSIGN_DAMAGE_ONE_AT_A_TIME]:
		if total_damage > 0:
			var extra_routed_one: Array[Array] = _apply_one_at_a_time_damage(side, total_damage, round_index, is_routing_lethal, hostile_card_id, on_event)
			newly_routed_units.append_array(extra_routed_one)
		if track_destroyed and not destroyed_records.is_empty():
			_flush_destroyed_records(side, destroyed_records, on_event)
		return newly_routed_units

	if side[S.MAXIMIZE_CASUALTIES]:
		if total_damage > 0:
			var extra_routed_max: Array[Array] = _apply_maximized_casualties_targeting(side, total_damage, max_protected_tier, hostile_card_id, on_event)
			newly_routed_units.append_array(extra_routed_max)
		if track_destroyed and not destroyed_records.is_empty():
			_flush_destroyed_records(side, destroyed_records, on_event)
		return newly_routed_units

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
				var eligible_prot: bool = (not effective_restrict or not prot_unit[U.ROUTED])
				if eligible_prot:
					perfect_target = prot_unit
		else:
			if can_assign_routed:
				perfect_target = CombatUnitOps.find_perfect_routed_absorption_target(units, total_damage)
			if perfect_target.is_empty():
				perfect_target = CombatUnitOps.find_perfect_absorption_target(units, total_damage, effective_restrict, is_routing_lethal, side)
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
		var sacrifice_target: Array = []
		if has_martyrdom:
			sacrifice_target = CombatUnitOps.find_lowest_tier_living_unit(units, effective_restrict)
		elif any_dmg_destroys:
			# Under Deep Strike, damage is assigned normally up to each unit's Health, and any leftover damage destroys another unit.
			# If a Custodes NO_ABILITY_DESTROY_UNIT is alive and another eligible unit exists, sacrifice the unprotected unit first so the protected unit can absorb leftovers.
			var prot_u = side[S.NO_ABILITY_DESTROY_UNIT]
			if prot_u != null and prot_u[U.HP] > 0:
				var non_prot: Array[Array] = []
				for u in units:
					if u[U.HP] > 0 and not is_same(u, prot_u):
						if not effective_restrict or not u[U.ROUTED]:
							non_prot.append(u)
				if not non_prot.is_empty():
					sacrifice_target = CombatUnitOps.find_lethal_sacrifice_target(non_prot, total_damage, round_index, false, true)
			if sacrifice_target.is_empty():
				sacrifice_target = CombatUnitOps.find_lethal_sacrifice_target(units, total_damage, round_index, effective_restrict, true)
		else:
			sacrifice_target = CombatUnitOps.find_lethal_sacrifice_target(units, total_damage, round_index, effective_restrict, is_routing_lethal)
		if sacrifice_target.is_empty():
			break

		var final_was_routed: bool = sacrifice_target[U.ROUTED]
		var hp_to_kill: int = int(sacrifice_target[U.HP])
		var final_routing_prevented: bool = CombatUnitOps.is_unit_rout_protected(side, sacrifice_target)
		var dmg_state = side[S.PARENT_STATE]
		var is_ambush_lethal: bool = false
		if dmg_state != null:
			var dmg_opp_id: int = Side.DEFENDER if is_same(side, dmg_state[M.ATTACKER]) else Side.ATTACKER
			is_ambush_lethal = CombatUnitOps.is_ambush_routing_lethal(side, dmg_state[dmg_opp_id])
		# Under GSC Purestrain Stalker (not Ambush), non-lethal damage routes the unit so AFTER_DAMAGE charges GSC's Morale cost
		if hp_to_kill > total_damage and not any_dmg_destroys and not is_ambush_lethal:
			if final_was_routed:
				if has_log:
					on_event.call("damage_absorbed", [side_name, sacrifice_target[U.NAME], total_damage, true])
			elif final_routing_prevented:
				if has_log:
					on_event.call("ability_triggered", [hostile_card_id, " Routing prevented! %s absorbs %d damage without routing." % [sacrifice_target[U.NAME], total_damage], "shield_icon"])
			else:
				CombatUnitOps.rout_unit(sacrifice_target, side_name, total_damage, newly_routed_units, on_event)
			sacrifice_target[U.HP] -= total_damage
			break

		var is_ambush_overkill: bool = (hp_to_kill > total_damage and is_ambush_lethal and not final_was_routed and not final_routing_prevented and not CombatUnitOps.is_unit_ability_destroy_protected(side, sacrifice_target))

		if not final_was_routed and not final_routing_prevented:
			newly_routed_units.append(sacrifice_target)

		if is_ambush_overkill:
			if has_log:
				on_event.call("ability_triggered", [hostile_card_id, "    AI executes healthy %s: Forced overkill because Routing is Lethal!" % sacrifice_target[U.NAME], "axe_icon"])

		var excess_damage: int = maxi(0, total_damage - hp_to_kill)
		total_damage = excess_damage
		var was_destroyed: bool = _destroy_or_retreat_in_damage_step(side, sacrifice_target, side_name, on_event)
		if was_destroyed and track_destroyed:
			destroyed_records.append([sacrifice_target, true])
		if was_destroyed and has_martyrdom:
			_trigger_martyrdom_on_kill(side, sacrifice_target, excess_damage, on_event)
			total_damage = 0
			break

	if track_destroyed and not destroyed_records.is_empty():
		_flush_destroyed_records(side, destroyed_records, on_event)

	return newly_routed_units


static func _flush_destroyed_records(side: Array, destroyed_records: Array[Array], on_event: Callable) -> void:
	var parent_state = side[S.PARENT_STATE]
	if parent_state == null:
		return
	if destroyed_records.size() > 1:
		destroyed_records.sort_custom(func(a: Array, b: Array) -> bool:
			var ua: Array = a[0]
			var ub: Array = b[0]
			if ua[U.TIER] != ub[U.TIER]:
				return ua[U.TIER] > ub[U.TIER]
			return ua[U.MATERIEL_COST] > ub[U.MATERIEL_COST]
		)
	for rec in destroyed_records:
		CombatEffectsGeneric.check_on_unit_destroyed_triggers(side, rec[0], parent_state, on_event, bool(rec[1]))


## Assigns damage first to a forced-target unit (Tau Mont'ka / IG Armoured Spearhead).
## Returns remaining damage after resolving the forced target (0 if Mont'ka's LOSE_EXCESS is active).
static func _apply_forced_first_target_damage(
	side: Array,
	total_damage: int,
	hostile_card_id: int,
	newly_routed_units: Array[Array],
	destroyed_records: Array[Array],
	track_destroyed: bool,
	on_event: Callable
) -> int:
	var ft = side[S.FORCED_FIRST_TARGET_UNIT]
	if ft == null or ft[U.HP] <= 0 or total_damage <= 0:
		return total_damage

	var side_name: String = side[S.NAME]
	var has_log: bool = on_event.is_valid()
	var lose_excess: bool = side[S.FORCED_FIRST_TARGET_LOSE_EXCESS]
	var any_dmg_destroys: bool = side[S.ANY_DAMAGE_DESTROYS] and not side[S.ALL_UNITS_NO_ABILITY_DESTROY]
	var is_deep_strike_kill: bool = any_dmg_destroys and not CombatUnitOps.is_unit_ability_destroy_protected(side, ft)
	var ft_hp: int = int(ft[U.HP])

	if side[S.ASSIGN_DAMAGE_ONE_AT_A_TIME]:
		if ft_hp <= 1 or is_deep_strike_kill:
			var was_routed_o: bool = ft[U.ROUTED]
			var rout_prot_o: bool = CombatUnitOps.is_unit_rout_protected(side, ft)
			if not was_routed_o and not rout_prot_o:
				newly_routed_units.append(ft)
			var excess_o: int = maxi(0, total_damage - 1)
			var was_dest_o: bool = _destroy_or_retreat_in_damage_step(side, ft, side_name, on_event)
			if was_dest_o and track_destroyed:
				destroyed_records.append([ft, true])
			if was_dest_o and side[S.MARTYRDOM_FX] != null:
				_trigger_martyrdom_on_kill(side, ft, excess_o, on_event)
				return 0
			return 0 if lose_excess else excess_o
		else:
			if ft[U.ROUTED]:
				if has_log:
					on_event.call("damage_absorbed", [side_name, ft[U.NAME], total_damage, true])
			elif CombatUnitOps.is_unit_rout_protected(side, ft):
				if has_log:
					on_event.call("ability_triggered", [hostile_card_id, " Routing prevented! %s absorbs %d non-accumulating damage without routing." % [ft[U.NAME], total_damage], "shield_icon"])
			else:
				CombatUnitOps.rout_unit(ft, side_name, 1, newly_routed_units, on_event)
			return 0

	if total_damage >= ft_hp or is_deep_strike_kill:
		var was_routed: bool = ft[U.ROUTED]
		var rout_prot: bool = CombatUnitOps.is_unit_rout_protected(side, ft)
		if not was_routed and not rout_prot:
			newly_routed_units.append(ft)
		var excess_damage: int = maxi(0, total_damage - ft_hp)
		var was_destroyed: bool = _destroy_or_retreat_in_damage_step(side, ft, side_name, on_event)
		if was_destroyed and track_destroyed:
			destroyed_records.append([ft, true])
		if was_destroyed and side[S.MARTYRDOM_FX] != null:
			_trigger_martyrdom_on_kill(side, ft, excess_damage, on_event)
			return 0
		if lose_excess:
			if has_log and excess_damage > 0:
				on_event.call("ability_triggered", [hostile_card_id, " Focused Fire: %d excess damage beyond %s's health is lost." % [excess_damage, ft[U.NAME]], "sword_icon"])
			return 0
		return excess_damage

	# Non-lethal damage absorbed by forced target
	if ft[U.ROUTED]:
		if has_log:
			on_event.call("damage_absorbed", [side_name, ft[U.NAME], total_damage, true])
	elif CombatUnitOps.is_unit_rout_protected(side, ft):
		if has_log:
			on_event.call("ability_triggered", [hostile_card_id, " Routing prevented! %s absorbs %d damage without routing." % [ft[U.NAME], total_damage], "shield_icon"])
	else:
		CombatUnitOps.rout_unit(ft, side_name, total_damage, newly_routed_units, on_event)
	ft[U.HP] -= total_damage
	return 0


static func _destroy_or_retreat_in_damage_step(side: Array, unit: Array, side_name: String, on_event: Callable) -> bool:
	var ret_rem: int = side[S.RETREAT_DESTROYED_IN_DAMAGE_STEP]
	if ret_rem != 0:
		if not CombatUnitOps.is_unit_retreat_protected(side, unit):
			if ret_rem > 0:
				side[S.RETREAT_DESTROYED_IN_DAMAGE_STEP] = ret_rem - 1
			CombatUnitOps.retreat_unit(unit, side_name, on_event, side)
			return false
	CombatUnitOps.destroy_unit(unit, side_name, on_event)
	return true


static func _should_track_destroyed(side: Array) -> bool:
	if side[S.MATERIEL_REFUND_MINUS_ONE] or side[S.FACTION_ID] == FactionRegistry.FactionID.THOUSAND_SONS or side[S.REINFORCE_ON_GROUND_DESTROY_FX] != null or side[S.REPLACE_CASUALTIES_FX] != null or side[S.REVIVE_UNIT_ROUTED_FX] != null or side[S.SPEND_DIE_REVIVE_ROUTED_FX] != null or side[S.DESTROY_ENEMY_ON_UNIT_DESTROYED_FX] != null or side[S.RESCUE_DESTROYED_THIS_ROUND]:
		return true
	var parent_state = side[S.PARENT_STATE]
	if parent_state != null:
		return parent_state[M.ATTACKER][S.KEEP_OFF_TOKENS_ON_DESTROY_CARD] != 0 or parent_state[M.DEFENDER][S.KEEP_OFF_TOKENS_ON_DESTROY_CARD] != 0
	return false


static func _trigger_martyrdom_on_kill(side: Array, destroyed_unit: Array, excess_lost: int, on_event: Callable) -> void:
	var mart_fx = side[S.MARTYRDOM_FX]
	if mart_fx == null:
		return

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
	var any_dmg_destroys: bool = side[S.ANY_DAMAGE_DESTROYS] and not side[S.ALL_UNITS_NO_ABILITY_DESTROY]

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
			# Priority 1: Destroy any 1-HP (or Deep Strike vulnerable) eligible living unit (unrouted-first; Vanguard is optional for defending player only)
			var max_restrict: bool = has_unrouted_units
			var kill_target: Array = []
			for unit in units:
				if unit[U.HP] <= 0:
					continue
				if max_restrict and unit[U.ROUTED]:
					continue
				var can_one_kill: bool = (unit[U.HP] <= 1) or (any_dmg_destroys and not CombatUnitOps.is_unit_ability_destroy_protected(side, unit))
				if can_one_kill:
					kill_target = unit
					break
			if not kill_target.is_empty():
				var kill_rout_prot: bool = CombatUnitOps.is_unit_rout_protected(side, kill_target)
				if not kill_target[U.ROUTED] and not kill_rout_prot:
					newly_routed_units.append(kill_target)
				var was_destroyed_max: bool = _destroy_or_retreat_in_damage_step(side, kill_target, side_name, on_event)
				if was_destroyed_max and track_destroyed:
					destroyed_this_step.append(kill_target)
				if was_destroyed_max and has_martyrdom:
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
		if any_dmg_destroys:
			var prot_unit = side[S.NO_ABILITY_DESTROY_UNIT]
			if prot_unit != null and prot_unit[U.HP] > 1:
				if not effective_restrict or not prot_unit[U.ROUTED]:
					perfect_target = prot_unit
		else:
			if can_assign_routed:
				perfect_target = CombatUnitOps.find_perfect_routed_absorption_target(units, 1)
			if perfect_target.is_empty():
				perfect_target = CombatUnitOps.find_perfect_absorption_target(units, 1, effective_restrict, is_routing_lethal, side)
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
		var one_state = side[S.PARENT_STATE]
		var is_ambush_one: bool = false
		if one_state != null:
			var one_opp_id: int = Side.DEFENDER if is_same(side, one_state[M.ATTACKER]) else Side.ATTACKER
			is_ambush_one = CombatUnitOps.is_ambush_routing_lethal(side, one_state[one_opp_id])
		# Under Stalker (not Ambush), 1 non-accumulating damage on a 2+ HP unit routes it so AFTER_DAMAGE charges Stalker's Morale
		if sacrifice_target[U.HP] > 1 and not any_dmg_destroys and not is_ambush_one:
			if final_was_routed:
				if has_log:
					on_event.call("damage_absorbed", [side_name, sacrifice_target[U.NAME], total_damage - pt_idx, true])
				break
			if final_routing_prevented:
				if has_log:
					on_event.call("ability_triggered", [hostile_card_id, " Routing prevented! %s absorbs %d non-accumulating damage without routing." % [sacrifice_target[U.NAME], total_damage - pt_idx], "shield_icon"])
				break
			CombatUnitOps.rout_unit(sacrifice_target, side_name, 1, newly_routed_units, on_event)
			continue

		if not final_was_routed and not final_routing_prevented:
			newly_routed_units.append(sacrifice_target)

		var was_destroyed_one: bool = _destroy_or_retreat_in_damage_step(side, sacrifice_target, side_name, on_event)
		if was_destroyed_one and track_destroyed:
			destroyed_this_step.append(sacrifice_target)
		if was_destroyed_one and has_martyrdom:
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
		var has_unrouted_units: bool = false
		for unit in units:
			if unit[U.HP] > 0:
				has_any_living_units = true
				if not unit[U.ROUTED]:
					has_unrouted_units = true
		if not has_any_living_units:
			break

		# Skitarii Vanguard is optional for the defending player; opponent-assigned damage must still target unrouted units first
		var effective_restrict: bool = has_unrouted_units

		# Priority 1: Destroy the lowest-health eligible target within kill threshold (respects unrouted-first targeting)
		var best_kill_target: Array = []
		var min_hp_to_kill: int = 999999
		var any_dmg_kills: bool = side[S.ANY_DAMAGE_DESTROYS] and not side[S.ALL_UNITS_NO_ABILITY_DESTROY]

		for unit in units:
			var raw_hp: int = unit[U.HP]
			if raw_hp <= 0:
				continue
			if effective_restrict and unit[U.ROUTED]:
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
			var was_destroyed_max: bool = _destroy_or_retreat_in_damage_step(side, best_kill_target, side_name, on_event)
			if was_destroyed_max and track_destroyed:
				destroyed_this_step.append(best_kill_target)
			if was_destroyed_max and side[S.MARTYRDOM_FX] != null:
				_trigger_martyrdom_on_kill(side, best_kill_target, excess_damage, on_event)
				total_damage = 0
				break
			continue

		# Priority 2: Spread 1 damage each to rout unrouted routable units (highest Morale, then highest Tier)
		var best_rout_target: Array = []
		var best_morale: int = -1
		var best_tier: int = -1
		for unit in units:
			if unit[U.HP] > 0 and not unit[U.ROUTED] and not CombatUnitOps.is_unit_rout_protected(side, unit):
				if unit[U.MORALE] > best_morale or (unit[U.MORALE] == best_morale and unit[U.TIER] > best_tier):
					best_morale = unit[U.MORALE]
					best_tier = unit[U.TIER]
					best_rout_target = unit

		if not best_rout_target.is_empty():
			CombatUnitOps.rout_unit(best_rout_target, side_name, 1, newly_routed_units, on_event)
			best_rout_target[U.HP] -= 1
			total_damage -= 1
			continue

		# Priority 3: No unrouted routable units left — dump remaining non-lethal damage into highest-tier eligible living unit
		var highest_tier_target: Array = []
		var max_tier: int = -1
		for unit in units:
			if unit[U.HP] <= 0:
				continue
			if effective_restrict and unit[U.ROUTED]:
				continue
			if unit[U.TIER] > max_tier:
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

				# 1. Passive: Custodes Purge the Weak (first routed enemy unit destroyed unless opponent routs another unit)
				if player_side[S.PURGE_THE_WEAK_ACTIVE]:
					var ptw_routed: Array = state[M.DEF_NEWLY_ROUTED] if s_id == Side.ATTACKER else state[M.ATK_NEWLY_ROUTED]
					if not ptw_routed.is_empty():
						var ptw_opp: Array = state[opp_id]
						for unit in ptw_routed:
							if unit[U.HP] <= 0:
								continue
							var ptw_killed: bool = CombatEffectsGeneric.check_purge_the_weak_on_rout(ptw_opp, opp_id, unit, state, on_event, true)
							if ptw_killed and ptw_opp[S.MARTYRDOM_FX] != null:
								_trigger_martyrdom_on_kill(ptw_opp, unit, 0, on_event)
							break

				# 3. Passive: Spend Dice to Destroy Newly Routed Enemy Units (e.g. GSC Purestrain Stalker)
				if player_side[S.SPEND_DICE_TO_DESTROY_ROUTED_FX] != null:
					var stalker_routed: Array = state[M.DEF_NEWLY_ROUTED] if s_id == Side.ATTACKER else state[M.ATK_NEWLY_ROUTED]
					if not stalker_routed.is_empty():
						var stalker_opp: Array = state[opp_id]
						var sorted_st: Array = stalker_routed.duplicate()
						if sorted_st.size() > 1:
							sorted_st.sort_custom(func(a: Array, b: Array) -> bool:
								if a[U.TIER] != b[U.TIER]:
									return a[U.TIER] > b[U.TIER]
								return a[U.MATERIEL_COST] > b[U.MATERIEL_COST]
							)
						for unit in sorted_st:
							var was_alive_st: bool = unit[U.HP] > 0
							CombatEffectsGeneric.check_spend_dice_to_destroy_routed(stalker_opp, opp_id, unit, state, on_event, false, true)
							if was_alive_st and unit[U.HP] <= 0 and not unit[U.RETREATED] and stalker_opp[S.MARTYRDOM_FX] != null:
								_trigger_martyrdom_on_kill(stalker_opp, unit, 0, on_event)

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
							on_event.call("dice_updated", [opp_role, opp_side[S.OFFENCE], opp_side[S.DEFENCE], opp_side[S.MORALE]])
					else:
						if has_log:
							on_event.call("ability_triggered", [active_card_id, " Ransom unpaid! Instant execution resolved on %s." % unit[U.NAME], "axe_icon"])
						CombatUnitOps.destroy_unit(unit, opp_role, on_event)
						CombatEffectsGeneric.check_on_unit_destroyed_triggers(opp_side, unit, state, on_event, true)
						if opp_side[S.MARTYRDOM_FX] != null:
							_trigger_martyrdom_on_kill(opp_side, unit, 0, on_event)

			# 5. End of Assess Damage Step: Replace Casualties (spawn 1 free CL0 plastic unit if any friendly unit died this round)
			for s_id in range(2):
				var side_rc: Array = state[s_id]
				var rc_fx = side_rc[S.REPLACE_CASUALTIES_FX]
				if rc_fx != null and (rc_fx[2] or side_rc[S.UNITS_DESTROYED_THIS_ROUND] > 0):
					side_rc[S.REPLACE_CASUALTIES_FX] = null
					var rc_card_id: int = int(rc_fx[1])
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

	# Sync live reveal-time unlock status onto this round's PLAY_AREA slot (drives Weirdboyz passive accurately)
	var cur_round_idx: int = int(state[M.ROUND_INDEX])
	var sync_unlock_slot: bool = (cur_round_idx >= 0 and cur_round_idx < side[S.UNIT_ABILITIES_UNLOCKED].size() and cur_round_idx < side[S.PLAY_AREA].size() and int(side[S.PLAY_AREA][cur_round_idx]) == active_card_id)
	if sync_unlock_slot:
		side[S.UNIT_ABILITIES_UNLOCKED][cur_round_idx] = has_valid_units

	# AdMech Sicarian Infiltrators (10004) General lets attacking player look at opponent's facedown combat card
	if active_card_id == CardBuilder.CardID.ADMECH_SICARIAN_INFILTRATORS and side_id == Side.ATTACKER and not block_general:
		side[S.CAN_PEEK_OPP_FACEDOWN] = true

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
				# Re-check unconditionally in case General spawned a required unit (Drop Pod) or routed/destroyed the last one (Lychguard)
				if not unit_req_types.is_empty():
					has_valid_units = CombatUnitOps.has_active_unit_type(side, unit_req_types)
				if sync_unlock_slot:
					side[S.UNIT_ABILITIES_UNLOCKED][cur_round_idx] = has_valid_units and not side[S.SKIP_UNIT_ABILITY]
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
				var pool_to_check: int = int(sub_fx[Fx.POOL])
				if not target_ctx.is_empty():
					var rr_stat: int = CombatSchema.STAT_BY_POOL.get(pool_to_check, -1)
					if rr_stat != -1:
						if target_ctx[rr_stat] > 0:
							valid_options.append(sub_fx)
					elif target_ctx[S.OFFENCE] + target_ctx[S.DEFENCE] + target_ctx[S.MORALE] > 0:
						valid_options.append(sub_fx)
			CardData.EffectType.REROLL_ALL_SPECIFIC_DICE:
				var rr_all_ctx: Array = opp_side if target_type == 1 else side
				var rr_all_stat: int = CombatSchema.STAT_BY_POOL.get(int(sub_fx[Fx.POOL]), -1)
				if rr_all_stat != -1 and not rr_all_ctx.is_empty() and rr_all_ctx[rr_all_stat] > 0:
					valid_options.append(sub_fx)
			CardData.EffectType.REROLL_SPLIT_TWO_POOLS:
				var rs_ctx: Array = opp_side if target_type == 1 else side
				if not rs_ctx.is_empty():
					var rs_s1: int = CombatSchema.STAT_BY_POOL.get(int(sub_fx[Fx.POOL]), -1)
					var rs_s2: int = CombatSchema.STAT_BY_POOL.get(int(sub_fx[Fx.GAIN_DICE_TYPE]), -1)
					if rs_s1 != -1 and rs_s2 != -1:
						var h1: int = rs_ctx[rs_s1]
						var h2: int = rs_ctx[rs_s2]
						var r1: int = int(sub_fx[Fx.VALUE])
						var r2: int = int(sub_fx[Fx.MAX_VALUE]) if sub_fx.size() > Fx.MAX_VALUE else 0
						var combined: int = h1 + h2
						if combined >= 2:
							if h1 >= r1 and h2 >= r2:
								valid_options.append(sub_fx)
						elif combined == 1:
							if (r1 == 2 and h1 == 1) or (r2 == 2 and h2 == 1):
								valid_options.append(sub_fx)
			CardData.EffectType.GAIN_TOKEN_PER_DIFFERENT_TIER_UNROUTED_UNITS:
				var td_tgt: Array = opp_side if target_type == 1 else side
				var td_tiers: int = CombatUnitOps.count_unrouted_units_of_different_tier(side)
				var td_pool: int = int(sub_fx[Fx.POOL])
				if td_tiers > 0 and not td_tgt.is_empty():
					if td_pool <= 0:
						if td_tiers >= 2 and not td_tgt[S.CANNOT_GAIN_OFF_TOKENS] and not td_tgt[S.CANNOT_GAIN_DEF_TOKENS]:
							valid_options.append(sub_fx)
					elif td_pool == CardData.CombatTokenType.OFFENSE and not td_tgt[S.CANNOT_GAIN_OFF_TOKENS]:
						valid_options.append(sub_fx)
					elif td_pool == CardData.CombatTokenType.DEFENSE and not td_tgt[S.CANNOT_GAIN_DEF_TOKENS]:
						valid_options.append(sub_fx)
			CardData.EffectType.GAIN_TOKENS_FOR_UNROUTED_UNITS_IN_EXCESS_TO_OPPONENT:
				var ex_tgt: Array = opp_side if target_type == 1 else side
				var ex_cnt: int = CombatUnitOps.count_excess_unrouted_units_compared_to_opponent(side, opp_side)
				var ex_pool: int = int(sub_fx[Fx.POOL])
				if ex_cnt > 0 and not ex_tgt.is_empty():
					if ex_pool <= 0:
						if ex_cnt >= 2 and not ex_tgt[S.CANNOT_GAIN_OFF_TOKENS] and not ex_tgt[S.CANNOT_GAIN_DEF_TOKENS]:
							valid_options.append(sub_fx)
					elif ex_pool == CardData.CombatTokenType.OFFENSE and not ex_tgt[S.CANNOT_GAIN_OFF_TOKENS]:
						valid_options.append(sub_fx)
					elif ex_pool == CardData.CombatTokenType.DEFENSE and not ex_tgt[S.CANNOT_GAIN_DEF_TOKENS]:
						valid_options.append(sub_fx)
			CardData.EffectType.GAIN_TOKEN_PER_SPECIFIC_UNROUTED_UNITS:
				var su_tgt: Array = opp_side if target_type == 1 else side
				var su_pool: int = int(sub_fx[Fx.POOL])
				var su_types: Array = sub_fx[Fx.GAIN_PER_UNIT_TYPE] if sub_fx.size() > Fx.GAIN_PER_UNIT_TYPE and sub_fx[Fx.GAIN_PER_UNIT_TYPE] is Array else []
				var su_cnt: int = 0
				for ut in su_types:
					su_cnt += CombatUnitOps.get_specific_unrouted_unit_amount_in_this_combat(su_tgt, int(ut))
				var su_blocked: bool = (su_pool == CardData.CombatTokenType.OFFENSE and su_tgt[S.CANNOT_GAIN_OFF_TOKENS]) or (su_pool == CardData.CombatTokenType.DEFENSE and su_tgt[S.CANNOT_GAIN_DEF_TOKENS])
				if su_cnt > 0 and not su_blocked:
					valid_options.append(sub_fx)
			CardData.EffectType.GAIN_DICE_PER_SPECIFIC_DICE:
				var gd_tgt: Array = opp_side if target_type == 1 else side
				var gd_src_stat: int = CombatSchema.STAT_BY_POOL.get(int(sub_fx[Fx.POOL]), -1)
				var gd_gain_pool: int = int(sub_fx[Fx.GAIN_DICE_TYPE]) if sub_fx.size() > Fx.GAIN_DICE_TYPE else 0
				var gd_mult: int = maxi(1, int(sub_fx[Fx.VALUE]))
				if gd_src_stat != -1 and not gd_tgt.is_empty():
					var gd_allowed: int = mini(side[gd_src_stat] * gd_mult, CombatUnitOps.get_dice_headroom(gd_tgt))
					if gd_allowed > 0:
						if gd_gain_pool <= 0:
							if gd_allowed >= 2:
								valid_options.append(sub_fx)
						elif not (gd_gain_pool == CardData.DicePoolType.MORALE and gd_tgt[S.CANNOT_GAIN_OR_SPEND_MORALE]):
							valid_options.append(sub_fx)
			CardData.EffectType.DESTROY_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS:
				var ds_tgt: Array = opp_side if target_type == 1 else side
				var ds_tier: int = int(sub_fx[Fx.SPECIFIC_UNIT_TIER]) if sub_fx.size() > Fx.SPECIFIC_UNIT_TIER else -1
				var ds_tok: int = int(sub_fx[Fx.GAIN_TOKEN_TYPE]) if sub_fx.size() > Fx.GAIN_TOKEN_TYPE else 0
				var ds_sec: int = int(sub_fx[Fx.MAX_VALUE]) if sub_fx.size() > Fx.MAX_VALUE else -1
				var ds_sec_tok: int = CardData.CombatTokenType.DEFENSE if ds_tok == CardData.CombatTokenType.OFFENSE else CardData.CombatTokenType.OFFENSE
				var ds_p_blk: bool = (ds_tok == CardData.CombatTokenType.OFFENSE and ds_tgt[S.CANNOT_GAIN_OFF_TOKENS]) or (ds_tok == CardData.CombatTokenType.DEFENSE and ds_tgt[S.CANNOT_GAIN_DEF_TOKENS])
				var ds_s_blk: bool = ds_sec <= 0 or (ds_sec_tok == CardData.CombatTokenType.OFFENSE and ds_tgt[S.CANNOT_GAIN_OFF_TOKENS]) or (ds_sec_tok == CardData.CombatTokenType.DEFENSE and ds_tgt[S.CANNOT_GAIN_DEF_TOKENS])
				var ds_ok_units: bool = (target_type != 0 or CombatUnitOps.count_living_units(side) >= 2) and CombatUnitOps.has_unrouted_unit_of_tier(ds_tgt, ds_tier)
				if ds_ok_units and not CombatUnitOps.is_damage_immunity_active(side) and not (ds_p_blk and ds_s_blk):
					valid_options.append(sub_fx)
			CardData.EffectType.DESTROY_SPECIFIC_TIER_PRIORITIZE_UNROUTED_FIRST:
				var dp_tgt: Array = opp_side if target_type == 1 else side
				var dp_tier: int = int(sub_fx[Fx.SPECIFIC_UNIT_TIER]) if sub_fx.size() > Fx.SPECIFIC_UNIT_TIER else -1
				if not dp_tgt.is_empty() and CombatUnitOps.has_destroyable_unit_of_tier(dp_tgt, dp_tier):
					valid_options.append(sub_fx)
			CardData.EffectType.ARMOURED_SPEARHEAD_GENERAL_ABILITY_GROUND:
				var as_want: int = maxi(1, int(sub_fx[Fx.VALUE]))
				var as_opp_dice: int = 0 if opp_side.is_empty() else int(opp_side[S.OFFENCE] + opp_side[S.DEFENCE] + opp_side[S.MORALE])
				var as_min_opp_dice: int = 3 if as_want >= 2 else 2
				var as_unrouted_g: int = CombatUnitOps.get_specific_unrouted_unit_amount_in_this_combat(side, CardData.UnitType.GUARDSMEN)
				if as_opp_dice >= as_min_opp_dice and CombatUnitOps.count_living_units(side) > as_want and as_unrouted_g >= as_want:
					valid_options.append(sub_fx)
			CardData.EffectType.ARMOURED_SPEARHEAD_GENERAL_ABILITY_VOID:
				var asv_opp_dice: int = 0 if opp_side.is_empty() else int(opp_side[S.OFFENCE] + opp_side[S.DEFENCE] + opp_side[S.MORALE])
				var asv_unrouted_c: int = CombatUnitOps.get_specific_unrouted_unit_amount_in_this_combat(side, CardData.UnitType.LUNAR_CLASS_CRUISERS)
				if asv_opp_dice >= 2 and CombatUnitOps.count_living_units(side) > 1 and asv_unrouted_c >= 1:
					valid_options.append(sub_fx)
			CardData.EffectType.DESTROY_UNROUTED_UNIT_FOR_WARRIOR_BROOD:
				if CombatUnitOps.count_living_units(side) >= 2 and CombatUnitOps.has_any_unrouted_units(side):
					valid_options.append(sub_fx)
			CardData.EffectType.TRIARCH_PRAETORIANS_UNIT_ABILITY:
				var tp_gain_pool: int = int(sub_fx[Fx.GAIN_DICE_TYPE]) if sub_fx.size() > Fx.GAIN_DICE_TYPE else 0
				var tp_gain_stat: int = CombatSchema.STAT_BY_POOL.get(tp_gain_pool, -1)
				if tp_gain_stat != -1 and not (tp_gain_stat == Stat.MORALE and side[S.CANNOT_GAIN_OR_SPEND_MORALE]):
					var tp_types: Array = sub_fx[Fx.GAIN_PER_UNIT_TYPE] if sub_fx.size() > Fx.GAIN_PER_UNIT_TYPE and sub_fx[Fx.GAIN_PER_UNIT_TYPE] is Array else []
					var tp_units: int = 0
					for ut in tp_types:
						tp_units += CombatUnitOps.get_specific_unrouted_unit_amount_in_this_combat(side, int(ut))
					if tp_units > 0:
						var tp_spendable: int = 0
						for st in range(3):
							if st == tp_gain_stat:
								continue
							if st == Stat.MORALE and side[S.CANNOT_GAIN_OR_SPEND_MORALE]:
								continue
							tp_spendable += side[st]
						if tp_spendable > 0:
							valid_options.append(sub_fx)
			CardData.EffectType.SPEND_ANY_DICE_FOR_TOKENS:
				var sa_want: int = int(sub_fx[Fx.MAX_SPEND]) if sub_fx.size() > Fx.MAX_SPEND and int(sub_fx[Fx.MAX_SPEND]) > 0 else 1
				var sa_tok: int = int(sub_fx[Fx.GAIN_TOKEN_TYPE]) if sub_fx.size() > Fx.GAIN_TOKEN_TYPE else 0
				var sa_blocked: bool = CombatUnitOps.is_damage_immunity_active(side) or (sa_tok == CardData.CombatTokenType.OFFENSE and side[S.CANNOT_GAIN_OFF_TOKENS]) or (sa_tok == CardData.CombatTokenType.DEFENSE and side[S.CANNOT_GAIN_DEF_TOKENS])
				if not sa_blocked and CombatEffectsGeneric.get_spendable_dice_count(side) >= sa_want:
					valid_options.append(sub_fx)
			CardData.EffectType.TAU_REGROUP_SPEND_TO_RALLY:
				if not side[S.CANNOT_RALLY_OR_REINFORCE]:
					var rg_routed: int = CombatUnitOps.count_routed_units(side)
					var rg_spendable: int = CombatEffectsGeneric.get_spendable_dice_count(side)
					var rg_possible: int = mini(rg_routed, rg_spendable >> 1)
					var rg_want: int = maxi(1, int(sub_fx[Fx.VALUE]))
					if rg_want == 1 and rg_possible >= 1:
						valid_options.append(sub_fx)
					elif rg_want > 1 and rg_possible >= 2:
						valid_options.append(sub_fx)
			CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS:
				var tok_val: int = int(sub_fx[Fx.VALUE])
				var tok_t: int = CombatUnitOps.validate_token_type(int(sub_fx[Fx.POOL]))
				var tok_tgt_id: int = (1 - side_id) if target_type == 1 else side_id
				var tok_tgt_side: Array = opp_side if target_type == 1 else side
				if tok_val < 0:
					if CombatUnitOps.get_token_amount(token_pools, tok_tgt_id, tok_t) > 0:
						valid_options.append(sub_fx)
				elif tok_val > 0:
					var tok_suppressed: bool = (tok_t == CardData.CombatTokenType.DEFENSE and tok_tgt_side[S.CANNOT_GAIN_DEF_TOKENS]) or (tok_t == CardData.CombatTokenType.OFFENSE and tok_tgt_side[S.CANNOT_GAIN_OFF_TOKENS])
					if not tok_suppressed:
						valid_options.append(sub_fx)
				else:
					valid_options.append(sub_fx)
			CardData.EffectType.GAIN_TOKEN_PER_SPECIFIC_DICE:
				var gt_tgt: Array = opp_side if target_type == 1 else side
				var gt_src_stat: int = CombatSchema.STAT_BY_POOL.get(int(sub_fx[Fx.POOL]), 0)
				var gt_tok_t: int = int(sub_fx[Fx.MAX_SPEND]) if sub_fx.size() > Fx.MAX_SPEND else 0
				var gt_mult: int = maxi(1, int(sub_fx[Fx.VALUE]))
				var gt_cap: int = int(sub_fx[Fx.MAX_VALUE]) if sub_fx.size() > Fx.MAX_VALUE else -1
				if not gt_tgt.is_empty() and gt_tgt[gt_src_stat] > 0:
					var gt_tot: int = int(gt_tgt[gt_src_stat]) * gt_mult
					if gt_cap > 0 and gt_tot > gt_cap:
						gt_tot = gt_cap
					var gt_ok: bool = true
					if gt_tok_t == CardData.CombatTokenType.OFFENSE and gt_tgt[S.CANNOT_GAIN_OFF_TOKENS]:
						gt_ok = false
					elif gt_tok_t == CardData.CombatTokenType.DEFENSE and gt_tgt[S.CANNOT_GAIN_DEF_TOKENS]:
						gt_ok = false
					elif gt_tok_t <= 0 and (gt_tot < 2 or gt_tgt[S.CANNOT_GAIN_OFF_TOKENS] or gt_tgt[S.CANNOT_GAIN_DEF_TOKENS]):
						gt_ok = false
					if gt_ok:
						valid_options.append(sub_fx)
			CardData.EffectType.GAIN_TOKENS_FOR_SPECIFIC_DICE_IN_EXCESS_TO_OPPONENT:
				var ge_tgt: Array = opp_side if target_type == 1 else side
				var ge_opp: Array = side if target_type == 1 else opp_side
				var ge_stat: int = CombatSchema.STAT_BY_POOL.get(int(sub_fx[Fx.POOL]), -1)
				var ge_tok: int = int(sub_fx[Fx.GAIN_TOKEN_TYPE]) if sub_fx.size() > Fx.GAIN_TOKEN_TYPE else 0
				if ge_stat != -1 and not ge_tgt.is_empty() and not ge_opp.is_empty():
					var ge_exc: int = int(ge_tgt[ge_stat]) - int(ge_opp[ge_stat])
					if ge_exc > 0:
						if ge_tok <= 0:
							if ge_exc >= 2 and not ge_tgt[S.CANNOT_GAIN_OFF_TOKENS] and not ge_tgt[S.CANNOT_GAIN_DEF_TOKENS]:
								valid_options.append(sub_fx)
						elif ge_tok == CardData.CombatTokenType.OFFENSE and not ge_tgt[S.CANNOT_GAIN_OFF_TOKENS]:
							valid_options.append(sub_fx)
						elif ge_tok == CardData.CombatTokenType.DEFENSE and not ge_tgt[S.CANNOT_GAIN_DEF_TOKENS]:
							valid_options.append(sub_fx)
			CardData.EffectType.GAIN_TOKENS_EQUAL_TO_HIGHEST_UNIT_MORALE:
				var hm_tgt: Array = opp_side if target_type == 1 else side
				var hm_tok: int = int(sub_fx[Fx.POOL])
				var hm_blk: bool = (hm_tok == CardData.CombatTokenType.OFFENSE and hm_tgt[S.CANNOT_GAIN_OFF_TOKENS]) or (hm_tok == CardData.CombatTokenType.DEFENSE and hm_tgt[S.CANNOT_GAIN_DEF_TOKENS])
				if not hm_blk:
					var hm_max: int = 0
					for u_hm in hm_tgt[S.UNITS]:
						if u_hm[U.HP] > 0 and int(u_hm[U.MORALE]) > hm_max:
							hm_max = int(u_hm[U.MORALE])
					if hm_max > 0:
						valid_options.append(sub_fx)
			CardData.EffectType.ROUT_SPECIFIC_TIER_UNIT_TO_GAIN_TOKENS:
				var rt_tier: int = int(sub_fx[Fx.SPECIFIC_UNIT_TIER]) if sub_fx.size() > Fx.SPECIFIC_UNIT_TIER else -1
				var rt_tok: int = int(sub_fx[Fx.GAIN_TOKEN_TYPE]) if sub_fx.size() > Fx.GAIN_TOKEN_TYPE else 0
				var rt_blk: bool = CombatUnitOps.is_damage_immunity_active(side) or CombatUnitOps.is_routing_lethal(side, opp_side) or (rt_tok == CardData.CombatTokenType.OFFENSE and side[S.CANNOT_GAIN_OFF_TOKENS]) or (rt_tok == CardData.CombatTokenType.DEFENSE and side[S.CANNOT_GAIN_DEF_TOKENS])
				if not rt_blk and rt_tier >= 0:
					for u_rt in side[S.UNITS]:
						if u_rt[U.HP] > 0 and not u_rt[U.ROUTED] and int(u_rt[U.TIER]) == rt_tier and not CombatUnitOps.is_unit_rout_protected(side, u_rt):
							valid_options.append(sub_fx)
							break
			CardData.EffectType.ROUT_UNIT_TO_RALLY_HIGHER_TIER:
				if not side[S.CANNOT_RALLY_OR_REINFORCE] and not CombatUnitOps.is_rout_destruction_active(opp_side):
					var rr_rout: Array = CombatUnitOps.find_lowest_tier_routable_unit(side)
					var rr_rally: Array = CombatUnitOps.find_highest_tier_routed_unit(side[S.UNITS])
					if not rr_rout.is_empty() and not rr_rally.is_empty() and int(rr_rally[U.TIER]) > int(rr_rout[U.TIER]):
						valid_options.append(sub_fx)
			CardData.EffectType.SPEND_DICE_TO_ROUT_ENEMY_MAX_TIER:
				var sr_m_cost: int = int(sub_fx[Fx.VALUE]) if int(sub_fx[Fx.VALUE]) > 0 else 1
				var sr_m_stat: int = CombatSchema.STAT_BY_POOL.get(int(sub_fx[Fx.POOL]), -1)
				var sr_m_tier: int = int(sub_fx[Fx.SPECIFIC_UNIT_TIER]) if sub_fx.size() > Fx.SPECIFIC_UNIT_TIER else 0
				if sr_m_stat != -1 and side[sr_m_stat] >= sr_m_cost and not (sr_m_stat == Stat.MORALE and side[S.CANNOT_GAIN_OR_SPEND_MORALE]) and not opp_side.is_empty():
					for u_srm in opp_side[S.UNITS]:
						if u_srm[U.HP] > 0 and not u_srm[U.ROUTED] and int(u_srm[U.TIER]) <= sr_m_tier and not CombatUnitOps.is_unit_rout_protected(opp_side, u_srm):
							valid_options.append(sub_fx)
							break
			CardData.EffectType.SPEND_DICE_TO_RETREAT_ENEMY_SPECIFIC_TIER:
				var sret_cost: int = int(sub_fx[Fx.VALUE]) if int(sub_fx[Fx.VALUE]) > 0 else 1
				var sret_stat: int = CombatSchema.STAT_BY_POOL.get(int(sub_fx[Fx.POOL]), -1)
				var sret_tier: int = int(sub_fx[Fx.SPECIFIC_UNIT_TIER]) if sub_fx.size() > Fx.SPECIFIC_UNIT_TIER else 0
				var sret_mode: int = int(sub_fx[Fx.DESTRUCTION_MODE]) if sub_fx.size() > Fx.DESTRUCTION_MODE else 0
				if sret_stat != -1 and side[sret_stat] >= sret_cost and not (sret_stat == Stat.MORALE and side[S.CANNOT_GAIN_OR_SPEND_MORALE]) and not opp_side.is_empty():
					for u_ret in opp_side[S.UNITS]:
						if u_ret[U.HP] <= 0 or int(u_ret[U.TIER]) != sret_tier:
							continue
						if sret_mode == 0 and u_ret[U.ROUTED]:
							continue
						if sret_mode == 1 and not u_ret[U.ROUTED]:
							continue
						if CombatUnitOps.is_unit_retreat_protected(opp_side, u_ret):
							continue
						valid_options.append(sub_fx)
						break
			CardData.EffectType.SPEND_ANY_DICE_TO_REMOVE_OPPONENT_DICE:
				var sad_src: int = CombatSchema.STAT_BY_POOL.get(int(sub_fx[Fx.POOL]), -1)
				var sad_opp: int = CombatSchema.STAT_BY_POOL.get(int(sub_fx[Fx.GAIN_DICE_TYPE]), -1)
				var sad_st = side[S.PARENT_STATE]
				var sad_ign: bool = (sad_opp == Stat.OFFENCE) and (CombatUnitOps.is_damage_immunity_active(side) or (sad_st != null and bool(sad_st[M.IGNORE_OFFENCE_DICE])))
				if not sad_ign and sad_src != -1 and sad_opp != -1 and not opp_side.is_empty() and opp_side[sad_opp] > 0 and side[sad_src] > 0 and not (sad_src == Stat.MORALE and side[S.CANNOT_GAIN_OR_SPEND_MORALE]):
					var sad_cap: int = int(sub_fx[Fx.VALUE]) if int(sub_fx[Fx.VALUE]) > 0 else 99
					var sad_eff: int = mini(int(side[sad_src]), mini(int(opp_side[sad_opp]), sad_cap))
					var sad_dup: bool = false
					for prev_sad in valid_options:
						if int(prev_sad[Fx.TYPE]) == CardData.EffectType.SPEND_ANY_DICE_TO_REMOVE_OPPONENT_DICE and int(prev_sad[Fx.POOL]) == int(sub_fx[Fx.POOL]) and int(prev_sad[Fx.GAIN_DICE_TYPE]) == int(sub_fx[Fx.GAIN_DICE_TYPE]):
							var prev_cap: int = int(prev_sad[Fx.VALUE]) if int(prev_sad[Fx.VALUE]) > 0 else 99
							if mini(int(side[sad_src]), mini(int(opp_side[sad_opp]), prev_cap)) == sad_eff:
								sad_dup = true
								break
					if not sad_dup:
						valid_options.append(sub_fx)
			CardData.EffectType.UNDIVIDED_DEVOTION_SPEND_TWO:
				if not side[S.CANNOT_GAIN_OR_SPEND_MORALE] and side[S.MORALE] >= 2 and not CombatUnitOps.is_damage_immunity_active(side) and not side[S.CANNOT_GAIN_DEF_TOKENS]:
					valid_options.append(sub_fx)
			CardData.EffectType.SPEND_MORALE_TO_REINFORCE_UNLESS_OPP_SPENDS:
				if not side[S.CANNOT_RALLY_OR_REINFORCE] and not side[S.CANNOT_GAIN_OR_SPEND_MORALE] and side[S.MORALE] >= 1:
					valid_options.append(sub_fx)
			CardData.EffectType.EMBRACE_THE_CHAOS_SELF_RETREAT:
				if CombatUnitOps.count_living_units(side) >= 2 and CombatUnitOps.has_any_retreatable_routed_unit(side):
					valid_options.append(sub_fx)
			CardData.EffectType.SWIFT_APPROACH_ABILITY:
				var sw_p: int = int(sub_fx[Fx.POOL])
				if not CombatUnitOps.is_damage_immunity_active(side):
					if sw_p == CardData.CombatTokenType.OFFENSE and not side[S.CANNOT_GAIN_OFF_TOKENS]:
						valid_options.append(sub_fx)
					elif sw_p == CardData.CombatTokenType.DEFENSE and not side[S.CANNOT_GAIN_DEF_TOKENS]:
						valid_options.append(sub_fx)
					elif sw_p <= 0 and not (side[S.CANNOT_GAIN_OFF_TOKENS] and side[S.CANNOT_GAIN_DEF_TOKENS]):
						valid_options.append(sub_fx)
			CardData.EffectType.ANCESTORS_ARE_WATCHING_SPAWN:
				var aw_p: int = int(sub_fx[Fx.POOL])
				var aw_both_blk: bool = side[S.CANNOT_GAIN_OFF_TOKENS] and side[S.CANNOT_GAIN_DEF_TOKENS]
				if aw_both_blk:
					if valid_options.is_empty():
						valid_options.append(sub_fx)
				elif aw_p == CardData.CombatTokenType.OFFENSE and not side[S.CANNOT_GAIN_OFF_TOKENS]:
					valid_options.append(sub_fx)
				elif aw_p == CardData.CombatTokenType.DEFENSE and not side[S.CANNOT_GAIN_DEF_TOKENS]:
					valid_options.append(sub_fx)
			CardData.EffectType.REROLL_ALL_TWO_POOLS:
				var r2_ctx: Array = opp_side if target_type == 1 else side
				var r2_s1: int = CombatSchema.STAT_BY_POOL.get(int(sub_fx[Fx.POOL]), -1)
				var r2_s2: int = CombatSchema.STAT_BY_POOL.get(int(sub_fx[Fx.GAIN_DICE_TYPE]), -1)
				if r2_s1 != -1 and r2_s2 != -1 and not r2_ctx.is_empty() and r2_ctx[r2_s1] > 0 and r2_ctx[r2_s2] > 0:
					valid_options.append(sub_fx)
			CardData.EffectType.DELAY_UNTIL_END_OF_DAMAGE_STEP:
				var de_inner = sub_fx[Fx.VALUE]
				var de_ok: bool = true
				if de_inner is Array and not de_inner.is_empty() and de_inner[0] is Array:
					var de0: Array = de_inner[0]
					if int(de0[Fx.TYPE]) == CardData.EffectType.CONVERT_DICE_TO_SPECIFIC_DICE:
						var de_stat: int = CombatSchema.STAT_BY_POOL.get(int(de0[Fx.POOL]), -1)
						if de_stat != -1 and side[de_stat] <= 0:
							de_ok = false
				if de_ok:
					valid_options.append(sub_fx)
			CardData.EffectType.SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS:
				var sp_stat: int = CombatSchema.STAT_BY_POOL.get(int(sub_fx[Fx.POOL]), 0)
				var sp_tok: int = int(sub_fx[Fx.GAIN_TOKEN_TYPE]) if sub_fx.size() > Fx.GAIN_TOKEN_TYPE else 0
				var sp_max: int = int(sub_fx[Fx.MAX_SPEND]) if sub_fx.size() > Fx.MAX_SPEND else -1
				var sp_blocked: bool = CombatUnitOps.is_damage_immunity_active(side) or (sp_stat == Stat.MORALE and side[S.CANNOT_GAIN_OR_SPEND_MORALE]) or (sp_tok == 2 and side[S.CANNOT_GAIN_DEF_TOKENS]) or (sp_tok == 1 and side[S.CANNOT_GAIN_OFF_TOKENS])
				if not sp_blocked and side[sp_stat] > 0:
					# Avoid duplicate 'Spend 1' vs 'Spend All' when pool has exactly 1 die
					if not (sp_max == 1 and side[sp_stat] == 1 and valid_options.size() > 0 and valid_options[0][Fx.TYPE] == CardData.EffectType.SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS and int(valid_options[0][Fx.POOL]) == int(sub_fx[Fx.POOL])):
						valid_options.append(sub_fx)
			CardData.EffectType.CONVERT_DICE_TO_RANDOM_DIFFERENT_DICE:
				var cr_ctx: Array = opp_side if target_type == 1 else side
				var cr_stat: int = CombatSchema.STAT_BY_POOL.get(int(sub_fx[Fx.POOL]), -1)
				if cr_stat != -1 and not cr_ctx.is_empty() and cr_ctx[cr_stat] > 0 and not (cr_stat == Stat.MORALE and cr_ctx[S.CANNOT_GAIN_OR_SPEND_MORALE]):
					valid_options.append(sub_fx)
			CardData.EffectType.CONVERT_DICE_TO_SPECIFIC_DICE:
				var target_ctx: Array = opp_side if target_type == 1 else side
				var src_pool: int = sub_fx[Fx.POOL]
				var src_stat: int = CombatSchema.STAT_BY_POOL.get(src_pool, -1)
				var conv_val: int = int(sub_fx[Fx.VALUE])
				var conv_gain_pool: int = int(sub_fx[Fx.GAIN_DICE_TYPE]) if sub_fx.size() > Fx.GAIN_DICE_TYPE else -1
				if src_stat == -1:
					if not target_ctx.is_empty():
						var gain_stat: int = CombatSchema.STAT_BY_POOL.get(conv_gain_pool, -1)
						var convertible: int = target_ctx[S.OFFENCE] + target_ctx[S.DEFENCE] + target_ctx[S.MORALE]
						if gain_stat != -1:
							convertible -= target_ctx[gain_stat]
						if convertible > 0:
							valid_options.append(sub_fx)
				elif not target_ctx.is_empty() and target_ctx[src_stat] > 0:
					# Avoid duplicate conversion counts when effective converted dice is identical (e.g. Convert 4 vs 2 vs 1)
					var eff_conv: int = mini(conv_val, int(target_ctx[src_stat]))
					var dup_conv: bool = false
					for prev_opt in valid_options:
						if int(prev_opt[Fx.TYPE]) == CardData.EffectType.CONVERT_DICE_TO_SPECIFIC_DICE and int(prev_opt[Fx.TARGET]) == target_type and int(prev_opt[Fx.POOL]) == int(src_pool) and int(prev_opt[Fx.GAIN_DICE_TYPE]) == int(conv_gain_pool):
							if mini(int(prev_opt[Fx.VALUE]), int(target_ctx[src_stat])) == eff_conv:
								dup_conv = true
								break
					if not dup_conv:
						valid_options.append(sub_fx)
			CardData.EffectType.STEAL_SPECIFIC_DICE:
				var st_stat: int = CombatSchema.STAT_BY_POOL.get(int(sub_fx[Fx.POOL]), -1)
				if st_stat != -1 and not opp_side.is_empty() and opp_side[st_stat] > 0:
					# Under Crucible of Malediction, avoid stealing Morale if opponent has Offense or Defense dice to steal instead
					if not (st_stat == Stat.MORALE and side[S.CANNOT_GAIN_OR_SPEND_MORALE] and (opp_side[S.OFFENCE] > 0 or opp_side[S.DEFENCE] > 0)):
						valid_options.append(sub_fx)
			CardData.EffectType.GAIN_OFFENSE_EQUAL_TO_MAX_UNROUTED_TIER:
				if not side[S.CANNOT_GAIN_OFF_TOKENS] and not CombatUnitOps.is_damage_immunity_active(side):
					var max_ut: int = 0
					for u in side[S.UNITS]:
						if u[U.HP] > 0 and not u[U.ROUTED] and u[U.TIER] > max_ut:
							max_ut = u[U.TIER]
					if max_ut >= 1:
						valid_options.append(sub_fx)
			CardData.EffectType.GAIN_OFF_AND_DEF_TOKENS:
				if not CombatUnitOps.is_damage_immunity_active(side) and not (side[S.CANNOT_GAIN_OFF_TOKENS] and side[S.CANNOT_GAIN_DEF_TOKENS]):
					valid_options.append(sub_fx)
			CardData.EffectType.SPEND_ANY_DIE_TO_RALLY:
				if not side[S.CANNOT_RALLY_OR_REINFORCE] and CombatUnitOps.has_any_routed_units(side) and CombatEffectsGeneric.get_spendable_dice_count(side) >= 1:
					valid_options.append(sub_fx)
			CardData.EffectType.ECSTATIC_CARNAGE_SPEND_FOR_DIE_AND_TOKEN:
				var ec_tok: int = int(sub_fx[Fx.GAIN_TOKEN_TYPE]) if sub_fx.size() > Fx.GAIN_TOKEN_TYPE else 0
				var ec_tok_blk: bool = (ec_tok == CardData.CombatTokenType.OFFENSE and side[S.CANNOT_GAIN_OFF_TOKENS]) or (ec_tok == CardData.CombatTokenType.DEFENSE and side[S.CANNOT_GAIN_DEF_TOKENS])
				if not ec_tok_blk and not CombatUnitOps.is_damage_immunity_active(side) and CombatEffectsGeneric.get_spendable_dice_count(side) >= 1:
					valid_options.append(sub_fx)
			CardData.EffectType.SANCTIFIED_CHARGE_STEP:
				var sc_pool: int = int(sub_fx[Fx.POOL])
				if sc_pool <= 0:
					if CombatUnitOps.get_dice_headroom(side) > 0:
						valid_options.append(sub_fx)
				else:
					var sc_stat: int = CombatSchema.STAT_BY_POOL.get(sc_pool, -1)
					if sc_stat != -1 and side[sc_stat] > 0:
						valid_options.append(sub_fx)
			CardData.EffectType.HOLY_TRINITY_GENERAL_ABILITY:
				if not opp_side.is_empty() and opp_side[S.OFFENCE] > 0:
					valid_options.append(sub_fx)
			CardData.EffectType.SPEND_DEF_OR_MORALE_TO_REMOVE_OPP_OFFENCE:
				var dm_st = side[S.PARENT_STATE]
				var dm_ign: bool = dm_st != null and bool(dm_st[M.IGNORE_OFFENCE_DICE])
				if not opp_side.is_empty() and opp_side[S.OFFENCE] > 0 and not CombatUnitOps.is_damage_immunity_active(side) and not dm_ign:
					var dm_pool: int = int(sub_fx[Fx.POOL])
					var dm_max: int = int(sub_fx[Fx.VALUE]) if int(sub_fx[Fx.VALUE]) > 0 else 99
					var avail_m: int = 0 if side[S.CANNOT_GAIN_OR_SPEND_MORALE] else int(side[S.MORALE])
					var avail_d: int = side[S.DEFENCE]
					var dm_ok: bool = false
					if dm_pool == CardData.DicePoolType.MORALE:
						var can_m: int = mini(opp_side[S.OFFENCE], avail_m)
						dm_ok = (can_m >= 1) and not (dm_max == 1 and can_m == 1)
					elif dm_pool == CardData.DicePoolType.DEFENSE:
						var can_d: int = mini(opp_side[S.OFFENCE], avail_d)
						dm_ok = (can_d >= 1) and not (dm_max == 1 and can_d == 1)
					else:
						# Both Morale + Defense only adds a distinct choice when BOTH pools are spendable and needed
						dm_ok = (avail_m > 0 and avail_d > 0 and opp_side[S.OFFENCE] >= 2)
					if dm_ok:
						valid_options.append(sub_fx)
			CardData.EffectType.SPEND_ANY_DICE_TO_DESTROY_SPECIFIC_TIER:
				var sd_cost: int = int(sub_fx[Fx.VALUE]) if int(sub_fx[Fx.VALUE]) > 0 else 2
				var sd_tier: int = int(sub_fx[Fx.SPECIFIC_UNIT_TIER]) if sub_fx.size() > Fx.SPECIFIC_UNIT_TIER else 0
				if CombatEffectsGeneric.get_spendable_dice_count(side) >= sd_cost and not opp_side.is_empty() and CombatUnitOps.has_destroyable_unit_of_tier(opp_side, sd_tier):
					valid_options.append(sub_fx)
			CardData.EffectType.SPEND_SPECIFIC_DICE_TO_SPAWN_REINFORCEMENT:
				var sr_cost: int = int(sub_fx[Fx.VALUE]) if int(sub_fx[Fx.VALUE]) > 0 else 1
				var sr_stat: int = CombatSchema.STAT_BY_POOL.get(int(sub_fx[Fx.POOL]), -1)
				if not side[S.CANNOT_RALLY_OR_REINFORCE] and sr_stat != -1 and side[sr_stat] >= sr_cost and not (sr_stat == Stat.MORALE and side[S.CANNOT_GAIN_OR_SPEND_MORALE]):
					valid_options.append(sub_fx)
			CardData.EffectType.ARMOURED_IN_FAITH_UNIT_ABILITY:
				if not opp_side.is_empty() and side[S.MORALE] > opp_side[S.MORALE] and CombatUnitOps.has_any_routable_units(opp_side):
					valid_options.append(sub_fx)
			CardData.EffectType.DRAW_COMBAT_CARDS:
				if not side[S.DECK].is_empty():
					valid_options.append(sub_fx)
			CardData.EffectType.PLAY_RANDOM_CARD_DO_NOT_RESOLVE_ABILITIES:
				if not side[S.HAND].is_empty():
					valid_options.append(sub_fx)
			CardData.EffectType.SKITARII_RANGERS_GENERAL_ABILITY:
				var sk_st = side[S.PARENT_STATE]
				if sk_st != null and int(sk_st[M.ROUND_INDEX]) >= 1:
					var prev_cid: int = int(side[S.PLAY_AREA][int(sk_st[M.ROUND_INDEX]) - 1])
					var c_db: Dictionary = sk_st[M.CARD_DB]
					if prev_cid != 0 and prev_cid != card_id and c_db.has(prev_cid):
						for pfx in c_db[prev_cid][CardField.EFFECTS]:
							if pfx[Fx.ABILITY_BLOCK] == AbilityBlock.GENERAL and EFFECT_RESOLVERS.has(pfx[Fx.TYPE]):
								valid_options.append(sub_fx)
								break
			CardData.EffectType.SIPHONED_VIGOUR_COPY_UNIT_OR_GAIN_DICE:
				var sv_st = side[S.PARENT_STATE]
				if sv_st != null and int(sv_st[M.ROUND_INDEX]) >= 1:
					var prev_cid: int = int(side[S.PLAY_AREA][int(sv_st[M.ROUND_INDEX]) - 1])
					var c_db: Dictionary = sv_st[M.CARD_DB]
					if prev_cid != 0 and c_db.has(prev_cid) and int(c_db[prev_cid][CardField.TIER]) <= CardData.CardTier.TIER_2:
						for pfx in c_db[prev_cid][CardField.EFFECTS]:
							if pfx[Fx.ABILITY_BLOCK] == AbilityBlock.UNIT and EFFECT_RESOLVERS.has(pfx[Fx.TYPE]):
								valid_options.append(sub_fx)
								break
			CardData.EffectType.CONDITIONAL:
				# Optional composite bundle (e.g. C.optional([...])): skip if its cost/payoff is invalid or suicidal
				var inner_list = sub_fx[Fx.VALUE]
				var bundle_valid: bool = true
				var has_non_token_payoff: bool = false
				var has_spawn_reinf: bool = false
				if inner_list is Array:
					for scan_fx in inner_list:
						if not scan_fx is Array or scan_fx.is_empty():
							continue
						var stype: int = int(scan_fx[Fx.TYPE])
						if stype == CardData.EffectType.SPAWN_REINFORCEMENT_TOKEN:
							has_spawn_reinf = true
							has_non_token_payoff = true
						elif stype in [
							CardData.EffectType.RALLY,
							CardData.EffectType.SPAWN_UNIT,
							CardData.EffectType.GAIN_DICE,
							CardData.EffectType.GAIN_SPECIFIC_DICE,
							CardData.EffectType.CONVERT_DICE_TO_SPECIFIC_DICE,
							CardData.EffectType.PROTECT_UNIT_FROM_ROUT_AND_RETREAT,
							CardData.EffectType.PROTECT_UNIT_FROM_ABILITY_DESTRUCTION,
							CardData.EffectType.ALL_UNITS_GAIN_DAMAGE_IMMUNITY_THIS_ROUND,
							CardData.EffectType.ROUT_LOWEST_TIER_OR_SPEND_DICE,
						]:
							has_non_token_payoff = true
						elif stype == CardData.EffectType.ROUT_LOWEST_TIER and int(scan_fx[Fx.TARGET]) == CardData.TargetType.OPPONENT:
							has_non_token_payoff = true
					for inner_fx in inner_list:
						if not inner_fx is Array or inner_fx.is_empty():
							continue
						var itype: int = int(inner_fx[Fx.TYPE])
						if itype == CardData.EffectType.DESTROY_LOWEST_TIER:
							if int(inner_fx[Fx.TARGET]) == CardData.TargetType.SELF:
								if not has_spawn_reinf and CombatUnitOps.count_living_units(side) < 2:
									bundle_valid = false
									break
								elif CombatUnitOps.count_living_units(side) < 1:
									bundle_valid = false
									break
							elif CombatUnitOps.find_highest_tier_destroyable_unit(opp_side).is_empty():
								bundle_valid = false
								break
						elif itype == CardData.EffectType.SPAWN_REINFORCEMENT_TOKEN:
							if side[S.CANNOT_RALLY_OR_REINFORCE]:
								bundle_valid = false
								break
						elif itype == CardData.EffectType.RALLY:
							if side[S.CANNOT_RALLY_OR_REINFORCE] or not CombatUnitOps.has_any_routed_units(side):
								bundle_valid = false
								break
						elif itype == CardData.EffectType.GAIN_OR_LOSE_COMBAT_TOKENS and int(inner_fx[Fx.TARGET]) == CardData.TargetType.SELF and int(inner_fx[Fx.VALUE]) > 0:
							if not has_non_token_payoff:
								var itok: int = CombatUnitOps.validate_token_type(int(inner_fx[Fx.POOL]))
								if CombatUnitOps.is_damage_immunity_active(side) or (itok == CardData.CombatTokenType.OFFENSE and side[S.CANNOT_GAIN_OFF_TOKENS]) or (itok == CardData.CombatTokenType.DEFENSE and side[S.CANNOT_GAIN_DEF_TOKENS]):
									bundle_valid = false
									break
						elif itype == CardData.EffectType.LOSE_SPECIFIC_DICE and int(inner_fx[Fx.TARGET]) == CardData.TargetType.SELF:
							var istat: int = CombatSchema.STAT_BY_POOL.get(int(inner_fx[Fx.POOL]), -1)
							if istat == -1 or side[istat] < int(inner_fx[Fx.VALUE]) or (istat == Stat.MORALE and side[S.CANNOT_GAIN_OR_SPEND_MORALE]):
								bundle_valid = false
								break
						elif itype == CardData.EffectType.ROUT_LOWEST_TIER:
							var is_opp_rt: bool = (int(inner_fx[Fx.TARGET]) == CardData.TargetType.OPPONENT)
							var rt_ctx: Array = opp_side if is_opp_rt else side
							if rt_ctx.is_empty() or not CombatUnitOps.has_any_routable_units(rt_ctx):
								bundle_valid = false
								break
							if not is_opp_rt and CombatUnitOps.is_routing_lethal(side, opp_side) and CombatUnitOps.count_living_units(side) < 2:
								bundle_valid = false
								break
						elif itype == CardData.EffectType.RETREAT_LOWEST_TIER:
							if int(inner_fx[Fx.TARGET]) == CardData.TargetType.SELF:
								if CombatUnitOps.count_living_units(side) < 2 or not CombatUnitOps.has_any_retreatable_routed_unit(side):
									bundle_valid = false
									break
						elif itype == CardData.EffectType.PROTECT_UNIT_FROM_ABILITY_DESTRUCTION:
							if side[S.ALL_UNITS_NO_ABILITY_DESTROY] or CombatUnitOps.count_living_units(side) == 0:
								bundle_valid = false
								break
						elif itype == CardData.EffectType.PROTECT_UNIT_FROM_ROUT_AND_RETREAT:
							if CombatUnitOps.count_living_units(side) == 0:
								bundle_valid = false
								break
						elif itype == CardData.EffectType.SPEND_SPECIFIC_DICE_TO_GAIN_TOKENS:
							var s_stat: int = CombatSchema.STAT_BY_POOL.get(int(inner_fx[Fx.POOL]), 0)
							var s_tok: int = int(inner_fx[Fx.GAIN_TOKEN_TYPE]) if inner_fx.size() > Fx.GAIN_TOKEN_TYPE else 0
							if CombatUnitOps.is_damage_immunity_active(side) or side[s_stat] <= 0 or (s_stat == Stat.MORALE and side[S.CANNOT_GAIN_OR_SPEND_MORALE]) or (s_tok == 1 and side[S.CANNOT_GAIN_OFF_TOKENS]) or (s_tok == 2 and side[S.CANNOT_GAIN_DEF_TOKENS]):
								bundle_valid = false
								break
				if bundle_valid:
					valid_options.append(sub_fx)
			_:
				valid_options.append(sub_fx)

	var final_pool: Array = valid_options if not valid_options.is_empty() else options
	var rng: RandomNumberGenerator = CombatSchema.get_rng(side)
	var chosen_sub_fx = null
	var parent_state = side[S.PARENT_STATE]

	if valid_options.is_empty() or final_pool.size() == 1:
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
			var ign_off: bool = parent_state[M.IGNORE_OFFENCE_DICE]
			var my_off_d: int = 0 if ign_off else int(side[S.OFFENCE])
			var opp_off_d: int = 0 if ign_off else int(opp_side[S.OFFENCE])
			var my_off: int = my_off_d + my_icons[IconSlot.OFFENCE] + token_pools[side_id * 2]
			var my_def: int = side[S.DEFENCE] + my_icons[IconSlot.DEFENCE] + token_pools[side_id * 2 + 1]
			var opp_off: int = opp_off_d + opp_icons[IconSlot.OFFENCE] + token_pools[(1 - side_id) * 2]
			var opp_def: int = opp_side[S.DEFENCE] + opp_icons[IconSlot.DEFENCE] + token_pools[(1 - side_id) * 2 + 1]
			var est_dmg_to_me: int = maxi(0, opp_off - my_def)
			var est_dmg_to_opp: int = maxi(0, my_off - opp_def)
			var should_activate: bool = (est_dmg_to_me > est_dmg_to_opp) and not CombatUnitOps.is_routing_lethal(side, opp_side)
			if not should_activate and r_idx == 2 and est_dmg_to_me > 0 and not CombatUnitOps.is_routing_lethal(side, opp_side):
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


static func _fx_is_stochastic(fx_arr: Array) -> bool:
	if fx_arr.is_empty():
		return false
	var ot: int = int(fx_arr[Fx.TYPE])
	match ot:
		CardData.EffectType.REROLL, \
		CardData.EffectType.REROLL_ALL_SPECIFIC_DICE, \
		CardData.EffectType.REROLL_SPLIT_TWO_POOLS, \
		CardData.EffectType.REROLL_ALL_TWO_POOLS, \
		CardData.EffectType.REROLL_ALL_DICE_AND_GAIN_MATCHING_TOKENS, \
		CardData.EffectType.GAIN_DICE, \
		CardData.EffectType.LOSE_DICE, \
		CardData.EffectType.CONVERT_DICE_TO_RANDOM_DIFFERENT_DICE, \
		CardData.EffectType.PLAY_RANDOM_CARD_AND_RESOLVE_ABILITIES, \
		CardData.EffectType.PLAY_RANDOM_CARD_DO_NOT_RESOLVE_ABILITIES, \
		CardData.EffectType.DRAW_COMBAT_CARDS, \
		CardData.EffectType.DISCARD_OPPONENT_TOP_DECK_CARD_AND_GAIN_ICON_AS_DICE, \
		CardData.EffectType.HOLY_TRINITY_GENERAL_ABILITY, \
		CardData.EffectType.SANCTIFIED_CHARGE_STEP, \
		CardData.EffectType.LOSE_DICE_MORALE_FIRST, \
		CardData.EffectType.EMBRACE_THE_CHAOS_SELF_RETREAT, \
		CardData.EffectType.ANCESTORS_ARE_WATCHING_SPAWN, \
		CardData.EffectType.SKITARII_RANGERS_GENERAL_ABILITY, \
		CardData.EffectType.SIPHONED_VIGOUR_COPY_UNIT_OR_GAIN_DICE:
			return true
		CardData.EffectType.CONDITIONAL, CardData.EffectType.CHOICE:
			var inner = fx_arr[Fx.VALUE]
			if inner is Array:
				for sub in inner:
					if sub is Array and _fx_is_stochastic(sub):
						return true
			if fx_arr.size() > Fx.ELSE_CHOICES and fx_arr[Fx.ELSE_CHOICES] is Array:
				for sub_e in fx_arr[Fx.ELSE_CHOICES]:
					if sub_e is Array and _fx_is_stochastic(sub_e):
						return true
	return false


## Tier 3 CRN selector for C.choice / C.optional options during live Gate 1 resolution.
static func _select_choice_via_tier3(state: Array, token_pools: Array, side_id: int, card_id: int, units_valid: bool, options: Array, ctx: Array, on_event: Callable) -> Array:
	var opt_count: int = options.size()
	var round_index: int = int(state[M.ROUND_INDEX])
	var card_db: Dictionary = state[M.CARD_DB]
	var opp_id: int = 1 - side_id
	var is_atk: bool = (side_id == Side.ATTACKER)
	var can_peek_opp: bool = (is_atk and (card_id == CardBuilder.CardID.SM_RECONNAISSANCE or card_id == CardBuilder.CardID.IG_SENTINEL_RECONNAISSANCE or state[side_id][S.CAN_PEEK_OPP_FACEDOWN]))

	var scratch = state[M.AI_SCRATCH_RNGS]
	var world_rng: RandomNumberGenerator = scratch[0]
	var rollout_rng: RandomNumberGenerator = scratch[1]
	var rollout_scratch: Array = scratch[2]
	world_rng.seed = CombatSchema.rand_seed(state[M.RNG])

	var worlds: int = TIER3_WORLDS_LOGGED if on_event.is_valid() else TIER3_WORLDS_MASS
	if not is_atk and round_index == 2:
		var any_stochastic: bool = false
		for opt in options:
			if opt is Array and _fx_is_stochastic(opt):
				any_stochastic = true
				break
		if not any_stochastic and ctx != null:
			var ordered_fx: Array = ctx[2]
			var next_idx: int = int(ctx[3])
			for j in range(next_idx, ordered_fx.size()):
				if ordered_fx[j] is Array and (int(ordered_fx[j][Fx.TYPE]) == CardData.EffectType.CHOICE or _fx_is_stochastic(ordered_fx[j])):
					any_stochastic = true
					break
		worlds = 2 if any_stochastic else 1

	var totals := PackedFloat32Array()
	totals.resize(opt_count)
	totals.fill(0.0)
	var opt_wins := PackedInt32Array()
	opt_wins.resize(opt_count)
	opt_wins.fill(0)
	var rollout_token_pools: Array = rollout_scratch[ScratchSlot.TOKEN_POOLS]
	var empty_cb := Callable()
	var worlds_done: int = 0

	for w in range(worlds):
		var world_cfg: Array = _build_tier3_world(state, side_id, round_index, can_peek_opp, world_rng)
		var sampled_my_deck: Array = world_cfg[0]
		var sampled_opp_hand: Array = world_cfg[1]
		var sampled_opp_deck: Array = world_cfg[2]
		var sampled_def_play_cid: int = int(world_cfg[3])
		var sim_seed: int = int(world_cfg[4])

		for opt_i in range(opt_count):
			var cand_fx: Array = options[opt_i]
			rollout_rng.seed = sim_seed

			var clone: Array = CombatSchema.copy_state_into(rollout_scratch, state, rollout_rng, token_pools)
			clone[side_id][S.DECK].assign(sampled_my_deck)
			clone[opp_id][S.HAND].assign(sampled_opp_hand)
			clone[opp_id][S.DECK].assign(sampled_opp_deck)
			if sampled_def_play_cid != -1:
				clone[Side.DEFENDER][S.PLAY_AREA][round_index] = sampled_def_play_cid
				clone[Side.DEFENDER][S.UNIT_ABILITIES_UNLOCKED][round_index] = false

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
		var peek_tag: String = " | Peek" if can_peek_opp else ""
		on_event.call("ability_triggered", [card_id, " [AI Choice %s%s | %dw] %s" % [CombatSchema.ROLE_NAMES[side_id], peek_tag, worlds_done, " vs ".join(parts)], "zap_icon"])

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
	var rollout_scratch: Array = scratch[2]
	world_rng.seed = CombatSchema.rand_seed(state[M.RNG])

	var worlds: int = TIER3_WORLDS_LOGGED if on_event.is_valid() else TIER3_WORLDS_MASS
	if not is_atk and round_index == 2:
		if action_mode == HandPlayAction.APPEND_ICONS_ONLY or action_mode == HandPlayAction.SWAP_FACEUP_ICONS_ONLY or action_mode == HandPlayAction.DISCARD_FOR_ICONS or action_mode == HandPlayAction.DISCARD_FOR_TOKENS:
			worlds = 1
		else:
			worlds = mini(worlds, 2)

	var totals := PackedFloat32Array()
	totals.resize(cand_count)
	totals.fill(0.0)
	var cand_wins := PackedInt32Array()
	cand_wins.resize(cand_count)
	cand_wins.fill(0)
	var rollout_token_pools: Array = rollout_scratch[ScratchSlot.TOKEN_POOLS]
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

			var clone: Array = CombatSchema.copy_state_into(rollout_scratch, state, rollout_rng, token_pools)
			var clone_side: Array = clone[side_id]
			clone_side[S.DECK].assign(sampled_my_deck)
			clone[opp_id][S.HAND].assign(sampled_opp_hand)
			clone[opp_id][S.DECK].assign(sampled_opp_deck)
			if sampled_def_play_cid != -1:
				clone[Side.DEFENDER][S.PLAY_AREA][round_index] = sampled_def_play_cid
				clone[Side.DEFENDER][S.UNIT_ABILITIES_UNLOCKED][round_index] = false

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
					HandPlayAction.EMPERORS_SPEAR_PLAY:
						for u_sp in clone_side[S.UNITS]:
							if u_sp[U.HP] > 0 and u_sp[U.TYPE] != CardData.UnitType.TRAJANN_VALORIS and not CombatUnitOps.is_unit_retreat_protected(clone_side, u_sp):
								CombatUnitOps.retreat_unit(u_sp, "", empty_cb, clone_side)
						CombatUnitOps.add_card_to_play_area(clone_side, cand_cid, -1)
						_resolve_instant_ability(cand_cid, card_db, rollout_token_pools, side_id, clone, empty_cb)
					HandPlayAction.DISCARD_FOR_TOKENS:
						CombatUnitOps.add_specific_card_to_combat_deck(clone_side, cand_cid, rollout_rng)
						CombatUnitOps.gain_or_lose_tokens(rollout_token_pools, side_id, target_slot >> 8, target_slot & 0xFF, false, clone, true, empty_cb)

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
			var cname: String = "Keep Unit Ability" if action_mode == HandPlayAction.CHANGE_OF_PLANS_DEFEND else "Pass"
			if c_h != -2:
				var cid: int = int(my_hand[c_h])
				cname = str(raw_db[cid].card_name) if raw_db.has(cid) else str(cid)
			ranked.append([totals[c_i] * inv_w, cname])
		ranked.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
		var parts: PackedStringArray = PackedStringArray()
		for entry in ranked:
			parts.append("%s (%.2f)" % [entry[1], entry[0]])
		var peek_tag: String = " | Peek" if can_peek_opp else ""
		var action_lbl: String = "AI Discard" if (action_mode == HandPlayAction.DISCARD_FOR_ICONS or action_mode == HandPlayAction.DISCARD_FOR_TOKENS) else ("AI Swap" if action_mode == HandPlayAction.SWAP_FACEUP_ICONS_ONLY else "AI Play")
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

	# 1. Check for playable combat cards in hand BEFORE retreating any unit!
	var hand: Array = side[S.HAND]
	var eligible_indices: Array[int] = []
	for i in range(hand.size()):
		if hand[i] != card_id:
			eligible_indices.append(i)

	if eligible_indices.is_empty():
		if has_log:
			on_event.call("ability_triggered", [card_id, " No other combat cards in hand to play (no units retreated).", "skip_icon"])
		return

	var pick_idx: int = -1
	var used_tier3: bool = false
	if not parent_state[M.IS_ROLLOUT]:
		var my_ai_worlds: int = int(parent_state[M.ATK_AI_WORLDS]) if side_id == Side.ATTACKER else int(parent_state[M.DEF_AI_WORLDS])
		var active_ctx = parent_state[M.ACTIVE_RESOLVE_CTX]
		if my_ai_worlds > 0 and active_ctx != null:
			pick_idx = _select_hand_card_via_tier3(parent_state, token_pools, side_id, card_id, HandPlayAction.EMPERORS_SPEAR_PLAY, -1, active_ctx, on_event, true, card_id)
			used_tier3 = true

	if used_tier3:
		if pick_idx == -2:
			if has_log:
				on_event.call("ability_triggered", [card_id, " Tactical Choice: %s elected to keep their army intact instead of activating The Emperor's Spear." % CombatSchema.ROLE_NAMES[side_id], "brain_icon"])
			return
	else:
		# Fast / Rollout fallback: decline retreating a healthy unrouted companion unit unless holding Praise to the Emperor on R1-2
		var has_unrouted_companion: bool = false
		for u_chk in side[S.UNITS]:
			if u_chk[U.HP] > 0 and not u_chk[U.ROUTED] and u_chk[U.TYPE] != CardData.UnitType.TRAJANN_VALORIS:
				has_unrouted_companion = true
				break
		if has_unrouted_companion:
			var praise_idx: int = -1
			if int(parent_state[M.ROUND_INDEX]) < 2:
				for ei in eligible_indices:
					if int(hand[ei]) == CardBuilder.CardID.CUSTODES_PRAISE_TO_THE_EMPEROR:
						praise_idx = ei
						break
			if praise_idx != -1:
				pick_idx = praise_idx
			else:
				if has_log:
					on_event.call("ability_triggered", [card_id, " The Emperor's Spear skipped: Keeping healthy companion unit in combat.", "skip_icon"])
				return
		else:
			pick_idx = eligible_indices[0] if eligible_indices.size() == 1 else eligible_indices[CombatSchema.rand_index(eligible_indices.size(), parent_state[M.RNG])]

	if pick_idx < 0:
		return

	# 2. Retreat all living friendly units that are not Trajann Valoris (skipping retreat-protected units)
	var retreated_names: Array[String] = []
	for unit in side[S.UNITS]:
		if unit[U.HP] > 0 and unit[U.TYPE] != CardData.UnitType.TRAJANN_VALORIS and not CombatUnitOps.is_unit_retreat_protected(side, unit):
			if has_log:
				retreated_names.append(unit[U.NAME])
			CombatUnitOps.retreat_unit(unit, self_role, on_event, side)

	if has_log and not retreated_names.is_empty():
		on_event.call("ability_triggered", [card_id, " Trajann Valoris steps forward! Retreated: [%s]" % ", ".join(retreated_names), "retreat_icon"])

	# 3. Play chosen card from hand and resolve its abilities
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
			pick_idx = _select_hand_card_via_tier3(parent_state, token_pools, side_id, card_id, HandPlayAction.CHANGE_OF_PLANS_DEFEND, -1, active_ctx, on_event, true)
			used_tier3 = true

	if used_tier3:
		if pick_idx == -2:
			if has_log:
				var keep_msg: String = "Keeping Unit ability instead of playing another card." if units_valid else "Passing to preserve hand cards."
				on_event.call("ability_triggered", [card_id, " Change of Plans: %s" % keep_msg, "brain_icon"])
			return
	else:
		# Fast fallback (Random mode & inside rollouts): keep Unit ability when under dice cap or when hand-starved for future rounds
		var rounds_left_after: int = 2 - int(parent_state[M.ROUND_INDEX])
		if hand.size() <= rounds_left_after or (units_valid and not CombatUnitOps.has_reached_max_dice(side)):
			if has_log:
				on_event.call("ability_triggered", [card_id, " Change of Plans: Keeping Unit ability / preserving hand cards.", "brain_icon"])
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


static func _execute_play_random_card_do_not_resolve_abilities(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state = side[S.PARENT_STATE]
	if parent_state == null: return

	var hand: Array = side[S.HAND]
	if hand.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Play failed: No cards remaining in hand.", "x_icon"])
		return

	var pick_idx: int = -1
	# fx[Fx.VALUE] == 1 means chosen inside an outer C.choice (e.g. DE Winged Strike Unit), so do not allow a no-op pass here
	var allow_pass_play: bool = (int(fx[Fx.VALUE]) != 1) and (int(parent_state[M.ROUND_INDEX]) < 2)
	if not parent_state[M.IS_ROLLOUT]:
		var my_ai_worlds: int = int(parent_state[M.ATK_AI_WORLDS]) if side_id == Side.ATTACKER else int(parent_state[M.DEF_AI_WORLDS])
		var active_ctx = parent_state[M.ACTIVE_RESOLVE_CTX]
		if my_ai_worlds > 0 and active_ctx != null:
			pick_idx = _select_hand_card_via_tier3(parent_state, token_pools, side_id, card_id, HandPlayAction.APPEND_ICONS_ONLY, -1, active_ctx, on_event, allow_pass_play)
			if pick_idx == -2:
				if on_event.is_valid():
					on_event.call("ability_triggered", [card_id, " Tactical Choice: %s elected to keep their hand card instead of playing icons-only." % CombatSchema.ROLE_NAMES[side_id], "brain_icon"])
				return

	if pick_idx == -1:
		pick_idx = 0 if hand.size() == 1 else CombatSchema.rand_index(hand.size(), parent_state[M.RNG])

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

	# Allow drawing any faceup combat card (including Teleport Crest itself on Round 1!)
	var slot_idx: int = CombatUnitOps.find_faceup_card_with_least_icons(side, card_db, -1, rng)
	if slot_idx == -1:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Swap skipped: No faceup combat cards available to draw.", "skip_icon"])
		return

	var hand_pick_idx: int = -1
	var used_tier3: bool = false
	if not parent_state[M.IS_ROLLOUT]:
		var my_ai_worlds: int = int(parent_state[M.ATK_AI_WORLDS]) if side_id == Side.ATTACKER else int(parent_state[M.DEF_AI_WORLDS])
		var active_ctx = parent_state[M.ACTIVE_RESOLVE_CTX]
		if my_ai_worlds > 0 and active_ctx != null:
			hand_pick_idx = _select_hand_card_via_tier3(parent_state, token_pools, side_id, card_id, HandPlayAction.SWAP_FACEUP_ICONS_ONLY, slot_idx, active_ctx, on_event, true)
			used_tier3 = true

	if used_tier3:
		if hand_pick_idx == -2:
			if on_event.is_valid():
				on_event.call("ability_triggered", [card_id, " Tactical Choice: %s elected not to swap a faceup combat card." % CombatSchema.ROLE_NAMES[side_id], "brain_icon"])
			return
	else:
		var cur_cid: int = int(side[S.PLAY_AREA][slot_idx])
		var cur_entry = card_db.get(cur_cid, [0, 0, 0])
		var cur_icons: int = int(cur_entry[CardField.OFFENCE]) + int(cur_entry[CardField.DEFENCE]) + int(cur_entry[CardField.MORALE])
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
		# Avoid strictly downgrading faceup icons in Fast / Rollout fallback (especially on Round 3)
		if current_round == 2 and max_hand_icons <= cur_icons:
			if on_event.is_valid():
				on_event.call("ability_triggered", [card_id, " Swap skipped: No hand card improves faceup icons on Round 3.", "skip_icon"])
			return
		hand_pick_idx = best_hand_indices[0] if best_hand_indices.size() == 1 else best_hand_indices[CombatSchema.rand_index(best_hand_indices.size(), rng)]

	if hand_pick_idx < 0:
		return

	var played_card_id: int = int(hand.pop_at(hand_pick_idx))
	var play_area: Array = side[S.PLAY_AREA]
	var drawn_card_id: int = int(play_area[slot_idx])
	play_area[slot_idx] = played_card_id
	hand.append(drawn_card_id)

	if on_event.is_valid():
		on_event.call("ability_triggered", [played_card_id, " %s drew a faceup card (#%d) to hand and played this card faceup (icons only)." % [CombatSchema.ROLE_NAMES[side_id], drawn_card_id], "cards_played_icon"])


static func _execute_discard_hand_card_for_tokens(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state = side[S.PARENT_STATE]
	if parent_state == null: return

	var hand: Array = side[S.HAND]
	if hand.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Discard skipped: No cards remaining in hand.", "skip_icon"])
		return

	var tok_type: int = CombatUnitOps.validate_token_type(int(fx[Fx.POOL]))
	var tok_amt: int = int(fx[Fx.VALUE]) if int(fx[Fx.VALUE]) > 0 else 2
	var suppressed: bool = CombatUnitOps.is_damage_immunity_active(side) or (tok_type == CardData.CombatTokenType.OFFENSE and side[S.CANNOT_GAIN_OFF_TOKENS]) or (tok_type == CardData.CombatTokenType.DEFENSE and side[S.CANNOT_GAIN_DEF_TOKENS])
	if suppressed:
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Discard skipped: Token gain suppressed or damage immunity active.", "skip_icon"])
		return

	var card_db: Dictionary = parent_state[M.CARD_DB]
	var rng: RandomNumberGenerator = parent_state[M.RNG]
	var round_index: int = int(parent_state[M.ROUND_INDEX])
	var pick_idx: int = -1
	var used_tier3: bool = false

	if not parent_state[M.IS_ROLLOUT]:
		var my_ai_worlds: int = int(parent_state[M.ATK_AI_WORLDS]) if side_id == Side.ATTACKER else int(parent_state[M.DEF_AI_WORLDS])
		var active_ctx = parent_state[M.ACTIVE_RESOLVE_CTX]
		if my_ai_worlds > 0 and active_ctx != null:
			var packed_tok: int = (tok_type << 8) | (tok_amt & 0xFF)
			pick_idx = _select_hand_card_via_tier3(parent_state, token_pools, side_id, card_id, HandPlayAction.DISCARD_FOR_TOKENS, packed_tok, active_ctx, on_event, true)
			used_tier3 = true

	if used_tier3:
		if pick_idx == -2:
			if on_event.is_valid():
				on_event.call("ability_triggered", [card_id, " Tactical Choice: %s elected to keep their hand cards." % CombatSchema.ROLE_NAMES[side_id], "brain_icon"])
			return
	else:
		# Fast / Rollout fallback: do not starve remaining rounds; pick lowest-tier / fewest-icon card to discard
		var rounds_left_after: int = 2 - round_index
		if hand.size() <= rounds_left_after:
			if on_event.is_valid():
				on_event.call("ability_triggered", [card_id, " Discard skipped: Preserving remaining hand cards for future rounds.", "skip_icon"])
			return
		var min_score: int = 999999
		var worst_indices: Array[int] = []
		for i in range(hand.size()):
			var cid: int = int(hand[i])
			var c_data = card_db.get(cid)
			var c_score: int = (int(c_data[CardField.TIER]) * 10 + int(c_data[CardField.OFFENCE]) + int(c_data[CardField.DEFENCE]) + int(c_data[CardField.MORALE])) if c_data != null else 0
			if c_score < min_score:
				min_score = c_score
				worst_indices.clear()
				worst_indices.append(i)
			elif c_score == min_score:
				worst_indices.append(i)
		pick_idx = worst_indices[0] if worst_indices.size() == 1 else worst_indices[CombatSchema.rand_index(worst_indices.size(), rng)]

	if pick_idx < 0:
		return

	var discarded_id: int = int(hand.pop_at(pick_idx))
	CombatUnitOps.add_specific_card_to_combat_deck(side, discarded_id, rng)

	var tok_idx: int = side_id * 2 + (0 if tok_type == CardData.CombatTokenType.OFFENSE else 1)
	var before_tok: int = int(token_pools[tok_idx])
	CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, tok_type, tok_amt, false, parent_state, true, on_event)

	if on_event.is_valid():
		var gained_tok: int = int(token_pools[tok_idx]) - before_tok
		var self_role: String = CombatSchema.ROLE_NAMES[side_id]
		var lbl: String = "Offense" if tok_type == CardData.CombatTokenType.OFFENSE else "Defense"
		on_event.call("ability_triggered", [card_id, " %s discarded card #%d -> gained +%d %s token(s)!" % [self_role, discarded_id, gained_tok, lbl], "token_icon"])
		on_event.call("tokens_updated", [self_role, token_pools[side_id * 2], token_pools[side_id * 2 + 1]])


static func _execute_discard_opponent_top_deck_card_and_gain_icon_as_dice(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null: return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var opp_deck: Array = opp_side[S.DECK]
	if opp_deck.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Scan skipped: Opponent's combat deck is empty.", "skip_icon"])
		return

	var discarded_id: int = int(opp_deck.pop_front())
	CombatUnitOps.add_specific_card_to_combat_deck(opp_side, discarded_id, state[M.RNG])

	var card_db: Dictionary = state[M.CARD_DB]
	if not card_db.has(discarded_id):
		return

	var card_data: Array = card_db[discarded_id]
	var available_pools: Array[int] = []
	if int(card_data[CardField.OFFENCE]) > 0:
		available_pools.append(CardData.DicePoolType.OFFENSE)
	if int(card_data[CardField.DEFENCE]) > 0:
		available_pools.append(CardData.DicePoolType.DEFENSE)
	if int(card_data[CardField.MORALE]) > 0 and not side[S.CANNOT_GAIN_OR_SPEND_MORALE]:
		available_pools.append(CardData.DicePoolType.MORALE)

	if on_event.is_valid():
		on_event.call("ability_triggered", [discarded_id, " Discarded from top of %s's combat deck!" % CombatSchema.ROLE_NAMES[opp_id], "discard_icon"])

	if available_pools.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " No gainable icons printed on discarded card; no bonus die gained.", "skip_icon"])
		return

	if available_pools.size() == 1 or CombatUnitOps.get_dice_headroom(side) <= 0:
		CombatEffectsGeneric.add_dice_to_pool(side, side_id, 1, available_pools[0], card_id, side, on_event)
		return

	# Route multi-icon selection through _execute_choice_selection so Tier 3 AI picks the optimal die!
	var dyn_opts: Array = []
	for p_type in available_pools:
		dyn_opts.append([CardData.EffectType.GAIN_SPECIFIC_DICE, CardData.TargetType.SELF, 1, p_type])
	var dyn_choice_fx: Array = [CardData.EffectType.CHOICE, CardData.TargetType.SELF, dyn_opts]
	_execute_choice_selection(dyn_choice_fx, token_pools, side, side_id, card_id, units_valid, on_event)


static func _execute_discard_hand_card_gain_icons_this_round(_fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, _units_valid: bool, on_event: Callable) -> void:
	var parent_state = side[S.PARENT_STATE]
	if parent_state == null: return

	var hand: Array = side[S.HAND]
	if hand.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Discard skipped: No cards remaining in hand.", "skip_icon"])
		return

	if CombatUnitOps.is_damage_immunity_active(side):
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Discard skipped: Damage immunity active this round.", "skip_icon"])
		return

	var card_db: Dictionary = parent_state[M.CARD_DB]
	var rng: RandomNumberGenerator = parent_state[M.RNG]
	var round_index: int = int(parent_state[M.ROUND_INDEX])
	var pick_idx: int = -1

	if not parent_state[M.IS_ROLLOUT]:
		var my_ai_worlds: int = int(parent_state[M.ATK_AI_WORLDS]) if side_id == Side.ATTACKER else int(parent_state[M.DEF_AI_WORLDS])
		var active_ctx = parent_state[M.ACTIVE_RESOLVE_CTX]
		if my_ai_worlds > 0 and active_ctx != null:
			pick_idx = _select_hand_card_via_tier3(parent_state, token_pools, side_id, card_id, HandPlayAction.DISCARD_FOR_ICONS, -1, active_ctx, on_event, true)
			if pick_idx == -2:
				if on_event.is_valid():
					on_event.call("ability_triggered", [card_id, " Tactical Choice: %s elected to keep their hand cards." % CombatSchema.ROLE_NAMES[side_id], "brain_icon"])
				return

	if pick_idx == -1:
		if round_index == 2:
			# Extra icons expire at end of execution round (before final Morale tiebreaker), so maximize Offense + Defense icons only
			var max_icons: int = -1
			var best_indices: Array[int] = []
			for i in range(hand.size()):
				var cid: int = int(hand[i])
				var c_data = card_db.get(cid)
				var total_icons: int = (int(c_data[CardField.OFFENCE]) + int(c_data[CardField.DEFENCE])) if c_data != null else 0
				if total_icons > max_icons:
					max_icons = total_icons
					best_indices.clear()
					best_indices.append(i)
				elif total_icons == max_icons:
					best_indices.append(i)
			pick_idx = best_indices[0] if best_indices.size() == 1 else best_indices[CombatSchema.rand_index(best_indices.size(), rng)]
		else:
			pick_idx = 0 if hand.size() == 1 else CombatSchema.rand_index(hand.size(), rng)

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

	# Copying Sicarian Infiltrators (10004) General block while attacking grants facedown peek
	if target_card_id == CardBuilder.CardID.ADMECH_SICARIAN_INFILTRATORS and target_block == AbilityBlock.GENERAL and side_id == Side.ATTACKER:
		side[S.CAN_PEEK_OPP_FACEDOWN] = true

	var card_data: Array = card_db[target_card_id]
	var effects_list: Array = card_data[CardField.EFFECTS]
	var matched_fx: Array = []
	for fx in effects_list:
		if fx[Fx.ABILITY_BLOCK] == target_block and EFFECT_RESOLVERS.has(fx[Fx.TYPE]):
			matched_fx.append(fx)

	if matched_fx.is_empty():
		return false

	var parent_state = side[S.PARENT_STATE]
	var active_ctx = parent_state[M.ACTIVE_RESOLVE_CTX] if (parent_state != null and not parent_state[M.IS_ROLLOUT]) else null
	var sub_frame: Array = []
	if active_ctx != null and matched_fx.size() > 1:
		sub_frame = [matched_fx, 0, target_card_id, true]
		active_ctx[10].append(sub_frame)

	for m_i in range(matched_fx.size()):
		if not sub_frame.is_empty():
			sub_frame[1] = m_i + 1
		var fx: Array = matched_fx[m_i]
		EFFECT_RESOLVERS[fx[Fx.TYPE]].call(fx, token_pools, side, side_id, target_card_id, true, on_event)

	if not sub_frame.is_empty():
		active_ctx[10].pop_back()

	return true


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


## Unified forced-first opponent unit targeting (Tau Mont'ka General & IG Armoured Spearhead Unit).
## fx[Fx.VALUE] = bonus Offense tokens (2 for Mont'ka, 0 for Armoured Spearhead)
## fx[Fx.MAX_SPEND] = 1 if excess damage beyond target's health is lost (Mont'ka), 0 otherwise
## fx[Fx.SPECIFIC_UNIT_TIER] = min target tier (-1 = any unit for Mont'ka, 2 = CL2/CL3 for Armoured Spearhead)
static func _execute_force_opponent_unit_damage_first(fx: Array, token_pools: Array, side: Array, side_id: int, card_id: int, units_valid: bool, on_event: Callable) -> void:
	var state = side[S.PARENT_STATE]
	if state == null:
		return

	var opp_id: int = 1 - side_id
	var opp_side: Array = state[opp_id]
	var opp_units: Array = opp_side[S.UNITS]
	var bonus_off_tokens: int = maxi(0, int(fx[Fx.VALUE]))
	var lose_excess: bool = (fx.size() > Fx.MAX_SPEND and int(fx[Fx.MAX_SPEND]) > 0)
	var min_tier: int = int(fx[Fx.SPECIFIC_UNIT_TIER]) if fx.size() > Fx.SPECIFIC_UNIT_TIER else -1

	# Collect deduplicated eligible enemy unit indices (preferring highest materiel_cost within identical profiles)
	var unique_indices: Array[int] = []
	for i in range(opp_units.size()):
		var u: Array = opp_units[i]
		if u[U.HP] <= 0:
			continue
		if min_tier >= 0 and u[U.TIER] < min_tier:
			continue
		var u_rout_prot: bool = CombatUnitOps.is_unit_rout_protected(opp_side, u)
		var u_dest_prot: bool = CombatUnitOps.is_unit_ability_destroy_protected(opp_side, u)
		var merged_idx: int = -1
		for k in range(unique_indices.size()):
			var prev_u: Array = opp_units[unique_indices[k]]
			if prev_u[U.TYPE] == u[U.TYPE] and prev_u[U.ROUTED] == u[U.ROUTED] and prev_u[U.HP] == u[U.HP] \
				and CombatUnitOps.is_unit_rout_protected(opp_side, prev_u) == u_rout_prot \
				and CombatUnitOps.is_unit_ability_destroy_protected(opp_side, prev_u) == u_dest_prot:
				merged_idx = k
				break
		if merged_idx != -1:
			if u[U.MATERIEL_COST] > opp_units[unique_indices[merged_idx]][U.MATERIEL_COST]:
				unique_indices[merged_idx] = i
		else:
			unique_indices.append(i)

	if unique_indices.is_empty():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Target selection skipped: No eligible enemy units.", "skip_icon"])
		return

	var chosen_u_idx: int = -2
	var used_tier3: bool = false
	if not state[M.IS_ROLLOUT]:
		var my_ai_worlds: int = int(state[M.ATK_AI_WORLDS]) if side_id == Side.ATTACKER else int(state[M.DEF_AI_WORLDS])
		var active_ctx = state[M.ACTIVE_RESOLVE_CTX]
		if my_ai_worlds > 0 and active_ctx != null:
			chosen_u_idx = _select_forced_target_via_tier3(state, token_pools, side_id, card_id, bonus_off_tokens, lose_excess, unique_indices, active_ctx, on_event)
			used_tier3 = true

	if not used_tier3:
		chosen_u_idx = _select_forced_target_heuristic(state, token_pools, side, side_id, opp_side, opp_id, card_id, units_valid, bonus_off_tokens, lose_excess, unique_indices)

	if chosen_u_idx == -2 or chosen_u_idx < 0 or chosen_u_idx >= opp_units.size():
		if on_event.is_valid():
			on_event.call("ability_triggered", [card_id, " Tactical Choice: %s elected to pass on forced-target lock." % CombatSchema.ROLE_NAMES[side_id], "brain_icon"])
		return

	var target_unit: Array = opp_units[chosen_u_idx]
	if bonus_off_tokens > 0:
		CombatUnitOps.gain_or_lose_tokens(token_pools, side_id, CardData.CombatTokenType.OFFENSE, bonus_off_tokens, false, state, true, on_event)
		if on_event.is_valid():
			var base_idx: int = side_id * 2
			on_event.call("tokens_updated", [CombatSchema.ROLE_NAMES[side_id], token_pools[base_idx], token_pools[base_idx + 1]])

	opp_side[S.FORCED_FIRST_TARGET_UNIT] = target_unit
	opp_side[S.FORCED_FIRST_TARGET_LOSE_EXCESS] = lose_excess

	if on_event.is_valid():
		var status_tag: String = "routed" if target_unit[U.ROUTED] else "unrouted"
		var tok_tag: String = "+%d Offence tokens and " % bonus_off_tokens if bonus_off_tokens > 0 else ""
		var excess_tag: String = " (excess damage lost)" if lose_excess else ""
		on_event.call("ability_triggered", [card_id, " %s%s locked onto %s (%s, %d HP) to suffer damage first%s!" % [tok_tag, CombatSchema.ROLE_NAMES[side_id], target_unit[U.NAME], status_tag, target_unit[U.HP], excess_tag], "axe_icon"])


## Layer A (Tier 3 Nash AI): evaluates every deduplicated enemy target + Pass in shared CRN worlds.
static func _select_forced_target_via_tier3(
	state: Array,
	token_pools: Array,
	side_id: int,
	card_id: int,
	bonus_off_tokens: int,
	lose_excess: bool,
	unique_indices: Array[int],
	ctx: Array,
	on_event: Callable
) -> int:
	var candidates: Array[int] = []
	for u_idx in unique_indices:
		candidates.append(u_idx)
	candidates.append(-2) # Pass option

	var cand_count: int = candidates.size()
	var round_index: int = int(state[M.ROUND_INDEX])
	var card_db: Dictionary = state[M.CARD_DB]
	var opp_id: int = 1 - side_id
	var is_atk: bool = (side_id == Side.ATTACKER)

	var scratch = state[M.AI_SCRATCH_RNGS]
	var world_rng: RandomNumberGenerator = scratch[0]
	var rollout_rng: RandomNumberGenerator = scratch[1]
	var rollout_scratch: Array = scratch[2]
	world_rng.seed = CombatSchema.rand_seed(state[M.RNG])

	var worlds: int = TIER3_WORLDS_LOGGED if on_event.is_valid() else TIER3_WORLDS_MASS
	if not is_atk and round_index == 2:
		worlds = 2 if bonus_off_tokens > 0 else 1

	var totals := PackedFloat32Array()
	totals.resize(cand_count)
	totals.fill(0.0)
	var cand_wins := PackedInt32Array()
	cand_wins.resize(cand_count)
	cand_wins.fill(0)
	var rollout_token_pools: Array = rollout_scratch[ScratchSlot.TOKEN_POOLS]
	var empty_cb := Callable()
	var worlds_done: int = 0

	for w in range(worlds):
		var world_cfg: Array = _build_tier3_world(state, side_id, round_index, false, world_rng)
		var sampled_my_deck: Array = world_cfg[0]
		var sampled_opp_hand: Array = world_cfg[1]
		var sampled_opp_deck: Array = world_cfg[2]
		var sampled_def_play_cid: int = int(world_cfg[3])
		var sim_seed: int = int(world_cfg[4])

		for c_i in range(cand_count):
			var u_idx: int = candidates[c_i]
			rollout_rng.seed = sim_seed

			var clone: Array = CombatSchema.copy_state_into(rollout_scratch, state, rollout_rng, token_pools)
			clone[side_id][S.DECK].assign(sampled_my_deck)
			clone[opp_id][S.HAND].assign(sampled_opp_hand)
			clone[opp_id][S.DECK].assign(sampled_opp_deck)
			if sampled_def_play_cid != -1:
				clone[Side.DEFENDER][S.PLAY_AREA][round_index] = sampled_def_play_cid
				clone[Side.DEFENDER][S.UNIT_ABILITIES_UNLOCKED][round_index] = false

			if u_idx != -2:
				if bonus_off_tokens > 0:
					CombatUnitOps.gain_or_lose_tokens(rollout_token_pools, side_id, CardData.CombatTokenType.OFFENSE, bonus_off_tokens, false, clone, true, empty_cb)
				clone[opp_id][S.FORCED_FIRST_TARGET_UNIT] = clone[opp_id][S.UNITS][u_idx]
				clone[opp_id][S.FORCED_FIRST_TARGET_LOSE_EXCESS] = lose_excess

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
	var chosen_u_idx: int = candidates[chosen_c_i]

	if on_event.is_valid():
		var opp_units: Array = state[opp_id][S.UNITS]
		var inv_w: float = 1.0 / float(maxi(1, worlds_done))
		var ranked: Array[Array] = []
		for c_i in range(cand_count):
			var cid_u: int = candidates[c_i]
			var lbl: String = "Pass"
			if cid_u != -2:
				var eu: Array = opp_units[cid_u]
				lbl = "%s%s" % [eu[U.NAME], " (R)" if eu[U.ROUTED] else ""]
			ranked.append([totals[c_i] * inv_w, lbl])
		ranked.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
		var parts: PackedStringArray = PackedStringArray()
		for entry in ranked:
			parts.append("%s (%.2f)" % [entry[1], entry[0]])
		on_event.call("ability_triggered", [card_id, " [AI Target %s | %dw] %s" % [CombatSchema.ROLE_NAMES[side_id], worlds_done, " vs ".join(parts)], "zap_icon"])

	return chosen_u_idx


## Layer B (Fast Mode & Inside Rollouts): expected-damage heuristic with strictly public info.
static func _select_forced_target_heuristic(
	state: Array,
	token_pools: Array,
	side: Array,
	side_id: int,
	opp_side: Array,
	opp_id: int,
	card_id: int,
	units_valid: bool,
	bonus_off_tokens: int,
	lose_excess: bool,
	unique_indices: Array[int]
) -> int:
	var round_index: int = int(state[M.ROUND_INDEX])
	var card_db: Dictionary = state[M.CARD_DB]
	var opp_units: Array = opp_side[S.UNITS]

	var my_icons: Array = CombatUnitOps.get_live_card_icons(side, card_db, round_index)
	var opp_exclude: int = round_index if side_id == Side.ATTACKER else -1
	var opp_icons: Array = CombatUnitOps.get_live_card_icons(opp_side, card_db, round_index, opp_exclude)

	var my_off_dice: int = 0 if state[M.IGNORE_OFFENCE_DICE] else int(side[S.OFFENCE])
	var my_off: int = my_off_dice + my_icons[IconSlot.OFFENCE] + int(token_pools[side_id * 2]) + side[S.EXTRA_ICONS][IconSlot.OFFENCE]
	# Account for Mont'ka's own Unit ability (+2 per spendable die, up to 2 dice) resolving right after General
	if card_id == CardBuilder.CardID.TAU_MONT_KA and units_valid and not side[S.CANNOT_GAIN_OFF_TOKENS]:
		my_off += mini(2, CombatEffectsGeneric.get_spendable_dice_count(side)) * 2

	var opp_def: int = opp_side[S.DEFENCE] + opp_icons[IconSlot.DEFENCE] + int(token_pools[opp_id * 2 + 1]) + opp_side[S.EXTRA_ICONS][IconSlot.DEFENCE]
	if side_id == Side.ATTACKER:
		opp_def += 1 # Expected average defense contribution of Defender's unrevealed card

	var actual_bonus: int = bonus_off_tokens if (bonus_off_tokens > 0 and not side[S.CANNOT_GAIN_OFF_TOKENS]) else 0
	var est_dmg_base: int = 0
	var est_dmg_active: int = 0
	if not state[M.ALL_DAMAGE_IMMUNE]:
		est_dmg_base = maxi(0, my_off - opp_def + side[S.ADD_DMG_INC] - opp_side[S.ADD_DMG_RED])
		est_dmg_active = maxi(0, (my_off + actual_bonus) - opp_def + side[S.ADD_DMG_INC] - opp_side[S.ADD_DMG_RED])
		var vuln: int = opp_side[S.ADD_DMG_ON_SUFFERING]
		if vuln > 0:
			if est_dmg_base > 0:
				est_dmg_base += vuln
			if est_dmg_active > 0:
				est_dmg_active += vuln

	var opp_living: int = CombatUnitOps.count_living_units(opp_side)
	var hp_cap: int = opp_side[S.ROUND_HP_CAP]
	var any_dmg_kills: bool = opp_side[S.ANY_DAMAGE_DESTROYS] and not opp_side[S.ALL_UNITS_NO_ABILITY_DESTROY]

	var best_u_idx: int = -2
	var best_score: float = -999999.0
	var best_kill_val: float = 0.0

	for u_idx in unique_indices:
		var u: Array = opp_units[u_idx]
		var u_hp_cur: int = int(u[U.HP])
		var raw_hp: int = mini(u_hp_cur, hp_cap) if hp_cap > 0 else u_hp_cur
		var is_ds_kill: bool = any_dmg_kills and not CombatUnitOps.is_unit_ability_destroy_protected(opp_side, u)
		var unit_val: float = float(u[U.TIER] * 4 + u[U.MORALE] * 2 + u[U.MATERIEL_COST]) + (2.0 if not u[U.ROUTED] else 0.0)
		var score: float = 0.0

		if est_dmg_active > 0 and (est_dmg_active >= raw_hp or is_ds_kill):
			var excess: int = maxi(0, est_dmg_active - raw_hp)
			score = 20.0 + unit_val - (float(excess) * 1.5 if lose_excess else 0.0)
			if opp_living == 1:
				score += 15.0
		elif est_dmg_active > 0:
			if u[U.ROUTED] or CombatUnitOps.is_unit_rout_protected(opp_side, u):
				score = -10.0
			else:
				score = 6.0 + float(u[U.MORALE]) * 2.5 + float(u[U.TIER]) * 2.0 + (float(u[U.TIER]) * 1.5 if round_index < 2 else 0.0)
		else:
			if bonus_off_tokens > 0 and not side[S.CANNOT_GAIN_OFF_TOKENS] and not state[M.ALL_DAMAGE_IMMUNE]:
				score = float(u[U.TIER]) * 2.0 + float(u[U.MORALE]) + (1.0 if not u[U.ROUTED] else 0.0)
			else:
				score = -1.0

		if score > best_score:
			best_score = score
			best_u_idx = u_idx
			best_kill_val = unit_val if (est_dmg_active > 0 and (est_dmg_active >= raw_hp or is_ds_kill)) else 0.0

	if best_score < 0.0:
		return -2

	# Mont'ka Pass check: if passing lets spread damage kill >= 2 cheaper units worth more than our best single snipe, pass
	if lose_excess and est_dmg_base >= 2 and opp_living >= 2:
		var cheap_units: Array[Array] = []
		for u in opp_units:
			if u[U.HP] <= 0:
				continue
			var u_hp_c: int = int(u[U.HP])
			var r_hp: int = mini(u_hp_c, hp_cap) if hp_cap > 0 else u_hp_c
			var e_hp: int = 1 if (any_dmg_kills and not CombatUnitOps.is_unit_ability_destroy_protected(opp_side, u)) else r_hp
			var u_val: float = float(u[U.TIER] * 4 + u[U.MORALE] * 2 + u[U.MATERIEL_COST]) + (2.0 if not u[U.ROUTED] else 0.0)
			cheap_units.append([1 if u[U.ROUTED] else 0, e_hp, u_val])
		cheap_units.sort_custom(func(a: Array, b: Array) -> bool:
			if a[0] != b[0]:
				return a[0] < b[0]
			return a[1] < b[1]
		)
		var rem_dmg: int = est_dmg_base
		var spread_kills: int = 0
		var spread_val: float = 0.0
		for entry in cheap_units:
			if rem_dmg >= int(entry[1]):
				rem_dmg -= int(entry[1])
				spread_kills += 1
				spread_val += float(entry[2])
			else:
				break
		if spread_kills >= 2 and spread_val > best_kill_val + 1.0:
			return -2

	return best_u_idx
