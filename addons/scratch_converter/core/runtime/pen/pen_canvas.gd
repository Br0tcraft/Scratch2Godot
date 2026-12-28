class_name ScratchPenCanvas
extends Node2D


const KIND_LINE := 0
const KIND_STAMP := 1

var _ops: Array = []


func clear() -> void:
	_ops.clear()
	queue_redraw()


func add_line(from: Vector2, to: Vector2, color: Color, width: float) -> void:
	if width <= 0.0:
		return
	_ops.append({
		"kind": KIND_LINE,
		"from": from,
		"to": to,
		"color": color,
		"width": width,
	})
	queue_redraw()


func add_stamp(sprite2d: Sprite2D) -> void:
	if sprite2d == null or sprite2d.texture == null:
		return
	var tex := sprite2d.texture
	var xform := get_global_transform().affine_inverse() * sprite2d.get_global_transform()
	var rect := Rect2(sprite2d.offset - tex.get_size() * 0.5, tex.get_size())
	_ops.append({
		"kind": KIND_STAMP,
		"texture": tex,
		"rect": rect,
		"xform": xform,
		"modulate": sprite2d.modulate,
	})
	queue_redraw()


func _draw() -> void:
	for op in _ops:
		if op["kind"] == KIND_LINE:
			draw_set_transform_matrix(Transform2D.IDENTITY)
			draw_line(op["from"], op["to"], op["color"], op["width"], true)
		elif op["kind"] == KIND_STAMP:
			draw_set_transform_matrix(op["xform"])
			draw_texture_rect(op["texture"], op["rect"], false, op["modulate"])
	draw_set_transform_matrix(Transform2D.IDENTITY)
