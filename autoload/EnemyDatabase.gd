# ============================================================
# EnemyDatabase.gd
# 敵データを管理するシングルトン
# ============================================================
extends Node

# ============================================================
# 敵データキャッシュ
# ============================================================
var enemies: Dictionary = {}

# ============================================================
# 初期化
# ============================================================
func _ready():
	_load_default_enemies()

# ============================================================
# デフォルト敵データの読み込み
# ============================================================
func _load_default_enemies():
	# ========== 序盤の敵 ==========
	enemies["slime"] = {
		"id": "slime",
		"name": "スライム",
		"description": "どこにでもいる弱い魔物。",
		"max_hp": 25,
		"max_mp": 0,
		"attack": 8,
		"defense": 3,
		"magic": 2,
		"magic_defense": 2,
		"speed": 4,
		"luck": 2,
		"exp_reward": 8,
		"gold_reward": 5,
		"element": "none",
		"weakness": "fire",
		"skills": [],
		"drop_items": [
			{"item_id": "potion", "rate": 0.15}
		],
		"ai_type": "random"
	}
	
	enemies["goblin"] = {
		"id": "goblin",
		"name": "ゴブリン",
		"description": "小柄だが凶暴な魔物。",
		"max_hp": 40,
		"max_mp": 0,
		"attack": 12,
		"defense": 5,
		"magic": 3,
		"magic_defense": 4,
		"speed": 8,
		"luck": 5,
		"exp_reward": 15,
		"gold_reward": 12,
		"element": "none",
		"weakness": "none",
		"skills": [],
		"drop_items": [
			{"item_id": "potion", "rate": 0.2},
			{"item_id": "antidote", "rate": 0.1}
		],
		"ai_type": "aggressive"
	}
	
	enemies["bat"] = {
		"id": "bat",
		"name": "コウモリ",
		"description": "暗闇に潜む小さな魔物。",
		"max_hp": 20,
		"max_mp": 5,
		"attack": 7,
		"defense": 2,
		"magic": 5,
		"magic_defense": 6,
		"speed": 15,
		"luck": 8,
		"exp_reward": 10,
		"gold_reward": 8,
		"element": "wind",
		"weakness": "earth",
		"skills": [],
		"drop_items": [],
		"ai_type": "random"
	}
	
	# ========== 中盤の敵 ==========
	enemies["wolf"] = {
		"id": "wolf",
		"name": "ダークウルフ",
		"description": "凶暴化した狼。群れで襲ってくる。",
		"max_hp": 65,
		"max_mp": 0,
		"attack": 22,
		"defense": 12,
		"magic": 5,
		"magic_defense": 8,
		"speed": 18,
		"luck": 10,
		"exp_reward": 35,
		"gold_reward": 25,
		"element": "none",
		"weakness": "fire",
		"skills": [],
		"drop_items": [
			{"item_id": "hi_potion", "rate": 0.1}
		],
		"ai_type": "aggressive"
	}
	
	enemies["skeleton"] = {
		"id": "skeleton",
		"name": "スケルトン",
		"description": "蘇りし骸骨の戦士。",
		"max_hp": 55,
		"max_mp": 0,
		"attack": 20,
		"defense": 15,
		"magic": 3,
		"magic_defense": 5,
		"speed": 8,
		"luck": 3,
		"exp_reward": 30,
		"gold_reward": 20,
		"element": "none",
		"weakness": "fire",
		"resist": "earth",
		"skills": [],
		"drop_items": [
			{"item_id": "iron_sword", "rate": 0.05}
		],
		"ai_type": "random"
	}
	
	enemies["fire_spirit"] = {
		"id": "fire_spirit",
		"name": "ファイアスピリット",
		"description": "炎の精霊。触れると火傷する。",
		"max_hp": 45,
		"max_mp": 30,
		"attack": 10,
		"defense": 8,
		"magic": 25,
		"magic_defense": 20,
		"speed": 12,
		"luck": 8,
		"exp_reward": 40,
		"gold_reward": 30,
		"element": "fire",
		"weakness": "water",
		"absorb": "fire",
		"skills": ["fire"],
		"drop_items": [
			{"item_id": "ether", "rate": 0.15}
		],
		"ai_type": "magical"
	}
	
	enemies["orc"] = {
		"id": "orc",
		"name": "オーク",
		"description": "巨体の獣人。力が強い。",
		"max_hp": 90,
		"max_mp": 0,
		"attack": 28,
		"defense": 18,
		"magic": 5,
		"magic_defense": 10,
		"speed": 6,
		"luck": 5,
		"exp_reward": 50,
		"gold_reward": 40,
		"element": "none",
		"weakness": "none",
		"skills": ["power_strike"],
		"drop_items": [
			{"item_id": "iron_armor", "rate": 0.05}
		],
		"ai_type": "aggressive"
	}
	
	# ========== 終盤の敵 ==========
	enemies["dark_knight"] = {
		"id": "dark_knight",
		"name": "ダークナイト",
		"description": "闇に堕ちた騎士。強力な剣技を使う。",
		"max_hp": 150,
		"max_mp": 20,
		"attack": 40,
		"defense": 30,
		"magic": 15,
		"magic_defense": 25,
		"speed": 15,
		"luck": 10,
		"exp_reward": 100,
		"gold_reward": 80,
		"element": "none",
		"weakness": "none",
		"skills": ["power_strike", "double_attack"],
		"drop_items": [
			{"item_id": "steel_sword", "rate": 0.1},
			{"item_id": "steel_armor", "rate": 0.05}
		],
		"ai_type": "aggressive"
	}
	
	enemies["dragon"] = {
		"id": "dragon",
		"name": "ドラゴン",
		"description": "古の竜。強大な力を持つ。",
		"max_hp": 300,
		"max_mp": 50,
		"attack": 50,
		"defense": 40,
		"magic": 35,
		"magic_defense": 35,
		"speed": 12,
		"luck": 15,
		"exp_reward": 200,
		"gold_reward": 150,
		"element": "fire",
		"weakness": "water",
		"skills": ["fire", "firaga"],
		"drop_items": [
			{"item_id": "elixir", "rate": 0.1}
		],
		"ai_type": "boss"
	}
	
	# ========== ボス ==========
	enemies["boss_bandit_leader"] = {
		"id": "boss_bandit_leader",
		"name": "盗賊の首領",
		"description": "森を根城にする盗賊団のボス。",
		"max_hp": 200,
		"max_mp": 10,
		"attack": 25,
		"defense": 15,
		"magic": 8,
		"magic_defense": 10,
		"speed": 14,
		"luck": 12,
		"exp_reward": 100,
		"gold_reward": 200,
		"element": "none",
		"weakness": "none",
		"skills": ["power_strike", "double_attack"],
		"drop_items": [
			{"item_id": "steel_sword", "rate": 0.5}
		],
		"ai_type": "boss",
		"is_boss": true,
		"boss_phases": [
			{"hp_threshold": 1.0, "pattern": ["attack", "attack", "power_strike"]},
			{"hp_threshold": 0.5, "pattern": ["power_strike", "double_attack", "attack"]}
		]
	}
	
	enemies["boss_demon_lord"] = {
		"id": "boss_demon_lord",
		"name": "魔王",
		"description": "世界を闇に染めんとする存在。",
		"max_hp": 800,
		"max_mp": 100,
		"attack": 55,
		"defense": 40,
		"magic": 50,
		"magic_defense": 45,
		"speed": 18,
		"luck": 20,
		"exp_reward": 500,
		"gold_reward": 1000,
		"element": "none",
		"weakness": "none",
		"skills": ["firaga", "waterga", "earth", "power_strike"],
		"drop_items": [],
		"ai_type": "boss",
		"is_boss": true,
		"boss_phases": [
			{"hp_threshold": 1.0, "pattern": ["attack", "firaga", "attack", "waterga"]},
			{"hp_threshold": 0.6, "pattern": ["firaga", "earth", "power_strike", "waterga"]},
			{"hp_threshold": 0.3, "pattern": ["firaga", "firaga", "power_strike", "earth", "waterga"]}
		]
	}

# ============================================================
# 敵取得
# ============================================================
func get_enemy(enemy_id: String) -> Dictionary:
	return enemies.get(enemy_id, {})

func has_enemy(enemy_id: String) -> bool:
	return enemy_id in enemies

# ============================================================
# 敵のランタイムデータ生成
# ============================================================
func create_enemy_instance(enemy_id: String) -> Dictionary:
	"""戦闘用の敵インスタンスを生成"""
	var base = get_enemy(enemy_id)
	if base.is_empty():
		return {}
	
	return {
		"id": base.id,
		"name": base.name,
		"is_boss": base.get("is_boss", false),
		
		"current_hp": base.max_hp,
		"current_mp": base.max_mp,
		"max_hp": base.max_hp,
		"max_mp": base.max_mp,
		
		"attack": base.attack,
		"defense": base.defense,
		"magic": base.magic,
		"magic_defense": base.magic_defense,
		"speed": base.speed,
		"luck": base.luck,
		
		"element": base.get("element", "none"),
		"element_weakness": base.get("weakness", "none"),
		"element_resist": base.get("resist", "none"),
		"element_absorb": base.get("absorb", "none"),
		
		"exp_reward": base.exp_reward,
		"gold_reward": base.gold_reward,
		"drop_items": base.get("drop_items", []),
		
		"skills": base.get("skills", []).duplicate(),
		"ai_type": base.get("ai_type", "random"),
		"boss_phases": base.get("boss_phases", []).duplicate(true),
		"current_phase": 0,
		"action_count": 0,
		
		"status_effects": [],
		"buffs": {}
	}

# ============================================================
# エリア別の敵グループ取得
# ============================================================
func get_area_enemies(area_id: String) -> Array:
	"""エリアに出現する敵のリストを取得"""
	var area_enemies = {
		"forest": ["slime", "goblin", "bat"],
		"cave": ["bat", "skeleton", "wolf"],
		"mountain": ["wolf", "orc", "fire_spirit"],
		"castle": ["skeleton", "dark_knight", "dragon"]
	}
	
	return area_enemies.get(area_id, ["slime"])

# ============================================================
# ランダムエンカウント生成
# ============================================================
func generate_random_encounter(area_id: String, difficulty: int = 1) -> Array:
	"""エリアとレベルに応じたランダムエンカウントを生成"""
	var possible_enemies = get_area_enemies(area_id)
	var encounter: Array = []
	
	# 敵の数（1〜3体）
	var enemy_count = randi_range(1, min(3, difficulty))
	
	for i in range(enemy_count):
		var enemy_id = possible_enemies[randi() % possible_enemies.size()]
		encounter.append(create_enemy_instance(enemy_id))
	
	return encounter

# ============================================================
# ドロップアイテム抽選
# ============================================================
func roll_drops(enemy_instance: Dictionary) -> Array:
	"""敵からのドロップアイテムを抽選"""
	var drops: Array = []
	
	for drop in enemy_instance.get("drop_items", []):
		if randf() < drop.get("rate", 0):
			drops.append(drop.item_id)
	
	return drops
