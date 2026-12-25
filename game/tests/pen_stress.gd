# 1,000 random shots. Exits 1 if any pen passes through another pen or the desk,
# or any shot is still moving after 6 seconds.
# godot --headless --fixed-fps 120 --script res://tests/pen_stress.gd [-- shots seed]
extends SceneTree


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var count := int(args[0]) if args.size() > 0 else 1000
	var seed_value := int(args[1]) if args.size() > 1 else 20261225
	await process_frame
	var sim := ShotSim.new(self, seed_value)
	await sim.run(count)
	for f in sim.failures.slice(0, 20):
		print("  ", f)
	print("Shots: %d  pen through pen: %d  pen through desk: %d  slower than 6 s: %d  longest rest: %.2f s" % [
		sim.shots, sim.pass_through, sim.through_desk, sim.too_slow, sim.longest_rest])
	sim.free_desk()
	quit(1 if sim.failed() > 0 else 0)
