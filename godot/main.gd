extends Node3D
var cam: Camera3D
var world := Node3D.new()
var ui := CanvasLayer.new()
var panel := VBoxContainer.new()
var label := Label.new()
var credits := 100
var level := 1
var runs := 0
var station := 0
var count := 1
var slots := []
var powered := []
var training := 0.0
var reward := 0
var total_earned := 0
var generation := 1
var location := 0
var evaluation := 0
var score := 0
var pending := false
var cable := false
var carrying := -1
var stock := [0,0,0,0,0]
var questions := ["What stores temporary data?", "Which part renders graphics?", "What powers the computer?", "What stores files?", "What connects the components?"]
var answers := ["RAM", "GPU", "Power supply", "Storage", "Motherboard"]
var choices := [["RAM","GPU","Storage"],["CPU","GPU","RAM"],["Power supply","Storage","RAM"],["Storage","CPU","GPU"],["Motherboard","Fan","Monitor"]]
var player_pos := Vector3(0,1.65,3.8)
var pitch := -0.08
var move_forward := false
var move_back := false
var move_left := false
var move_right := false
var yaw := 0.0
var distance := 13.0
var focus := Vector3(0, 0, 0)
var mode := "lab"
var names := ["Motherboard", "CPU", "RAM", "GPU", "Storage"]
var prices := [15,25,15,30,15]
var colors := [Color("#398779"),Color("#c6d5e1"),Color("#a580ef"),Color("#3e9cdd"),Color("#e2b45a")]
var positions := [Vector3(-2,0,-2),Vector3(1,0,-2),Vector3(-5,0,-2),Vector3(1,0,2),Vector3(-2,0,2),Vector3(-5,0,2)]
var meshes := Node3D.new()
var dragging := false
var last := Vector2.ZERO
var info := Label.new()
var notice := ""
func _ready():
 add_child(world)
 add_child(meshes)
 cam = Camera3D.new()
 add_child(cam)
 cam.current = true
 var light = DirectionalLight3D.new()
 add_child(light)
 light.rotation_degrees = Vector3(-55,-35,0)
 light.light_energy = 1.1
 light.shadow_enabled = true
 var env = WorldEnvironment.new()
 var e = Environment.new()
 e.background_mode = Environment.BG_COLOR
 e.background_color = Color("#101a28")
 e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 e.ambient_light_color = Color("#a7c8ff")
 e.ambient_light_energy = 0.65
 env.environment = e
 add_child(env)
 for i in range(6):
  slots.append([false,false,false,false,false])
  powered.append(false)
 load_game()
 add_child(ui)
 var root = Control.new()
 ui.add_child(root)
 root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 root.mouse_filter = Control.MOUSE_FILTER_PASS
 var top = PanelContainer.new()
 root.add_child(top)
 top.position = Vector2(18,14)
 top.custom_minimum_size = Vector2(250,58)
 var top_style = StyleBoxFlat.new()
 top_style.bg_color = Color(0.07,0.08,0.09,0.88)
 top_style.set_corner_radius_all(12)
 top.add_theme_stylebox_override("panel",top_style)
 top.add_child(label)
 label.add_theme_font_size_override("font_size",22)
 label.add_theme_color_override("font_color",Color("#fff4df"))
 var nav = HBoxContainer.new()
 root.add_child(nav)
 nav.set_anchors_preset(Control.PRESET_CENTER_TOP)
 nav.position = Vector2(-215,16)
 nav.add_theme_constant_override("separation",8)
 make_nav(nav,"SHOP",func(): change("shop"))
 make_nav(nav,"TERMINAL",func(): change("train"))
 make_nav(nav,"BROWSER",func(): change("evaluate"))
 var side = PanelContainer.new()
 root.add_child(side)
 side.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
 side.offset_left = -238
 side.offset_right = -14
 side.offset_top = -165
 side.offset_bottom = 165
 var side_style = StyleBoxFlat.new()
 side_style.bg_color = Color(0.055,0.065,0.075,0.86)
 side_style.set_corner_radius_all(14)
 side.add_theme_stylebox_override("panel",side_style)
 side.add_child(panel)
 panel.add_theme_constant_override("separation",7)
 var task = PanelContainer.new()
 root.add_child(task)
 task.position = Vector2(18,110)
 task.custom_minimum_size = Vector2(230,110)
 var task_style=StyleBoxFlat.new()
 task_style.bg_color=Color(0.98,0.86,0.58,0.96)
 task_style.set_corner_radius_all(12)
 task.add_theme_stylebox_override("panel",task_style)
 var task_label=Label.new()
 task_label.text="□  BUILD YOUR AI\nPick up parts, install them\nand start your first computer."
 task_label.add_theme_color_override("font_color",Color("#332516"))
 task_label.add_theme_font_size_override("font_size",17)
 task_label.autowrap_mode=TextServer.AUTOWRAP_WORD
 task.add_child(task_label)
 var hint = Label.new()
 root.add_child(hint)
 hint.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
 hint.offset_left = 18
 hint.offset_top = -34
 hint.text = "DRAG TO LOOK  •  USE THE D-PAD TO MOVE"
 hint.add_theme_color_override("font_color",Color("#ffffff"))
 hint.add_theme_font_size_override("font_size",14)
 add_move_controls(root)
 refresh()
func make_nav(parent: HBoxContainer, caption: String, action: Callable):
 var b=Button.new()
 b.text=caption
 b.custom_minimum_size=Vector2(112,48)
 b.add_theme_font_size_override("font_size",15)
 var normal=StyleBoxFlat.new()
 normal.bg_color=Color(0.09,0.10,0.12,0.94)
 normal.border_color=Color("#d5a52d")
 normal.set_border_width_all(2)
 normal.set_corner_radius_all(22)
 b.add_theme_stylebox_override("normal",normal)
 var hover=normal.duplicate()
 hover.bg_color=Color("#d5a52d")
 b.add_theme_stylebox_override("hover",hover)
 b.pressed.connect(action)
 parent.add_child(b)
func save_game():
 var f = ConfigFile.new()
 f.set_value("game","credits",credits)
 f.set_value("game","level",level)
 f.set_value("game","runs",runs)
 f.set_value("game","station",station)
 f.set_value("game","count",count)
 f.set_value("game","slots",slots)
 f.set_value("game","powered",powered)
 f.set_value("game","training",training)
 f.set_value("game","reward",reward)
 f.set_value("game","total_earned",total_earned)
 f.set_value("game","generation",generation)
 f.set_value("game","location",location)
 f.set_value("game","evaluation",evaluation)
 f.set_value("game","score",score)
 f.set_value("game","pending",pending)
 f.set_value("game","cable",cable)
 f.set_value("game","stock",stock)
 f.set_value("game","carrying",carrying)
 f.save("user://game.cfg")
func load_game():
 var f = ConfigFile.new()
 if f.load("user://game.cfg") != OK: return
 credits = f.get_value("game","credits",100)
 level = f.get_value("game","level",1)
 runs = f.get_value("game","runs",0)
 station = f.get_value("game","station",0)
 count = f.get_value("game","count",1)
 slots = f.get_value("game","slots",slots)
 powered = f.get_value("game","powered",powered)
 training = f.get_value("game","training",0.0)
 reward = f.get_value("game","reward",0)
 total_earned = f.get_value("game","total_earned",0)
 generation = f.get_value("game","generation",1)
 location = f.get_value("game","location",0)
 evaluation = f.get_value("game","evaluation",0)
 score = f.get_value("game","score",0)
 pending = f.get_value("game","pending",false)
 cable = f.get_value("game","cable",false)
 stock = f.get_value("game","stock",stock)
 carrying = f.get_value("game","carrying",-1)
func cube(parent: Node3D, pos: Vector3, size: Vector3, color: Color, glow := false):
 var m = MeshInstance3D.new()
 var b = BoxMesh.new()
 b.size = size
 var mat = StandardMaterial3D.new()
 mat.albedo_color = color
 if glow:
  mat.emission_enabled = true
  mat.emission = color
  mat.emission_energy_multiplier = 0.6
 b.material = mat
 m.mesh = b
 parent.add_child(m)
 m.position = pos
func cylinder(parent: Node3D, pos: Vector3, radius: float, height: float, color: Color, glow := false):
 var m = MeshInstance3D.new()
 var shape = CylinderMesh.new()
 shape.top_radius = radius
 shape.bottom_radius = radius
 shape.height = height
 shape.radial_segments = 16
 var mat = StandardMaterial3D.new()
 mat.albedo_color = color
 mat.metallic = 0.35
 if glow:
  mat.emission_enabled = true
  mat.emission = color
  mat.emission_energy_multiplier = 0.7
 shape.material = mat
 m.mesh = shape
 parent.add_child(m)
 m.position = pos
func fan(parent: Node3D, p: Vector3, r: float):
 cylinder(parent,p,r,0.035,Color("#19232e"))
 cylinder(parent,p+Vector3(0,0.024,0),r*0.82,0.018,Color("#38d9ed"),true)
 for k in range(4):
  var pivot = Node3D.new()
  parent.add_child(pivot)
  pivot.position = p+Vector3(0,0.045,0)
  pivot.rotation.y = k*PI/2
  cube(pivot,Vector3(r*0.38,0,0),Vector3(r*0.75,0.018,r*0.22),Color("#233345"))
 cylinder(parent,p+Vector3(0,0.06,0),r*0.2,0.035,Color("#a8b9ca"))
func pc(parent: Node3D, origin: Vector3, idx: int):
 var shell = Color("#253345")
 var metal = Color("#62768b")
 cube(parent,origin+Vector3(0,0.06,0),Vector3(1.65,0.12,1.2),shell)
 cube(parent,origin+Vector3(-0.78,0.52,0),Vector3(0.08,0.9,1.2),metal)
 cube(parent,origin+Vector3(0,0.52,-0.56),Vector3(1.6,0.9,0.08),shell)
 for x in [-0.72,0.72]:
  for z in [-0.5,0.5]:
   cube(parent,origin+Vector3(x,0.51,z),Vector3(0.07,0.9,0.07),metal)
 cube(parent,origin+Vector3(0,0.98,-0.52),Vector3(1.55,0.07,0.12),metal)
 cube(parent,origin+Vector3(0,0.98,0.52),Vector3(1.55,0.07,0.12),metal)
 if slots[idx][0]:
  cube(parent,origin+Vector3(0,0.17,0),Vector3(1.42,0.07,0.99),Color("#286c60"))
  for k in range(5):
   cube(parent,origin+Vector3(-0.55+k*0.22,0.212,0.36),Vector3(0.12,0.018,0.12),Color("#c2a86a"))
 if slots[idx][1]:
  cube(parent,origin+Vector3(-0.37,0.26,-0.18),Vector3(0.36,0.13,0.36),Color("#c1cbd4"))
  fan(parent,origin+Vector3(-0.37,0.35,-0.18),0.16)
 if slots[idx][2]:
  for k in range(2):
   cube(parent,origin+Vector3(0.02+k*0.15,0.31,-0.2),Vector3(0.08,0.22,0.48),Color("#54468e"))
   cube(parent,origin+Vector3(0.02+k*0.15,0.43,-0.2),Vector3(0.06,0.025,0.42),Color("#c18cff"),powered[idx])
 if slots[idx][3]:
  cube(parent,origin+Vector3(0,0.49,0.25),Vector3(1.27,0.22,0.3),Color("#283e56"))
  for k in range(3):
   fan(parent,origin+Vector3(-0.4+k*0.4,0.62,0.25),0.13)
 if slots[idx][4]:
  cube(parent,origin+Vector3(0.48,0.27,-0.25),Vector3(0.28,0.12,0.39),Color("#c3a15b"))
  cube(parent,origin+Vector3(0.48,0.34,-0.25),Vector3(0.19,0.02,0.24),Color("#101923"))
 if powered[idx]:
  cube(parent,origin+Vector3(0,0.99,0.53),Vector3(1.25,0.025,0.035),Color("#45f2d0"),true)
func detailed_pc_case(parent: Node3D, o: Vector3):
 # Upright steel chassis with open glass side and individually modelled internals.
 var steel=Color("#171d24")
 var edge=Color("#46515b")
 var glass=Color("#263d4b")
 cube(parent,o+Vector3(0,0.78,0),Vector3(0.82,1.52,0.58),steel)
 cube(parent,o+Vector3(0,0.78,0.305),Vector3(0.76,1.42,0.035),glass)
 for x in [-0.39,0.39]:
  cube(parent,o+Vector3(x,0.78,0.33),Vector3(0.035,1.5,0.045),edge)
 for y in [0.05,1.51]:
  cube(parent,o+Vector3(0,y,0.33),Vector3(0.8,0.035,0.045),edge)
 # motherboard tray and board
 cube(parent,o+Vector3(-0.08,0.82,0.23),Vector3(0.53,1.05,0.035),Color("#235b4c"))
 cube(parent,o+Vector3(-0.08,0.92,0.205),Vector3(0.25,0.25,0.045),Color("#343d48"))
 cube(parent,o+Vector3(-0.08,1.08,0.18),Vector3(0.17,0.035,0.035),Color("#b6c2c8"))
 # RAM sticks with gold contacts
 for x in [0.09,0.2]:
  cube(parent,o+Vector3(x,1.12,0.17),Vector3(0.045,0.48,0.055),Color("#282d3e"))
  cube(parent,o+Vector3(x,0.88,0.202),Vector3(0.04,0.012,0.012),Color("#d9b45e"))
 # CPU cooler with radial fan blades
 cube(parent,o+Vector3(-0.08,1.18,0.16),Vector3(0.27,0.26,0.08),Color("#8b969e"))
 fan(parent,o+Vector3(-0.08,1.18,0.105),0.115)
 # GPU body, triple fans and heatsink
 cube(parent,o+Vector3(0.02,0.58,0.13),Vector3(0.64,0.18,0.15),Color("#202832"))
 for x in [-0.19,0.02,0.23]:
  fan(parent,o+Vector3(x,0.58,0.035),0.075)
 # PSU shroud, front intake and rear exhaust
 cube(parent,o+Vector3(0,0.16,0.17),Vector3(0.7,0.16,0.23),Color("#303a43"))
 for x in [-0.22,0,0.22]:
  var f=Node3D.new()
  parent.add_child(f)
  f.position=o+Vector3(x,0.78,0.36)
  f.rotation.x=PI/2
  fan(f,Vector3.ZERO,0.105)
 # feet and front I/O
 for x in [-0.3,0.3]:
  cube(parent,o+Vector3(x,0.015,0),Vector3(0.16,0.04,0.5),Color("#080b0e"))
 cube(parent,o+Vector3(0.26,1.49,0.34),Vector3(0.12,0.018,0.018),Color("#35d9e9"),true)
func detailed_monitor(parent: Node3D, o: Vector3):
 cube(parent,o+Vector3(0,0.62,0),Vector3(1.35,0.82,0.09),Color("#111820"))
 cube(parent,o+Vector3(0,0.62,0.052),Vector3(1.24,0.7,0.018),Color("#102b3a"))
 cube(parent,o+Vector3(0,0.62,0.064),Vector3(1.15,0.025,0.008),Color("#1b8196"),true)
 cube(parent,o+Vector3(0,0.15,0),Vector3(0.12,0.42,0.12),Color("#424d56"))
 cube(parent,o+Vector3(0,0.025,0.03),Vector3(0.55,0.05,0.32),Color("#303a43"))
func detailed_gpu_box(parent: Node3D, o: Vector3):
 cube(parent,o,Vector3(0.92,0.2,0.34),Color("#202832"))
 for x in [-0.25,0.0,0.25]:
  var f=Node3D.new()
  parent.add_child(f)
  f.position=o+Vector3(x,0.105,0.18)
  f.rotation.x=PI/2
  fan(f,Vector3.ZERO,0.085)
 cube(parent,o+Vector3(0,0.11,-0.18),Vector3(0.82,0.025,0.025),Color("#4a5966"))
func rotated_cube(parent: Node3D, pos: Vector3, size: Vector3, color: Color, rot: Vector3):
 var n = MeshInstance3D.new()
 var b = BoxMesh.new()
 b.size = size
 var mat = StandardMaterial3D.new()
 mat.albedo_color = color
 mat.roughness = 0.72
 b.material = mat
 n.mesh = b
 parent.add_child(n)
 n.position = pos
 n.rotation = rot
 return n
func wheel(parent: Node3D, p: Vector3, radius: float, tire: Color):
 var n = MeshInstance3D.new()
 var m = CylinderMesh.new()
 m.top_radius = radius
 m.bottom_radius = radius
 m.height = 0.09
 m.radial_segments = 32
 var mat = StandardMaterial3D.new()
 mat.albedo_color = tire
 mat.roughness = 0.9
 m.material = mat
 n.mesh = m
 parent.add_child(n)
 n.position = p
 n.rotation.x = PI/2
 cylinder(parent,p, radius*0.83,0.095,Color("#aeb8bd"))
 cylinder(parent,p, radius*0.1,0.12,Color("#45515a"))
func make_bicycle(parent: Node3D, p: Vector3):
 wheel(parent,p+Vector3(-0.85,0.48,0),0.48,Color("#171c20"))
 wheel(parent,p+Vector3(0.85,0.48,0),0.48,Color("#171c20"))
 var blue=Color("#2686c7")
 rotated_cube(parent,p+Vector3(-0.38,0.85,0),Vector3(0.95,0.055,0.055),blue,Vector3(0,0,-0.52))
 rotated_cube(parent,p+Vector3(0.37,0.85,0),Vector3(0.95,0.055,0.055),blue,Vector3(0,0,0.52))
 rotated_cube(parent,p+Vector3(0,0.9,0),Vector3(0.78,0.055,0.055),blue,Vector3(0,0,0.7))
 rotated_cube(parent,p+Vector3(-0.38,0.85,0),Vector3(0.85,0.05,0.05),blue,Vector3(0,0,0.9))
 cylinder(parent,p+Vector3(-0.38,0.92,0),0.12,0.05,Color("#242a30"))
 rotated_cube(parent,p+Vector3(0.85,1.05,0),Vector3(0.42,0.045,0.045),Color("#303b44"),Vector3(0,0,-0.5))
 rotated_cube(parent,p+Vector3(0.85,1.2,0),Vector3(0.4,0.055,0.055),Color("#20272d"),Vector3(0,0,0))

func add_generated_model(parent: Node3D, file_name: String, pos: Vector3, model_scale: Vector3, model_rotation: Vector3) -> bool:
 var path = "res://assets/models/" + file_name + ".glb"
 if not ResourceLoader.exists(path):
  return false
 var packed = load(path) as PackedScene
 if packed == null:
  return false
 var instance = packed.instantiate() as Node3D
 if instance == null:
  return false
 parent.add_child(instance)
 instance.position = pos
 instance.rotation_degrees = model_rotation
 instance.scale = model_scale
 return true

func make_bench(parent: Node3D):
 var wood=Color("#96633d")
 cube(parent,Vector3(0,1.05,-4.65),Vector3(5.6,0.16,1.0),wood)
 for x in [-2.55,2.55]:
  for z in [-4.98,-4.32]:
   cube(parent,Vector3(x,0.52,z),Vector3(0.13,1.05,0.13),Color("#414b53"))
 cube(parent,Vector3(0,0.18,-4.65),Vector3(5.3,0.12,0.75),Color("#59616a"))
 # drawers and cabinet fronts
 for x in [-1.9,-1.25,1.25,1.9]:
  cube(parent,Vector3(x,0.78,-4.1),Vector3(0.56,0.42,0.08),Color("#53616b"))
  cube(parent,Vector3(x,0.79,-4.045),Vector3(0.12,0.025,0.025),Color("#c0c6c9"))
 # monitor and keyboard
 cube(parent,Vector3(-0.45,1.55,-4.7),Vector3(1.0,0.68,0.08),Color("#17232d"))
 cube(parent,Vector3(-0.45,1.55,-4.64),Vector3(0.88,0.55,0.018),Color("#1b5a72"),true)
 cube(parent,Vector3(-0.45,1.18,-4.65),Vector3(0.12,0.25,0.12),Color("#4b555e"))
 cube(parent,Vector3(-0.45,1.05,-4.4),Vector3(0.68,0.04,0.32),Color("#28343e"))
 for x in range(12):
  cube(parent,Vector3(-0.74+x*0.053,1.078,-4.4),Vector3(0.035,0.012,0.22),Color("#89949c"))
 # open computer test bench and motherboard
 cube(parent,Vector3(1.2,1.36,-4.65),Vector3(0.85,0.58,0.48),Color("#202b35"))
 cube(parent,Vector3(1.2,1.4,-4.38),Vector3(0.68,0.46,0.025),Color("#26725e"))
 for x in range(4):
  cube(parent,Vector3(0.95+x*0.16,1.5,-4.35),Vector3(0.09,0.18,0.04),Color("#a8b5bf"))
 # small tool drawers and red toolbox
 cube(parent,Vector3(2.05,1.19,-4.05),Vector3(0.58,0.25,0.42),Color("#bd332b"))
 cube(parent,Vector3(2.05,1.33,-4.05),Vector3(0.32,0.05,0.16),Color("#d8dce0"))
func make_garage(parent: Node3D):
 # Prefer the detailed Blender-built garage shell and workshop environment.
 if add_generated_model(parent,"build_an_ai_garage",Vector3.ZERO,Vector3.ONE,Vector3.ZERO):
  # Keep the existing playable PC stations and generated hardware inside the new room.
  for i in range(count):
   var p=Vector3(-1.65+(i%3)*1.65,1.08,-3.95+float(i/3)*0.85)
   if not add_generated_model(parent,"build_an_ai_pc_case",p,Vector3(2.8,1.6,2.2),Vector3(-90,90,0)):
    detailed_pc_case(parent,p)
   if i == 0:
    if not add_generated_model(parent,"build_an_ai_gpu",p+Vector3(0.9,0.18,-0.12),Vector3(2.0,2.0,2.0),Vector3(-90,0,0)):
     detailed_gpu_box(parent,p+Vector3(0.9,0.18,-0.12))
  if not add_generated_model(parent,"build_an_ai_monitor",Vector3(-0.45,1.28,-4.7),Vector3(1.8,1.5,2.0),Vector3(-90,90,0)):
   detailed_monitor(parent,Vector3(-0.45,1.28,-4.7))
  return
 var floor=Color("#c9c5bc")
 var wall=Color("#e6d8c2")
 var wood=Color("#b78350")
 # polished concrete floor with expansion joints
 cube(parent,Vector3(0,-0.16,0),Vector3(16,0.3,13),floor)
 for x in [-5.3,-1.8,1.8,5.3]:
  cube(parent,Vector3(x,0.002,0),Vector3(0.018,0.008,12.8),Color("#aaa79f"))
 for z in [-4.2,-0.2,3.8]:
  cube(parent,Vector3(0,0.003,z),Vector3(15.8,0.008,0.018),Color("#aaa79f"))
 # side and rear plaster walls
 cube(parent,Vector3(0,1.85,-6.35),Vector3(16,3.7,0.22),wall)
 cube(parent,Vector3(-7.9,1.85,0),Vector3(0.22,3.7,13),wall)
 cube(parent,Vector3(7.9,1.85,0),Vector3(0.22,3.7,13),wall)
 # timber plank ceiling
 cube(parent,Vector3(0,3.68,0),Vector3(16,0.18,13),Color("#8b5b36"))
 for x in range(32):
  cube(parent,Vector3(-7.75+x*0.5,3.79,0),Vector3(0.035,0.035,12.9),Color("#70482e"))
 for z in [-4.5,-1.2,2.2]:
  cube(parent,Vector3(0,3.54,z),Vector3(2.7,0.08,0.32),Color("#fff5dc"),true)
  cube(parent,Vector3(0,3.48,z),Vector3(2.9,0.04,0.4),Color("#c6b89f"))
 # left wall window and sill
 cube(parent,Vector3(-7.76,2.45,-1.8),Vector3(0.06,1.35,2.25),Color("#b7d8e5"),true)
 for z in [-2.95,-0.65]:
  cube(parent,Vector3(-7.69,2.45,z),Vector3(0.1,1.5,0.08),Color("#f5f0e7"))
 cube(parent,Vector3(-7.68,2.45,-1.8),Vector3(0.1,0.08,1.35),Color("#f5f0e7"))
 # wall outlet and cable
 cube(parent,Vector3(7.75,1.65,-0.2),Vector3(0.05,0.42,0.34),Color("#f5f2e8"))
 for x in [7.73,7.73]:
  cylinder(parent,Vector3(x,1.68,-0.27),0.025,0.02,Color("#3a4148"))
 # rear pegboard with tool silhouettes
 cube(parent,Vector3(0,2.2,-6.18),Vector3(5.9,1.5,0.09),Color("#b68c62"))
 for x in range(18):
  for y in range(4):
   cylinder(parent,Vector3(-2.75+x*0.32,1.68+y*0.32,-6.11),0.018,0.025,Color("#604b39"))
 for i in range(7):
  var x=-2.4+i*0.72
  rotated_cube(parent,Vector3(x,2.22,-6.08),Vector3(0.055,0.62,0.05),Color("#d1d7d9"),Vector3(0,0,(i%3-1)*0.18))
  cube(parent,Vector3(x+0.08,2.49,-6.08),Vector3(0.2,0.07,0.07),Color("#dc8738"))
 # shelves at right wall, orange industrial rails
 for x in [5.25,7.05]:
  for z in [-5.9,-3.25]:
   cube(parent,Vector3(x,1.65,z),Vector3(0.09,3.2,0.09),Color("#454c53"))
 for h in [0.35,1.25,2.15,3.05]:
  cube(parent,Vector3(6.15,h,-4.55),Vector3(2.0,0.11,2.8),Color("#d58a2e"))
 # boxes on shelving
 for i in range(3):
  cube(parent,Vector3(5.75,2.48,-5.45+i*0.8),Vector3(0.72,0.48,0.58),Color("#e7e0d2"))
  cube(parent,Vector3(6.55,2.48,-5.45+i*0.8),Vector3(0.55,0.48,0.58),Color("#d2d9dc"))
 # workbench and tool wall
 if not add_generated_model(parent,"build_an_ai_workbench",Vector3(0,0,-4.65),Vector3(3.1,1.2,1.2),Vector3(-90,0,0)):
  make_bench(parent)
 # fridge / cabinet on left back
 cube(parent,Vector3(-6.3,1.15,-5.45),Vector3(0.95,2.3,0.85),Color("#d8dedb"))
 cube(parent,Vector3(-6.3,1.15,-4.99),Vector3(0.82,2.15,0.035),Color("#e9eeeb"))
 cube(parent,Vector3(-6.0,1.3,-4.94),Vector3(0.035,0.65,0.035),Color("#8b969c"))
 # bicycle against left wall
 make_bicycle(parent,Vector3(-6.35,0.12,0.2))
 # lawn mower body and wheels
 cube(parent,Vector3(-4.2,0.36,-0.1),Vector3(1.15,0.32,0.82),Color("#269c67"))
 for x in [-4.65,-3.75]:
  for z in [-0.4,0.2]:
   wheel(parent,Vector3(x,0.2,z),0.17,Color("#20252a"))
 rotated_cube(parent,Vector3(-4.15,0.93,-0.48),Vector3(0.06,1.0,0.06),Color("#39464b"),Vector3(0.3,0,0))
 # fire extinguisher
 cylinder(parent,Vector3(-3.25,0.55,-4.95),0.16,0.65,Color("#c92d25"))
 cube(parent,Vector3(-3.25,0.94,-4.95),Vector3(0.2,0.12,0.18),Color("#252b31"))
 # paint buckets at right foreground
 for i in range(2):
  cylinder(parent,Vector3(6.65+i*0.72,0.3,4.7),0.28,0.55,Color("#e7e2d8"))
  cylinder(parent,Vector3(6.65+i*0.72,0.57,4.7),0.29,0.045,Color("#d59b38"))
 # Detailed desktop tower builds, screens and loose GPU workpiece.
 for i in range(count):
  var p=Vector3(-1.65+(i%3)*1.65,1.08,-3.95+float(i/3)*0.85)
  if not add_generated_model(parent,"build_an_ai_pc_case",p,Vector3(2.8,1.6,2.2),Vector3(-90,90,0)):
   detailed_pc_case(parent,p)
  if i == 0:
   if not add_generated_model(parent,"build_an_ai_gpu",p+Vector3(0.9,0.18,-0.12),Vector3(2.0,2.0,2.0),Vector3(-90,0,0)):
    detailed_gpu_box(parent,p+Vector3(0.9,0.18,-0.12))
 if not add_generated_model(parent,"build_an_ai_monitor",Vector3(-0.45,1.28,-4.7),Vector3(1.8,1.5,2.0),Vector3(-90,90,0)):
  detailed_monitor(parent,Vector3(-0.45,1.28,-4.7))
 # ambient shadow and warm lighting
func rebuild():
 for child in meshes.get_children():
  meshes.remove_child(child)
  child.queue_free()
 make_garage(meshes)
func camera_update():
 cam.position = player_pos
 cam.rotation = Vector3(pitch,yaw,0)
func _process(delta):
 var direction = Vector3(float(move_right)-float(move_left),0,float(move_back)-float(move_forward))
 if direction.length() > 0:
  direction = direction.normalized().rotated(Vector3.UP,yaw)
  player_pos += direction*delta*3.0
  player_pos.x = clamp(player_pos.x,-7.2,7.2)
  player_pos.z = clamp(player_pos.z,-5.2,5.2)
 camera_update()
 if mode == "train" and panel.has_node("TrainingProgress"):
  panel.get_node("TrainingProgress").value = 15-training
 if training > 0:
  training -= delta
  if training <= 0:
   training = 0
   pending = true
   evaluation = 0
   score = 0
   mode = "evaluate"
   notice = "Training complete. Evaluate your AI!"
   save_game()
   save_game()
   refresh()
func button(t: String, action: Callable):
 var b = Button.new()
 b.text = t
 b.custom_minimum_size.y = 40
 b.add_theme_font_size_override("font_size",16)
 var normal=StyleBoxFlat.new()
 normal.bg_color=Color("#292b2c")
 normal.set_corner_radius_all(8)
 b.add_theme_stylebox_override("normal",normal)
 var hover=normal.duplicate()
 hover.bg_color=Color("#9b752d")
 b.add_theme_stylebox_override("hover",hover)
 b.add_theme_color_override("font_color",Color("#fff7e8"))
 panel.add_child(b)
 b.pressed.connect(action)
func change(m: String):
 mode = m
 notice = ""
 if m == "pc":
  player_pos = positions[station]+Vector3(0,1.8,2.0)
  yaw = 0
  pitch = -0.35
 elif m == "lab":
  player_pos = Vector3(0,1.65,3.8)
  yaw = 0
  pitch = -0.08
 refresh()
func refresh():
 for child in panel.get_children():
  panel.remove_child(child)
  child.queue_free()
 label.text = "BUILD AN AI    $%d    GEN %d" % [credits,generation]
 if mode == "lab":
  focus = Vector3.ZERO
  distance = 15
  button("Build PC %d" % (station+1),func(): change("pc"))
  button("Parts shop",func(): change("shop"))
  button("Disconnect power" if cable else "Connect power",connect_cable)
  button("Expand garage",func(): change("expand"))
  if pending: button("Evaluate AI",func(): change("evaluate"))
  button("Train AI",func(): change("train"))
  button("Stations",func(): change("stations"))
  button("Upgrades",func(): change("upgrade"))
 elif mode == "pc":
  focus = Vector3.ZERO
  distance = 4
  for i in range(5):
   var j = i
   button(names[i]+("  Installed" if slots[station][i] else ("  Install" if stock[i] > 0 else "  $%d" % prices[i])),func(): part(j))
  button("Power off" if powered[station] else "Power on",toggle_power)
 elif mode == "train":
  focus = Vector3.ZERO
  distance = 5
  button("Training..." if training > 0 else "Start training",train)
  var status = Label.new()
  status.text = "Completed runs: %d" % runs
  panel.add_child(status)
  if training > 0:
   var progress = ProgressBar.new()
   progress.max_value = 15
   progress.value = 15-training
   progress.name = "TrainingProgress"
   panel.add_child(progress)
 elif mode == "stations":
  for i in range(count):
   var j = i
   button("PC %d" % (i+1),func(): select_pc(j))
  if count < 6: button("Add station $75",add_station)
 elif mode == "shop":
  for i in range(5):
   var j = i
   button(names[i]+" $%d (stock %d)" % [prices[i],stock[i]],func(): buy_box(j))
  if carrying >= 0: button("Deliver box",deliver_box)
 elif mode == "evaluate":
  if pending and evaluation < 5:
   var q = Label.new()
   q.text = "%d/5: %s" % [evaluation+1,questions[evaluation]]
   q.autowrap_mode = TextServer.AUTOWRAP_WORD
   panel.add_child(q)
   for i in range(3):
    var answer = choices[evaluation][i]
    button(answer,func(): answer_question(answer))
  else: button("Collect reward",collect_ai)
 elif mode == "expand":
  button("Loft $250",func(): expand_lab(1))
  button("Data center $600",func(): expand_lab(2))
  var place = Label.new()
  place.text = ["Garage","Loft","Data center"][location]
  panel.add_child(place)
 elif mode == "upgrade":
  button("Upgrade $50",upgrade)
  var stats = Label.new()
  stats.text = "Lab level: %d\nTraining runs: %d\nStations: %d" % [level,runs,count]
  panel.add_child(stats)
 if mode != "lab": button("Back",func(): change("lab"))
 if notice != "":
  var l = Label.new()
  l.text = notice
  l.autowrap_mode = TextServer.AUTOWRAP_WORD
  panel.add_child(l)
 rebuild()
func part(i: int):
 if powered[station]:
  notice = "Turn off power first"
 elif slots[station][i]:
  slots[station][i] = false
  credits += prices[i]
  notice = "Part removed"
 elif stock[i] > 0:
  stock[i] -= 1
  slots[station][i] = true
  notice = "Part installed"
 elif credits >= prices[i]:
  credits -= prices[i]
  slots[station][i] = true
  notice = "Part installed"
 else: notice = "Not enough credits"
 save_game()
 refresh()
func toggle_power():
 if powered[station] and training > 0:
  notice = "Training in progress"
 elif powered[station]: powered[station] = false
 elif not cable: notice = "Connect power cable first"
 elif not slots[station].has(false): powered[station] = true
 else: notice = "Install all parts first"
 save_game()
 refresh()
func train():
 if training > 0: notice = "Already training"
 elif pending: notice = "Evaluate your AI first"
 elif not powered[station]: notice = "Power on PC first"
 else:
  training = 15
  reward = 40+5*(level-1)+10*(count-1)
  notice = "Training started"
 save_game()
 refresh()
func select_pc(i: int):
 if training > 0:
  notice = "Finish training first"
  refresh()
  return
 station = i
 save_game()
 change("pc")
func add_station():
 if credits >= 75 and count < 6 and training <= 0:
  credits -= 75
  count += 1
  save_game()
  select_pc(count-1)
 else:
  notice = "Need $75 and no active training"
  refresh()
func upgrade():
 if credits >= 50:
  credits -= 50
  level += 1
  notice = "Lab upgraded"
 else: notice = "Not enough credits"
 save_game()
 refresh()
func add_move_controls(root: Control):
 var pad = GridContainer.new()
 root.add_child(pad)
 pad.columns = 3
 pad.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
 pad.offset_left = 16
 pad.offset_top = -132
 pad.offset_right = 156
 pad.offset_bottom = -42
 for item in ["", "▲", "", "◀", "▼", "▶"]:
  if item == "":
   pad.add_child(Control.new())
   continue
  var b = Button.new()
  b.text = item
  b.custom_minimum_size = Vector2(44,40)
  pad.add_child(b)
  b.button_down.connect(func(): set_move(item,true))
  b.button_up.connect(func(): set_move(item,false))
func set_move(key: String, value: bool):
 match key:
  "▲": move_forward = value
  "▼": move_back = value
  "◀": move_left = value
  "▶": move_right = value
func _unhandled_input(event):
 if event is InputEventScreenTouch:
  dragging = event.pressed
  last = event.position
 elif event is InputEventScreenDrag and dragging:
  yaw -= event.relative.x*0.008
  pitch = clamp(pitch-event.relative.y*0.008,-1.2,1.2)
 elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
  dragging = event.pressed
 elif event is InputEventMouseMotion and dragging:
  yaw -= event.relative.x*0.008

func connect_cable():
 cable = not cable
 if not cable:
  for i in range(count): powered[i] = false
  if training > 0:
   training = 0
   reward = 0
 notice = "Power cable connected" if cable else "Power disconnected"
 save_game()
 refresh()
func buy_box(i: int):
 if carrying >= 0: notice = "Deliver your current box first"
 elif credits >= prices[i]:
  credits -= prices[i]
  carrying = i
  notice = "Carrying "+names[i]+" box"
 else: notice = "Not enough credits"
 save_game()
 refresh()
func deliver_box():
 if carrying >= 0:
  stock[carrying] += 1
  carrying = -1
  notice = "Box delivered to inventory"
 save_game()
 refresh()
func answer_question(answer: String):
 if not pending or evaluation >= 5: return
 if answer == answers[evaluation]: score += 1
 evaluation += 1
 notice = "Evaluation finished" if evaluation == 5 else ""
 save_game()
 refresh()
func collect_ai():
 if not pending or evaluation < 5: return
 var payout = int(reward * (0.5 + float(score)/10.0))
 credits += payout
 total_earned += payout
 runs += 1
 pending = false
 reward = 0
 generation += 1
 notice = "AI graded %d/5. Earned $%d!" % [score,payout]
 save_game()
 refresh()
func expand_lab(i: int):
 var cost = 250 if i == 1 else 600
 if i <= location: notice = "Already unlocked"
 elif i == 2 and location < 1: notice = "Unlock loft first"
 elif credits < cost: notice = "Not enough credits"
 else:
  credits -= cost
  location = i
  level += 1
  notice = "New location unlocked!"
 save_game()
 refresh()
