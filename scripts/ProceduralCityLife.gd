class_name ProceduralCityLife
extends Node3D
## Lightweight procedural city activity layer: markets, stocked stalls and moving traffic.

const MARKET_STOCK := {
	"Vegetable Market":["Tomato","Potato","Onion","Carrot","Cauliflower","Cabbage","Spinach","Brinjal","Okra","Pumpkin","Cucumber","Green Peas","Chilli","Coriander","Ginger","Garlic","Lemon","Radish","Bottle Gourd","Capsicum"],
	"Fruit Market":["Apple","Banana","Mango","Orange","Guava","Papaya","Watermelon","Grapes","Pomegranate","Coconut","Pineapple","Pear"],
	"General Store":["Rice","Wheat Flour","Lentils","Cooking Oil","Salt","Sugar","Tea","Biscuits","Soap","Bandages","Batteries","Torch","Rope","Water Bottle","First Aid Kit"],
	"Hardware Shop":["Hammer","Nails","Wood Planks","Rope","Repair Kit","Metal Sheet","Flashlight","Toolbox"],
	"Clothing Shop":["Jacket","Boots","Gloves","Raincoat","Backpack","Cap","Socks"],
	"Ranger Supply":["Medical Kit","Radio Battery","Rescue Rope","Water Filter","Emergency Blanket","Food Pack","Signal Flare"]
}

var _traffic: Array[Dictionary] = []
var _elapsed := 0.0
var _traffic_enabled := true

func _ready() -> void:
	var population := ProceduralPopulationSystem.new()
	population.name = "CityResidents"
	population.configure({"setting":"city","seed":hash("NIGHTRIFT.city.residents")}, Vector3.ZERO)
	add_child(population)
	_build_market()
	_build_traffic()
	_build_transport_hub()

func _process(delta: float) -> void:
	if not _traffic_enabled:
		return
	_elapsed += delta
	for item in _traffic:
		var vehicle: Node3D = item["node"]
		var speed := float(item["speed"])
		vehicle.position.z += speed * delta
		if vehicle.position.z > 52.0:
			vehicle.position.z = -52.0
		elif vehicle.position.z < -52.0:
			vehicle.position.z = 52.0

func set_traffic_enabled(value: bool) -> void:
	_traffic_enabled = value

func get_shop_catalog(shop_name: String) -> Array:
	return (MARKET_STOCK.get(shop_name, []) as Array).duplicate()

func get_shop_names() -> Array:
	return MARKET_STOCK.keys()

func _build_market() -> void:
	var shop_names := MARKET_STOCK.keys()
	var positions := [
		Vector3(-8.5,0.0,-25.0), Vector3(8.5,0.0,-25.0),
		Vector3(-8.5,0.0,25.0), Vector3(8.5,0.0,25.0),
		Vector3(-25.0,0.0,-8.5), Vector3(25.0,0.0,8.5)
	]
	for i in shop_names.size():
		_build_stall(String(shop_names[i]), positions[i], i)

func _build_stall(shop_name: String, at: Vector3, variant: int) -> void:
	var root := Node3D.new()
	root.name = shop_name.replace(" ", "_")
	root.position = at
	add_child(root)
	var base := BoxMesh.new()
	base.size = Vector3(6.0,0.22,4.0)
	_add_mesh(root,base,Color(0.34,0.25,0.16),Vector3(0.0,0.14,0.0))
	var counter := BoxMesh.new()
	counter.size = Vector3(5.4,1.0,0.72)
	_add_mesh(root,counter,Color(0.42,0.27,0.13),Vector3(0.0,0.72,1.15))
	var canopy := BoxMesh.new()
	canopy.size = Vector3(6.2,0.16,4.3)
	var canopy_colours := [Color(0.72,0.18,0.12),Color(0.86,0.48,0.12),Color(0.18,0.42,0.28),Color(0.18,0.34,0.58),Color(0.48,0.24,0.48),Color(0.18,0.48,0.48)]
	_add_mesh(root,canopy,canopy_colours[variant % canopy_colours.size()],Vector3(0.0,3.0,0.0))
	for x in [-2.7,2.7]:
		for z in [-1.8,1.8]:
			var post := CylinderMesh.new()
			post.top_radius = 0.07
			post.bottom_radius = 0.09
			post.height = 3.0
			_add_mesh(root,post,Color(0.22,0.18,0.13),Vector3(x,1.5,z))
	var stock: Array = MARKET_STOCK[shop_name]
	for j in mini(stock.size(), 18):
		var row := int(j / 6)
		var col := j % 6
		var produce := SphereMesh.new()
		produce.radius = 0.22 if shop_name in ["Vegetable Market","Fruit Market"] else 0.16
		produce.height = produce.radius * 1.7
		var palette := [Color(0.82,0.16,0.12),Color(0.92,0.68,0.12),Color(0.24,0.58,0.22),Color(0.82,0.78,0.58),Color(0.62,0.24,0.58),Color(0.18,0.48,0.72)]
		_add_mesh(root,produce,palette[(j + variant) % palette.size()],Vector3(-2.1 + float(col)*0.82,1.34 + float(row)*0.34,0.98))
	var sign := Label3D.new()
	sign.text = shop_name + "\nStock available"
	sign.font_size = 30
	sign.pixel_size = 0.008
	sign.position = Vector3(0.0,3.65,-1.75)
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	root.add_child(sign)

func _build_transport_hub() -> void:
	# A compact airport and a marked racing circuit sit beyond the market blocks.
	var runway := BoxMesh.new()
	runway.size = Vector3(112.0,0.16,15.0)
	_add_mesh(self,runway,Color(0.12,0.13,0.15),Vector3(112.0,0.12,112.0))
	var centre_line := BoxMesh.new()
	centre_line.size = Vector3(100.0,0.04,0.22)
	_add_mesh(self,centre_line,Color(0.92,0.9,0.76),Vector3(112.0,0.22,112.0))
	for end_x in [62.0,162.0]:
		var threshold := BoxMesh.new()
		threshold.size = Vector3(0.32,0.05,10.0)
		_add_mesh(self,threshold,Color(0.96,0.96,0.9),Vector3(end_x,0.23,112.0))
	var terminal := BoxMesh.new()
	terminal.size = Vector3(30.0,8.0,13.0)
	_add_mesh(self,terminal,Color(0.48,0.55,0.6),Vector3(112.0,4.0,130.0))
	var terminal_glass := BoxMesh.new()
	terminal_glass.size = Vector3(25.0,3.2,0.16)
	_add_mesh(self,terminal_glass,Color(0.16,0.34,0.42),Vector3(112.0,4.4,123.35))
	var tower := BoxMesh.new()
	tower.size = Vector3(5.0,17.0,5.0)
	_add_mesh(self,tower,Color(0.58,0.62,0.64),Vector3(132.0,8.5,126.0))
	var tower_top := BoxMesh.new()
	tower_top.size = Vector3(7.0,2.0,7.0)
	_add_mesh(self,tower_top,Color(0.18,0.34,0.42),Vector3(132.0,17.8,126.0))
	var hangar := BoxMesh.new()
	hangar.size = Vector3(20.0,9.0,18.0)
	_add_mesh(self,hangar,Color(0.34,0.39,0.42),Vector3(82.0,4.5,137.0))
	var hangar_door := BoxMesh.new()
	hangar_door.size = Vector3(12.0,6.0,0.18)
	_add_mesh(self,hangar_door,Color(0.12,0.2,0.24),Vector3(82.0,3.0,127.9))
	var airport_sign := Label3D.new()
	airport_sign.text = "RANGER AIRPORT\\nRUNWAY AND FLIGHT SERVICES"
	airport_sign.font_size = 34
	airport_sign.pixel_size = 0.012
	airport_sign.position = Vector3(112.0,10.0,122.0)
	airport_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(airport_sign)
	# Four broad road strips form a simple circuit with a visible start/finish marker.
	var track_colour := Color(0.075,0.085,0.1)
	var track_parts := [
		{"size":Vector3(76.0,0.12,7.0),"pos":Vector3(-112.0,0.08,112.0)},
		{"size":Vector3(76.0,0.12,7.0),"pos":Vector3(-112.0,0.08,158.0)},
		{"size":Vector3(7.0,0.12,52.0),"pos":Vector3(-146.0,0.08,135.0)},
		{"size":Vector3(7.0,0.12,52.0),"pos":Vector3(-78.0,0.08,135.0)}
	]
	for part in track_parts:
		var track := BoxMesh.new()
		track.size = part.size
		_add_mesh(self,track,track_colour,part.pos)
	var start_line := BoxMesh.new()
	start_line.size = Vector3(0.3,0.16,7.0)
	_add_mesh(self,start_line,Color(0.95,0.95,0.9),Vector3(-112.0,0.2,112.0))
	var race_sign := Label3D.new()
	race_sign.text = "RACING CIRCUIT\\nCAR AND BIKE TRACK"
	race_sign.font_size = 30
	race_sign.pixel_size = 0.012
	race_sign.position = Vector3(-112.0,4.0,104.0)
	race_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(race_sign)

func _build_traffic() -> void:
	var fleet := [
		{"name":"City Taxi","colour":Color(0.86,0.68,0.12),"x":-3.0,"z":-44.0,"speed":9.0},
		{"name":"City Bus","colour":Color(0.18,0.42,0.68),"x":3.0,"z":-18.0,"speed":6.0},
		{"name":"Delivery Van","colour":Color(0.72,0.76,0.78),"x":-3.0,"z":10.0,"speed":7.0},
		{"name":"Ranger Jeep","colour":Color(0.18,0.42,0.24),"x":3.0,"z":34.0,"speed":8.0},
		{"name":"Market Truck","colour":Color(0.62,0.32,0.14),"x":-3.0,"z":-30.0,"speed":5.5}
	]
	for data in fleet:
		var root := Node3D.new()
		root.name = String(data.name).replace(" ","_")
		root.position = Vector3(float(data.x),0.0,float(data.z))
		add_child(root)
		var body := BoxMesh.new()
		body.size = Vector3(2.0,1.0,3.6 if data.name != "City Bus" else 6.0)
		_add_mesh(root,body,data.colour,Vector3(0.0,0.95,0.0))
		var cabin := BoxMesh.new()
		cabin.size = Vector3(1.75,0.75,1.65)
		_add_mesh(root,cabin,Color(0.12,0.24,0.3),Vector3(0.0,1.72,-0.25))
		for wx in [-0.92,0.92]:
			for wz in [-1.15,1.15]:
				var wheel := CylinderMesh.new()
				wheel.top_radius = 0.38
				wheel.bottom_radius = 0.38
				wheel.height = 0.22
				var wheel_node := _add_mesh(root,wheel,Color(0.035,0.04,0.045),Vector3(wx,0.42,wz))
				wheel_node.rotation.z = PI * 0.5
		_traffic.append({"node":root,"speed":float(data.speed) * (1.0 if float(data.x) < 0.0 else -1.0)})

func _add_mesh(parent: Node3D, mesh: Mesh, colour: Color, at: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 0.82
	node.material_override = material
	node.position = at
	parent.add_child(node)
	return node
