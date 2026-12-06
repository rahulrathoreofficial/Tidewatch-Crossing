extends Node

const BED_DB := -8.0
var music := AudioStreamPlayer.new()
var jump := AudioStreamPlayer.new()
var bridge := AudioStreamPlayer.new()
var beacon := AudioStreamPlayer.new()
var fade: Tween

func _ready() -> void:
    configure(music, preload("res://audio/harbour_at_rest.wav"), BED_DB)
    configure(jump, preload("res://audio/keeper_hop.wav"), -8.0)
    configure(bridge, preload("res://audio/bridge_latch.wav"), -5.0)
    configure(beacon, preload("res://audio/beacon_waltz.wav"), -4.0)
    beacon.finished.connect(restore_bed)
    if not OS.has_feature("web"):
        music.play()
        set_process_input(false)

func configure(player: AudioStreamPlayer, stream: AudioStream, gain_db: float) -> void:
    player.stream = stream
    player.volume_db = gain_db
    add_child(player)

func _input(event: InputEvent) -> void:
    # The browser can start audio after the first player gesture.
    if event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch:
        if event.is_pressed():
            music.play()
            set_process_input(false)

func hop() -> void:
    jump.play()

func turn_bridge(travel_seconds: float) -> void:
    bridge.pitch_scale = bridge.stream.get_length() / travel_seconds
    bridge.play()

func celebrate() -> void:
    set_bed_gain(-18.0, 0.15)
    beacon.play()

func enter_island() -> void:
    jump.stop()
    bridge.stop()
    beacon.stop()
    restore_bed()

func restore_bed() -> void:
    set_bed_gain(BED_DB, 0.50)

func set_bed_gain(gain_db: float, seconds: float) -> void:
    if fade:
        fade.kill()
    fade = create_tween()
    fade.tween_property(music, "volume_db", gain_db, seconds)
