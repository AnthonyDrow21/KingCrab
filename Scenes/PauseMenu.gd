extends CanvasLayer

func _ready() -> void:
	hide();

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):   # Escape by default
		toggle()
		get_viewport().set_input_as_handled()

func toggle() -> void:
	visible = not visible;
	get_tree().paused = visible;


func _on_btn_quit_pressed() -> void:
	get_tree().quit();


func _on_btn_resume_pressed() -> void:
	toggle();
