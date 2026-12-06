extends Node3D

const START := Vector2i(1, 4)
const SWITCH := Vector2i(1, 2)
const SPAN := Vector2i(3, 3)
const DOCK := Vector2i(5, 2)
const MAP := ["       ", " tt  lt", " pp  pp", " pppppp", " pp  pt", " tp    "]
const CREAM := "#ffe6b2"
const CORAL := "#ef644e"
const INK := "#254958"
const BRASS := "#efb94b"
const MINT := "#8be3b9"
var materials := {}
var robot: Node3D
var boots: Array[Node3D] = []
var hinge: Node3D
var button: Node3D
var lamp: MeshInstance3D
var lens: Node3D
var gulls: Array[Node3D] = []
var boat: Node3D
var status: Label
var cell := START
var walking := false
var lowering := false
var opened := false
var finished := false
var elapsed := 0.0
var swipe_origin := Vector2.ZERO
var eyes: Array[Node3D] = []
var arms: Array[Node3D] = []
var flags: Array[Node3D] = []
var beam: MeshInstance3D
var bridge_light: MeshInstance3D
var stride := 1.0

func group(parent: Node3D, pos: Vector3) -> Node3D:
    var node := Node3D.new()
    parent.add_child(node)
    node.position = pos
    return node

func material(tint: String) -> StandardMaterial3D:
    if not materials.has(tint):
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(tint)
        mat.roughness = 1
        materials[tint] = mat
    return materials[tint]

func piece(parent: Node3D, pos: Vector3, mesh: PrimitiveMesh, tint: String) -> MeshInstance3D:
    var part := MeshInstance3D.new()
    part.mesh = mesh
    part.material_override = material(tint)
    parent.add_child(part)
    part.position = pos
    return part

func box(parent: Node3D, pos: Vector3, size: Vector3, tint: String) -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = size
    return piece(parent, pos, mesh, tint)

func round_part(parent: Node3D, pos: Vector3, bottom: float, top: float, height: float, tint: String, sides := 10) -> MeshInstance3D:
    var mesh := CylinderMesh.new()
    mesh.top_radius = top
    mesh.bottom_radius = bottom
    mesh.radial_segments = sides
    mesh.rings = 0
    mesh.height = height
    return piece(parent, pos, mesh, tint)

func location(tile: Vector2i) -> Vector3:
    return Vector3((tile.x - 3) * 1.65, 0, (tile.y - 3) * 1.65)

func _ready() -> void:
    make_light()
    make_coast()
    make_bridge()
    make_keeper()
    make_ui()

func make_light() -> void:
    var world := WorldEnvironment.new()
    world.environment = Environment.new()
    world.environment.background_mode = Environment.BG_COLOR
    world.environment.background_color = Color("#7ccbc7")
    world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    world.environment.ambient_light_color = Color("#ffefdb")
    world.environment.ambient_light_energy = 0.53
    add_child(world)
    var sun := DirectionalLight3D.new()
    add_child(sun)
    sun.rotation_degrees = Vector3(-53, -40, 0)
    sun.light_color = Color("#fff1d9")
    sun.light_energy = 0.48
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 38
    var cam := Camera3D.new()
    cam.projection = Camera3D.PROJECTION_ORTHOGONAL
    cam.size = 11.85
    add_child(cam)
    cam.position = Vector3(10, 10, 15)
    cam.look_at(Vector3(0, 0.55, 0), Vector3.UP)

func make_coast() -> void:
    var ocean := box(self, Vector3(0,-1.85,0), Vector3(120,0.2,120), "#66bdbb")
    var water := ShaderMaterial.new()
    water.shader = preload("res://levels/level_01/harbour_water.gdshader")
    ocean.material_override = water
    var rng := RandomNumberGenerator.new()
    rng.seed = 413
    for outcrop in [Vector3(-5.7,-1.7,1.8),Vector3(4.7,-1.7,3.0),Vector3(-1,-1.7,-5.5)]:
        for i in 4:
            var offset := Vector3(rng.randf_range(-0.62,0.62),0,rng.randf_range(-0.55,0.55))
            var radius := rng.randf_range(0.2,0.51)
            var rock := round_part(self,outcrop+offset,radius,radius*0.63,radius*1.2,"#657e80",5)
            rock.rotation.z = rng.randf_range(-0.25,0.25)
    for z in MAP.size():
        for x in MAP[z].length():
            var tile := Vector2i(x,z)
            var kind: String = MAP[z][x]
            if kind == " " or tile == SPAN:
                continue
            var land := group(self, location(tile))
            box(land,Vector3(0,-1.55,0),Vector3(1.72,0.43,1.72),"#acd5bf")
            box(land,Vector3(0,-0.92,0),Vector3(1.63,1.15,1.63),"#bc866c")
            box(land,Vector3(0,-0.45,0),Vector3(1.66,0.34,1.66),"#e5ba88")
            box(land,Vector3(0,-0.16,0),Vector3(1.65,0.32,1.65),"#94b77c")
            # A few exposed strata break up the vertical faces of the quay.
            var below: bool = z+1 == MAP.size() or MAP[z+1][x] == " "
            if below:
                for j in 3:
                    var face := Vector3((j-1)*0.51,-0.69-rng.randf_range(0,0.37),0.82)
                    box(land,face,Vector3(rng.randf_range(0.29,0.48),0.16,0.09),"#a67c69")
            if kind == "p":
                var paving: String = ["#d5bc91","#dbc7a3","#d1bd99"][(z+x)%3]
                box(land, Vector3(0,0.018,0), Vector3(1.52,0.045,1.52), paving)
            if kind == "t":
                tree(land, 0.78 + 0.18 * ((x+z)%3))
            if kind == "l":
                lighthouse(land)
    button = group(self,location(SWITCH))
    round_part(button,Vector3(0,0.08,0),0.64,0.63,0.13,INK)
    round_part(button,Vector3(0,0.19,0),0.51,0.51,0.14,MINT)
    box(button,Vector3(0,0.27,0),Vector3(0.51,0.03,0.09),INK)
    var dock := group(self,location(DOCK))
    round_part(dock,Vector3(0,0.07,0),0.63,0.58,0.09,BRASS)
    round_part(dock,Vector3(0,0.13,0),0.33,0.33,0.04,CREAM)
    for i in 4:
        var angle := i*PI/2
        var tick := box(dock,Vector3(sin(angle)*0.45,0.129,cos(angle)*0.45),Vector3(0.07,0.03,0.15),INK)
        tick.rotation.y = angle
    make_harbour_life()

func make_harbour_life() -> void:
    boat = group(self,Vector3(-2,-1.56,5.5))
    var hull := round_part(boat,Vector3.ZERO,0.55,0.85,0.30,CORAL,6)
    hull.scale.z = 0.47
    box(boat,Vector3(0,0.7,0),Vector3(0.055,1.25,0.055),INK)
    var sail := round_part(boat,Vector3(0.16,0.77,0),0.49,0.015,0.95,CREAM,3)
    sail.scale.z = 0.12
    var gunwale := round_part(boat,Vector3(0,0.15,0),0.83,0.83,0.065,CREAM,6)
    gunwale.scale.z = 0.47
    pennant(boat,Vector3(0,1.34,0),0.40,CORAL)
    for i in 3:
        var bird := group(self,Vector3.ZERO)
        for side in [-1,1]:
            var wing := box(bird,Vector3(side*0.15,0,0),Vector3(0.34,0.055,0.12),CREAM)
            wing.rotation.z = side*0.24
        gulls.append(bird)

func tree(parent: Node3D, height: float) -> void:
    round_part(parent,Vector3(0,0.35,0),0.13,0.1,0.7,"#94664e")
    for i in 3:
        round_part(parent,Vector3(0,(0.80+0.43*i)*height,0),(0.68-0.12*i)*height,0.018,0.91*height,["#367969","#4a9377","#75aa78"][i],7)
    for i in 3:
        round_part(parent,Vector3(0.48-i*0.29,0.09,0.49),0.085,0.055,0.17,BRASS,5)

func lighthouse(parent: Node3D) -> void:
    round_part(parent,Vector3(0,0.14,0),0.88,0.85,0.28,INK)
    round_part(parent,Vector3(0,0.83,0),0.68,0.55,1.12,CREAM)
    round_part(parent,Vector3(0,1.7,0),0.55,0.47,0.64,CORAL)
    round_part(parent,Vector3(0,2.27,0),0.47,0.42,0.5,CREAM)
    box(parent,Vector3(0,0.60,0.59),Vector3(0.36,0.66,0.13),INK)
    round_part(parent,Vector3(0,2.58,0),0.71,0.71,0.14,INK)
    lamp = round_part(parent,Vector3(0,2.94,0),0.43,0.43,0.60,"#9bbcb0")
    for i in 6:
        var a := TAU*i/6
        box(parent,Vector3(cos(a)*0.48,2.97,sin(a)*0.48),Vector3(0.06,0.69,0.06),INK)
    round_part(parent,Vector3(0,3.53,0),0.78,0.08,0.51,CORAL)
    round_part(parent,Vector3(0,3.90,0),0.055,0.035,0.35,INK)
    pennant(parent,Vector3(0,4.05,0),0.66,CORAL)
    for i in 10:
        var a := TAU*i/10
        var balcony := Vector3(sin(a)*0.69,2.78,cos(a)*0.69)
        round_part(parent,balcony,0.023,0.023,0.34,INK,5)
        var rail := box(parent,Vector3(sin(a+PI/10)*0.66,2.94,cos(a+PI/10)*0.66),Vector3(0.44,0.045,0.045),INK)
        rail.rotation.y = a+PI/10
    for y in [1.18,2.17]:
        var port := round_part(parent,Vector3(0,y,0.51 if y<2 else 0.45),0.14,0.14,0.08,BRASS)
        port.rotation.x = PI/2
        var glass := round_part(port,Vector3(0,0.047,0),0.094,0.094,0.02,INK)
        glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    lens = group(parent,Vector3(0,2.95,0))
    box(lens,Vector3(0,0,0.43),Vector3(0.18,0.34,0.07),CREAM)
    beam = round_part(lens,Vector3(0,0,1.85),0.46,0.13,2.8,CREAM,16)
    beam.rotation.x = -PI/2
    var glow := StandardMaterial3D.new()
    glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    glow.albedo_color = Color(1.0,0.87,0.46,0.22)
    beam.material_override = glow
    beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    beam.hide()

func pennant(parent: Node3D, pos: Vector3, width: float, tint: String) -> void:
    var mesh := ImmediateMesh.new()
    mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
    for tip in [Vector3.ZERO,Vector3(width,-width*0.12,0.05),Vector3.DOWN*width*0.43]:
        mesh.surface_set_normal(Vector3.BACK)
        mesh.surface_add_vertex(tip)
    mesh.surface_end()
    var flag := MeshInstance3D.new()
    flag.mesh = mesh
    var cloth := material(tint).duplicate() as StandardMaterial3D
    cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
    flag.material_override = cloth
    parent.add_child(flag)
    flag.position = pos
    flags.append(flag)

func make_bridge() -> void:
    hinge = group(self,location(SPAN)-Vector3(0.825,0,0))
    box(hinge, Vector3(0.825,0,0), Vector3(1.52,0.14,1.40), "#b88054")
    for side in [-1,1]:
        box(hinge,Vector3(0.82,-0.10,side*0.42),Vector3(1.65,0.14,0.12),INK)
        for x in [-0.19,1.82]:
            var post := location(SPAN)+Vector3(x-0.825,0.27,side*0.72)
            round_part(self,post,0.10,0.10,0.62,INK)
            round_part(self,post+Vector3.UP*0.32,0.11,0.11,0.08,BRASS)
    hinge.rotation.z = deg_to_rad(77)
    bridge_light = round_part(self,location(SPAN)+Vector3(-0.99,0.71,0.72),0.11,0.085,0.15,CORAL)
    for side in [-1,1]:
        for end in [0.18,1.47]:
            round_part(hinge,Vector3(end,0.078,side*0.58),0.047,0.047,0.02,INK,6)

func make_keeper() -> void:
    robot = group(self,location(START))
    for side in [-1,1]:
        boots.append(box(robot,Vector3(side*0.18,0.16,0.05),Vector3(0.23,0.29,0.35),INK))
        arms.append(box(robot,Vector3(side*0.39,0.55,0),Vector3(0.16,0.35,0.23),CORAL))
    box(robot,Vector3(0,0.50,0),Vector3(0.61,0.47,0.43),"#477e81")
    box(robot,Vector3(0,0.98,0),Vector3(0.77,0.52,0.54),BRASS)
    box(robot,Vector3(0,0.98,0.28),Vector3(0.59,0.29,0.06),INK)
    for side in [-1,1]:
        eyes.append(box(robot,Vector3(side*0.15,1,0.32),Vector3(0.10,0.12,0.03),MINT))
    box(robot,Vector3(0,0.54,0.23),Vector3(0.24,0.13,0.045),CREAM)
    box(robot,Vector3(0,0.56,-0.28),Vector3(0.46,0.38,0.18),CORAL)
    round_part(robot,Vector3(0.22,1.35,0),0.03,0.03,0.28,INK)
    round_part(robot,Vector3(0.22,1.51,0),0.08,0.06,0.10,CORAL)

func make_ui(port_name := "Tidewatch Crossing", port_number := 1, hint := "Find the mint switch to lower the bridge.") -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var chip := ColorRect.new()
    chip.color = Color(INK)
    chip.position = Vector2(24,22)
    chip.size = Vector2(244,67)
    chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.add_child(chip)
    label(chip,"%02d   /   KEEPER ISLANDS" % port_number,Vector2(14,7),12,MINT)
    label(chip,port_name,Vector2(13,23),23,CREAM)
    var footer := ColorRect.new()
    footer.color = Color(INK)
    footer.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
    footer.offset_top = -40
    layer.add_child(footer)
    status = label(footer,hint,Vector2(18,8),15,CREAM)
    var keys := label(footer,"WASD / arrows or swipe    ·    R restart",Vector2.ZERO,14,MINT)
    keys.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
    keys.offset_left = -280

func label(parent: Control, words: String, pos: Vector2, size_px: int, tint: String) -> Label:
    var node := Label.new()
    node.text = words
    node.add_theme_font_size_override("font_size",size_px)
    node.modulate = Color(tint)
    parent.add_child(node)
    node.position = pos
    return node

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
        get_tree().reload_current_scene()
    if event is InputEventScreenTouch:
        if event.pressed:
            swipe_origin = event.position
        elif finished:
            return
        else:
            var drag: Vector2 = event.position - swipe_origin
            if drag.length() >= 16:
                var projected := Vector2(drag.x + drag.y*1.05,-drag.x*0.67 + drag.y*1.58)
                if abs(projected.x) > abs(projected.y):
                    move(Vector2i(signi(roundi(projected.x)),0))
                else:
                    move(Vector2i(0,signi(roundi(projected.y))))

func _process(delta: float) -> void:
    elapsed += delta
    for eye in eyes:
        eye.scale.y = 0.17 if fmod(elapsed,3.7)>3.54 else 1.0
    for flag in flags:
        flag.rotation.y = 0.20 + 0.28*sin(elapsed*3.6 + flag.position.y)
    boat.position.y = -1.54+0.09*sin(elapsed*1.4)
    boat.rotation.z = 0.07*sin(elapsed*1.1)
    lens.rotation.y += delta*(2.6 if finished else 0.48)
    for i in gulls.size():
        var a := elapsed*0.30+i*0.48
        gulls[i].position = Vector3(-4+2.5*cos(a),3.4+0.18*sin(a*5+i),-3+1.5*sin(a))
        gulls[i].rotation.y = -a
        gulls[i].rotation.z = sin(a*12+i)*0.16
    if walking or finished:
        return
    var dir := Input.get_vector("move_left","move_right","move_up","move_down")
    if dir == Vector2.ZERO:
        dir = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
    if abs(dir.x)>abs(dir.y):
        move(Vector2i(signi(roundi(dir.x)),0))
    elif dir.y != 0:
        move(Vector2i(0,signi(roundi(dir.y))))

func move(direction: Vector2i) -> void:
    if walking or finished:
        return
    var target := cell+direction
    if not can_enter(target):
        return
    walking = true
    HarbourAudio.hop()
    var start := location(cell)
    var end := location(target)
    var facing := robot.rotation.y
    var heading := atan2(direction.x,direction.y)
    stride *= -1
    var step := create_tween()
    step.tween_method(func(t: float):
        var arc := sin(PI*t)
        robot.rotation.y = lerp_angle(facing,heading,smoothstep(0.0,0.65,t))
        robot.position = start.lerp(end,t)+Vector3.UP*0.24*arc
        boots[0].rotation.x = stride*arc*0.65
        boots[1].rotation.x = -stride*arc*0.65
        arms[0].rotation.x = -stride*arc*0.48
        arms[1].rotation.x = stride*arc*0.48
    ,0.0,1.0,0.27)
    await step.finished
    cell = target
    walking = false
    arrived()

func can_enter(target: Vector2i) -> bool:
    if target.y<0 or target.y>=MAP.size() or target.x<0 or target.x>=MAP[target.y].length():
        return false
    return MAP[target.y][target.x] == "p" and (target != SPAN or opened)

func arrived() -> void:
    if cell == SWITCH and not opened and not lowering:
        lowering = true
        HarbourAudio.turn_bridge(0.78)
        status.text = "Lowering the drawbridge…"
        var unfold := create_tween().set_parallel()
        unfold.tween_property(button,"position:y",-0.10,0.18)
        unfold.tween_property(hinge,"rotation:z",0.0,0.78).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
        await unfold.finished
        opened = true
        bridge_light.material_override = material(MINT)
        lowering = false
        status.text = "Cross to the brass pad beside the lighthouse."
    elif cell == DOCK:
        light_beacon()

func light_beacon() -> void:
    finished = true
    HarbourAudio.celebrate()
    beam.show()
    lamp.material_override = material("#ffdc73")
    status.text = "Beacon lit!"
    robot.rotation.y = 0.4
    var cheer := create_tween().set_loops(2)
    cheer.tween_property(robot,"position:y",0.52,0.20).set_trans(Tween.TRANS_SINE)
    cheer.tween_property(robot,"position:y",0.0,0.20).set_trans(Tween.TRANS_SINE)
