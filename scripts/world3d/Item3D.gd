class_name Item3D
extends Node3D
## A carryable thing in the 3D world: shown as a camera-facing icon that bobs gently. Group "items".

## Icons are preloaded: a texture first loaded inside a draw call can render white.
const ICONS := {
	&"coffee": preload("res://assets/items/coffee.png"),
	&"coffee_milk": preload("res://assets/items/coffee_milk.png"),
	&"trash_bag": preload("res://assets/items/trash_bag.png"),
	&"keys": preload("res://assets/items/keys.png"),
	&"laundry": preload("res://assets/items/laundry.png"),
	&"mail": preload("res://assets/items/mail.png"),
	&"leash": preload("res://assets/items/leash.png"),
	&"grocery_bag": preload("res://assets/items/grocery_bag.png"),
	&"sponge": preload("res://assets/items/sponge.png"),
	&"remote": preload("res://assets/items/remote.png"),
	&"dinner_plate": preload("res://assets/items/dinner_plate.png"),
	&"ingredients": preload("res://assets/items/ingredients.png"),
	&"water": preload("res://assets/items/water.png"),
	&"ketchup": preload("res://assets/items/ketchup.png"),
	&"cookie": preload("res://assets/items/cookie.png"),
	&"toy": preload("res://assets/items/toy.png"),
	&"pasta": preload("res://assets/items/pasta.png"),
	&"tomato": preload("res://assets/items/tomato.png"),
	&"carrot": preload("res://assets/items/carrot.png"),
	&"basil": preload("res://assets/items/basil.png"),
	&"cheese": preload("res://assets/items/cheese.png"),
	&"money_bag": preload("res://assets/items/money_bag.png"),
	&"ring": preload("res://assets/items/ring.png"),
	&"coat": preload("res://assets/items/coat.png"),
	&"plane": preload("res://assets/items/plane.png"),
	&"sports_car": preload("res://assets/items/sports_car.png"),
	&"house": preload("res://assets/items/house.png"),
	&"pistol": preload("res://assets/items/pistol.png"),
	&"shotgun": preload("res://assets/items/shotgun.png"),
	&"smg": preload("res://assets/items/smg.png"),
	&"rifle": preload("res://assets/items/rifle.png"),
	&"vest": preload("res://assets/items/vest.png"),
	&"bank": preload("res://assets/items/bank.png"),
	&"gun_shop": preload("res://assets/items/gun_shop.png"),
	&"necklace": preload("res://assets/items/necklace.png"),
	&"hospital": preload("res://assets/items/hospital.png"),
	&"police": preload("res://assets/items/police.png"),
	&"pub": preload("res://assets/items/pub.png"),
	&"restaurant": preload("res://assets/items/restaurant.png"),
	&"clothes": preload("res://assets/items/clothes.png"),
	&"club": preload("res://assets/items/club.png"),
	&"phone": preload("res://assets/items/phone.png"),
	&"taxi": preload("res://assets/items/taxi.png"),
	&"costume": preload("res://assets/items/costume.png"),
	&"mall": preload("res://assets/items/mall.png"),
	&"wrench": preload("res://assets/items/wrench.png"),
	&"casino": preload("res://assets/items/casino.png"),
	&"agency": preload("res://assets/items/agency.png"),
	&"broker": preload("res://assets/items/broker.png"),
	&"intel_memo": preload("res://assets/items/intel_memo.png"),
	&"intel_photos": preload("res://assets/items/intel_photos.png"),
	&"intel_blackfile": preload("res://assets/items/intel_blackfile.png"),
	&"brick_red": preload("res://assets/items/brick_red.png"),
	&"brick_blue": preload("res://assets/items/brick_blue.png"),
	&"brick_yellow": preload("res://assets/items/brick_yellow.png"),
	&"brick_green": preload("res://assets/items/brick_green.png"),
}
const PIXEL_SIZE := 0.0045

var item_id: StringName = &""
## The quest this item belongs to (0 = none). Used to remove it when the quest ends.
var quest_uid: int = 0
## The Player3D carrying it, or null when it lies on the floor.
var holder: Node3D = null

var _sprite: Sprite3D
var _t := 0.0


static func create(id: StringName, uid: int = 0) -> Item3D:
	var item := Item3D.new()
	item.item_id = id
	item.quest_uid = uid
	item.name = "Item_%s" % id
	item.add_to_group("items")
	return item


func _ready() -> void:
	_t = randf() * TAU
	_sprite = Sprite3D.new()
	var tex: Texture2D = ICONS.get(item_id)
	_sprite.texture = tex
	_sprite.pixel_size = PIXEL_SIZE
	_sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_sprite.shaded = false
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	_sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if tex != null:
		_sprite.offset = Vector2(0.0, tex.get_height() * 0.5) # pivot at the bottom of the icon
	add_child(_sprite)
	add_child(ContactShadow.make(Vector2(0.3, 0.2), 0.12, 0.4))


func _process(delta: float) -> void:
	_t += delta * 3.0
	var lift := 0.0 if holder != null else 0.18 + sin(_t) * 0.05
	_sprite.position.y = lift


## Remove the item from the game, freeing the holder's hands if someone carries it.
func destroy() -> void:
	if is_instance_valid(holder) and holder.get("held_item") == self:
		holder.set("held_item", null)
	holder = null
	queue_free()
