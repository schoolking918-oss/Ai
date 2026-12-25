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
