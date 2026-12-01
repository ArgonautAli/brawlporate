extends PlayerState

@export var clips: Array[AttackClip] = []

var _active: bool = false


func enter() -> void:
	_active = true
	if not player.animated_sprite.animation_finished.is_connected(_on_torso_finished):
		player.animated_sprite.animation_finished.connect(_on_torso_finished)
	player.begin_attack(_clip())


func exit() -> void:
	_active = false
	if player.animated_sprite.animation_finished.is_connected(_on_torso_finished):
		player.animated_sprite.animation_finished.disconnect(_on_torso_finished)
	player.end_attack_visuals()


func physics_process(_delta: float) -> void:
	if player.is_on_floor():
		player.apply_ground_movement()
	else:
		player.apply_air_movement()


func _clip() -> AttackClip:
	if clips.is_empty():
		return AttackClip.new()
	return clips[0]


func _on_torso_finished() -> void:
	if not _active:
		return
	if player.animated_sprite.animation != _clip().torso_animation:
		return
	transition_to(player.post_attack_state_name())
