# Replays one shot from the stress test and prints its pens frame by frame.
# godot --headless --fixed-fps 240 --script res://tests/tools/replay_shot.gd -- <shot number> [seed]
extends SceneTree


func _initialize() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	var seed_value := int(args[1]) if args.size() > 1 else 20261225
	var sim := ShotSim.new(self, seed_value)
	sim.trace_shot = int(args[0])
	await sim.run(sim.trace_shot)
	print(sim.failures.filter(func(f: String) -> bool: return f.contains("shot %d " % sim.trace_shot)))
	sim.free_desk()
	quit()
