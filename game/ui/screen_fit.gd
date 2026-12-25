class_name ScreenFit
extends RefCounted
## Keeps the 2D layer the right size on every screen shape.
## Portrait uses the 1080 x 1920 base. Landscape swaps it to 1920 x 1080, so the
## short side always maps to 1080 canvas pixels. Without the swap a landscape phone
## would draw every button at about a quarter of its portrait size, far under 48 dp.

const BASE_PORTRAIT := Vector2i(1080, 1920)
const BASE_LANDSCAPE := Vector2i(1920, 1080)
const MIN_TOUCH_DP := 48.0


static func base_for(window: Vector2i) -> Vector2i:
	return BASE_LANDSCAPE if window.x > window.y else BASE_PORTRAIT


## The canvas size the UI really gets for a window (stretch canvas_items, aspect expand).
static func canvas_for(window: Vector2i) -> Vector2:
	var base := Vector2(base_for(window))
	var scale := minf(window.x / base.x, window.y / base.y)
	return Vector2(window) / scale


## Canvas pixels per window pixel. Window pixels are treated as dp for the check sizes.
static func px_per_dp(window: Vector2i) -> float:
	return canvas_for(window).x / window.x


static func min_touch_px(window: Vector2i) -> float:
	return MIN_TOUCH_DP * px_per_dp(window)


## Applies the right base size to a window. App calls this on every resize.
static func apply(win: Window) -> void:
	var base := base_for(win.size)
	if win.content_scale_size != base:
		win.content_scale_size = base


## Safe-area insets in canvas pixels (left, top, right, bottom). Zero on desktop.
static func safe_insets(win: Window) -> Vector4:
	var safe := DisplayServer.get_display_safe_area()
	var screen := DisplayServer.screen_get_size()
	if safe.size == Vector2i.ZERO or screen == Vector2i.ZERO or win.mode != Window.MODE_FULLSCREEN:
		return Vector4.ZERO
	var k := canvas_for(win.size).x / float(win.size.x)
	return Vector4(safe.position.x, safe.position.y,
		screen.x - safe.end.x, screen.y - safe.end.y) * k
