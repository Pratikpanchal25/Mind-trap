class_name GameplayBackground
extends Control
## Reusable gameplay backdrop that softens, desaturates, and frames decorative room art so puzzle elements pop.

const SOFTEN_SHADER := preload("res://assets/shaders/bg_soften.gdshader")

@onready var _bg_rect: TextureRect = $BackgroundTexture
@onready var _level_env: LevelEnvironment = $LevelEnvironment
@onready var _wash_rect: ColorRect = $SoftWash

var _mat: ShaderMaterial


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg_rect.material = null
	if _wash_rect != null:
		_wash_rect.color = Color(1.0, 1.0, 1.0, 0.0)


func configure(texture_path: String, particle_mode: String, mood_tint: Color) -> void:
	if not texture_path.is_empty() and ResourceLoader.exists(texture_path):
		_bg_rect.texture = load(texture_path) as Texture2D
	if _level_env != null:
		_level_env.configure(particle_mode, mood_tint)
	if _wash_rect != null:
		_wash_rect.color = Color(1.0, 1.0, 1.0, 0.0)
