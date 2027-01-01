class_name AutoResolution
extends Node
## Draws the 3D room at a lower resolution on phones that cannot keep up (menus and text stay
## sharp). On the Vivo V2355 this took play from 39 to about 60 fps (1 Jan 2027), but on the
## Galaxy F17 a lower resolution was slower, so it is tried only after WINDOWS slow spells in
## a row and kept, and remembered, only when it helps. main.gd adds it on phones.

const LOW := 0.7
const WINDOW_USEC := 5_000_000
const WINDOWS := 3
const SLOW_FPS := 45.0
## Least gain (fps) that makes the softer picture worth keeping.
const GAIN := 5.0
const KEY := &"low_resolution"

var done := false
var _fps: Array[float] = []
var _before := 0.0        # fps at full resolution, once the lower one is being tried
var _since := 0
var _frames := 0


func _ready() -> void:
	if Settings.is_on(KEY):
		done = true
		_scale(LOW)


func _process(_delta: float) -> void:
	# Still screens and the battery saver draw 30 frames a second on purpose.
	if done or Engine.max_fps < 60:
		_since = 0
		return
	var now := Time.get_ticks_usec()
	if _since == 0:
		_since = now
		_frames = 0
		return
	_frames += 1
	if now - _since >= WINDOW_USEC:
		add_window(_frames * 1_000_000.0 / (now - _since))
		_since = 0


## Takes the frame rate of one spell of play and decides what to do.
func add_window(fps: float) -> void:
	if done:
		return
	if _before == 0.0 and fps >= SLOW_FPS:
		_fps.clear()
		return
	_fps.append(fps)
	if _fps.size() < WINDOWS:
		return
	var mean: float = _fps.reduce(func(a: float, b: float) -> float: return a + b) / WINDOWS
	_fps.clear()
	if _before == 0.0:
		_before = mean
		_scale(LOW)
		return
	done = true
	if mean >= _before + GAIN:
		Settings.set_on(KEY, true)
	else:
		_scale(1.0)
	print("RESOLUTION %.0f fps before, %.0f after, scale %.1f" % [_before, mean, get_viewport().scaling_3d_scale])


func _scale(s: float) -> void:
	get_viewport().scaling_3d_scale = s
