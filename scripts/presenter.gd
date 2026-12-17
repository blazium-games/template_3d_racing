extends Node3D

const Rules = preload("res://scripts/rules.gd")
const RIM := 6.0
const LANE_HALF := 1.3
const LAPS_NEEDED := 2
const BLEND_SEGMENTS := 64
const KERB_PIECES := 48
const GROVE := [
	preload("res://assets/kaykit_forest/Tree_1_A_Color1.gltf"),
	preload("res://assets/kaykit_forest/Tree_3_A_Color1.gltf"),
	preload("res://assets/kaykit_forest/Tree_4_A_Color1.gltf"),
]
const PEBBLE := preload("res://assets/kaykit_forest/Rock_1_A_Color1.gltf")
const SHRUB := preload("res://assets/kaykit_city_builder/bush.gltf")

var rules = Rules.new()
var along := 0.0
var rival_along := 1.2
var reject_left := 0.0
var shake_left := 0.0

@onready var oval_car: Node3D = $OvalCar
@onready var rival_mark: Node3D = $RivalCar
@onready var lap_board: Label = $Board/LapBoard
@onready var pause_veil: Control = $Board/PauseVeil
@onready var rig_eye: Camera3D = $RigEye
@onready var dust: CPUParticles3D = $OvalCar/Dust
@onready var cheer: CPUParticles3D = $StartStripe/Cheer
@onready var mid_stripe: MeshInstance3D = $MidStripe

func _ready() -> void:
	_lay_asphalt()
	_lay_kerbs()
	_plant_scenery()
	# The car starts parked on the stripe. That touch is not a lap.
	rules.note_stripe(true)
	_refresh_board()

func _process(delta: float) -> void:
	# W drives forward around the oval. S backs up. Backing over the stripe never counts.
	var forward := Input.is_action_pressed("stride_north")
	var backing := not forward and Input.is_action_pressed("stride_south")
	if forward:
		along = fposmod(along + delta, TAU)
	elif backing:
		along = fposmod(along - delta * 0.5, TAU)
	dust.emitting = forward or backing
	_park_on_oval(oval_car, along, 0.0)
	var mid := absf(along - PI) < 0.35
	var had_mid: bool = rules.mid_seen
	rules.note_mid(mid and forward)
	if rules.mid_seen and not had_mid:
		_flash_mid()
	var touching := along < 0.35 or along > TAU - 0.35
	var entering: bool = touching and not rules.on_stripe
	if entering:
		if rules.note_stripe(true):
			_cheer_lap()
		else:
			_reject_lap()
	else:
		rules.note_stripe(touching)
	reject_left = maxf(reject_left - delta, 0.0)
	rival_along = fposmod(rival_along + delta * 0.35, TAU)
	_park_on_oval(rival_mark, rival_along, 0.0)
	_shake_eye(delta)
	_refresh_board()
	if rules.may_finish():
		_go("res://scenes/finish.tscn")

func _notification(what: int) -> void:
	# BootGuard pauses the tree on Esc. Show the veil and a soft tone.
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_UNPAUSED:
		if pause_veil == null:
			return
		pause_veil.visible = what == NOTIFICATION_PAUSED
		$Chimes/PauseChime.play()

func _park_on_oval(body: Node3D, angle: float, lift: float) -> void:
	body.position = Vector3(sin(angle) * RIM, lift, cos(angle) * RIM)
	body.rotation.y = angle - PI / 2.0

func _refresh_board() -> void:
	var text := "Laps %d / %d" % [rules.laps, LAPS_NEEDED]
	if reject_left > 0.0:
		text += "\nNo lap: pass the yellow mid stripe first"
	if lap_board.text != text:
		lap_board.text = text
		lap_board.reset_size()

func _cheer_lap() -> void:
	cheer.restart()
	$Chimes/LapChime.play()
	shake_left = 0.25
	_pop_board(Color(0.85, 1.0, 0.6))

func _reject_lap() -> void:
	reject_left = 2.0
	$Chimes/NoLapChime.play()
	shake_left = 0.35
	_pop_board(Color(1.0, 0.45, 0.4))

func _flash_mid() -> void:
	$Chimes/MidChime.play()
	var glow := create_tween()
	glow.tween_property(mid_stripe, "scale", Vector3(1.6, 3.0, 1.0), 0.12)
	glow.tween_property(mid_stripe, "scale", Vector3.ONE, 0.3)

func _pop_board(tint: Color) -> void:
	lap_board.pivot_offset = lap_board.size / 2.0
	lap_board.modulate = tint
	var pop := create_tween().set_parallel()
	pop.tween_property(lap_board, "scale", Vector2(1.15, 1.15), 0.1)
	pop.tween_property(lap_board, "scale", Vector2.ONE, 0.25).set_delay(0.1)
	pop.tween_property(lap_board, "modulate", Color.WHITE, 0.6).set_delay(0.3)

func _shake_eye(delta: float) -> void:
	# Gentle screen shake through the camera offsets, so the rig itself never moves.
	shake_left = maxf(shake_left - delta, 0.0)
	var strength := shake_left * 0.4
	rig_eye.h_offset = randf_range(-strength, strength)
	rig_eye.v_offset = randf_range(-strength, strength)

func _lay_asphalt() -> void:
	# One flat ring mesh for the road, built once from the oval radius.
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(Vector3.UP)
	for i in BLEND_SEGMENTS:
		var a0 := float(i) / BLEND_SEGMENTS * TAU
		var a1 := float(i + 1) / BLEND_SEGMENTS * TAU
		var quad := [
			_ring_point(a0, RIM - LANE_HALF), _ring_point(a1, RIM - LANE_HALF),
			_ring_point(a1, RIM + LANE_HALF), _ring_point(a0, RIM + LANE_HALF),
		]
		for k in [0, 1, 2, 0, 2, 3]:
			tool.add_vertex(quad[k])
	var asphalt := StandardMaterial3D.new()
	asphalt.albedo_color = Color(0.2, 0.21, 0.25)
	asphalt.roughness = 0.9
	asphalt.cull_mode = BaseMaterial3D.CULL_DISABLED
	var road := MeshInstance3D.new()
	road.name = "Asphalt"
	road.mesh = tool.commit()
	road.material_override = asphalt
	add_child(road)

func _lay_kerbs() -> void:
	# Red and white kerb blocks on both edges, drawn as one MultiMesh.
	var block := BoxMesh.new()
	block.size = Vector3(0.22, 0.06, TAU * (RIM + LANE_HALF) / KERB_PIECES)
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	block.material = paint
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_colors = true
	many.mesh = block
	many.instance_count = KERB_PIECES * 2
	for i in KERB_PIECES:
		var angle := (float(i) + 0.5) / KERB_PIECES * TAU
		var shade := Color(0.85, 0.15, 0.15) if i % 2 == 0 else Color(0.95, 0.95, 0.95)
		for side in 2:
			var radius := RIM - LANE_HALF - 0.11 if side == 0 else RIM + LANE_HALF + 0.11
			var spot := Transform3D(Basis(Vector3.UP, angle + PI / 2.0),_ring_point(angle, radius) + Vector3(0, 0.03, 0))
			many.set_instance_transform(i * 2 + side, spot)
			many.set_instance_color(i * 2 + side, shade)
	var kerbs := MultiMeshInstance3D.new()
	kerbs.name = "Kerbs"
	kerbs.multimesh = many
	add_child(kerbs)

func _plant_scenery() -> void:
	# A fixed seed keeps the trees in the same spots on every run.
	var dice := RandomNumberGenerator.new()
	dice.seed = 7
	for i in 22:
		var angle := float(i) / 22.0 * TAU + dice.randf_range(-0.1, 0.1)
		_plant(GROVE[i % GROVE.size()], _ring_point(angle, dice.randf_range(10.0, 14.0)), dice.randf_range(0.6, 0.9), dice)
	for i in 5:
		_plant(SHRUB, _ring_point(float(i) / 5.0 * TAU + 0.6, dice.randf_range(2.2, 3.4)), 3.5, dice)
		_plant(PEBBLE, _ring_point(float(i) / 5.0 * TAU + 1.1, dice.randf_range(8.0, 9.0)), 1.2, dice)

func _plant(scene: PackedScene, spot: Vector3, size: float, dice: RandomNumberGenerator) -> void:
	var prop: Node3D = scene.instantiate()
	prop.position = spot
	prop.rotation.y = dice.randf() * TAU
	prop.scale = Vector3.ONE * size
	$Scenery.add_child(prop)

func _ring_point(angle: float, radius: float) -> Vector3:
	return Vector3(sin(angle) * radius, 0.0, cos(angle) * radius)

func _go(next_path: String) -> void:
	get_tree().change_scene_to_file(next_path)
