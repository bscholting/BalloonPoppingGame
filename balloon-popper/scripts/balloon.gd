extends Area2D

signal popped
signal escaped

@export var speed: float = 150.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#Click detection
	input_event.connect(_on_input_event)
	# Miss detection when it leaves on screen
	$VisibleOnScreenEnabler2D.screen_exited.connect(_on_screen_exited)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position.y -= speed * delta

func _on_input_event(_viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		popped.emit()
		queue_free()

func _on_screen_exited() -> void:
	escaped.emit()
	queue_free()
