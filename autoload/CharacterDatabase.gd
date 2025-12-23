# ============================================================
# CharacterDatabase.gd
# プレイヤーキャラクターのデータを管理
# ============================================================
extends Node

# ============================================================
# キャラクターデータ
# ============================================================
var characters: Dictionary = {}

# ============================================================
# 初期化
# ============================================================
func _ready():
	_load_default_characters()

# ============================================================
# デフォルトキャラクターの読み込み
# ============================================================
func _load_default_characters():
	# ========== 主人公（バランス型） ==========
	characters["hero"] = {
		"id": "hero",
		"name": "主人公",
		"description": "運命に導かれし若者。バランスの取れた能力を持つ。",
		
		# 基礎ステータス（Lv1）
		"base_hp": 100,
		"base_mp": 20,
		"base_attack": 12,
		"base_defense": 10,
		"base_magic": 8,
		"base_magic_defense": 8,
		"base_speed": 10,
		"base_luck": 10,
		
		# 成長率
		"hp_growth": 15,
		"mp_growth": 3,
		"attack_growth": 3,
		"defense_growth": 2.5,
		"magic_growth": 2,
		"magic_defense_growth": 2,
		"speed_growth": 1.5,
		"luck_growth": 1,
		
		# 習得スキル {レベル: スキルID}
		"learnable_skills": {
			1: "attack",
			3: "power_strike",
			8: "heal",
			12: "fire",
			18: "double_attack",
			25: "firaga"
		},
		
		# 初期装備
		"initial_weapon": "wooden_sword",
		"initial_armor": "cloth_armor",
		"initial_accessory": ""
	}
	
	# ========== 魔法使い（魔法特化） ==========
	characters["mage"] = {
		"id": "mage",
		"name": "リーナ",
		"description": "若き魔道士。攻撃魔法を得意とする。",
		
		"base_hp": 70,
		"base_mp": 40,
		"base_attack": 6,
		"base_defense": 6,
		"base_magic": 15,
		"base_magic_defense": 12,
		"base_speed": 8,
		"base_luck": 8,
		
		"hp_growth": 10,
		"mp_growth": 6,
		"attack_growth": 1,
		"defense_growth": 1.5,
		"magic_growth": 4,
		"magic_defense_growth": 3,
		"speed_growth": 1.5,
		"luck_growth": 1,
		
		"learnable_skills": {
			1: "attack",
			1: "fire",
			5: "water",
			10: "wind",
			15: "firaga",
			20: "waterga",
			25: "earth"
		},
		
		"initial_weapon": "",
		"initial_armor": "cloth_armor",
		"initial_accessory": ""
	}
	
	# ========== 戦士（物理特化） ==========
	characters["warrior"] = {
		"id": "warrior",
		"name": "ガルド",
		"description": "歴戦の傭兵。圧倒的な攻撃力を誇る。",
		
		"base_hp": 130,
		"base_mp": 10,
		"base_attack": 18,
		"base_defense": 14,
		"base_magic": 3,
		"base_magic_defense": 6,
		"base_speed": 7,
		"base_luck": 6,
		
		"hp_growth": 20,
		"mp_growth": 1,
		"attack_growth": 4,
		"defense_growth": 3,
		"magic_growth": 0.5,
		"magic_defense_growth": 1,
		"speed_growth": 1,
		"luck_growth": 1,
		
		"learnable_skills": {
			1: "attack",
			1: "power_strike",
			8: "double_attack",
			15: "power_strike",  # 強化版として再習得
			22: "double_attack"
		},
		
		"initial_weapon": "iron_sword",
		"initial_armor": "leather_armor",
		"initial_accessory": ""
	}
	
	# ========== 回復役（サポート特化） ==========
	characters["healer"] = {
		"id": "healer",
		"name": "セラ",
		"description": "神殿の巫女。回復と補助魔法のエキスパート。",
		
		"base_hp": 80,
		"base_mp": 35,
		"base_attack": 5,
		"base_defense": 8,
		"base_magic": 12,
		"base_magic_defense": 14,
		"base_speed": 9,
		"base_luck": 12,
		
		"hp_growth": 12,
		"mp_growth": 5,
		"attack_growth": 1,
		"defense_growth": 2,
		"magic_growth": 3,
		"magic_defense_growth": 3.5,
		"speed_growth": 1.5,
		"luck_growth": 2,
		
		"learnable_skills": {
			1: "attack",
			1: "heal",
			6: "protect",
			10: "healga",
			15: "haste",
			18: "revive",
			22: "power_up"
		},
		
		"initial_weapon": "",
		"initial_armor": "cloth_armor",
		"initial_accessory": ""
	}

# ============================================================
# キャラクター取得
# ============================================================
func get_character(char_id: String) -> Dictionary:
	return characters.get(char_id, {})

func has_character(char_id: String) -> bool:
	return char_id in characters

# ============================================================
# ランタイムデータ生成
# ============================================================
func create_character_instance(char_id: String, level: int = 1) -> Dictionary:
	"""戦闘/ゲーム用のキャラクターインスタンスを生成"""
	var base = get_character(char_id)
	if base.is_empty():
		return {}
	
	var stats = calculate_stats(base, level)
	var skills = get_learned_skills(base, level)
	
	return {
		"id": base.id,
		"name": base.name,
		"level": level,
		"exp": calculate_total_exp(level),
		"exp_to_next": calculate_exp_to_next(level),
		
		"current_hp": stats.max_hp,
		"current_mp": stats.max_mp,
		"max_hp": stats.max_hp,
		"max_mp": stats.max_mp,
		
		"attack": stats.attack,
		"defense": stats.defense,
		"magic": stats.magic,
		"magic_defense": stats.magic_defense,
		"speed": stats.speed,
		"luck": stats.luck,
		
		# 基礎値（装備ボーナス計算用）
		"base_attack": stats.attack,
		"base_defense": stats.defense,
		"base_magic": stats.magic,
		"base_magic_defense": stats.magic_defense,
		"base_speed": stats.speed,
		
		"element": "none",
		"element_weakness": "none",
		"element_resist": "none",
		
		"weapon": base.get("initial_weapon", ""),
		"armor": base.get("initial_armor", ""),
		"accessory": base.get("initial_accessory", ""),
		
		"skills": skills,
		"status_effects": [],
		"buffs": {},
		
		"portrait_path": "",
		"map_sprite_path": ""
	}

# ============================================================
# レベルに応じたステータス計算
# ============================================================
func calculate_stats(base: Dictionary, level: int) -> Dictionary:
	return {
		"max_hp": int(base.base_hp + base.hp_growth * (level - 1)),
		"max_mp": int(base.base_mp + base.mp_growth * (level - 1)),
		"attack": int(base.base_attack + base.attack_growth * (level - 1)),
		"defense": int(base.base_defense + base.defense_growth * (level - 1)),
		"magic": int(base.base_magic + base.magic_growth * (level - 1)),
		"magic_defense": int(base.base_magic_defense + base.magic_defense_growth * (level - 1)),
		"speed": int(base.base_speed + base.speed_growth * (level - 1)),
		"luck": int(base.base_luck + base.luck_growth * (level - 1))
	}

# ============================================================
# 習得済みスキル取得
# ============================================================
func get_learned_skills(base: Dictionary, level: int) -> Array:
	var skills: Array = []
	var learnable = base.get("learnable_skills", {})
	
	for learn_level in learnable.keys():
		if learn_level <= level:
			var skill_id = learnable[learn_level]
			if skill_id not in skills:
				skills.append(skill_id)
	
	return skills

# ============================================================
# 経験値計算
# ============================================================
func calculate_total_exp(level: int) -> int:
	"""指定レベルまでの累計経験値"""
	if level <= 1:
		return 0
	return int(pow(level, 3) * 4)

func calculate_exp_to_next(level: int) -> int:
	"""次のレベルに必要な経験値"""
	return calculate_total_exp(level + 1) - calculate_total_exp(level)

# ============================================================
# レベルアップ処理
# ============================================================
func process_level_up(character: Dictionary) -> Dictionary:
	"""レベルアップ処理を行い、結果を返す"""
	var result = {
		"leveled_up": false,
		"new_level": character.level,
		"stat_gains": {},
		"new_skills": []
	}
	
	var char_base = get_character(character.id)
	if char_base.is_empty():
		return result
	
	while character.exp >= character.exp_to_next and character.level < 99:
		character.level += 1
		character.exp -= character.exp_to_next
		character.exp_to_next = calculate_exp_to_next(character.level)
		result.leveled_up = true
		result.new_level = character.level
		
		# ステータス上昇
		var old_stats = {
			"max_hp": character.max_hp,
			"max_mp": character.max_mp,
			"attack": character.base_attack,
			"defense": character.base_defense,
			"magic": character.base_magic,
			"magic_defense": character.base_magic_defense,
			"speed": character.base_speed,
			"luck": character.luck
		}
		
		var new_stats = calculate_stats(char_base, character.level)
		
		# 差分を計算
		for stat in new_stats.keys():
			var gain = new_stats[stat] - old_stats.get(stat, 0)
			if gain > 0:
				result.stat_gains[stat] = result.stat_gains.get(stat, 0) + gain
		
		# ステータス更新
		character.max_hp = new_stats.max_hp
		character.max_mp = new_stats.max_mp
		character.base_attack = new_stats.attack
		character.base_defense = new_stats.defense
		character.base_magic = new_stats.magic
		character.base_magic_defense = new_stats.magic_defense
		character.base_speed = new_stats.speed
		character.luck = new_stats.luck
		
		# 装備ボーナスを再計算
		_recalculate_equipment_bonus(character)
		
		# HP/MP全回復
		character.current_hp = character.max_hp
		character.current_mp = character.max_mp
		
		# 新スキル習得チェック
		var learnable = char_base.get("learnable_skills", {})
		if character.level in learnable:
			var new_skill = learnable[character.level]
			if new_skill not in character.skills:
				character.skills.append(new_skill)
				result.new_skills.append(new_skill)
	
	return result

func _recalculate_equipment_bonus(character: Dictionary):
	"""装備ボーナスを再計算"""
	character.attack = character.base_attack
	character.defense = character.base_defense
	character.magic = character.base_magic
	character.magic_defense = character.base_magic_defense
	character.speed = character.base_speed
	
	# 装備からのボーナスを加算
	for slot in ["weapon", "armor", "accessory"]:
		var item_id = character.get(slot, "")
		if not item_id.is_empty():
			var item_stats = ItemDatabase.get_equipment_stats(item_id)
			for stat in item_stats.keys():
				if character.has(stat):
					character[stat] += item_stats[stat]
