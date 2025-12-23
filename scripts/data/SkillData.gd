# ============================================================
# SkillData.gd
# スキル/魔法の基本データを定義するリソースクラス
# ============================================================
extends Resource
class_name SkillData

# ============================================================
# スキルタイプ
# ============================================================
enum SkillType {
	PHYSICAL,    # 物理攻撃
	MAGICAL,     # 魔法攻撃
	HEAL,        # 回復
	BUFF,        # 強化
	DEBUFF,      # 弱体化
	STATUS       # 状態異常付与
}

# ============================================================
# ターゲットタイプ
# ============================================================
enum TargetType {
	SINGLE_ENEMY,   # 敵単体
	ALL_ENEMIES,    # 敵全体
	SINGLE_ALLY,    # 味方単体
	ALL_ALLIES,     # 味方全体
	SELF            # 自分自身
}

# ============================================================
# 属性
# ============================================================
enum Element { NONE, FIRE, WATER, WIND, EARTH }

# ============================================================
# 基本情報
# ============================================================
@export var id: String = ""
@export var name: String = ""
@export_multiline var description: String = ""
@export var icon: Texture2D

# ============================================================
# スキル設定
# ============================================================
@export_group("Skill Settings")
@export var skill_type: SkillType = SkillType.PHYSICAL
@export var target_type: TargetType = TargetType.SINGLE_ENEMY
@export var mp_cost: int = 0
@export var element: Element = Element.NONE

# ============================================================
# ダメージ/回復計算
# ============================================================
@export_group("Power")
@export var base_power: int = 50           # 基礎威力
@export var attack_multiplier: float = 1.0  # 攻撃力倍率
@export var magic_multiplier: float = 0.0   # 魔力倍率
@export var fixed_damage: int = 0           # 固定ダメージ（追加）

# ============================================================
# バフ/デバフ設定
# ============================================================
@export_group("Buff/Debuff")
@export var stat_changes: Dictionary = {}  # {"attack": 20, "defense": -10}
@export var buff_duration: int = 3         # 効果ターン数

# ============================================================
# 状態異常
# ============================================================
@export_group("Status Effect")
@export var status_effect: String = ""     # 付与する状態異常ID
@export var status_chance: float = 1.0     # 付与確率（0.0〜1.0）

# ============================================================
# 演出
# ============================================================
@export_group("Animation")
@export var animation_name: String = ""    # アニメーション名
@export var sound_effect: AudioStream      # 効果音

# ============================================================
# ダメージ計算
# ============================================================
func calculate_damage(user: Dictionary, target: Dictionary) -> int:
	var damage = base_power
	
	# 攻撃力/魔力によるダメージ計算
	damage += int(user.attack * attack_multiplier)
	damage += int(user.magic * magic_multiplier)
	damage += fixed_damage
	
	# 防御力による軽減
	var defense_stat = 0
	if skill_type == SkillType.PHYSICAL:
		defense_stat = target.defense
	elif skill_type == SkillType.MAGICAL:
		defense_stat = target.magic_defense
	
	damage -= int(defense_stat * 0.5)
	
	# 属性相性
	var element_mod = _calculate_element_modifier(target)
	damage = int(damage * element_mod)
	
	# 最低ダメージ保証
	damage = max(damage, 1)
	
	# ランダム幅（±10%）
	var variance = randf_range(0.9, 1.1)
	damage = int(damage * variance)
	
	return damage

# ============================================================
# 回復量計算
# ============================================================
func calculate_heal(user: Dictionary, target: Dictionary) -> int:
	var heal = base_power
	
	# 魔力による回復量増加
	heal += int(user.magic * magic_multiplier)
	heal += fixed_damage
	
	# ランダム幅（±5%）
	var variance = randf_range(0.95, 1.05)
	heal = int(heal * variance)
	
	return heal

# ============================================================
# 属性相性計算
# ============================================================
func _calculate_element_modifier(target: Dictionary) -> float:
	if element == Element.NONE:
		return 1.0
	
	# 吸収
	if target.has("element_absorb") and element == target.element_absorb:
		return -1.0
	
	# 弱点
	if target.has("element_weakness") and element == target.element_weakness:
		return 2.0
	
	# 耐性
	if target.has("element_resist") and element == target.element_resist:
		return 0.5
	
	return 1.0

# ============================================================
# スキル使用可能判定
# ============================================================
func can_use(user: Dictionary) -> bool:
	return user.current_mp >= mp_cost

# ============================================================
# MP消費
# ============================================================
func consume_mp(user: Dictionary) -> void:
	user.current_mp -= mp_cost

# ============================================================
# スキル効果適用
# ============================================================
func apply(user: Dictionary, target: Dictionary) -> Dictionary:
	"""
	スキル効果を適用
	戻り値: {success: bool, damage: int, heal: int, message: String, critical: bool}
	"""
	var result = {
		"success": true,
		"damage": 0,
		"heal": 0,
		"message": "",
		"critical": false,
		"element_effective": false,
		"absorbed": false
	}
	
	match skill_type:
		SkillType.PHYSICAL, SkillType.MAGICAL:
			var damage = calculate_damage(user, target)
			
			# クリティカル判定（10%）
			if randf() < 0.1 + (user.luck * 0.002):
				damage = int(damage * 1.5)
				result.critical = true
			
			# 属性効果判定
			var element_mod = _calculate_element_modifier(target)
			if element_mod > 1.0:
				result.element_effective = true
			elif element_mod < 0:
				result.absorbed = true
				target.current_hp = min(target.current_hp - damage, target.max_hp)
				result.heal = -damage
				result.message = target.name + "はダメージを吸収した！"
				return result
			
			result.damage = damage
			target.current_hp = max(target.current_hp - damage, 0)
			result.message = target.name + "に" + str(damage) + "のダメージ！"
		
		SkillType.HEAL:
			var heal = calculate_heal(user, target)
			result.heal = heal
			target.current_hp = min(target.current_hp + heal, target.max_hp)
			result.message = target.name + "のHPが" + str(heal) + "回復した！"
		
		SkillType.BUFF, SkillType.DEBUFF:
			# バフ/デバフの適用
			for stat in stat_changes.keys():
				if target.has(stat):
					target[stat] += stat_changes[stat]
			result.message = name + "の効果が発動！"
		
		SkillType.STATUS:
			# 状態異常付与
			if randf() < status_chance:
				if not status_effect in target.status_effects:
					target.status_effects.append(status_effect)
				result.message = target.name + "は" + status_effect + "状態になった！"
			else:
				result.message = "しかし効かなかった..."
	
	return result

# ============================================================
# スキルタイプの文字列取得
# ============================================================
func get_type_string() -> String:
	match skill_type:
		SkillType.PHYSICAL: return "物理"
		SkillType.MAGICAL: return "魔法"
		SkillType.HEAL: return "回復"
		SkillType.BUFF: return "強化"
		SkillType.DEBUFF: return "弱体"
		SkillType.STATUS: return "状態"
	return ""

# ============================================================
# ターゲットタイプの文字列取得
# ============================================================
func get_target_string() -> String:
	match target_type:
		TargetType.SINGLE_ENEMY: return "敵単体"
		TargetType.ALL_ENEMIES: return "敵全体"
		TargetType.SINGLE_ALLY: return "味方単体"
		TargetType.ALL_ALLIES: return "味方全体"
		TargetType.SELF: return "自分"
	return ""
