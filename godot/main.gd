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
var yaw := 0.65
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
 root.mouse_filter = Control.MOUSE_FILTER_IGNORE
 var top = PanelContainer.new()
 root.add_child(top)
 top.position = Vector2(12,10)
 top.size = Vector2(360,42)
 top.add_child(label)
 var side = PanelContainer.new()
 root.add_child(side)
 side.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
 side.offset_left = -260
 side.offset_right = -12
 side.offset_top = -205
 side.offset_bottom = 205
 side.add_child(panel)
 var hint = Label.new()
 root.add_child(hint)
 hint.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
 hint.offset_left = 15
 hint.offset_top = -38
 hint.text = "Drag scene to orbit"
 refresh()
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
func pc(parent: Node3D, origin: Vector3, idx: int):
 var dark = Color("#34475d")
 cube(parent,origin+Vector3(0,0.05,0),Vector3(1.5,0.1,1.1),dark)
 cube(parent,origin+Vector3(-0.7,0.48,0),Vector3(0.08,0.85,1.1),dark)
 cube(parent,origin+Vector3(0,0.48,-0.5),Vector3(1.5,0.85,0.08),dark)
 var offsets = [Vector3(0,0.15,0),Vector3(-0.35,0.24,-0.22),Vector3(0.12,0.25,-0.2),Vector3(0,0.38,0.27),Vector3(0.45,0.22,-0.2)]
 var sizes = [Vector3(1.25,0.05,0.9),Vector3(0.3,0.15,0.3),Vector3(0.12,0.2,0.45),Vector3(0.95,0.22,0.2),Vector3(0.25,0.1,0.3)]
 for j in range(5):
  if slots[idx][j]:
   cube(parent,origin+offsets[j],sizes[j],colors[j])
 if powered[idx]:
  cube(parent,origin+Vector3(0,0.9,-0.5),Vector3(1.3,0.04,0.08),Color("#46edda"),true)
func rebuild():
 for child in meshes.get_children():
  meshes.remove_child(child)
  child.queue_free()
 if mode == "lab":
  cube(meshes,Vector3(0,-0.16,0),Vector3(16,0.3,12),Color("#35485c"))
  cube(meshes,Vector3(0,1.4,-5.9),Vector3(16,3,0.15),Color("#43566d"))
  cube(meshes,Vector3(-7.9,1.4,0),Vector3(0.15,3,12),Color("#394c61"))
  for j in range(5):
   cube(meshes,Vector3(-6+j*3,1.6,-5.78),Vector3(2.1,1.2,0.06),Color("#182c40"))
   cube(meshes,Vector3(-6+j*3,1.2,-5.72),Vector3(1.8,0.08,0.04),Color("#37cce5"),true)
  for i in range(count):
   var p: Vector3 = positions[i]
   cube(meshes,p+Vector3(0,0.8,0),Vector3(2.4,0.16,1.7),Color("#667f94"))
   for x in [-1,1]:
    for z in [-0.65,0.65]:
     cube(meshes,p+Vector3(x,0.4,z),Vector3(0.12,0.8,0.12),Color("#34465a"))
   pc(meshes,p+Vector3(0,0.9,0),i)
 else:
  cube(meshes,Vector3(0,-0.13,0),Vector3(3.5,0.2,2.8),Color("#566d83"))
  pc(meshes,Vector3(0,0,0),station)
func camera_update():
 cam.position = focus + Vector3(sin(yaw)*distance,distance*0.65,cos(yaw)*distance)
 cam.look_at(focus,Vector3.UP)
func _process(delta):
 camera_update()
 if training > 0:
  training -= delta
  if training <= 0:
   training = 0
   credits += reward
   runs += 1
   reward = 0
   notice = "Training complete!"
   save_game()
   refresh()
func button(t: String, action: Callable):
 var b = Button.new()
 b.text = t
 b.custom_minimum_size.y = 38
 panel.add_child(b)
 b.pressed.connect(action)
func change(m: String):
 mode = m
 notice = ""
 refresh()
func refresh():
 for child in panel.get_children():
  panel.remove_child(child)
  child.queue_free()
 label.text = "BUILD AN AI    $%d    LVL %d" % [credits,level]
 if mode == "lab":
  focus = Vector3.ZERO
  distance = 15
  button("Build PC",func(): change("pc"))
  button("Train AI",func(): change("train"))
  button("Stations",func(): change("stations"))
  button("Upgrades",func(): change("upgrade"))
 elif mode == "pc":
  focus = Vector3.ZERO
  distance = 4
  for i in range(5):
   var j = i
   button(names[i]+("  ON" if slots[station][i] else "  $%d" % prices[i]),func(): part(j))
  button("Power off" if powered[station] else "Power on",toggle_power)
 elif mode == "train":
  focus = Vector3.ZERO
  distance = 5
  button("Training..." if training > 0 else "Start training",train)
  button("Runs: %d" % runs,func(): pass)
 elif mode == "stations":
  for i in range(count):
   var j = i
   button("PC %d" % (i+1),func(): select_pc(j))
  if count < 6: button("Add station $75",add_station)
 elif mode == "upgrade":
  button("Upgrade $50",upgrade)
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
 elif not slots[station].has(false): powered[station] = true
 else: notice = "Install all parts first"
 save_game()
 refresh()
func train():
 if training > 0: notice = "Already training"
 elif not powered[station]: notice = "Power on PC first"
 else:
  training = 15
  reward = 40+5*(level-1)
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
func _unhandled_input(event):
 if event is InputEventScreenTouch:
  dragging = event.pressed
  last = event.position
 elif event is InputEventScreenDrag and dragging:
  yaw -= event.relative.x*0.008
 elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
  dragging = event.pressed
 elif event is InputEventMouseMotion and dragging:
  yaw -= event.relative.x*0.008
