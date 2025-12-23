# ============================================================
# SkillDatabase.gd
# スキルデータを管理するシングルトン
# ============================================================
extends Node

# ============================================================
# スキルデータキャッシュ
# ============================================================
var skills: Dictionary = {}

# ============================================================
# 初期化
# ============================================================
func _ready():
	_load_default_skills()

# ============================================================
# デフォルトスキルの読み込み
# ============================================================
func _load_default_skills():
	# ========== 物理スキル ==========
	skills["attack"] = {
		"id": "attack",
		"name": "こうげき",
		"description": "通常攻撃",
		"type": "physical",
		"target": "single_enemy",
		"mp_cost": 0,
		"element": "none",
		"power": 100,
		"attack_multiplier": 1.0,
		"magic_multiplier": 0.0
	}
	
	skills["power_strike"] = {
		"id": "power_strike",
		"name": "パワーストライク",
		"description": "力を込めた強力な一撃",
		"type": "physical",
		"target": "single_enemy",
		"mp_cost": 5,
		"element": "none",
		"power": 150,
		"attack_multiplier": 1.5,
		"magic_multiplier": 0.0
	}
	
	skills["double_attack"] = {
		"id": "double_attack",
		"name": "二連撃",
		"description": "素早く2回攻撃する",
		"type": "physical",
		"target": "single_enemy",
		"mp_cost": 8,
		"element": "none",
		"power": 70,
		"attack_multiplier": 1.0,
		"magic_multiplier": 0.0,
		"hits": 2
	}
	
	# ========== 火属性魔法 ==========
	skills["fire"] = {
		"id": "fire",
		"name": "ファイア",
		"description": "炎で敵を攻撃する",
		"type": "magical",
		"target": "single_enemy",
		"mp_cost": 4,
		"element": "fire",
		"power": 80,
		"attack_multiplier": 0.0,
		"magic_multiplier": 1.2
	}
	
	skills["firaga"] = {
		"id": "firaga",
		"name": "ファイガ",
		"description": "強力な炎で敵全体を攻撃",
		"type": "magical",
		"target": "all_enemies",
		"mp_cost": 12,
		"element": "fire",
		"power": 120,
		"attack_multiplier": 0.0,
		"magic_multiplier": 1.5
	}
	
	# ========== 水属性魔法 ==========
	skills["water"] = {
		"id": "water",
		"name": "ウォータ",
		"description": "水流で敵を攻撃する",
		"type": "magical",
		"target": "single_enemy",
		"mp_cost": 4,
		"element": "water",
		"power": 80,
		"attack_multiplier": 0.0,
		"magic_multiplier": 1.2
	}
	
	skills["waterga"] = {
		"id": "waterga",
		"name": "ウォタガ",
		"description": "大波で敵全体を攻撃",
		"type": "magical",
		"target": "all_enemies",
		"mp_cost": 12,
		"element": "water",
		"power": 120,
		"attack_multiplier": 0.0,
		"magic_multiplier": 1.5
	}
	
	# ========== 風属性魔法 ==========
	skills["wind"] = {
		"id": "wind",
		"name": "エアロ",
		"description": "風の刃で敵を攻撃",
		"type": "magical",
		"target": "single_enemy",
		"mp_cost": 4,
		"element": "wind",
		"power": 80,
		"attack_multiplier": 0.0,
		"magic_multiplier": 1.2
	}
	
	# ========== 土属性魔法 ==========
	skills["earth"] = {
		"id": "earth",
		"name": "クエイク",
		"description": "大地の力で敵全体を攻撃",
		"type": "magical",
		"target": "all_enemies",
		"mp_cost": 10,
		"element": "earth",
		"power": 100,
		"attack_multiplier": 0.0,
		"magic_multiplier": 1.3
	}
	
	# ========== 回復魔法 ==========
	skills["heal"] = {
		"id": "heal",
		"name": "ヒール",
		"description": "味方一人のHPを回復",
		"type": "heal",
		"target": "single_ally",
		"mp_cost": 4,
		"element": "none",
		"power": 80,
		"attack_multiplier": 0.0,
		"magic_multiplier": 1.0
	}
	
	skills["healga"] = {
		"id": "healga",
		"name": "ヒールガ",
		"description": "味方全員のHPを回復",
		"type": "heal",
		"target": "all_allies",
		"mp_cost": 12,
		"element": "none",
		"power": 100,
		"attack_multiplier": 0.0,
		"magic_multiplier": 1.2
	}
	
	skills["revive"] = {
		"id": "revive",
		"name": "レイズ",
		"description": "戦闘不能の味方を復活",
		"type": "revive",
		"target": "single_ally",
		"mp_cost": 15,
		"element": "none",
		"power": 50,  # 最大HPの50%で復活
		"attack_multiplier": 0.0,
		"magic_multiplier": 0.0
	}
	
	# ========== 補助魔法 ==========
	skills["protect"] = {
		"id": "protect",
		"name": "プロテス",
		"description": "味方の防御力を上げる",
		"type": "buff",
		"target": "single_ally",
		"mp_cost": 6,
		"element": "none",
		"stat_changes": {"defense": 10},
		"duration": 5
	}
	
	skills["haste"] = {
		"id": "haste",
		"name": "ヘイスト",
		"description": "味方の素早さを上げる",
		"type": "buff",
		"target": "single_ally",
		"mp_cost": 8,
		"element": "none",
		"stat_changes": {"speed": 15},
		"duration": 5
	}
	
	skills["power_up"] = {
		"id": "power_up",
		"name": "パワーアップ",
		"description": "味方の攻撃力を上げる",
		"type": "buff",
		"target": "single_ally",
		"mp_cost": 6,
		"element": "none",
		"stat_changes": {"attack": 10},
		"duration": 5
	}
	
	# ========== 状態異常 ==========
	skills["poison"] = {
		"id": "poison",
		"name": "ポイズン",
		"description": "敵を毒状態にする",
		"type": "status",
		"target": "single_enemy",
		"mp_cost": 5,
		"element": "none",
		"status_effect": "poison",
		"success_rate": 0.7
	}
	
	skills["sleep"] = {
		"id": "sleep",
		"name": "スリプル",
		"description": "敵を眠らせる",
		"type": "status",
		"target": "single_enemy",
		"mp_cost": 6,
		"element": "none",
		"status_effect": "sleep",
		"success_rate": 0.6
	}

# ============================================================
# スキル取得
# ============================================================
func get_skill(skill_id: String) -> Dictionary:
	return skills.get(skill_id, {})

func has_skill(skill_id: String) -> bool:
	return skill_id in skills

# ============================================================
# スキルの使用可能判定
# ============================================================
func can_use_skill(skill_id: String, user: Dictionary) -> bool:
	var skill = get_skill(skill_id)
	if skill.is_empty():
		return false
	return user.current_mp >= skill.get("mp_cost", 0)

# ============================================================
# スキルのダメージ/回復量計算
# ============================================================
func calculate_skill_effect(skill_id: String, user: Dictionary, target: Dictionary) -> int:
	var skill = get_skill(skill_id)
	if skill.is_empty():
		return 0
	
	var power = skill.get("power", 0)
	var attack_mult = skill.get("attack_multiplier", 0.0)
	var magic_mult = skill.get("magic_multiplier", 0.0)
	
	var base_value = power
	base_value += int(user.attack * attack_mult)
	base_value += int(user.magic * magic_mult)
	
	# ダメージ系スキルの場合は防御を考慮
	if skill.type in ["physical", "magical"]:
		var defense = target.defense if skill.type == "physical" else target.magic_defense
		base_value -= int(defense * 0.5)
		base_value = max(base_value, 1)
		
		# 属性相性
		var element_mod = _calculate_element_modifier(skill.get("element", "none"), target)
		base_value = int(base_value * element_mod)
	
	# ランダム幅
	var variance = randf_range(0.9, 1.1)
	return int(base_value * variance)

# ============================================================
# 属性相性計算
# ============================================================
func _calculate_element_modifier(element: String, target: Dictionary) -> float:
	if element == "none":
		return 1.0
	
	var weakness = target.get("element_weakness", "none")
	var resist = target.get("element_resist", "none")
	var absorb = target.get("element_absorb", "none")
	
	if element == absorb:
		return -1.0  # 吸収
	elif element == weakness:
		return 2.0   # 弱点
	elif element == resist:
		return 0.5   # 耐性
	
	return 1.0

# ============================================================
# スキルタイプ取得
# ============================================================
func get_skill_type(skill_id: String) -> String:
	var skill = get_skill(skill_id)
	return skill.get("type", "")

func get_skill_target(skill_id: String) -> String:
	var skill = get_skill(skill_id)
	return skill.get("target", "single_enemy")

func get_skill_mp_cost(skill_id: String) -> int:
	var skill = get_skill(skill_id)
	return skill.get("mp_cost", 0)
