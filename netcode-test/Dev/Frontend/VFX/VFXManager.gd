extends Node
class_name VFXManager

static var Manager : VFXManager;

var cachedEffects : Dictionary[String, Array];

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Manager = self;
	cachedEffects = {};
	CacheChildrenEffects();
	pass # Replace with function body.

func CacheChildrenEffects():
	var children = get_children();
	
	for child in children:
		if(child is VFXCacheData):
			var vfxCacheData = child as VFXCacheData;
			CacheVFXFromCacheData(vfxCacheData);
		elif(child is VisualEffect):
			CacheEffect(child as VisualEffect, 1, true);
	pass;
	
func CacheVFXFromCacheData(vfxCacheData : VFXCacheData):
	var newVFX = vfxCacheData.vfx.instantiate();
	CacheEffect(newVFX, vfxCacheData.cacheAmount);
	newVFX.queue_free();

func CacheEffect(vfx : VisualEffect, amount : int = 1, addPrefabToCacheList : bool = false):
	if(!cachedEffects.has(vfx.codename)):
		cachedEffects.set(vfx.codename, []);
	
	if(addPrefabToCacheList && !cachedEffects[vfx.codename].has(vfx)):
		cachedEffects[vfx.codename].push_back(vfx);
		vfx.reparent(self);
	
	var numToSpawn = amount;
	if(addPrefabToCacheList):
		numToSpawn -= 1;
		
	for i in numToSpawn:
		CacheIndividualEffect(vfx, cachedEffects[vfx.codename]);
	
	pass;

func CacheIndividualEffect(vfx : VisualEffect, list : Array) -> VisualEffect:
	var newVfx = vfx.duplicate() as VisualEffect;
	list.push_back(newVfx);
	add_child(newVfx);
	return newVfx;
	
func Play(vfxName : String, transform : Transform3D, params : Dictionary = {}):
	if(!cachedEffects.has(vfxName)):
		print_rich("[color=tomato]VFX Error: Unknown/uncached VFX of name \'", vfxName, "\'. Please cache this VFX before playing![/color]");
		return;
		
	var list = cachedEffects[vfxName];
	
	if(list.size() == 0):
		print_rich("[color=tomato]VFX Error: VFX named \'", vfxName, "\' is known but cache list contains no cached VFX.[/color]");
		return;
	
	var vfx = GetCachedEffect(list);
	vfx.transform = transform;
	vfx.Play(params);
	pass;
	
	
func GetCachedEffect(list : Array) -> VisualEffect:
	var lastVFX : VisualEffect = null;
	
	for item in list:
		var vfx = item as VisualEffect;
		lastVFX = vfx;
		if(!vfx.visible):
			return vfx;
	
	print_rich("[color=gold]VFX Warning: needed to cache more VFX of \'", lastVFX.codename, "\'. Please cache more at load![/color]");
	return CacheIndividualEffect(lastVFX, list);

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
