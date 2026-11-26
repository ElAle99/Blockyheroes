extends RefCounted

const HERO_NAMES = ["niko", "luma", "bloop", "trix"]
const ANIMATIONS = ["idle", "walk", "run", "jump", "double_jump", "fall", "damage", "celebrate", "die"]
static var cache: Dictionary = {}
static var frame_cache: Dictionary = {}

static func texture(path: String) -> Texture2D:
	if not cache.has(path): cache[path] = load("res://assets/" + path + ".png")
	return cache[path]

static func frames(hero_id: int) -> SpriteFrames:
	if frame_cache.has(hero_id): return frame_cache[hero_id]
	var result := SpriteFrames.new()
	result.remove_animation("default")
	for row in ANIMATIONS.size():
		var animation: String = ANIMATIONS[row]
		result.add_animation(animation)
		result.set_animation_speed(animation, 10 if animation in ["run", "walk"] else 7)
		result.set_animation_loop(animation, animation != "die")
		for col in 6:
			var frame := AtlasTexture.new()
			frame.atlas = texture("characters/" + HERO_NAMES[hero_id])
			frame.region = Rect2(col * 192, row * 192, 192, 192)
			result.add_frame(animation, frame)
	frame_cache[hero_id] = result
	return result

static func portrait(hero_id: int, size := 1.0) -> AnimatedSprite2D:
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = frames(hero_id)
	sprite.scale = Vector2.ONE * size
	sprite.play("idle")
	return sprite

static func prop(index: int) -> AtlasTexture:
	var result := AtlasTexture.new()
	result.atlas = texture("world/props")
	result.region = Rect2(index*128, 0, 128, 128)
	return result
