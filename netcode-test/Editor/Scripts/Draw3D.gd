@tool
extends Node

func GetNewMesh(color = Color.FLORAL_WHITE) -> MeshInstance3D:
	var meshInstance : MeshInstance3D = MeshInstance3D.new();
	var actualMesh : ImmediateMesh = ImmediateMesh.new();
	var material : ORMMaterial3D = ORMMaterial3D.new();
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED;
	material.albedo_color = color;
	
	meshInstance.mesh = actualMesh;
	meshInstance.material_override = material;
	
	meshInstance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;
	
	get_tree().root.add_child(meshInstance);
	
	return meshInstance;
	pass;

func DrawLine(a : Vector3, b : Vector3, color = Color.FLORAL_WHITE) -> MeshInstance3D:
	var meshInstance = GetNewMesh(color);
	var actualMesh : ImmediateMesh = meshInstance.mesh;
	
	actualMesh.surface_begin(Mesh.PRIMITIVE_LINES);
	actualMesh.surface_add_vertex(a);
	actualMesh.surface_add_vertex(b);
	actualMesh.surface_end();
	
	return meshInstance;
	
func DrawSeparateLines(points : Array[Vector3], nLength := 1.0, color := Color.FLORAL_WHITE) -> MeshInstance3D:
	var meshInstance = GetNewMesh(color);
	var actualMesh : ImmediateMesh = meshInstance.mesh;
	
	var index = 0;
	while index < (points.size() - 1):
		var a = points[index];
		var b = points[index + 1];
		actualMesh.surface_begin(Mesh.PRIMITIVE_LINES);
		actualMesh.surface_add_vertex(a);
		actualMesh.surface_add_vertex(a.lerp(b, nLength));
		actualMesh.surface_end();
		index += 2;
		


	return meshInstance;

func ClearAllLines():
	var children = get_tree().root.get_children();
	for child : Node in children:
		if(child.owner == null):
			if(child.name.begins_with("@MeshInstance")):
				print(child.name);
				child.queue_free();
	pass;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
