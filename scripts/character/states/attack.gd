extends PlayerState

@export var clips: Array[AttackClip] = []

var _active: bool = false
var _current_clip: AttackClip


func enter() -> void:
	_active = true
	_current_clip = _pick_clip()
	_connect_torso_end()
	player.begin_attack(_current_clip)


func exit() -> void:
	_active = false
	_current_clip = null
	_disconnect_torso_end()
	player.end_attack_visuals()


func physics_process(_delta: float) -> void:
	if player.is_on_floor():
		player.apply_ground_movement()
	else:
		player.apply_air_movement()


func _pick_clip() -> AttackClip:
	if clips.is_empty():
		return AttackClip.new()
	return clips[randi() % clips.size()]


func _connect_torso_end() -> void:
	var sprite := player.animated_sprite
	if not sprite.animation_finished.is_connected(_on_torso_finished):
		sprite.animation_finished.connect(_on_torso_finished)
	if not sprite.animation_looped.is_connected(_on_torso_finished):
		sprite.animation_looped.connect(_on_torso_finished)


func _disconnect_torso_end() -> void:
	var sprite := player.animated_sprite
	if sprite.animation_finished.is_connected(_on_torso_finished):
		sprite.animation_finished.disconnect(_on_torso_finished)
	if sprite.animation_looped.is_connected(_on_torso_finished):
		sprite.animation_looped.disconnect(_on_torso_finished)


func _on_torso_finished() -> void:
	if not _active or _current_clip == null:
		return
	if player.animated_sprite.animation != _current_clip.torso_animation:
		return
	transition_to(player.post_attack_state_name())
