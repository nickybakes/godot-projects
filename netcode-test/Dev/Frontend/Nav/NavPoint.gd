@tool
extends Node3D
class_name NavPoint

@export var transitions : Array[NavTransition] = [];

@export_tool_button("Clear All Drawn Lines") var clearAllDrawnLines = ClearAllDrawnLines;

var selected : bool = false;

var debugDraw : MeshInstance3D;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if(Engine.is_editor_hint()):
		EditorInterface.get_selection().selection_changed.connect(OnEditorStateChanged);
		return;
		
	visible = false;
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func OnEditorStateChanged():
	var isInSelection = EditorInterface.get_selection().get_selected_nodes().has(self);
	if(isInSelection && !selected):
		selected = true;
		DrawTransitions();
	elif(!isInSelection && selected):
		selected = false;
		EraseTransitions();

func GetCenter() -> Vector3:
	return global_position;

func RedrawTransitions():
	EraseTransitions();
	if(selected):
		DrawTransitions();

func DrawTransitions():
	var points : Array[Vector3] = [];
	for transition in transitions:
		if(transition.to):
			points.push_back(GetCenter());
			points.push_back(get_node(transition.to).GetCenter());
	debugDraw = Draw3D.DrawSeparateLines(points, .9);
	pass
	
func EraseTransitions():
	if(debugDraw):
		debugDraw.queue_free();
	pass

func ClearAllDrawnLines():
	Draw3D.ClearAllLines();
