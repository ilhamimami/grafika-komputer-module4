@tool
extends Node3D

@export var scripted_speed: float = 1.0
@export var stride_per_cycle: float = 1.0
@export var cycle_rate: float = 1.0
@export var loop_seconds: float = 8.0

var _body: Node3D
var _model: Node3D
var _anim_player: AnimationPlayer
var _markers: Node3D
var _t := 0.0
var _next_footfall_t := 0.0
var _step := 0


func _ready() -> void:
	_body = Node3D.new()
	add_child(_body)

	var model_scene = load("res://assets/male_skeleton_animated.glb")

	if model_scene:
		_model = model_scene.instantiate()
		_body.add_child(_model)

		_model.scale = Vector3(0.2, 0.2, 0.2)
		_model.position = Vector3.ZERO
		_model.rotation.y = PI / 2

		_anim_player = _find_animation_player(_model)

		if _anim_player:
			print("Animasi tersedia: ", _anim_player.get_animation_list())

			if _anim_player.has_animation("walk"):
				var walk_anim: Animation = _anim_player.get_animation("walk")
				walk_anim.loop_mode = Animation.LOOP_LINEAR

				print("Durasi animasi walk: ", walk_anim.length, " detik")

				_anim_player.play("walk")
				print("Animasi WALK berhasil diputar dan di-loop!")
			else:
				push_warning("Animasi walk tidak ditemukan!")
		else:
			push_warning("AnimationPlayer tidak ditemukan pada model!")

	else:
		push_error("Model GLB gagal dimuat!")

	_markers = Node3D.new()
	add_child(_markers)


func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node

	for child in node.get_children():
		var result = _find_animation_player(child)
		if result != null:
			return result

	return null


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return

	_t += delta

	if _t > loop_seconds:
		_restart()

	_body.position.x = scripted_speed * _t

	var half_cycle := 1.0 / (2.0 * cycle_rate)

	if _t >= _next_footfall_t:
		_drop_footfall(_t)
		_next_footfall_t += half_cycle


func _restart() -> void:
	_t = 0.0
	_next_footfall_t = 0.0
	_step = 0

	for m in _markers.get_children():
		m.queue_free()


func _drop_footfall(t: float) -> void:
	var marker := MeshInstance3D.new()
	var box := BoxMesh.new()

	box.size = Vector3(0.3, 0.02, 0.15)
	marker.mesh = box

	var animated_x: float = stride_per_cycle * cycle_rate * t
	var side := 1.0 if _step % 2 == 0 else -1.0
	_step += 1

	marker.position = Vector3(animated_x, 0.01, 0.12 * side)

	var mat := StandardMaterial3D.new()
	var slide: float = scripted_speed * t - animated_x

	if abs(slide) > 0.05:
		mat.albedo_color = Color(0.9, 0.2, 0.2)
	else:
		mat.albedo_color = Color(0.2, 0.9, 0.3)

	marker.material_override = mat
	_markers.add_child.call_deferred(marker)
