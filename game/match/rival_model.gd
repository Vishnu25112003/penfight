class_name RivalModel
extends RefCounted
## A quick guess at what a flick will do, so a rival can try many shots without running
## the physics (Plan/Solo/Rivals.md). Pens are segments on the desk seen from above.
##
## Measured from the real physics (test_rivals.gd checks these still match):
## - SLIDE: how far each pen slides when flicked at its balance point, for pulls 0.5 to
##   3.0 in steps of 0.25 (20 = goes off any desk).
## - A hit pen travels about PUSH x (how far the shooter would still have slid) x (how far
##   that pen slides compared with the First Bench).
## - The shooter carries on part of its leftover slide: about 0.1 of it at pull 1.5 up to
##   0.32 at full pull, times 2m/(m + m_target).
## - A full-power flick from very close makes the shooter jump and fly off sideways
##   (JUMP_PULL, JUMP_GAP): predict() marks it, and rivals treat it as a big risk.
## - A glancing hit: the shooter keeps about GLANCE x sin^2 of its leftover slide, sideways.

const SLIDE := {
	&"first_bench": [0.07, 0.16, 0.27, 0.42, 0.7, 1.15, 1.82, 2.75, 4.0, 5.62, 7.64],
	&"needle": [0.12, 0.29, 0.44, 0.74, 1.27, 2.11, 3.34, 5.01, 7.2, 20.0, 20.0],
	&"rubber_dada": [0.04, 0.09, 0.16, 0.25, 0.41, 0.67, 1.05, 1.57, 2.25, 3.12, 4.17],
	&"top_heavy": [0.08, 0.19, 0.35, 0.54, 0.8, 1.22, 1.84, 2.7, 3.86, 5.35, 7.22],
	&"gel_gundu": [0.06, 0.15, 0.27, 0.41, 0.65, 1.02, 1.59, 2.38, 3.44, 4.82, 6.54],
	&"steel_sir": [0.06, 0.13, 0.23, 0.34, 0.55, 0.88, 1.37, 2.06, 2.99, 4.19, 5.7],
	&"triangle_crown": [0.06, 0.08, 0.12, 0.25, 0.49, 0.88, 1.48, 2.31, 3.44, 4.9, 6.73],
}
const PULL_FIRST := 0.5
const PULL_STEP := 0.25
const PUSH := 0.5
const FOLLOW_LOW := 0.1
const FOLLOW_HIGH := 0.32
const GLANCE := 0.8
const JUMP_PULL := 2.75
const JUMP_GAP := 0.45
const CONTACT := 0.14          # two pen radii, roughly, for when two pens touch


## How far `pen_id` slides for a pull (straight-line, no hit).
static func slide(pen_id: StringName, pull: float) -> float:
	var row: Array = SLIDE.get(pen_id, SLIDE[&"first_bench"])
	var f := (clampf(pull, PULL_FIRST, PenPhysics.MAX_PULL) - PULL_FIRST) / PULL_STEP
	var i := mini(int(f), row.size() - 2)
	if pull < PULL_FIRST:
		return float(row[0]) * pull / PULL_FIRST
	return lerpf(float(row[i]), float(row[i + 1]), f - i)


## How far a pen slides compared with the First Bench (mid pulls).
static func slide_ratio(pen_id: StringName) -> float:
	return slide(pen_id, 2.25) / slide(&"first_bench", 2.25)


## One pen as the model sees it: {id, pos (Vector2 x,z), axis (unit Vector2), half, mass}.
static func pen_state(pen: Pen) -> Dictionary:
	var b := pen.balance_point()
	var a := pen.axis_point(1.0) - pen.axis_point(-1.0)
	var ax := Vector2(a.x, a.z)
	return {id = pen.data.id, pos = Vector2(b.x, b.z), axis = ax.normalized() if ax.length() > 0.01 else Vector2.RIGHT,
		half = pen.data.length * 0.5, mass = pen.data.mass}


## Where `me`, moving along `dir`, first touches `other`: {at (distance, INF if never),
## normal (unit Vector2 from me towards other at the touch)}.
static func contact(me: Dictionary, dir: Vector2, other: Dictionary) -> Dictionary:
	var best := INF
	var normal := dir
	for u in [-1.0, -0.5, 0.0, 0.5, 1.0]:
		var p: Vector2 = me.pos + me.axis * me.half * u
		for v in [-1.0, -0.75, -0.5, -0.25, 0.0, 0.25, 0.5, 0.75, 1.0]:
			var q: Vector2 = other.pos + other.axis * other.half * v
			var w := q - p
			var along := w.dot(dir)
			if along <= 0.0:
				continue
			var perp := absf(w.cross(dir))
			if perp < CONTACT:
				var s := along - sqrt(CONTACT * CONTACT - perp * perp)
				if s < best:
					best = s
					normal = (q - (p + dir * s)).normalized()
	return {at = best, normal = normal}


## How far `me` can move along `dir` before touching `other`, or INF.
static func contact_distance(me: Dictionary, dir: Vector2, other: Dictionary) -> float:
	return contact(me, dir, other).at


## What a flick of pens[me] along dir with pull does:
## {hit (index or -1), me_end (Vector2), target_end (Vector2), jump (bool)}.
## A hit sends the other pen along the contact normal with the square part of the blow
## (cos^2 of the energy); the shooter keeps the glancing part (sin^2) and slides off sideways.
static func predict(pens: Array, me: int, dir: Vector2, pull: float, push_scale := 1.0) -> Dictionary:
	var shooter: Dictionary = pens[me]
	var reach := slide(shooter.id, pull)
	var hit := -1
	var first := {at = INF, normal = dir}
	for i in pens.size():
		if i == me or pens[i] == null:
			continue
		var c := contact(shooter, dir, pens[i])
		if c.at < first.at:
			first = c
			hit = i
	var at: float = first.at
	if hit < 0 or at >= reach:
		return {hit = -1, me_end = shooter.pos + dir * reach, target_end = Vector2.ZERO, jump = false}
	var left := reach - at
	var target: Dictionary = pens[hit]
	var n: Vector2 = first.normal
	var square := clampf(dir.dot(n), 0.0, 1.0)
	square *= square
	var push: float = PUSH * left * slide_ratio(target.id) * push_scale * square
	var keep := lerpf(FOLLOW_LOW, FOLLOW_HIGH, clampf((pull - 1.5) / 1.5, 0.0, 1.0))
	var follow: float = keep * left * 2.0 * shooter.mass / (shooter.mass + target.mass) * square
	var tangent := dir - n * dir.dot(n)
	var glance: float = GLANCE * left * (1.0 - square)
	var me_end: Vector2 = shooter.pos + dir * at + dir * follow
	if tangent.length() > 0.001:
		me_end += tangent.normalized() * glance
	return {hit = hit, me_end = me_end, target_end = target.pos + n * push,
		jump = pull > JUMP_PULL and at < JUMP_GAP}


## How far inside the desk a point is (negative = off).
static func margin(p: Vector2, desk_size: Vector2) -> float:
	return minf(desk_size.x * 0.5 - absf(p.x), desk_size.y * 0.5 - absf(p.y))
