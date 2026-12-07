class_name PuzzleSlotData
extends Resource
## Target or arrangement slot definition for drag-and-drop and arrangement puzzles.

@export var slot_id: String = "slot_1"
@export var label: String = ""
@export var stage_position: Vector2 = Vector2(300, 450)
@export var stage_size: Vector2 = Vector2(150, 150)
@export var accepted_object_id: String = ""
@export var accepted_object_ids: PackedStringArray = PackedStringArray()
@export var snap_on_drop: bool = true
@export var slot_color: Color = Color(0.95, 0.88, 0.74, 0.55)
