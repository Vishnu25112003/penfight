class_name Motion
extends RefCounted
## Shared motion from Plan/Look and Feel.md.
## Default: fast start, soft stop (QUINT, OUT). Paper and stamps overshoot (BACK, OUT).
## With reduce_motion on, slides, tilts, pops and shakes become a short fade.
## Moves use Control.offset_transform_*, so they work inside containers too.

const PRESS := 0.15
const CARD := 0.3
const PAGE := 0.5
const FADE := 0.15

## Set from the Home Menu switch (saved by the Save page).
static var reduce_motion := false


## A quick squash on press.
static func press(c: Control) -> Tween:
	_prepare(c)
	var tw := c.create_tween()
	if reduce_motion:
		tw.tween_property(c, "modulate:a", 0.75, FADE * 0.5)
		tw.tween_property(c, "modulate:a", 1.0, FADE * 0.5)
		return tw
	tw.tween_property(c, "offset_transform_scale", Vector2(0.96, 0.96), PRESS * 0.4).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tw.tween_property(c, "offset_transform_scale", Vector2.ONE, PRESS * 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return tw


## A card arriving: grows from slightly small with a little overshoot.
static func pop_in(c: Control) -> Tween:
	_prepare(c)
	var tw := c.create_tween()
	if reduce_motion:
		return fade_in(c)
	c.modulate.a = 0.0
	c.offset_transform_scale = Vector2(0.85, 0.85)
	tw.set_parallel(true)
	tw.tween_property(c, "modulate:a", 1.0, CARD * 0.6)
	tw.tween_property(c, "offset_transform_scale", Vector2.ONE, CARD).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return tw


## A page sliding in from `from` pixels away (for example Vector2(0, 600) = from below).
static func slide_in(c: Control, from: Vector2) -> Tween:
	_prepare(c)
	if reduce_motion:
		return fade_in(c)
	var tw := c.create_tween()
	c.offset_transform_position = from
	tw.tween_property(c, "offset_transform_position", Vector2.ZERO, PAGE).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	return tw


## A stamp landing: big, then down with overshoot.
static func stamp(c: Control) -> Tween:
	_prepare(c)
	if reduce_motion:
		return fade_in(c)
	var tw := c.create_tween()
	c.offset_transform_scale = Vector2(1.6, 1.6)
	c.modulate.a = 0.0
	tw.set_parallel(true)
	tw.tween_property(c, "modulate:a", 1.0, PRESS)
	tw.tween_property(c, "offset_transform_scale", Vector2.ONE, CARD).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return tw


## A small sideways shake, for "not allowed".
static func shake(c: Control, strength := 14.0) -> Tween:
	_prepare(c)
	if reduce_motion:
		var f := c.create_tween()
		f.tween_property(c, "modulate:a", 0.6, FADE * 0.5)
		f.tween_property(c, "modulate:a", 1.0, FADE * 0.5)
		return f
	var tw := c.create_tween()
	for x in [strength, -strength * 0.8, strength * 0.5, -strength * 0.25, 0.0]:
		tw.tween_property(c, "offset_transform_position", Vector2(x, 0), PRESS / 5.0)
	return tw


static func fade_in(c: Control) -> Tween:
	var tw := c.create_tween()
	c.modulate.a = 0.0
	tw.tween_property(c, "modulate:a", 1.0, FADE)
	return tw


static func fade_out(c: Control) -> Tween:
	var tw := c.create_tween()
	tw.tween_property(c, "modulate:a", 0.0, FADE)
	return tw


## A fixed tilt that does not change layout or touch areas. Ignored with reduce motion.
static func tilt(c: Control, degrees: float) -> void:
	_prepare(c)
	c.offset_transform_rotation = 0.0 if reduce_motion else deg_to_rad(degrees)


static func _prepare(c: Control) -> void:
	c.offset_transform_enabled = true
	c.offset_transform_visual_only = true
	c.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
