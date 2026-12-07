class_name PuzzleDefinition
extends Resource
## Complete data-driven puzzle specification interpreted by PuzzleRunner.

enum SolutionMode {
	ALL_GOALS,
	ANY_GOAL,
	RULE_SOLVE_ONLY,
}

@export var objects: Array[PuzzleObjectData] = []
@export var slots: Array[PuzzleSlotData] = []
@export var rules: Array[PuzzleRuleData] = []

@export var solution_mode: SolutionMode = SolutionMode.RULE_SOLVE_ONLY
@export var required_goals: PackedStringArray = PackedStringArray()

## Optional sequence mechanic: ordered object_ids the player must tap.
@export var required_sequence: PackedStringArray = PackedStringArray()
@export var reset_sequence_on_wrong: bool = true

## Optional connection mechanic: pairs formatted as "obj_a->obj_b" (undirected).
@export var expected_connections: PackedStringArray = PackedStringArray()
@export var allow_connections: bool = false

## Optional path-drawing mechanic: draw from start_id to end_id, optionally touching waypoints.
@export var enable_path_drawing: bool = false
@export var path_start_id: String = ""
@export var path_end_id: String = ""
@export var path_waypoint_ids: PackedStringArray = PackedStringArray()
@export var path_avoid_ids: PackedStringArray = PackedStringArray()

## Optional arrange mechanic: check all slots have their accepted_object_id(s) placed.
@export var check_slots_arrangement: bool = false
@export var expected_slot_set: PackedStringArray = PackedStringArray()

## Optional state & dial matching: object_id -> expected state string.
@export var expected_states: Dictionary = {}
@export var require_all_rotations_aligned: bool = false

## Optional memory preview (seconds before memory objects mask/stop flashing).
@export var memory_preview_seconds: float = 0.0
@export var memory_flash_sequence: PackedStringArray = PackedStringArray()

## Optional weight / live balance scale mechanics.
@export var target_weight_sum: float = 0.0
@export var weight_slot_ids: PackedStringArray = PackedStringArray()
@export var enable_live_scale_pans: bool = false
@export var scale_left_slot_id: String = ""
@export var scale_right_slot_id: String = ""

## Optional light/laser beam visual chain across objects/mirrors.
@export var enable_light_beam_visual: bool = false
@export var beam_chain_ids: PackedStringArray = PackedStringArray()
@export var beam_color: Color = Color(1.0, 0.92, 0.35, 0.90)
