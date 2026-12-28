class_name ScratchPen
extends RefCounted


const DEFAULT_COLOR := 66.66
const MIN_SIZE := 1.0
const MAX_SIZE := 1200.0

var _sprite: ScratchSprite
var _down := false
var _hue := DEFAULT_COLOR
var _saturation := 100.0
var _brightness := 100.0
var _transparency := 0.0
var _size := MIN_SIZE
var _last_pos: Variant = null


func _init(sprite: ScratchSprite) -> void:
	_sprite = sprite


func _canvas() -> ScratchPenCanvas:
	if _sprite == null or not is_instance_valid(_sprite):
		return null
	var stage := _sprite.stage
	if stage == null:
		return null
	return stage.get_pen_canvas()


# Canvas-local position of the sprite origin. The pen layer is a child of the
# stage at its origin, and sprites share the stage's parent, so the sprite's
# local position already matches the pen layer's coordinate space.
func _pos() -> Vector2:
	return _sprite.position


func _color() -> Color:
	var h := fposmod(_hue, 100.0) / 100.0
	var s := clampf(_saturation / 100.0, 0.0, 1.0)
	var v := clampf(_brightness / 100.0, 0.0, 1.0)
	var a := 1.0 - clampf(_transparency / 100.0, 0.0, 1.0)
	return Color.from_hsv(h, s, v, a)


func pen_down() -> void:
	_down = true
	_last_pos = _pos()


func pen_up() -> void:
	_down = false


func clear() -> void:
	var c := _canvas()
	if c != null:
		c.clear()


func stamp() -> void:
	var c := _canvas()
	if c == null:
		return
	c.add_stamp(_sprite.get_node_or_null("Sprite2D") as Sprite2D)


func set_color_to(rgb: Variant) -> void:
	var n := int(round(S.num(rgb)))
	var col := Color8((n >> 16) & 0xFF, (n >> 8) & 0xFF, n & 0xFF)
	_hue = col.h * 100.0
	_saturation = col.s * 100.0
	_brightness = col.v * 100.0


func set_color_param_to(param: String, value: float) -> void:
	match param:
		"color":
			_hue = fposmod(value, 100.0)
		"saturation":
			_saturation = clampf(value, 0.0, 100.0)
		"brightness":
			_brightness = clampf(value, 0.0, 100.0)
		"transparency":
			_transparency = clampf(value, 0.0, 100.0)


func change_color_param_by(param: String, value: float) -> void:
	match param:
		"color":
			_hue = fposmod(_hue + value, 100.0)
		"saturation":
			_saturation = clampf(_saturation + value, 0.0, 100.0)
		"brightness":
			_brightness = clampf(_brightness + value, 0.0, 100.0)
		"transparency":
			_transparency = clampf(_transparency + value, 0.0, 100.0)


func set_size_to(value: float) -> void:
	_size = clampf(value, MIN_SIZE, MAX_SIZE)


func change_size_by(delta: float) -> void:
	set_size_to(_size + delta)


func get_size() -> float:
	return _size


# Called by ScratchSprite on every transform change. Draws a trail segment when
# the sprite's position changed while the pen is down (rotation/scale changes
# leave the position untouched and are ignored).
func on_transform_changed() -> void:
	if _sprite == null or not is_instance_valid(_sprite):
		return
	var p := _pos()
	if _last_pos == null:
		_last_pos = p
		return
	if p == _last_pos:
		return
	if _down:
		var c := _canvas()
		if c != null:
			c.add_line(_last_pos, p, _color(), _size)
	_last_pos = p
