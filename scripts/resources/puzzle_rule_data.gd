class_name PuzzleRuleData
extends Resource
## Declarative interaction rule linking a player action to puzzle state changes or victory.

enum TriggerType {
	TAP,
	DROP_ON,
	COMBINE,
	ROTATE_TO,
	REVEAL,
	MOVE_AWAY,
	CONNECT,
	PATH_DRAWN,
	SEQUENCE_MATCH,
	ARRANGE_MATCH,
	EXPERIMENT_STEP,
	HOLD,
	STATE_MATCH,
	WEIGHT_BALANCE,
}

enum ActionType {
	SOLVE,
	COMPLETE_GOAL,
	SET_STATE,
	REVEAL_OBJECT,
	HIDE_OBJECT,
	TRANSFORM_OBJECT,
	ADVANCE_STEP,
	WRONG_ATTEMPT,
	TOGGLE_OBJECTS,
}

@export var rule_id: String = "rule_1"
@export var trigger: TriggerType = TriggerType.TAP
@export var source_id: String = ""
@export var target_id: String = ""

## -1 applies at any step; >= 0 requires current_step == required_step.
@export var required_step: int = -1
@export var required_source_state: String = ""
@export var required_target_state: String = ""

@export var result_action: ActionType = ActionType.SOLVE
@export var result_target_id: String = ""
@export var result_value: String = ""
@export var feedback_text: String = ""
@export var hero_expression: int = -1 # -1 = keep current
@export var sfx_name: String = "pop"
@export var one_shot: bool = true
