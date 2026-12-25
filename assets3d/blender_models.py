import bpy, math, os
OUT="godot/assets/models"; os.makedirs(OUT,exist_ok=True)
def mat(n,c,metal=0,rough=.4,emit=0):
 m=bpy.data.materials.new(n); m.diffuse_color=(*c,1); m.use_nodes=True
 p=m.node_tree.nodes.get("Principled BSDF"); p.inputs["Base Color"].default_value=(*c,1); p.inputs["Metallic"].default_value=metal; p.inputs["Roughness"].default_value=rough
 if emit: p.inputs["Emission Color"].default_value=(*c,1); p.inputs["Emission Strength"].default_value=emit
 return m
black=mat("Graphite powder coat",(.025,.035,.05),.7,.27); dark=mat("Dark steel",(.07,.09,.12),.8,.3); silver=mat("Brushed aluminium",(.45,.51,.57),.8,.25); glass=mat("Smoked tempered glass",(.025,.11,.15),.25,.14); cyan=mat("Cyan RGB",(.01,.5,.8),.1,.2,2.2); violet=mat("Violet RGB",(.3,.025,.8),.1,.2,2); wood=mat("Warm timber",(.3,.16,.07),0,.72); grain=mat("Wood grain",(.48,.29,.13),0,.7); rubber=mat("Rubber",(.01,.012,.015),0,.85); screen=mat("Display glass",(.01,.04,.07),.15,.12,.3); pcb=mat("Motherboard PCB",(.02,.18,.11),.2,.4); gold=mat("Gold contacts",(.7,.43,.08),.75,.25)
def finish(o,n,m,b=.008):
 o.name=n; o.data.materials.append(m)
 if b: q=o.modifiers.new("Bevelled edges","BEVEL"); q.width=b; q.segments=3; o.modifiers.new("Weighted normals","WEIGHTED_NORMAL")
 return o
def box(n,p,s,m,b=.008):
 bpy.ops.mesh.primitive_cube_add(size=1,location=p); o=bpy.context.object; o.dimensions=s; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); return finish(o,n,m,b)
def cyl(n,p,r,d,m,rot=(0,0,0),v=48):
 bpy.ops.mesh.primitive_cylinder_add(vertices=v,radius=r,depth=d,location=p,rotation=rot); return finish(bpy.context.object,n,m,.002)
def ring(n,p,r,t,m,rot=(0,0,0)):
 bpy.ops.mesh.primitive_torus_add(major_radius=r,minor_radius=t,major_segments=40,minor_segments=10,location=p,rotation=rot); return finish(bpy.context.object,n,m,0)
def fan(prefix,x,y,z,r):
 ring(prefix+" RGB ring",(x,y,z),r*.83,r*.07,cyan,(math.pi/2,0,0)); cyl(prefix+" rotor",(x,y+.005,z),r*.67,.02,dark,(math.pi/2,0,0))
 for i in range(7):
  a=i*math.tau/7; o=box(prefix+" blade",(x+math.cos(a)*r*.34,y-.018,z+math.sin(a)*r*.34),(r*.52,.015,r*.12),silver,.004); o.rotation_euler[1]=-a
 cyl(prefix+" hub",(x,y-.03,z),r*.18,.04,black,(math.pi/2,0,0))
def reset():
 bpy.ops.object.select_all(action="SELECT"); bpy.ops.object.delete(use_global=False)
def export(n):
 bpy.ops.object.select_all(action="SELECT"); bpy.ops.export_scene.gltf(filepath=os.path.join(OUT,n+".glb"),export_format="GLB",use_selection=True,export_apply=True); print("EXPORTED",n)
# PC tower
reset(); box("Chassis",(0,0,.39),(.48,.48,.76),black,.025); box("Front fascia",(0,-.246,.39),(.445,.018,.72),dark,.016)
for z in (.18,.39,.60): fan("Front fan",0,-.263,z,.105)
box("Tempered glass side",(.247,0,.4),(.012,.425,.68),glass,.006); box("Motherboard tray",(.225,.02,.4),(.012,.36,.58),pcb,.004)
box("GPU shroud",(.235,-.01,.30),(.025,.30,.075),dark,.006)
for x in (-.09,0,.09): cyl("GPU fan",(x,0,.30),.035,.018,black,(0,math.pi/2,0),32)
for z in (.48,.56): box("RGB RAM",(.24,-.04,z),(.025,.035,.14),violet,.004)
box("CPU cooler",(.24,.11,.51),(.035,.12,.12),silver,.008); cyl("CPU fan",(.263,.11,.51),.048,.012,black,(0,math.pi/2,0))
for x in (-.14,.14):
 for y in (-.16,.16): box("Rubber foot",(x,y,.018),(.09,.10,.035),rubber,.008)
box("Top ventilation",(0,0,.78),(.35,.34,.012),dark,.004)
for i in range(7): box("Vent slot",(-.12+i*.04,0,.789),(.012,.25,.006),black,.001)
box("Front IO",(0,-.26,.75),(.18,.012,.025),silver,.003); export("build_an_ai_pc_case")
# GPU
reset(); box("GPU shroud",(0,0,0),(.92,.30,.10),black,.02); box("Backplate",(0,0,.057),(.88,.28,.018),dark,.01)
for x in (-.29,0,.29): fan("Triple GPU fan",x,0,.075,.105)
box("PCIe gold edge",(0,-.165,-.015),(.48,.018,.012),gold,.002); box("I/O bracket",(-.475,0,0),(.018,.29,.12),silver,.003)
for i in range(13): box("Heatsink fin",(-.36+i*.06,.17,-.01),(.012,.08,.055),silver,.001)
box("GPU light strip",(0,0,.07),(.15,.012,.008),cyan,.002); export("build_an_ai_gpu")
# Monitor
reset(); box("Monitor body",(0,0,.43),(1,.07,.61),black,.02); box("Display",(0,-.039,.44),(.94,.008,.54),screen,.008)
box("Bottom bezel",(0,-.045,.125),(.99,.018,.045),dark,.004); box("Status LED",(.42,-.057,.125),(.018,.008,.008),cyan,.001)
cyl("Webcam",(0,-.045,.745),.012,.012,silver,(math.pi/2,0,0),24); box("Stand neck",(0,.025,.055),(.075,.09,.24),silver,.008)
box("Weighted base",(0,-.015,-.075),(.38,.27,.035),black,.01); box("Stand accent",(0,-.155,-.075),(.22,.008,.008),cyan,.001); export("build_an_ai_monitor")
# Workbench
reset(); box("Timber worktop",(0,0,.84),(1.8,.82,.085),wood,.02)
for i in range(22): box("Wood grain",(-.84+i*.08,0,.885),(.003,.76,.002),grain,.001)
for x in (-.82,.82):
 for y in (-.34,.34):
  box("Steel leg",(x,y,.41),(.065,.065,.78),dark,.01); box("Rubber foot",(x,y,.025),(.08,.08,.04),rubber,.006)
box("Lower shelf",(0,0,.25),(1.55,.58,.055),grain,.01); box("Front support",(0,-.36,.72),(1.68,.045,.07),silver,.006); box("Rear support",(0,.36,.72),(1.68,.045,.07),silver,.006)
box("Drawer cabinet",(-.48,-.24,.64),(.55,.20,.30),dark,.01)
for z in (.55,.64,.73): box("Drawer front",(-.48,-.347,z),(.51,.012,.075),silver,.004); box("Drawer pull",(-.48,-.36,z),(.13,.018,.012),black,.003)
export("build_an_ai_workbench")


# Extra details matching the four original Meshy design briefs.
# Add a rear exhaust fan, front mesh perforations and rear I/O to the PC case.
reset()
box("Chassis", (0,0,.39), (.48,.48,.76), black,.025)
box("Front fascia", (0,-.246,.39), (.445,.018,.72), dark,.016)
for z in (.18,.39,.60): fan("Front intake",0,-.263,z,.105)
# Fine perforated mesh represented by a dense grid of tiny dark perforations.
meshmat=mat("Fine black front mesh",(.012,.018,.024),.25,.52)
box("Front mesh backing",(0,-.275,.39),(.40,.004,.67),meshmat,.004)
for ix in range(25):
 for iz in range(39):
  # sparse small circular perforations, kept light for mobile performance
  x=-.19+ix*.0158; z=.075+iz*.0162
  cyl("Mesh perforation",(x,-.278,z),.0018,.0012,black,(math.pi/2,0,0),8)
box("Tempered glass side",(.247,0,.4),(.012,.425,.68),glass,.006)
box("Motherboard tray",(.225,.02,.4),(.012,.36,.58),pcb,.004)
box("PSU shroud",(.225,-.005,.12),(.025,.39,.13),dark,.006)
box("GPU shroud",(.235,-.01,.30),(.025,.30,.075),dark,.006)
for x in (-.09,0,.09): cyl("GPU fan",(x,0,.30),.035,.018,black,(0,math.pi/2,0),32)
for z in (.48,.56): box("RGB RAM",(.24,-.04,z),(.025,.035,.14),violet,.004)
box("CPU cooler",(.24,.11,.51),(.035,.12,.12),silver,.008)
cyl("CPU fan",(.263,.11,.51),.048,.012,black,(0,math.pi/2,0))
# Rear exhaust and rear motherboard I/O
ring("Rear exhaust RGB", (0,.245,.60),.09,.009,cyan,(math.pi/2,0,0))
cyl("Rear exhaust fan",(0,.245,.60),.075,.018,black,(math.pi/2,0,0))
for i in range(5): box("Rear ventilation slot",(-.15+i*.075,.253,.20),(.045,.006,.012),silver,.002)
box("Rear I/O panel",(.14,.253,.48),(.12,.008,.25),silver,.003)
for i in range(6): box("Rear port",(.11+i*.012,.259,.48),(.006,.004,.018),black,.001)
for x in (-.14,.14):
 for y in (-.16,.16): box("Rubber foot",(x,y,.018),(.09,.10,.035),rubber,.008)
box("Top ventilation",(0,0,.78),(.35,.34,.012),dark,.004)
for i in range(7): box("Vent slot",(-.12+i*.04,0,.789),(.012,.25,.006),black,.001)
box("Front IO",(0,-.26,.75),(.18,.012,.025),silver,.003)
for x in (-.055,0,.055): cyl("Front USB port",(x,-.269,.75),.008,.004,black,(math.pi/2,0,0),16)
export("build_an_ai_pc_case")
# GPU: premium dark triple-fan card with heatsink edge, PCIe connector and I/O bracket.
reset()
box("GPU shroud",(0,0,0),(.92,.30,.10),black,.02)
box("Backplate",(0,0,.057),(.88,.28,.018),dark,.01)
for x in (-.29,0,.29): fan("Triple GPU fan",x,0,.075,.105)
box("PCIe gold edge",(0,-.165,-.015),(.48,.018,.012),gold,.002)
box("I/O bracket",(-.475,0,0),(.018,.29,.12),silver,.003)
for i in range(13): box("Heatsink fin",(-.36+i*.06,.17,-.01),(.012,.08,.055),silver,.001)
box("GPU light strip",(0,0,.07),(.15,.012,.008),cyan,.002)
for i in range(4): box("Display port",(-.48,-.10+i*.055,-.015),(.006,.03,.025),black,.002)
export("build_an_ai_gpu")
# Monitor: flat 27-inch widescreen, thin bezel, stand/base, rear ventilation and cable ports.
reset()
box("Monitor body",(0,0,.43),(1,.07,.61),black,.02)
box("Display",(0,-.039,.44),(.94,.008,.54),screen,.008)
# Restrained cyan abstract glow accents on the display surface.
for i in range(5):
 o=box("Cyan screen glow",( -.30+i*.15,-.045,.40+i*.012),(.11,.002,.003),cyan,.001)
 o.rotation_euler[1]=-.12
box("Bottom bezel",(0,-.045,.125),(.99,.018,.045),dark,.004)
box("Status LED",(.42,-.057,.125),(.018,.008,.008),cyan,.001)
cyl("Webcam",(0,-.045,.745),.012,.012,silver,(math.pi/2,0,0),24)
box("Stand neck",(0,.025,.055),(.075,.09,.24),silver,.008)
box("Weighted base",(0,-.015,-.075),(.38,.27,.035),black,.01)
box("Stand accent",(0,-.155,-.075),(.22,.008,.008),cyan,.001)
for i in range(12): box("Rear ventilation",( -.40+i*.073,.037,.65),(.025,.008,.012),dark,.002)
for i in range(3): box("Rear cable port",(.18+i*.055,.04,.22),(.025,.01,.018),silver,.002)
export("build_an_ai_monitor")
# Workbench: thick worn natural timber top, charcoal steel frame, shelf and one-side drawers.
reset()
box("Timber worktop",(0,0,.84),(1.8,.82,.085),wood,.02)
for i in range(22): box("Wood grain",(-.84+i*.08,0,.885),(.003,.76,.002),grain,.001)
# Subtle edge wear strips and grain knots.
for x in (-.72,-.31,.22,.68): cyl("Wood knot",(x,-.18,.887),.012,.002,grain,(0,0,0),20)
for x in (-.82,.82):
 for y in (-.34,.34):
  box("Steel leg",(x,y,.41),(.065,.065,.78),dark,.01)
  box("Rubber foot",(x,y,.025),(.08,.08,.04),rubber,.006)
box("Lower shelf",(0,0,.25),(1.55,.58,.055),grain,.01)
box("Front support",(0,-.36,.72),(1.68,.045,.07),silver,.006)
box("Rear support",(0,.36,.72),(1.68,.045,.07),silver,.006)
box("Drawer cabinet",(-.48,-.24,.64),(.55,.20,.30),dark,.01)
for z in (.55,.64,.73):
 box("Drawer front",(-.48,-.347,z),(.51,.012,.075),silver,.004)
 box("Drawer pull",(-.48,-.36,z),(.13,.018,.012),black,.003)
export("build_an_ai_workbench")


# Full player garage environment: warm timber ceiling, plaster walls and concrete floor.
reset()
concrete=mat("Garage concrete",(.48,.47,.43),0,.88)
plaster=mat("Warm beige plaster",(.72,.65,.53),0,.9)
timber=mat("Ceiling timber",(.24,.12,.055),0,.78)
timber_light=mat("Timber board",(.38,.22,.11),0,.8)
steel=mat("Garage steel",(.09,.11,.12),.75,.35)
shelf_orange=mat("Workshop safety orange",(.8,.31,.055),.25,.45)
white=mat("Appliance enamel",(.76,.79,.76),.15,.3)
windowglass=mat("Garage window glass",(.12,.28,.34),.1,.16,.25)
toolmetal=mat("Tool steel",(.42,.48,.5),.8,.25)
# Concrete slab and subtle expansion joints
box("Continuous concrete floor",(0,-.12,0),(16,.24,13),concrete,.025)
for x in (-5.3,-1.8,1.8,5.3): box("Floor expansion joint",(x,.005,0),(.012,.004,12.8),dark,.001)
for z in (-4.2,-.2,3.8): box("Floor expansion joint",(0,.006,z),(15.8,.004,.012),dark,.001)
# Three enclosed walls, open front for entry; garage opening frame at front
box("Rear plaster wall",(0,1.9,-6.42),(16,3.8,.22),plaster,.015)
box("Left plaster wall",(-7.92,1.9,0),(.22,3.8,13),plaster,.015)
box("Right plaster wall",(7.92,1.9,0),(.22,3.8,13),plaster,.015)
# Overhead roof and exposed timber planks
box("Ceiling backing",(0,3.82,0),(16,.16,13),timber,.012)
for x in range(33):
 box("Ceiling timber plank",(-7.75+x*.485,3.92,0),(.46,.055,12.9),timber_light if x%3 else timber,.006)
for z in (-5.7,-2.6,.7,4.0):
 box("Ceiling cross beam",(0,3.69,z),(16,.18,.18),timber,.012)
# Warm linear workshop ceiling lights
for z in (-4.3,-.8,2.8):
 box("LED light housing",(0,3.65,z),(2.6,.09,.24),white,.035)
 box("LED diffuser",(0,3.595,z),(2.42,.025,.16),mat("Warm LED",(.98,.82,.58),0,.25,1.4),.018)
# Garage front opening and segmented roll-up door, partially raised
for x in (-6.9,6.9):
 box("Garage door frame",(x,1.8,6.37),(.18,3.6,.18),steel,.012)
box("Garage door header",(0,3.58,6.37),(13.9,.22,.18),steel,.012)
box("Raised garage door panel",(0,2.65,6.27),(12.8,1.65,.10),white,.018)
for y in (2.0,2.4,2.8,3.2):
 box("Door horizontal seam",(0,y,6.215),(12.7,.018,.018),silver,.003)
# Left wall window with frame and divider
box("Window glass",(-7.78,2.45,-1.75),(.025,1.35,2.2),windowglass,.006)
for y in (1.75,3.15): box("Window frame",(-7.70,y,-1.75),(.12,.07,2.34),white,.008)
for z in (-2.91,-.59): box("Window frame",(-7.70,2.45,z),(.12,1.48,.07),white,.008)
box("Window mullion",(-7.68,2.45,-1.75),(.13,1.32,.045),white,.004)
# Back wall pegboard with holes and organized hanging hand tools
box("Pegboard backing",(0,2.15,-6.27),(6.2,1.55,.09),timber_light,.008)
for ix in range(19):
 for iy in range(5):
  cyl("Pegboard hole",(-2.85+ix*.315,1.58+iy*.285,-6.215),.018,.012,dark,(math.pi/2,0,0),12)
for i in range(8):
 x=-2.55+i*.72
 box("Hanging screwdriver shaft",(x,2.17,-6.19),(.035,.48,.035),toolmetal,.004)
 box("Screwdriver handle",(x,2.43,-6.19),(.10,.16,.075),shelf_orange,.025)
# Heavy duty shelving on right side
for x in (5.15,7.12):
 for z in (-5.85,-3.25):
  box("Shelf upright",(x,1.85,z),(.09,3.5,.09),steel,.01)
for y in (.38,1.25,2.12,2.99):
 box("Orange shelf beam",(6.14,y,-4.55),(2.0,.10,2.72),shelf_orange,.012)
 box("Shelf deck",(6.14,y+.06,-4.55),(2.0,.055,2.72),steel,.008)
# Cardboard and plastic storage bins on shelves
for i in range(3):
 z=-5.48+i*.83
 box("Cardboard storage box",(5.63,2.42,z),(.66,.48,.58),wood,.018)
 box("Box packing tape",(5.63,2.668,z),(.08,.008,.59),gold,.002)
 box("Plastic parts bin",(6.55,2.42,z),(.72,.45,.56),white,.018)
# Tall fridge / storage cabinet along left rear
box("Workshop fridge",(-6.35,1.18,-5.45),(.96,2.36,.9),white,.035)
box("Fridge door",(-6.35,1.18,-4.975),(.88,2.22,.035),silver,.018)
box("Fridge handle",(-6.04,1.35,-4.94),(.035,.62,.035),steel,.008)
# Fire extinguisher and safety bracket
cyl("Fire extinguisher",(-3.2,.55,-5.98),.15,.66,mat("Extinguisher red",(.65,.035,.025),.2,.32),v=32)
box("Extinguisher neck",(-3.2,.91,-5.98),(.15,.10,.15),steel,.008)
box("Extinguisher bracket",(-3.2,.58,-6.12),(.38,.045,.06),steel,.008)
# Paint tins and workshop supplies in foreground right
for i in range(3):
 x=5.7+i*.68
 cyl("Paint bucket",(x,.29,4.8),.25,.52,white,v=40)
 cyl("Paint bucket lid",(x,.56,4.8),.255,.035,silver,v=40)
 box("Paint label",(x,.30,5.052),(.24,.17,.008),shelf_orange,.002)
# Workbench model centered at back of garage, beneath pegboard
# Compact workbench geometry integrated into the room.
box("Workbench timber top",(0,1.04,-4.65),(5.6,.16,.98),wood,.025)
for x in (-2.55,2.55):
 for z in (-4.98,-4.32):
  box("Workbench steel leg",(x,.52,z),(.13,1.05,.13),steel,.012)
box("Workbench lower shelf",(0,.18,-4.65),(5.3,.12,.75),timber_light,.012)
for x in (-1.9,-1.25,1.25,1.9):
 box("Workbench drawer",(x,.78,-4.08),(.56,.42,.08),dark,.012)
 box("Drawer pull",(x,.79,-4.025),(.12,.025,.025),silver,.004)
# Wall-mounted power outlet and cable reel
box("Power outlet",(7.78,1.58,-.25),(.045,.38,.30),white,.008)
ring("Cable reel",(7.68,1.1,1.15),.22,.035,steel,(0,math.pi/2,0))
cyl("Cable reel hub",(7.68,1.1,1.15),.08,.10,silver,(0,math.pi/2,0))
export("build_an_ai_garage")
