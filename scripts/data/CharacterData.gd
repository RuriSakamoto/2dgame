# ============================================================
# CharacterData.gd
# キャラクターの基本データを定義するリソースクラス
# ============================================================
extends Resource
class_name CharacterData

# ============================================================
# 属性タイプ
# ============================================================
enum Element { NONE, FIRE, WATER, WIND, EARTH }

# ============================================================
# 基本情報
# ============================================================
@export var id: String = ""
@export var name: String = ""
@export var description: String = ""

# ============================================================
# グラフィック
# ============================================================
@export var portrait: Texture2D      # 立ち絵/顔グラフィック
@export var battle_sprite: Texture2D  # 戦闘用スプライト（ドラクエ式なら不要）
@export var map_sprite: Texture2D     # マップ用スプライト

# ============================================================
# 基礎ステータス（Lv1時の値）
# ============================================================
@export_group("Base Stats")
@export var base_hp: int = 100
@export var base_mp: int = 20
@export var base_attack: int = 10
@export var base_defense: int = 10
@export var base_magic: int = 10
@export var base_magic_defense: int = 10
@export var base_speed: int = 10
@export var base_luck: int = 10

# ============================================================
# 成長率（レベルアップ時の上昇量）
# ============================================================
@export_group("Growth Rates")
@export var hp_growth: float = 15.0      # Lv上昇時のHP上昇量
@export var mp_growth: float = 3.0
@export var attack_growth: float = 2.0
@export var defense_growth: float = 2.0
@export var magic_growth: float = 2.0
@export var magic_defense_growth: float = 2.0
@export var speed_growth: float = 1.5
@export var luck_growth: float = 1.0

# ============================================================
# 属性
# ============================================================
@export_group("Element")
@export var element: Element = Element.NONE
@export var element_weakness: Element = Element.NONE  # 弱点属性
@export var element_resist: Element = Element.NONE    # 耐性属性

# ============================================================
# スキル（習得レベルとスキルIDのペア）
# ============================================================
@export_group("Skills")
@export var learnable_skills: Dictionary = {}  # {level: skill_id}

# ============================================================
# 初期装備
# ============================================================
@export_group("Initial Equipment")
@export var initial_weapon: String = ""
@export var initial_armor: String = ""
@export var initial_accessory: String = ""

# ============================================================
# ランタイムデータ生成（実際のゲーム内データ）
# ============================================================
func create_runtime_data(level: int = 1) -> Dictionary:
	var stats = calculate_stats(level)
	return {
		"id": id,
		"name": name,
		"level": level,
		"exp": _calculate_total_exp(level),
		"exp_to_next": _calculate_exp_to_next(level),
		
		# 現在値
		"current_hp": stats.max_hp,
		"current_mp": stats.max_mp,
		
		# 最大値
		"max_hp": stats.max_hp,
		"max_mp": stats.max_mp,
		
		# ステータス
		"attack": stats.attack,
		"defense": stats.defense,
		"magic": stats.magic,
		"magic_defense": stats.magic_defense,
		"speed": stats.speed,
		"luck": stats.luck,
		
		# 属性
		"element": element,
		"element_weakness": element_weakness,
		"element_resist": element_resist,
		
		# 装備
		"weapon": initial_weapon,
		"armor": initial_armor,
		"accessory": initial_accessory,
		
		# 習得済みスキル
		"skills": _get_learned_skills(level),
		
		# 状態異常
		"status_effects": [],
		
		# グラフィック参照
		"portrait_path": portrait.resource_path if portrait else "",
		"map_sprite_path": map_sprite.resource_path if map_sprite else ""
	}

# ============================================================
# レベルに応じたステータス計算
# ============================================================
func calculate_stats(level: int) -> Dictionary:
	return {
		"max_hp": int(base_hp + hp_growth * (level - 1)),
		"max_mp": int(base_mp + mp_growth * (level - 1)),
		"attack": int(base_attack + attack_growth * (level - 1)),
		"defense": int(base_defense + defense_growth * (level - 1)),
		"magic": int(base_magic + magic_growth * (level - 1)),
		"magic_defense": int(base_magic_defense + magic_defense_growth * (level - 1)),
		"speed": int(base_speed + speed_growth * (level - 1)),
		"luck": int(base_luck + luck_growth * (level - 1))
	}

# ============================================================
# 指定レベルまでに習得しているスキル
# ============================================================
func _get_learned_skills(level: int) -> Array:
	var skills: Array = []
	for learn_level in learnable_skills.keys():
		if learn_level <= level:
			skills.append(learnable_skills[learn_level])
	return skills

# ============================================================
# 経験値計算（累計）
# ============================================================
func _calculate_total_exp(level: int) -> int:
	# 経験値曲線: level^3 * 4
	if level <= 1:
		return 0
	return int(pow(level, 3) * 4)

# ============================================================
# 次のレベルに必要な経験値
# ============================================================
func _calculate_exp_to_next(level: int) -> int:
	return _calculate_total_exp(level + 1) - _calculate_total_exp(level)
