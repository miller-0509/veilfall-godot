extends SceneTree

func _init() -> void:
	var min_spikes := 999
	var shard_hits := 0
	var seeds_below_3 := []
	for s in range(1, 41):
		var layout := LevelOne.generate(s)
		var count: int = layout["spikes"].size()
		min_spikes = min(min_spikes, count)
		if count < 3:
			seeds_below_3.append(s)
		for spike in layout["spikes"]:
			for shard in LevelOne.SHARDS:
				if absf(spike[0] - shard[0]) < spike[2] * 0.5 + 34.0:
					shard_hits += 1
	print("MIN_SPIKES=%d shard_hits=%d seeds_below_3=%s" % [min_spikes, shard_hits, str(seeds_below_3)])
	quit()
