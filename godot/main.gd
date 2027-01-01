extends Node3D

const VehicleScript = preload("res://vehicle.gd")
var vehicle: CharacterBody3D
var camera: Camera3D
var speed_label: Label
var touch_left := false
var touch_right := false
var touch_gas := false
var touch_brake := false
var road_material: StandardMaterial3D
var building_materials: Array[StandardMaterial3D] = []

func _ready() -> void:
    _build_world()
    _build_vehicle()
    _build_camera()
    _build_hud()

func _build_world() -> void:
    var sky := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.68, 0.73, 0.8)
    env.ambient_light_energy = 0.7
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    sky.environment = env
    add_child(sky)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    add_child(sun)
    var ground := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(260, 260)
    ground.mesh = plane
    var grass := StandardMaterial3D.new()
    grass.albedo_color = Color(0.16, 0.29, 0.19)
    ground.material_override = grass
    ground.position.y = -0.12
    add_child(ground)
    road_material = StandardMaterial3D.new()
    road_material.albedo_color = Color(0.105, 0.115, 0.13)
    _box(Vector3(0, -0.04, 0), Vector3(14, 0.18, 220), road_material)
    var marking := StandardMaterial3D.new()
    marking.albedo_color = Color(0.92, 0.86, 0.62)
    for z in range(-105, 110, 9):
        _box(Vector3(0, 0.065, z), Vector3(0.16, 0.025, 4.2), marking)
    var curb := StandardMaterial3D.new()
    curb.albedo_color = Color(0.72, 0.72, 0.68)
    for side in [-1, 1]:
        _box(Vector3(side * 7.2, 0.12, 0), Vector3(0.35, 0.28, 220), curb)
    _make_city()
    _make_roadside_details()

func _make_city() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 2027
    for side in [-1, 1]:
        for i in range(22):
            var z := -100.0 + i * 9.4
            var width := rng.randf_range(5.0, 9.0)
            var depth := rng.randf_range(5.0, 9.0)
            var height := rng.randf_range(7.0, 27.0)
            var mat := StandardMaterial3D.new()
            mat.albedo_color = Color.from_hsv(rng.randf_range(0.52, 0.62), rng.randf_range(0.12, 0.34), rng.randf_range(0.38, 0.68))
            mat.roughness = 0.82
            var building := _box(Vector3(side * rng.randf_range(14.0, 21.0), height / 2.0, z), Vector3(width, height, depth), mat)
            building_materials.append(mat)
            var window_mat := StandardMaterial3D.new()
            window_mat.albedo_color = Color(0.45, 0.68, 0.78)
            window_mat.metallic = 0.15
            window_mat.roughness = 0.25
            for floor_index in range(maxi(1, int(height / 3.0))):
                for col in range(2):
                    var wx := side * (14.0 + (width * 0.22) + col * 1.4)
                    _box(Vector3(wx, 1.5 + floor_index * 2.6, z + depth * 0.5 + 0.03), Vector3(0.75, 1.05, 0.08), window_mat)

func _make_roadside_details() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 904
    var trunk_mat := StandardMaterial3D.new()
    trunk_mat.albedo_color = Color(0.25, 0.16, 0.1)
    var leaf_mat := StandardMaterial3D.new()
    leaf_mat.albedo_color = Color(0.12, 0.3, 0.18)
    for side in [-1, 1]:
        for i in range(18):
            var z := -92.0 + i * 10.5
            var px := side * rng.randf_range(9.0, 11.0)
            _box(Vector3(px, 1.0, z), Vector3(0.35, 2.0, 0.35), trunk_mat)
            var crown := MeshInstance3D.new()
            var sphere := SphereMesh.new()
            sphere.radius = 1.15
            sphere.height = 2.4
            crown.mesh = sphere
            crown.material_override = leaf_mat
            crown.position = Vector3(px, 2.7, z)
            add_child(crown)

func _build_vehicle() -> void:
    vehicle = CharacterBody3D.new()
    vehicle.set_script(VehicleScript)
    var collider := CollisionShape3D.new()
    var collision_box := BoxShape3D.new()
    collision_box.size = Vector3(1.9, 1.35, 4.0)
    collider.shape = collision_box
    collider.position.y = 0.82
    vehicle.add_child(collider)
    add_child(vehicle)
    var body_mat := StandardMaterial3D.new()
    body_mat.albedo_color = Color(0.78, 0.12, 0.08)
    body_mat.metallic = 0.62
    body_mat.roughness = 0.28
    var body := _box(Vector3(0, 0.85, 0), Vector3(2.0, 0.65, 4.2), body_mat, vehicle)
    var glass := StandardMaterial3D.new()
    glass.albedo_color = Color(0.055, 0.12, 0.17)
    glass.metallic = 0.25
    glass.roughness = 0.16
    _box(Vector3(0, 1.43, -0.12), Vector3(1.65, 0.65, 1.9), glass, vehicle)
    var tire_mat := StandardMaterial3D.new()
    tire_mat.albedo_color = Color(0.025, 0.028, 0.03)
    for x in [-0.98, 0.98]:
        for z in [-1.35, 1.35]:
            var tire := MeshInstance3D.new()
            var mesh := CylinderMesh.new()
            mesh.top_radius = 0.39
            mesh.bottom_radius = 0.39
            mesh.height = 0.24
            tire.mesh = mesh
            tire.material_override = tire_mat
            tire.rotation_degrees.z = 90
            tire.position = Vector3(x, 0.43, z)
            vehicle.add_child(tire)
    var head_mat := StandardMaterial3D.new()
    head_mat.albedo_color = Color(1.0, 0.9, 0.65)
    head_mat.emission_enabled = true
    head_mat.emission = Color(1.0, 0.8, 0.48)
    for x in [-0.67, 0.67]:
        _box(Vector3(x, 0.88, -2.12), Vector3(0.42, 0.18, 0.06), head_mat, vehicle)
    vehicle.position = Vector3(0, 0, 25)

func _build_camera() -> void:
    camera = Camera3D.new()
    camera.current = true
    camera.fov = 72
    add_child(camera)

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 18)
    layer.add_child(panel)
    var box := VBoxContainer.new()
    panel.add_child(box)
    speed_label = Label.new()
    speed_label.add_theme_font_size_override("font_size", 28)
    speed_label.text = "0 km/h"
    box.add_child(speed_label)
    var hint := Label.new()
    hint.text = "EVO 3D  ·  W/A/S/D o controles táctiles"
    box.add_child(hint)
    var controls := HBoxContainer.new()
    controls.anchor_top = 1.0
    controls.anchor_bottom = 1.0
    controls.offset_top = -100
    controls.offset_bottom = -18
    controls.offset_left = 18
    controls.offset_right = -18
    layer.add_child(controls)
    _add_control(controls, "◀", "left")
    _add_control(controls, "▶", "right")
    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    controls.add_child(spacer)
    _add_control(controls, "FRENO", "brake")
    _add_control(controls, "ACELERAR", "gas")

func _add_control(parent: Control, caption: String, action: String) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(82, 72)
    button.button_down.connect(func(): _set_touch(action, true))
    button.button_up.connect(func(): _set_touch(action, false))
    parent.add_child(button)

func _set_touch(action: String, pressed: bool) -> void:
    match action:
        "left": touch_left = pressed
        "right": touch_right = pressed
        "gas": touch_gas = pressed
        "brake": touch_brake = pressed

func _box(pos: Vector3, size: Vector3, material: Material, parent: Node3D = null) -> MeshInstance3D:
    if parent == null:
        parent = self
    var node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    node.mesh = mesh
    node.material_override = material
    node.position = pos
    parent.add_child(node)
    return node

func _process(delta: float) -> void:
    if not is_instance_valid(vehicle):
        return
    var steer := float(touch_right or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(touch_left or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
    vehicle.drive_input = float(touch_gas or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)) - float(touch_brake or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
    vehicle.steer_input = steer
    speed_label.text = "%d km/h" % roundi(absf(vehicle.current_speed) * 3.6)
    var follow := vehicle.global_position + Vector3(0, 5.2, 9.5).rotated(Vector3.UP, vehicle.rotation.y)
    camera.global_position = camera.global_position.lerp(follow, 1.0 - exp(-5.0 * delta))
    camera.look_at(vehicle.global_position + Vector3(0, 1.0, -5.0).rotated(Vector3.UP, vehicle.rotation.y), Vector3.UP)
