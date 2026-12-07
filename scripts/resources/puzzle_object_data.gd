class_name PuzzleObjectData
extends Resource
## Data definition for an interactive object in a data-driven Mind Trap puzzle.

@export var object_id: String = "obj"
@export var display_name: String = "Object"
@export var visual_type: String = "block"
@export_file("*.png", "*.jpg", "*.svg") var texture_path: String = ""
@export var color_tint: Color = Color(1.0, 0.82, 0.28)
@export var custom_label: String = ""

## Position in virtual 1000x900 stage coordinates (auto-scaled to responsive PuzzleStage).
@export var stage_position: Vector2 = Vector2(500, 500)
@export var stage_size: Vector2 = Vector2(140, 140)
@export var initial_rotation_deg: float = 0.0
@export var target_rotation_deg: float = 0.0
@export var rotation_step_deg: float = 90.0

@export var can_tap: bool = true
@export var can_drag: bool = false
@export var can_rotate: bool = false
@export var is_connectable: bool = false
@export var return_on_miss: bool = false
@export var is_hidden: bool = false
@export var hidden_under_id: String = ""
@export var reveal_distance: float = 110.0
@export var z_order: int = 0
@export var initial_state: String = "default"

## Extended mechanics (dials, hold, lens hover reveal, weights, memory)
@export var cycle_states: PackedStringArray = PackedStringArray()
@export var hold_duration: float = 0.0
@export var reveal_on_hover_tool_id: String = ""
@export var hover_reveal_text: String = ""
@export var weight: float = 0.0
@export var is_memory_hidden: bool = false
@export var memory_flash_order: int = 0
@export var allow_offstage_drag: bool = false
