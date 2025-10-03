extends Node3D

var noise := FastNoiseLite.new()
var image : Image

func _ready():
	# noise configrationn for smoother terrain
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 4
	noise.frequency = 0.02   

	# Generate grayscale noise image
	image = noise.get_seamless_image(128, 128)

	# Build a 64x64 terrain grid
	create_landscape(64, 64, 1.0)

# Create a texture from the noise image
	var texture = ImageTexture.create_from_image(image)

	# Get the 2D sprite and assign the texture
	var noise_sprite = get_node("UI/NoisePreview")
	noise_sprite.texture = texture
	noise_sprite.position = Vector2(80, 80)   
	noise_sprite.scale = Vector2(0.5, 0.5) 

func get_height(x: int, z: int) -> float:
	var color = image.get_pixel(x, z)
	return color.r * 12.0  


func make_quad(x: int, z: int, size: float) -> MeshInstance3D:
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Heights
	var h00 = get_height(x, z)
	var h10 = get_height(x + 1, z)
	var h11 = get_height(x + 1, z + 1)
	var h01 = get_height(x, z + 1)

	# Vertices (XZ plane is ground, Y is height)
	var v0 = Vector3(x * size, h00, z * size)
	var v1 = Vector3((x + 1) * size, h10, z * size)
	var v2 = Vector3((x + 1) * size, h11, (z + 1) * size)
	var v3 = Vector3(x * size, h01, (z + 1) * size)

	# Add vertices with UVs
	st.set_uv(Vector2(0, 0)); st.add_vertex(v0)
	st.set_uv(Vector2(1, 0)); st.add_vertex(v1)
	st.set_uv(Vector2(1, 1)); st.add_vertex(v2)
	st.set_uv(Vector2(0, 1)); st.add_vertex(v3)

	# Two triangles (counter-clockwise winding so normals face UP)
	st.add_index(0); st.add_index(1); st.add_index(2)
	st.add_index(0); st.add_index(2); st.add_index(3)

	st.generate_normals()
	var mesh = st.commit()

	var quad_instance = MeshInstance3D.new()
	quad_instance.mesh = mesh

	# Simple grey material
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.6, 0.6, 0.6)
	mat.roughness = 1.0
	quad_instance.material_override = mat

	return quad_instance



func create_landscape(cols: int, rows: int, size: float):
	for x in range(cols):
		for z in range(rows):
			var quad = make_quad(x, z, size)
			add_child(quad)
