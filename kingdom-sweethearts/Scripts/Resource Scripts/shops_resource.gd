extends Resource

class_name ShopsResource

enum ItemType {WritingMaterials, 
			   Postcards, 
			   BakedGoods,
			   Flowers,
			   Bouquet}

@export var description: String
@export var price: String
@export var texture: Texture2D
@export var item_type: ItemType
@export var flower_textures: Array[Texture2D] = []
@export var flower_colours: Array[String] = []
@export var colour_index: int
