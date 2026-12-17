extends Node

# Scripted walkthrough for the preview video and a quick smoke check.
# It moves itself under /root, opens the real main scene, and presses the same
# actions a player would. Open tools/capture/capture.tscn and press F6 to watch it.

const OPENER := "res://scenes/opener.tscn"

# Each step: start second, kind, argument, then a note for the overlay.
const SCRIPT_STEPS := [
	[0.6, "press", "stride_north", "Hold W to drive the blue car around the oval."],
	[1.5, "release", "stride_north", ""],
	[1.7, "press", "stride_south", "S backs up. Backing over the white stripe is not a lap."],
	[3.3, "release", "stride_south", ""],
	[3.4, "check_backed", null, ""],
	[3.6, "press", "stride_north", "Pass the yellow mid stripe, then cross the white stripe."],
	[9.6, "check_lap", null, "One lap counted."],
	[9.8, "halt", null, "Esc pauses the race."],
	[10.1, "mark", null, ""],
	[10.8, "check_paused", null, ""],
	[11.0, "halt", null, "Esc again resumes. Second lap opens the finish."],
	[17.4, "release", "stride_north", ""],
	[17.6, "check_finish", null, "Two laps: scenes/finish.tscn"],
	[19.0, "finish", null, ""],
]

var clock := 0.0
var step := 0
var paused_along := 0.0
var held: PackedStringArray = []
var failures: PackedStringArray = []
var note: Label

func _ready() -> void:
	# Keep ticking while BootGuard pauses the tree.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup.call_deferred()

func _setup() -> void:
	var tree := get_tree()
	get_parent().remove_child(self)
	tree.root.add_child(self)
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	note = Label.new()
	# DEMO_NO_CAPTIONS=1 hides the overlay and the HUD, for clean frames such as the header image.
	note.visible = OS.get_environment("DEMO_NO_CAPTIONS") == ""
	note.add_theme_font_override("font", load("res://assets/font_m5x7/m5x7.ttf"))
	note.position = Vector2(24, 650)
	note.add_theme_font_size_override("font_size", 32)
	note.add_theme_constant_override("outline_size", 6)
	note.add_theme_color_override("font_outline_color", Color(0.137, 0.11, 0.216))
	layer.add_child(note)
	# Let BootGuard finish its camera check on HoldEye before the swap.
	await tree.process_frame
	await tree.process_frame
	tree.change_scene_to_file(OPENER)

func _physics_process(delta: float) -> void:
	clock += delta
	# Clean mode also hides the race HUD, so header frames show only the track.
	if note != null and not note.visible and _race() != null:
		_race().get_node("Board").visible = false
	# Re-press held actions each tick: a focus change can release them mid-run.
	for action in held:
		Input.action_press(action)
	while step < SCRIPT_STEPS.size() and clock >= SCRIPT_STEPS[step][0]:
		_play_step(SCRIPT_STEPS[step])
		step += 1

func _play_step(entry: Array) -> void:
	var kind: String = entry[1]
	var arg = entry[2]
	if entry[3] != "":
		note.text = entry[3]
	var race := _race()
	match kind:
		"press":
			held.append(arg)
			Input.action_press(arg)
		"release":
			held.remove_at(held.find(arg))
			Input.action_release(arg)
		"halt":
			# Send a real event so BootGuard's _unhandled_input sees it.
			var tap := InputEventAction.new()
			tap.action = "halt"
			tap.pressed = true
			Input.parse_input_event(tap)
		"mark":
			paused_along = race.along
		"check_backed":
			print("demo: along=%.2f laps=%d reject_left=%.2f" % [race.along, race.rules.laps, race.reject_left])
			_expect(race.rules.laps == 0, "backing over the stripe did not count")
			_expect(race.reject_left > 0.0, "the board showed the rejection")
		"check_lap":
			print("demo: along=%.2f laps=%d" % [race.along, race.rules.laps])
			_expect(race.rules.laps == 1, "one forward lap counted")
		"check_paused":
			print("demo: paused=%s along=%.2f" % [get_tree().paused, race.along])
			_expect(get_tree().paused, "Esc paused the tree")
			_expect(is_equal_approx(race.along, paused_along), "the car held still while paused")
		"check_finish":
			var scene := get_tree().current_scene
			print("demo: scene=%s" % (scene.name if scene != null else "none"))
			_expect(scene != null and scene.name == "Follow", "two laps opened the finish scene")
		"finish":
			print("demo: %s" % ("PASS" if failures.is_empty() else "FAIL " + ", ".join(failures)))
			get_tree().quit(0 if failures.is_empty() else 1)

func _race() -> Node3D:
	var scene := get_tree().current_scene
	if scene == null or scene.name != "Opener":
		return null
	return scene

func _expect(ok: bool, what: String) -> void:
	print("demo: %s %s" % ["ok" if ok else "FAILED", what])
	if not ok:
		failures.append(what)
