# ============================================================
# ItemData.gd
# アイテムの基本データを定義するリソースクラス
# ============================================================
extends Resource
class_name ItemData

# ============================================================
# アイテムタイプ
# ============================================================
enum ItemType {
	CONSUMABLE,   # 消費アイテム
	KEY_ITEM,     # 大事なもの
	WEAPON,       # 武器
	ARMOR,        # 防具
	ACCESSORY     # アクセサリー
}

# ============================================================
# 効果タイプ
# ============================================================
enum EffectType {
	NONE,
	HEAL_HP,
	HEAL_MP,
	HEAL_HP_PERCENT,
	HEAL_MP_PERCENT,
	REVIVE,
	CURE_STATUS,
	BUFF_ATTACK,
	BUFF_DEFENSE,
	DAMAGE
}

# ============================================================
# 属性（装備用）
# ============================================================
enum Element { NONE, FIRE, WATER, WIND, EARTH }

# ============================================================
# 基本情報
# ============================================================
@export var id: String = ""
@export var name: String = ""
@export_multiline var description: String = ""
@export var icon: Texture2D
@export var item_type: ItemType = ItemType.CONSUMABLE

# ============================================================
# 価格
# ============================================================
@export_group("Price")
@export var buy_price: int = 0
@export var sell_price: int = 0

# ============================================================
# 消費アイテム効果
# ============================================================
@export_group("Consumable Effect")
@export var effect_type: EffectType = EffectType.NONE
@export var effect_value: int = 0
@export var usable_in_battle: bool = true
@export var usable_in_field: bool = true
@export var target_all: bool = false  # 全体対象か

# ============================================================
# 装備ステータス
# ============================================================
@export_group("Equipment Stats")
@export var attack_bonus: int = 0
@export var defense_bonus: int = 0
@export var magic_bonus: int = 0
@export var magic_defense_bonus: int = 0
@export var speed_bonus: int = 0
@export var hp_bonus: int = 0
@export var mp_bonus: int = 0

# ============================================================
# 装備の属性
# ============================================================
@export_group("Equipment Element")
@export var equipment_element: Element = Element.NONE  # 武器の属性
@export var resist_element: Element = Element.NONE     # 耐性を得る属性

# ============================================================
# 装備可能キャラ（空の場合は全員装備可能）
# ============================================================
@export_group("Restrictions")
@export var equippable_characters: Array[String] = []

# ============================================================
# アイテム使用可能か判定
# ============================================================
func can_use_in_battle() -> bool:
	return item_type == ItemType.CONSUMABLE and usable_in_battle

func can_use_in_field() -> bool:
	return item_type == ItemType.CONSUMABLE and usable_in_field

# ============================================================
# 装備可能か判定
# ============================================================
func can_equip(character_id: String) -> bool:
	if item_type != ItemType.WEAPON and item_type != ItemType.ARMOR and item_type != ItemType.ACCESSORY:
		return false
	if equippable_characters.is_empty():
		return true
	return character_id in equippable_characters

# ============================================================
# アイテム効果を適用
# ============================================================
func apply_effect(target: Dictionary) -> Dictionary:
	"""
	消費アイテムの効果を適用し、結果を返す
	target: キャラクターのランタイムデータ
	戻り値: {success: bool, message: String, value: int}
	"""
	var result = {"success": false, "message": "", "value": 0}
	
	match effect_type:
		EffectType.HEAL_HP:
			var heal_amount = effect_value
			var before_hp = target.current_hp
			target.current_hp = min(target.current_hp + heal_amount, target.max_hp)
			var actual_heal = target.current_hp - before_hp
			result.success = true
			result.value = actual_heal
			result.message = target.name + "のHPが" + str(actual_heal) + "回復した！"
		
		EffectType.HEAL_MP:
			var heal_amount = effect_value
			var before_mp = target.current_mp
			target.current_mp = min(target.current_mp + heal_amount, target.max_mp)
			var actual_heal = target.current_mp - before_mp
			result.success = true
			result.value = actual_heal
			result.message = target.name + "のMPが" + str(actual_heal) + "回復した！"
		
		EffectType.HEAL_HP_PERCENT:
			var heal_amount = int(target.max_hp * effect_value / 100.0)
			var before_hp = target.current_hp
			target.current_hp = min(target.current_hp + heal_amount, target.max_hp)
			var actual_heal = target.current_hp - before_hp
			result.success = true
			result.value = actual_heal
			result.message = target.name + "のHPが" + str(actual_heal) + "回復した！"
		
		EffectType.HEAL_MP_PERCENT:
			var heal_amount = int(target.max_mp * effect_value / 100.0)
			var before_mp = target.current_mp
			target.current_mp = min(target.current_mp + heal_amount, target.max_mp)
			var actual_heal = target.current_mp - before_mp
			result.success = true
			result.value = actual_heal
			result.message = target.name + "のMPが" + str(actual_heal) + "回復した！"
		
		EffectType.REVIVE:
			if target.current_hp <= 0:
				var heal_amount = int(target.max_hp * effect_value / 100.0)
				target.current_hp = heal_amount
				result.success = true
				result.value = heal_amount
				result.message = target.name + "は生き返った！"
			else:
				result.message = target.name + "は倒れていない！"
		
		EffectType.CURE_STATUS:
			# TODO: 状態異常回復の実装
			result.success = true
			result.message = target.name + "の状態異常が回復した！"
		
		_:
			result.message = "効果がなかった..."
	
	return result

# ============================================================
# 装備時のステータス変化を取得
# ============================================================
func get_stat_changes() -> Dictionary:
	return {
		"attack": attack_bonus,
		"defense": defense_bonus,
		"magic": magic_bonus,
		"magic_defense": magic_defense_bonus,
		"speed": speed_bonus,
		"max_hp": hp_bonus,
		"max_mp": mp_bonus
	}

# ============================================================
# アイテムタイプの文字列取得
# ============================================================
func get_type_string() -> String:
	match item_type:
		ItemType.CONSUMABLE: return "消費アイテム"
		ItemType.KEY_ITEM: return "大事なもの"
		ItemType.WEAPON: return "武器"
		ItemType.ARMOR: return "防具"
		ItemType.ACCESSORY: return "アクセサリー"
	return ""
