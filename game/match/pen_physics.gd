class_name PenPhysics
extends RefCounted
## Shared physics numbers for the desk and pens. 1 unit = 10 cm.

const DESK_TOP_Y := 0.0
const DESK_SIZE := Vector2(5.5, 8.0)        # x = width, y = depth (world Z)
const DESK_SIZE_WIDE := Vector2(8.5, 8.0)   # the desk for 4 to 6 players
const DESK_THICKNESS := 0.3
const FLOOR_Y := -7.5                         # 75 cm below the desk top

## "Stopped": every pen in play under these speeds for STOP_TIME seconds.
const STOP_LINEAR := 0.05                     # units/s (5 mm/s)
const STOP_ANGULAR := 0.3                     # rad/s
const STOP_TIME := 0.4
## Game Rules: "a pen balances forever: if nothing has moved for 2 seconds, it
## is in". Nothing moved = no pen in play left these limits around where it was.
const BALANCE_TIME := 2.0
const BALANCE_MOVE := 0.05                    # units (5 mm)
const BALANCE_TURN := 0.1                     # radians
## Settling: a pen rocking slowly on an edge or on another pen keeps going far
## longer than a real one. After SETTLE_TIME seconds under these speeds it is
## slowed by SETTLE_DAMP per second until it stops.
const SETTLE_LINEAR := 0.3
const SETTLE_ANGULAR := 3.0
const SETTLE_TIME := 0.8
const SETTLE_DAMP := 8.0
## If it is still creeping after this long (resting on another pen or on the
## desk edge, where the engine can feed it tiny motion), it is put to sleep.
## It wakes as soon as anything touches it.
const SETTLE_SLEEP_TIME := 2.0
## "Out": the pen's balance point is this far below the desk top.
## A pen hanging over the edge stays above it, so it is still in.
const OUT_DEPTH := 0.5

## Flick strength. The final pull-to-power curve belongs to Flick and Aim;
## these values give the measured feel: a pull of 0.8 pen lengths slides the
## standard pen about a quarter of a pen length.
## The three static vars can be changed while running (the physics lab does).
## A full pull is 2 pen lengths: long enough for control, short enough that a pen
## at the far edge of the desk can still be pulled on a small phone (Flick and Aim).
const MAX_PULL := 3.0                         # units of pull for full power
static var pull_curve := 2.0                  # power = (pull / MAX_PULL) ^ pull_curve
static var max_impulse := 26.0
## How much a push away from the balance point turns the pen. 1.0 = a true
## off-centre impulse, which spins a pen far faster than a real flick.
static var spin_factor := 0.5
## Safety limits. Faster than this, the desk contact cannot keep up with a pen
## as thin as ours, and pens start to dig into the desk.
const MAX_SPEED := 40.0                       # units/s (4 m/s)
const MAX_SPIN := 25.0                        # rad/s

const LAYER_DESK := 1 << 0
const LAYER_PENS := 1 << 1
const LAYER_FLOOR := 1 << 2
const LAYER_ROOM := 1 << 3


static func power_for_pull(pull: float) -> float:
	return pow(clampf(pull / MAX_PULL, 0.0, 1.0), pull_curve)


## A finger gives a light pen less push than a heavy one, so the impulse grows
## with the square root of the mass: light pens still go faster, but not wildly.
static func impulse_for_pull(pull: float, mass: float = 1.0) -> float:
	return power_for_pull(pull) * max_impulse * sqrt(mass)
