extends Object
class_name CombatConditions


static func evaluate(condition_rule: int, token_pools: Array, side: Array, opp_side: Array, side_id: int) -> bool:
	var opp_id: int = 1 - side_id
	match condition_rule:
		CardData.ConditionType.IS_GROUND_COMBAT:
			return CombatUnitOps.is_ground_combat(side)
		CardData.ConditionType.IS_ATTACKING:
			return side_id == CombatSchema.Side.ATTACKER
		CardData.ConditionType.IS_DEFENDING:
			return side_id == CombatSchema.Side.DEFENDER
		CardData.ConditionType.HAS_MORE_UNROUTED_UNITS_THAN_ENEMY:
			return CombatUnitOps.has_more_unrouted_units_than_opponent(side, opp_side)
		CardData.ConditionType.HAS_LESS_LIVING_UNITS_THAN_ENEMY:
			return not CombatUnitOps.has_more_living_units_than_opponent(side, opp_side)

		# --- PLAYER DICE POOL CHECKS ---
		CardData.ConditionType.HAS_8_DICE:
			return CombatUnitOps.has_reached_max_dice(side)
		CardData.ConditionType.HAS_OFFENCE_DICE:
			return CombatUnitOps.has_specific_dice(side, 1, 1)
		CardData.ConditionType.HAS_NO_OFFENCE_DICE:
			return not CombatUnitOps.has_specific_dice(side, 1, 1)
		CardData.ConditionType.HAS_DEFENCE_DICE:
			return CombatUnitOps.has_specific_dice(side, 2, 1)
		CardData.ConditionType.HAS_NO_DEFENCE_DICE:
			return not CombatUnitOps.has_specific_dice(side, 2, 1)
		CardData.ConditionType.HAS_MORALE_DICE:
			return CombatUnitOps.has_specific_dice(side, 3, 1)
		CardData.ConditionType.HAS_NO_MORALE_DICE:
			return not CombatUnitOps.has_specific_dice(side, 3, 1)
		CardData.ConditionType.HAS_AT_LEAST_2_MORALE_DICE:
			return CombatUnitOps.has_specific_dice(side, 3, 2)
		CardData.ConditionType.HAS_AT_LEAST_2_OFFENCE_DICE:
			return CombatUnitOps.has_specific_dice(side, 1, 2)
		CardData.ConditionType.HAS_CARDS_IN_HAND:
			return not side[CombatSchema.S.HAND].is_empty()

		# --- OPPONENT DICE POOL CHECKS ---
		CardData.ConditionType.OPPONENT_HAS_OFFENCE_DICE:
			return CombatUnitOps.has_specific_dice(opp_side, 1, 1)
		CardData.ConditionType.OPPONENT_HAS_NO_OFFENCE_DICE:
			return not CombatUnitOps.has_specific_dice(opp_side, 1, 1)
		CardData.ConditionType.OPPONENT_HAS_DEFENCE_DICE:
			return CombatUnitOps.has_specific_dice(opp_side, 2, 1)
		CardData.ConditionType.OPPONENT_HAS_NO_DEFENCE_DICE:
			return not CombatUnitOps.has_specific_dice(opp_side, 2, 1)
		CardData.ConditionType.OPPONENT_HAS_MORALE_DICE:
			return CombatUnitOps.has_specific_dice(opp_side, 3, 1)
		CardData.ConditionType.OPPONENT_HAS_NO_MORALE_DICE:
			return not CombatUnitOps.has_specific_dice(opp_side, 3, 1)

		CardData.ConditionType.HAS_MORE_MORALE_THAN_OPPONENT:
			return CombatUnitOps.has_more_specific_dice_than_opponent(side, opp_side, 3)
		CardData.ConditionType.HAS_MORE_OFFENCE_DICE_THAN_OPPONENT:
			return CombatUnitOps.has_more_specific_dice_than_opponent(side, opp_side, 1)

		# --- PLAYER UNIT STATUS CHECKS ---
		CardData.ConditionType.HAS_UNITS:
			return CombatUnitOps.has_units(side)
		CardData.ConditionType.HAS_ROUTED_UNITS:
			return CombatUnitOps.has_any_routed_units(side)
		CardData.ConditionType.HAS_NO_ROUTED_UNITS:
			return not CombatUnitOps.has_any_routed_units(side)
		CardData.ConditionType.HAS_UNROUTED_UNITS:
			return CombatUnitOps.has_any_unrouted_units(side)
		CardData.ConditionType.HAS_NO_UNROUTED_UNITS:
			return not CombatUnitOps.has_any_unrouted_units(side)
		CardData.ConditionType.HAS_UNROUTED_UNITS_AND_OPPONENT_HAS_NO_ROUTED_UNITS:
			return CombatUnitOps.has_any_unrouted_units(side) and not CombatUnitOps.has_any_routed_units(opp_side)

		# --- OPPONENT UNIT STATUS CHECKS ---
		CardData.ConditionType.OPPONENT_HAS_ROUTED_UNITS:
			return CombatUnitOps.has_any_routed_units(opp_side)
		CardData.ConditionType.OPPONENT_HAS_NO_ROUTED_UNITS:
			return not CombatUnitOps.has_any_routed_units(opp_side)
		CardData.ConditionType.OPPONENT_HAS_UNROUTED_UNITS:
			return CombatUnitOps.has_any_unrouted_units(opp_side)
		CardData.ConditionType.OPPONENT_HAS_NO_UNROUTED_UNITS:
			return not CombatUnitOps.has_any_unrouted_units(opp_side)

		CardData.ConditionType.HAS_TIER_0_UNITS:
			return CombatUnitOps.has_specific_tier_units(side, 0)
		CardData.ConditionType.OPPONENT_HAS_TIER_0_UNITS:
			return CombatUnitOps.has_specific_tier_units(opp_side, 0)
		CardData.ConditionType.OPPONENT_HAS_TIER_1_UNITS:
			return CombatUnitOps.has_specific_tier_units(opp_side, 1)
		CardData.ConditionType.HAS_AT_LEAST_2_UNITS:
			return CombatUnitOps.has_at_least_2_units(side)
		CardData.ConditionType.IS_GROUND_COMBAT_AND_HAS_AT_LEAST_2_UNITS:
			return CombatUnitOps.is_ground_combat(side) and CombatUnitOps.has_at_least_2_units(side)
		CardData.ConditionType.IS_VOID_COMBAT_AND_HAS_AT_LEAST_2_UNITS:
			return not CombatUnitOps.is_ground_combat(side) and CombatUnitOps.has_at_least_2_units(side)
		CardData.ConditionType.HAS_AT_LEAST_2_UNITS_AND_HAS_TIER_0_UNIT:
			return CombatUnitOps.has_at_least_2_units(side) and CombatUnitOps.has_specific_tier_units(side, 0)
		CardData.ConditionType.HAS_AT_LEAST_3_TIER_0_UNITS:
			return CombatUnitOps.count_tier_0_units(side) >= 3

		CardData.ConditionType.HAS_MORE_UNROUTED_UNITS_THAN_OPPONENT:
			return CombatUnitOps.has_more_unrouted_units_than_opponent(side, opp_side)

		# --- FACTION SPECIFIC ATOMIC CHECKS ---
		CardData.ConditionType.OPPONENT_HAS_TWO_OR_MORE_DEFENSE_TOKENS:
			return CombatUnitOps.get_token_amount(token_pools, opp_id, 2) >= 2
		CardData.ConditionType.OPPONENT_HAS_FEWER_THAN_TWO_DEFENSE_TOKENS:
			return CombatUnitOps.get_token_amount(token_pools, opp_id, 2) < 2
		CardData.ConditionType.HAS_CULTISTS:
			return CombatUnitOps.has_specific_unit(side, CardData.UnitType.CULTISTS)
		CardData.ConditionType.CANNOT_GAIN_DEFENSE_TOKENS_THIS_ROUND_IS_ACTIVE:
			return CombatUnitOps.is_cannot_gain_defense_tokens_active(side)
		CardData.ConditionType.CANNOT_GAIN_DEFENSE_TOKENS_THIS_ROUND_IS_NOT_ACTIVE:
			return not CombatUnitOps.is_cannot_gain_defense_tokens_active(side)
		CardData.ConditionType.IS_FIRST_COMBAT_ROUND:
			return CombatUnitOps.get_current_combat_round_index(side) == 0
		CardData.ConditionType.IS_NOT_FIRST_COMBAT_ROUND:
			return CombatUnitOps.get_current_combat_round_index(side) != 0
		CardData.ConditionType.IS_NOT_LAST_COMBAT_ROUND:
			return CombatUnitOps.get_current_combat_round_index(side) != 2
		CardData.ConditionType.ALL_UNITS_HAVE_DAMAGE_IMMUNITY:
			return CombatUnitOps.is_damage_immunity_active(side)
		CardData.ConditionType.HAS_MORE_TIER_0_UNITS_THAN_OPPONENT:
			return CombatUnitOps.has_more_tier_0_units_than_opponent(side, opp_side)
		CardData.ConditionType.OPPONENT_HAS_ROUTED_TIER_0_UNITS:
			return CombatUnitOps.has_routed_unit_of_specific_tier(opp_side, 0)
		CardData.ConditionType.OPPONENT_HAS_ROUTED_TIER_0_UNITS_OR_ROUTED_TIER_1_UNITS:
			return CombatUnitOps.has_routed_unit_of_specific_tier(opp_side, 0) or CombatUnitOps.has_routed_unit_of_specific_tier(opp_side, 1)
		CardData.ConditionType.IS_GROUND_COMBAT_AND_HAS_MORALE_DICE:
			return CombatUnitOps.is_ground_combat(side) and CombatUnitOps.has_specific_dice(side, 3, 1)
		CardData.ConditionType.HAS_UNROUTED_UNITS_AND_ROUTING_DESTRUCTION_IS_NOT_ACTIVE:
			return CombatUnitOps.has_any_unrouted_units(side) and not CombatUnitOps.is_rout_destruction_active(opp_side)
		CardData.ConditionType.HAS_8_DICE_AND_HAS_ROUTED_UNITS:
			return CombatUnitOps.has_reached_max_dice(side) and CombatUnitOps.has_any_routed_units(side)
		CardData.ConditionType.HAS_DEFENCE_DICE_AND_HAS_ROUTED_UNITS:
			return CombatUnitOps.has_specific_dice(side, 2, 1) and CombatUnitOps.has_any_routed_units(side)
		CardData.ConditionType.OPPONENT_HAS_MORE_UNROUTED_UNITS:
			return CombatUnitOps.has_more_unrouted_units_than_opponent(opp_side, side)
		CardData.ConditionType.OPPONENT_HAS_UNROUTED_NON_TIER_0_UNIT:
			return CombatUnitOps.has_unrouted_non_tier_0_unit(opp_side)
		CardData.ConditionType.HAS_OFFENCE_DICE_OR_TOKEN:
			return side[CombatSchema.S.OFFENCE] >= 1 or CombatUnitOps.get_token_amount(token_pools, side_id, 1) >= 1
		CardData.ConditionType.OPPONENT_HAS_AT_LEAST_2_UNITS:
			return CombatUnitOps.has_at_least_2_units(opp_side)
		CardData.ConditionType.ALWAYS:
			return true
		_:
			return true
