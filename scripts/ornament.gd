class_name Ornament
extends Control

## Gothic chrome for the interface: a corner frame and a rule with a central diamond.

var kind := "rule"
var color := Palette.GOLD


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	if kind == "frame":
		_frame()
	else:
		_rule()


func _frame() -> void:
	var inset := 14.0
	var arm := 42.0
	var w := size.x
	var h := size.y
	draw_rect(Rect2(inset, inset, w - inset * 2.0, h - inset * 2.0), Color(color, 0.06), false, 1.0)
	var corners := [
		Vector2(inset, inset),
		Vector2(w - inset, inset),
		Vector2(inset, h - inset),
		Vector2(w - inset, h - inset),
	]
	for corner in corners:
		var sx := 1.0 if corner.x < w * 0.5 else -1.0
		var sy := 1.0 if corner.y < h * 0.5 else -1.0
		draw_line(corner, corner + Vector2(arm * sx, 0.0), Color(color, 0.5), 1.0)
		draw_line(corner, corner + Vector2(0.0, arm * sy), Color(color, 0.5), 1.0)
		_diamond(corner, 4.0, Color(color, 0.55))


func _rule() -> void:
	var y := size.y * 0.5
	var half := size.x * 0.5
	var line := Color(color, 0.7)
	draw_line(Vector2(0.0, y), Vector2(half - 18.0, y), line, 1.0)
	draw_line(Vector2(half + 18.0, y), Vector2(size.x, y), line, 1.0)
	_diamond(Vector2(half, y), 5.0, Color(color, 0.85))


func _diamond(center: Vector2, radius: float, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0.0, -radius),
		center + Vector2(radius, 0.0),
		center + Vector2(0.0, radius),
		center + Vector2(-radius, 0.0),
	]), col)
