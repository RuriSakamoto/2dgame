# ============================================================
# ItemDatabase.gd
# アイテムデータを管理するシングルトン
# ============================================================
extends Node

# ============================================================
# アイテムデータキャッシュ
# ============================================================
var items: Dictionary = {}

# ============================================================
# 初期化
# ============================================================
func _ready():
	_load_default_items()

# ============================================================
# デフォルトアイテムの読み込み
# ============================================================
func _load_default_items():
	# ========== 回復アイテム ==========
	items["potion"] = {
		"id": "potion",
		"name": "ポーション",
		"description": "HPを50回復する",
		"type": "consumable",
		"effect": "heal_hp",
		"effect_value": 50,
		"buy_price": 50,
		"sell_price": 25,
		"usable_field": true,
		"usable_battle": true
	}
	
	items["hi_potion"] = {
		"id": "hi_potion",
		"name": "ハイポーション",
		"description": "HPを150回復する",
		"type": "consumable",
		"effect": "heal_hp",
		"effect_value": 150,
		"buy_price": 150,
		"sell_price": 75,
		"usable_field": true,
		"usable_battle": true
	}
	
	items["mega_potion"] = {
		"id": "mega_potion",
		"name": "メガポーション",
		"description": "HPを全回復する",
		"type": "consumable",
		"effect": "heal_hp_full",
		"effect_value": 100,  # パーセント
		"buy_price": 500,
		"sell_price": 250,
		"usable_field": true,
		"usable_battle": true
	}
	
	items["ether"] = {
		"id": "ether",
		"name": "エーテル",
		"description": "MPを30回復する",
		"type": "consumable",
		"effect": "heal_mp",
		"effect_value": 30,
		"buy_price": 100,
		"sell_price": 50,
		"usable_field": true,
		"usable_battle": true
	}
	
	items["hi_ether"] = {
		"id": "hi_ether",
		"name": "ハイエーテル",
		"description": "MPを80回復する",
		"type": "consumable",
		"effect": "heal_mp",
		"effect_value": 80,
		"buy_price": 300,
		"sell_price": 150,
		"usable_field": true,
		"usable_battle": true
	}
	
	items["elixir"] = {
		"id": "elixir",
		"name": "エリクサー",
		"description": "HP/MPを全回復する",
		"type": "consumable",
		"effect": "heal_full",
		"effect_value": 100,
		"buy_price": 0,  # 非売品
		"sell_price": 500,
		"usable_field": true,
		"usable_battle": true
	}
	
	# ========== 状態回復アイテム ==========
	items["antidote"] = {
		"id": "antidote",
		"name": "毒消し",
		"description": "毒状態を回復する",
		"type": "consumable",
		"effect": "cure_status",
		"effect_value": "poison",
		"buy_price": 30,
		"sell_price": 15,
		"usable_field": true,
		"usable_battle": true
	}
	
	items["eye_drops"] = {
		"id": "eye_drops",
		"name": "目薬",
		"description": "暗闇状態を回復する",
		"type": "consumable",
		"effect": "cure_status",
		"effect_value": "blind",
		"buy_price": 30,
		"sell_price": 15,
		"usable_field": true,
		"usable_battle": true
	}
	
	items["phoenix_down"] = {
		"id": "phoenix_down",
		"name": "フェニックスの尾",
		"description": "戦闘不能から復活させる",
		"type": "consumable",
		"effect": "revive",
		"effect_value": 25,  # 最大HPの25%で復活
		"buy_price": 300,
		"sell_price": 150,
		"usable_field": false,
		"usable_battle": true
	}
	
	# ========== 武器 ==========
	items["wooden_sword"] = {
		"id": "wooden_sword",
		"name": "木の剣",
		"description": "木でできた剣。初心者向け。",
		"type": "weapon",
		"attack": 5,
		"buy_price": 50,
		"sell_price": 25
	}
	
	items["iron_sword"] = {
		"id": "iron_sword",
		"name": "鉄の剣",
		"description": "鉄製の剣。バランスが良い。",
		"type": "weapon",
		"attack": 12,
		"buy_price": 200,
		"sell_price": 100
	}
	
	items["steel_sword"] = {
		"id": "steel_sword",
		"name": "鋼の剣",
		"description": "鋼で鍛えられた剣。",
		"type": "weapon",
		"attack": 22,
		"buy_price": 500,
		"sell_price": 250
	}
	
	items["silver_sword"] = {
		"id": "silver_sword",
		"name": "銀の剣",
		"description": "銀でできた美しい剣。",
		"type": "weapon",
		"attack": 35,
		"buy_price": 1200,
		"sell_price": 600
	}
	
	items["flame_sword"] = {
		"id": "flame_sword",
		"name": "炎の剣",
		"description": "炎の力が宿る剣。",
		"type": "weapon",
		"attack": 30,
		"element": "fire",
		"buy_price": 1500,
		"sell_price": 750
	}
	
	# ========== 防具 ==========
	items["cloth_armor"] = {
		"id": "cloth_armor",
		"name": "布の服",
		"description": "ただの服。",
		"type": "armor",
		"defense": 2,
		"buy_price": 30,
		"sell_price": 15
	}
	
	items["leather_armor"] = {
		"id": "leather_armor",
		"name": "革の鎧",
		"description": "革でできた軽い鎧。",
		"type": "armor",
		"defense": 8,
		"buy_price": 150,
		"sell_price": 75
	}
	
	items["iron_armor"] = {
		"id": "iron_armor",
		"name": "鉄の鎧",
		"description": "鉄製の鎧。重いが丈夫。",
		"type": "armor",
		"defense": 18,
		"buy_price": 400,
		"sell_price": 200
	}
	
	items["steel_armor"] = {
		"id": "steel_armor",
		"name": "鋼の鎧",
		"description": "鋼製の頑丈な鎧。",
		"type": "armor",
		"defense": 30,
		"buy_price": 1000,
		"sell_price": 500
	}
	
	# ========== アクセサリー ==========
	items["power_ring"] = {
		"id": "power_ring",
		"name": "力の指輪",
		"description": "攻撃力が少し上がる。",
		"type": "accessory",
		"attack": 5,
		"buy_price": 300,
		"sell_price": 150
	}
	
	items["guard_ring"] = {
		"id": "guard_ring",
		"name": "守りの指輪",
		"description": "防御力が少し上がる。",
		"type": "accessory",
		"defense": 5,
		"buy_price": 300,
		"sell_price": 150
	}
	
	items["speed_boots"] = {
		"id": "speed_boots",
		"name": "韋駄天のブーツ",
		"description": "素早さが上がる。",
		"type": "accessory",
		"speed": 10,
		"buy_price": 500,
		"sell_price": 250
	}
	
	items["hp_pendant"] = {
		"id": "hp_pendant",
		"name": "HPのペンダント",
		"description": "最大HPが上がる。",
		"type": "accessory",
		"max_hp": 50,
		"buy_price": 800,
		"sell_price": 400
	}
	
	# ========== 大事なもの ==========
	items["village_key"] = {
		"id": "village_key",
		"name": "村のカギ",
		"description": "始まりの村の倉庫のカギ。",
		"type": "key_item",
		"buy_price": 0,
		"sell_price": 0
	}
	
	items["old_map"] = {
		"id": "old_map",
		"name": "古い地図",
		"description": "古城への道が記された地図。",
		"type": "key_item",
		"buy_price": 0,
		"sell_price": 0
	}

# ============================================================
# アイテム取得
# ============================================================
func get_item(item_id: String) -> Dictionary:
	return items.get(item_id, {})

func has_item(item_id: String) -> bool:
	return item_id in items

func get_item_name(item_id: String) -> String:
	var item = get_item(item_id)
	return item.get("name", item_id)

func get_item_description(item_id: String) -> String:
	var item = get_item(item_id)
	return item.get("description", "")

func get_item_type(item_id: String) -> String:
	var item = get_item(item_id)
	return item.get("type", "")

func get_buy_price(item_id: String) -> int:
	var item = get_item(item_id)
	return item.get("buy_price", 0)

func get_sell_price(item_id: String) -> int:
	var item = get_item(item_id)
	return item.get("sell_price", 0)

# ============================================================
# アイテム効果適用
# ============================================================
func use_item(item_id: String, target: Dictionary) -> Dictionary:
	"""
	アイテムを使用して効果を適用
	戻り値: {success: bool, message: String, value: int}
	"""
	var item = get_item(item_id)
	var result = {"success": false, "message": "", "value": 0}
	
	if item.is_empty():
		result.message = "アイテムが見つからない"
		return result
	
	if item.type != "consumable":
		result.message = "使用できないアイテム"
		return result
	
	var effect = item.get("effect", "")
	var value = item.get("effect_value", 0)
	
	match effect:
		"heal_hp":
			var before = target.current_hp
			target.current_hp = min(target.current_hp + value, target.max_hp)
			var healed = target.current_hp - before
			result.success = true
			result.value = healed
			result.message = target.name + "のHPが" + str(healed) + "回復した！"
		
		"heal_hp_full":
			var before = target.current_hp
			target.current_hp = target.max_hp
			var healed = target.current_hp - before
			result.success = true
			result.value = healed
			result.message = target.name + "のHPが全回復した！"
		
		"heal_mp":
			var before = target.current_mp
			target.current_mp = min(target.current_mp + value, target.max_mp)
			var restored = target.current_mp - before
			result.success = true
			result.value = restored
			result.message = target.name + "のMPが" + str(restored) + "回復した！"
		
		"heal_full":
			target.current_hp = target.max_hp
			target.current_mp = target.max_mp
			result.success = true
			result.message = target.name + "のHP/MPが全回復した！"
		
		"cure_status":
			var status = str(value)
			if status in target.get("status_effects", []):
				target.status_effects.erase(status)
				result.success = true
				result.message = target.name + "の" + status + "が回復した！"
			else:
				result.message = "効果がなかった..."
		
		"revive":
			if target.current_hp <= 0:
				var revive_hp = int(target.max_hp * value / 100.0)
				target.current_hp = revive_hp
				result.success = true
				result.value = revive_hp
				result.message = target.name + "は復活した！"
			else:
				result.message = target.name + "は倒れていない！"
	
	return result

# ============================================================
# 装備ステータス取得
# ============================================================
func get_equipment_stats(item_id: String) -> Dictionary:
	var item = get_item(item_id)
	var stats = {}
	
	if item.has("attack"):
		stats["attack"] = item.attack
	if item.has("defense"):
		stats["defense"] = item.defense
	if item.has("magic"):
		stats["magic"] = item.magic
	if item.has("magic_defense"):
		stats["magic_defense"] = item.magic_defense
	if item.has("speed"):
		stats["speed"] = item.speed
	if item.has("max_hp"):
		stats["max_hp"] = item.max_hp
	if item.has("max_mp"):
		stats["max_mp"] = item.max_mp
	
	return stats
