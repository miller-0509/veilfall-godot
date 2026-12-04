class_name Effects
extends RefCounted


static func burst(parent: Node, at: Vector2, amount: int, color: Color) -> void:
	var particles := CPUParticles2D.new()
	particles.position = at
	particles.amount = amount
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.lifetime = 0.5
	particles.spread = 180.0
	particles.initial_velocity_min = 60.0
	particles.initial_velocity_max = 180.0
	particles.gravity = Vector2(0.0, 300.0)
	particles.scale_amount_min = 2.0
	particles.scale_amount_max = 4.0
	particles.color = color
	parent.add_child(particles)
	particles.emitting = true
	particles.finished.connect(particles.queue_free)
