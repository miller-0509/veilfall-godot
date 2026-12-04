class_name Shard
extends Node2D

## Data shard: a pulsing cyan orb the player collects for points and rank.

var taken := false


func _ready() -> void:
	var art := Art.new()
	art.kind = "orb"
	art.animated = true
	add_child(art)


func collect() -> void:
	taken = true
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2(1.8, 1.8), 0.14)
	tween.tween_property(self, "modulate:a", 0.0, 0.14)
	tween.chain().tween_callback(hide)
