extends "res://levels/level_01/main.gd"

const PORTS := preload("res://levels/charts.gd").PORTS
const CIRCUITS := ["#6ee0b2","#ee886f","#87b9f2"]
const SYMBOLS := ["I","II","III"]
const SWITCHES := {"a":1,"b":2,"c":4,"d":3,"e":6}
var number := 2
var port: Dictionary
var tiles := {}
var gates := {}
var marks := {}
var power := 0
var centre := Vector2.ZERO
var mill: Node3D

func _ready() -> void:
    port = PORTS[number-2]
    var width := 0
    for y in port.rows.size():
        var row: String = port.rows[y]
        width = maxi(width,row.length())
        for x in row.length():
            if row[x] != " ":
                tiles[Vector2i(x,y)] = row[x]
                if row[x] == "S":
                    cell = Vector2i(x,y)
    centre = Vector2(width-1,port.rows.size()-1)*0.5
    make_light()
    get_viewport().get_camera_3d().size = maxf(12.0, width*0.88+port.rows.size()*0.92+2.0)
    make_board()
    make_keeper()
    robot.position = location(cell)
    make_ui(port.name,number,port.hint)

func location(tile: Vector2i) -> Vector3:
    return Vector3((tile.x-centre.x)*1.65,0,(tile.y-centre.y)*1.65)

func make_board() -> void:
    var ocean := box(self,Vector3(0,-1.85,0),Vector3(120,0.2,120),INK)
    var water := ShaderMaterial.new()
    water.shader = preload("res://levels/level_01/harbour_water.gdshader")
    water.set_shader_parameter("deep",Color(port.palette[0]))
    water.set_shader_parameter("shoal",Color(port.palette[1]))
    ocean.material_override = water
    for tile: Vector2i in tiles:
        var kind: String = tiles[tile]
        if kind in ["A","B","C","1","2","3"]:
            make_span(tile,kind)
            continue
        var island := group(self,location(tile))
        box(island,Vector3(0,-1.40,0),Vector3(1.69,0.65,1.69),"#a2b9a9")
        box(island,Vector3(0,-0.82,0),Vector3(1.64,0.95,1.64),"#aa826c")
        box(island,Vector3(0,-0.34,0),Vector3(1.65,0.25,1.65),"#d9b38b")
        box(island,Vector3(0,-0.13,0),Vector3(1.65,0.26,1.65),"#89a77f")
        match kind:
            "t": tree(island,0.9)
            "l": lighthouse(island)
            "m": landmark(island)
            _:
                box(island,Vector3(0,0.018,0),Vector3(1.52,0.045,1.52),port.palette[2])
                if SWITCHES.has(kind):
                    make_switch(island,tile,SWITCHES[kind])
                if kind == "X":
                    round_part(island,Vector3.UP*0.09,0.60,0.56,0.12,BRASS)
                    round_part(island,Vector3.UP*0.16,0.33,0.31,0.05,CREAM)
    make_harbour_life()
    boat.position = Vector3(-1,-1.56,centre.y*1.65+1.4)

func landmark(island: Node3D) -> void:
    match number:
        4,9:
            round_part(island,Vector3.UP*0.82,0.53,0.34,1.6,CREAM)
            round_part(island,Vector3.UP*1.82,0.61,0.04,0.56,CORAL)
            mill = group(island,Vector3(0,1.35,0.45))
            for i in 4:
                var spoke := group(mill,Vector3.ZERO)
                spoke.rotation.z = PI*0.5*i
                box(spoke,Vector3(0,0.46,0),Vector3(0.12,0.96,0.06),INK)
                box(spoke,Vector3(0.12,0.62,0),Vector3(0.25,0.50,0.04),CREAM)
        5,8,10:
            for side in [-1,1]:
                box(island,Vector3(side*0.48,0.75,0),Vector3(0.16,1.5,0.2),INK)
            box(island,Vector3.UP*1.5,Vector3(1.25,0.18,0.3),CORAL)
            round_part(island,Vector3.UP*1.04,0.34,0.17,0.62,BRASS)
            round_part(island,Vector3.UP*0.69,0.10,0.09,0.13,INK)
        _:
            for i in 3:
                round_part(island,Vector3(-0.40+i*0.39,0.20,0),0.35,0.05,0.54,CREAM,5)

func make_switch(island: Node3D,tile: Vector2i,mask: int) -> void:
    var disc := group(island,Vector3.UP*0.06)
    round_part(disc,Vector3.UP*0.04,0.63,0.63,0.10,INK)
    var ids: Array[int] = []
    for i in 3:
        if mask & (1<<i):
            ids.append(i)
    for j in ids.size():
        var id := ids[j]
        var pad := group(disc,Vector3((j-(ids.size()-1)*0.5)*0.48,0.15,0))
        var radius := 0.49 if ids.size()==1 else 0.27
        round_part(pad,Vector3.ZERO,radius,radius,0.10,CIRCUITS[id])
        engrave(pad,id,0.06)
    marks[tile] = disc

func engrave(parent: Node3D,id: int,height: float) -> void:
    for i in id+1:
        box(parent,Vector3((i-id*0.5)*0.12,height,0),Vector3(0.06,0.025,0.29),INK)

func make_span(tile: Vector2i,kind: String) -> void:
    var inverse := "123".contains(kind)
    var id := ("123" if inverse else "ABC").find(kind)
    var root := group(self,location(tile))
    if not is_path(tile+Vector2i.LEFT) or not is_path(tile+Vector2i.RIGHT):
        root.rotation.y = PI/2
    var pivot := group(root,Vector3(-0.825,0,0))
    var deck := group(pivot,Vector3(0.825,0,0))
    box(deck,Vector3.ZERO,Vector3(1.53,0.15,1.40),"#a47253")
    for face in [-1,1]:
        box(deck,Vector3.UP*0.085*face,Vector3(0.65,0.035,0.50),CIRCUITS[id])
        engrave(deck,id,0.115*face)
        if inverse:
            for x in [-0.54,0.54]:
                box(deck,Vector3(x,0.09*face,0),Vector3(0.09,0.03,1.32),CREAM)
    for side in [-1,1]:
        round_part(root,Vector3(-0.81,0.24,side*0.73),0.09,0.09,0.51,INK)
        round_part(root,Vector3(-0.81,0.52,side*0.73),0.11,0.09,0.08,CIRCUITS[id])
    pivot.rotation.z = 0.0 if inverse else deg_to_rad(75)
    gates[tile] = {"pivot":pivot,"bit":1<<id,"inverse":inverse}

func is_path(tile: Vector2i) -> bool:
    return tiles.has(tile) and tiles[tile] not in ["t","l","m"]

func can_enter(target: Vector2i) -> bool:
    if lowering or not is_path(target):
        return false
    if gates.has(target):
        var gate: Dictionary = gates[target]
        return bool(power & int(gate.bit)) != bool(gate.inverse)
    return true

func arrived() -> void:
    var kind: String = tiles[cell]
    if kind == "X":
        light_beacon()
    elif SWITCHES.has(kind):
        var mask: int = SWITCHES[kind]
        power ^= mask
        lowering = true
        HarbourAudio.turn_bridge(0.40)
        var turn := create_tween().set_parallel()
        for gate: Dictionary in gates.values():
            if mask & int(gate.bit):
                var lowered := bool(power & int(gate.bit)) != bool(gate.inverse)
                turn.tween_property(gate.pivot,"rotation:z",0.0 if lowered else deg_to_rad(75),0.40).set_trans(Tween.TRANS_SINE)
        var sign: Node3D = marks[cell]
        sign.position.y = -0.03
        turn.tween_property(sign,"position:y",0.06,0.35)
        var lit := PackedStringArray()
        for i in 3:
            if power & (1<<i):
                lit.append(SYMBOLS[i])
        status.text = "Powered circuits: %s   ·   Step on a switch again to reverse it." % (", ".join(lit) if not lit.is_empty() else "none")
        await turn.finished
        lowering = false

func _process(delta: float) -> void:
    super._process(delta)
    if mill:
        mill.rotation.z += delta*0.6
