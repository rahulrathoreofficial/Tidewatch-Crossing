extends Node

const FIRST := preload("res://levels/level_01/main.tscn")
const HARBOUR := preload("res://levels/harbour.gd")
const CHARTS := preload("res://levels/charts.gd").PORTS
const SAVE := "user://keeper_islands.cfg"
var current := 1
var cleared := 0
var level
var chart := OptionButton.new()
var next_button := Button.new()
var recorded := false

func _ready() -> void:
    var save := ConfigFile.new()
    if save.load(SAVE) == OK:
        current = clampi(int(save.get_value("voyage","port",1)),1,10)
        cleared = int(save.get_value("voyage","cleared",0))
    var hud := CanvasLayer.new()
    hud.layer = 3
    add_child(hud)
    var controls := VBoxContainer.new()
    hud.add_child(controls)
    controls.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
    controls.offset_left = -214
    controls.offset_right = -16
    controls.offset_top = 18
    controls.add_child(chart)
    chart.tooltip_text = "Choose an island"
    chart.focus_mode = Control.FOCUS_NONE
    chart.fit_to_longest_item = false
    chart.item_selected.connect(func(i: int): visit(i+1))
    controls.add_child(next_button)
    next_button.focus_mode = Control.FOCUS_NONE
    next_button.pressed.connect(advance)
    visit(current)

func visit(number: int) -> void:
    HarbourAudio.enter_island()
    if is_instance_valid(level):
        remove_child(level)
        level.queue_free()
    current = number
    if current == 1:
        level = FIRST.instantiate()
    else:
        level = HARBOUR.new()
        level.number = current
    recorded = false
    next_button.hide()
    add_child(level)
    refresh_chart()
    save_progress()

func refresh_chart() -> void:
    chart.clear()
    for i in 10:
        var title: String = "Tidewatch Crossing" if i == 0 else CHARTS[i-1].name
        var mark := "  ✓" if cleared & (1 << i) else ""
        chart.add_item("%02d   %s%s" % [i+1,title,mark])
    chart.select(current-1)

func _process(_delta: float) -> void:
    if not recorded and level.finished:
        recorded = true
        cleared |= 1 << (current-1)
        next_button.text = "Next island   →" if current < 10 else "Sail again   ↻"
        next_button.show()
        if current == 10:
            level.status.text = "Last Light is shining. Voyage complete!"
        refresh_chart()
        save_progress()

func _unhandled_key_input(event: InputEvent) -> void:
    if recorded and event.is_action_pressed("ui_accept"):
        advance()

func advance() -> void:
    if recorded:
        visit(current+1 if current < 10 else 1)

func save_progress() -> void:
    var save := ConfigFile.new()
    save.set_value("voyage","port",current)
    save.set_value("voyage","cleared",cleared)
    if save.save(SAVE) != OK:
        push_warning("Could not save island progress.")
