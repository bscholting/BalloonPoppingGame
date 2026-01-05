extends Node2D

@export var balloon_scene: PackedScene
@export var max_misses: int = 5
@export var spawn_y_offset: float = 30.0
@export var padding_x: float = 40.0


var score: int = 0
var misses: int = 0
var playing: bool = true

@onready var score_label: Label = $CanvasLayer/ScoreLabel
@onready var miss_label: Label = $CanvasLayer/MissLabel
@onready var state_label: Label = $CanvasLayer/StateLabel
@onready var spawn_timer: Timer = $SpawnTimer
@onready var spawn_bottom: Marker2D = $SpawnBottom

func _ready() -> void:
	randomize()
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	_update_ui()

func _on_spawn_timer_timeout() -> void:
	if not playing:
		return
	_spawn_balloon()

func _spawn_balloon() -> void:
	if balloon_scene == null:
		push_warning("balloon_scene not set in Inspector!")
		return

	var b := balloon_scene.instantiate() as Area2D
	add_child(b)

	var view_w := get_viewport_rect().size.x
	var x := randf_range(padding_x, view_w - padding_x)

	var y := spawn_bottom.global_position.y + spawn_y_offset
	b.global_position = Vector2(x, y)

	# Connect signals from balloon
	b.popped.connect(_on_balloon_popped)
	b.escaped.connect(_on_balloon_escaped)

func _on_balloon_popped() -> void:
	score += 1
	_update_ui()

func _on_balloon_escaped() -> void:
	misses += 1
	if misses >= max_misses:
		_game_over()
	_update_ui()

func _game_over() -> void:
	playing = false
	spawn_timer.stop()
	state_label.text = "Game Over! Press R to restart."

func _update_ui() -> void:
	score_label.text = "Score: %d" % score
	miss_label.text = "Misses: %d/%d" % [misses, max_misses]
	if playing:
		state_label.text = "Pop balloons!"

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_R:
		get_tree().reload_current_scene()
