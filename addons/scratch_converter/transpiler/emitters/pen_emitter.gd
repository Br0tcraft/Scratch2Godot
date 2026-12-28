class_name PenEmitter
extends RefCounted

static func emit_statement(block: ScratchBlockModel, ctx: EmitContext) -> void:
    match block.opcode:
        "pen_clear":
            ctx.writer.line("pen.clear()")
        "pen_stamp":
            ctx.writer.line("pen.stamp()")
        "pen_penDown":
            ctx.writer.line("pen.pen_down()")
        "pen_penUp":
            ctx.writer.line("pen.pen_up()")
        "pen_setPenColorToColor":
            ctx.writer.line("pen.set_color_to(%s)" % _emit_color_input(block, "COLOR", ctx))
        "pen_setPenColorParamTo":
            var p_set := _field(block, "COLOR_PARAM", "color")
            var v_set := ExpressionEmitter.emit(block.inputs.get("VALUE"), ctx)
            ctx.writer.line("pen.set_color_param_to(\"%s\", S.num(%s))" % [p_set, v_set])
        "pen_changePenColorParamBy":
            var p_chg := _field(block, "COLOR_PARAM", "color")
            var v_chg := ExpressionEmitter.emit(block.inputs.get("VALUE"), ctx)
            ctx.writer.line("pen.change_color_param_by(\"%s\", S.num(%s))" % [p_chg, v_chg])
        "pen_setPenSizeTo":
            var s_set := ExpressionEmitter.emit(block.inputs.get("SIZE"), ctx)
            ctx.writer.line("pen.set_size_to(S.num(%s))" % s_set)
        "pen_changePenSizeBy":
            var s_chg := ExpressionEmitter.emit(block.inputs.get("SIZE"), ctx)
            ctx.writer.line("pen.change_size_by(S.num(%s))" % s_chg)
        _:
            ctx.writer.line("# TODO pen: " + block.opcode)

# The COLOR input of "set pen color to [color]" is a colour picker (hex string) by
# default, but can also be any numeric reporter. Emit a numeric RGB value either way.
static func _emit_color_input(block: ScratchBlockModel, key: String, ctx: EmitContext) -> String:
    var inp := block.inputs.get(key)
    if inp == null:
        return "0.0"
    if inp.type == ScratchInputModel.InputType.VALUE and inp.value is String:
        var rgb := _parse_color_string(inp.value)
        if rgb >= 0:
            return str(rgb)
    return "S.num(%s)" % ExpressionEmitter.emit(inp, ctx)

# Returns the packed 0xRRGGBB integer for a "#rrggbb" (or "rrggbb") string, else -1.
static func _parse_color_string(raw: String) -> int:
    var s := raw.strip_edges()
    if s.begins_with("#"):
        s = s.substr(1)
    if s.length() != 6:
        return -1
    for ch in s:
        if not (ch.is_valid_int() or (ch.to_lower() >= "a" and ch.to_lower() <= "f")):
            return -1
    return s.hex_to_int()

static func _field(block: ScratchBlockModel, key: String, default_val: String) -> String:
    var f = block.fields.get(key)
    return f.value if f else default_val
