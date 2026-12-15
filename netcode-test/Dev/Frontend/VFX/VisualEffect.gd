@tool
extends Node3D
class_name VisualEffect

@export var codename : String;
@export var lifetime : float = 1.0;

@export var animationPlayers : Array[AnimationPlayer];

@export var meshesToTint : Array[MeshInstance3D];
@export var colors : Array[Color];

@export var randomizeRotation : bool;

@export_tool_button("Play") var play = Play;

var materialsToTint : Array[ShaderMaterial];

var currentTime : float = 0;

func Play(params : Dictionary = {}):
	currentTime = 0;
	visible = true;
	if(randomizeRotation):
		rotation.x = randf_range(0, TAU);
		rotation.y = randf_range(0, TAU);
		rotation.z = randf_range(0, TAU);
		
	if(params.has('colorIndex')):
		var colorIndex = params['colorIndex'];
		for mat in materialsToTint:
			mat.set_shader_parameter('color', colors[colorIndex]);
		
	for animPlayer in animationPlayers:
		animPlayer.stop();
		animPlayer.play("spawn");
	pass;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if(Engine.is_editor_hint()):
		return;
		
	visible = false;
	
	for mesh in meshesToTint:
		var mat = mesh.material_override.duplicate();
		materialsToTint.push_back(mat);
		mesh.material_override = mat;
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if(Engine.is_editor_hint()):
		return;
		
	if(visible):
		currentTime += delta;
		if(currentTime >= lifetime):
			visible = false;
	pass
