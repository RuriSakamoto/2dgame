# ============================================================
# EffectManager.gd
# 戦闘・フィールド用のエフェクト演出
# ============================================================
extends CanvasLayer

# ============================================================
# エフェクトプリセット
# ============================================================
const EFFECT_PRESETS = {
	"damage": {
		"type": "flash",
		"color": Color(1, 0, 0, 0.5),
		"duration": 0.2
	},
	"heal": {
		"type": "particles",
		"color": Color(0.3, 1, 0.3),
		"duration": 0.8
	},
	"fire": {
		"type": "flash",
		"color": Color(1, 0.5, 0),
		"duration": 0.3
	},
	"water": {
		"type": "flash",
		"color": Color(0.3, 0.5, 1),
		"duration": 0.3
	},
	"wind": {
		"type": "flash",
		"color": Color(0.7, 1, 0.7),
		"duration": 0.3
	},
	"earth": {
		"type": "flash",
		"color": Color(0.6, 0.4, 0.2),
		"duration": 0.3
	},
	"critical": {
		"type": "multi_flash",
		"color": Color(1, 1, 0),
		"duration": 0.4
	},
	"miss": {
		"type": "text",
		"text": "MISS",
		"color": Color(0.7, 0.7, 0.7),
		"duration": 0.8
	}
}

# ============================================================
# ノード
# ============================================================
var _effect_container: Control
var _damage_numbers: Array = []

# ============================================================
# 初期化
# ============================================================
func _ready():
	layer = 60
	_setup_container()

func _setup_container():
	_effect_container = Control.new()
	_effect_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	_effect_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_effect_container)

# ============================================================
# ダメージ数値表示
# ============================================================
func show_damage_number(value: int, position: Vector2, is_critical: bool = false, is_heal: bool = false):
	"""ダメージ/回復数値を表示"""
	var label = Label.new()
	label.text = str(value)
	label.position = position - Vector2(20, 20)
	label.z_index = 100
	
	# スタイル設定
	if is_heal:
		label.add_theme_color_override("font_color", Color(0.3, 1, 0.3))
		label.add_theme_font_size_override("font_size", 20)
	elif is_critical:
		label.add_theme_color_override("font_color", Color(1, 0.8, 0))
		label.add_theme_font_size_override("font_size", 28)
		label.text = str(value) + "!"
	else:
		label.add_theme_color_override("font_color", Color(1, 1, 1))
		label.add_theme_font_size_override("font_size", 20)
	
	# 影
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	
	_effect_container.add_child(label)
	
	# アニメーション
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", position.y - 60, 0.8).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, 0.8).set_delay(0.3)
	
	tween.set_parallel(false)
	tween.tween_callback(label.queue_free)

# ============================================================
# MISS表示
# ============================================================
func show_miss(position: Vector2):
	"""MISS表示"""
	var label = Label.new()
	label.text = "MISS"
	label.position = position - Vector2(25, 10)
	label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	
	_effect_container.add_child(label)
	
	var tween = create_tween()
	tween.tween_property(label, "modulate:a", 0.0, 0.6)
	tween.tween_callback(label.queue_free)

# ============================================================
# ターゲットフラッシュ
# ============================================================
func flash_target(target_node: Node2D, color: Color = Color.WHITE, duration: float = 0.2):
	"""ターゲットを点滅させる"""
	if not target_node:
		return
	
	var original_modulate = target_node.modulate
	var tween = create_tween()
	
	tween.tween_property(target_node, "modulate", color, duration * 0.3)
	tween.tween_property(target_node, "modulate", original_modulate, duration * 0.7)

# ============================================================
# 画面エフェクト
# ============================================================
func play_screen_effect(effect_name: String):
	"""プリセットエフェクトを再生"""
	if not EFFECT_PRESETS.has(effect_name):
		return
	
	var preset = EFFECT_PRESETS[effect_name]
	
	match preset.type:
		"flash":
			_screen_flash(preset.color, preset.duration)
		"multi_flash":
			_multi_flash(preset.color, preset.duration)

func _screen_flash(color: Color, duration: float):
	"""画面フラッシュ"""
	var flash = ColorRect.new()
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.color = color
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_effect_container.add_child(flash)
	
	var tween = create_tween()
	tween.tween_property(flash, "modulate:a", 0.0, duration)
	tween.tween_callback(flash.queue_free)

func _multi_flash(color: Color, duration: float):
	"""複数回フラッシュ"""
	var flash = ColorRect.new()
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.color = color
	flash.modulate.a = 0
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_effect_container.add_child(flash)
	
	var tween = create_tween()
	var flash_time = duration / 4
	
	tween.tween_property(flash, "modulate:a", 1.0, flash_time)
	tween.tween_property(flash, "modulate:a", 0.0, flash_time)
	tween.tween_property(flash, "modulate:a", 1.0, flash_time)
	tween.tween_property(flash, "modulate:a", 0.0, flash_time)
	tween.tween_callback(flash.queue_free)

# ============================================================
# 属性エフェクト
# ============================================================
func play_element_effect(element: String, position: Vector2 = Vector2(320, 240)):
	"""属性エフェクトを再生"""
	match element:
		"fire":
			_screen_flash(Color(1, 0.3, 0, 0.4), 0.3)
		"water":
			_screen_flash(Color(0.2, 0.4, 1, 0.4), 0.3)
		"wind":
			_screen_flash(Color(0.5, 1, 0.5, 0.3), 0.3)
		"earth":
			_screen_flash(Color(0.5, 0.3, 0.1, 0.4), 0.3)
			SceneManager.shake_screen(0.2, 4.0)

# ============================================================
# 状態異常エフェクト
# ============================================================
func show_status_effect(status: String, position: Vector2):
	"""状態異常アイコン/テキスト表示"""
	var label = Label.new()
	label.position = position - Vector2(30, 0)
	label.add_theme_font_size_override("font_size", 14)
	
	match status:
		"poison":
			label.text = "毒"
			label.add_theme_color_override("font_color", Color(0.6, 0, 0.8))
		"sleep":
			label.text = "眠り"
			label.add_theme_color_override("font_color", Color(0.4, 0.4, 0.8))
		"blind":
			label.text = "暗闇"
			label.add_theme_color_override("font_color", Color(0.3, 0.3, 0.3))
		_:
			label.text = status
			label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	
	_effect_container.add_child(label)
	
	var tween = create_tween()
	tween.tween_property(label, "position:y", position.y - 30, 0.8)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.8)
	tween.tween_callback(label.queue_free)

# ============================================================
# 回復エフェクト
# ============================================================
func play_heal_effect(position: Vector2):
	"""回復エフェクト"""
	_screen_flash(Color(0.3, 1, 0.3, 0.3), 0.4)
	
	# 上昇する光の粒子風
	for i in range(5):
		var particle = ColorRect.new()
		particle.size = Vector2(8, 8)
		particle.color = Color(0.5, 1, 0.5, 0.8)
		particle.position = position + Vector2(randf_range(-30, 30), randf_range(-10, 10))
		_effect_container.add_child(particle)
		
		var tween = create_tween()
		tween.set_parallel(true)
		tween.tween_property(particle, "position:y", particle.position.y - 80, 0.8)
		tween.tween_property(particle, "modulate:a", 0.0, 0.8)
		tween.set_parallel(false)
		tween.tween_callback(particle.queue_free)
		
		await get_tree().create_timer(0.1).timeout

# ============================================================
# 勝利エフェクト
# ============================================================
func play_victory_effect():
	"""戦闘勝利時のエフェクト"""
	_screen_flash(Color(1, 1, 0.5, 0.4), 0.5)

# ============================================================
# 敗北エフェクト
# ============================================================
func play_defeat_effect():
	"""戦闘敗北時のエフェクト"""
	var overlay = ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.2, 0, 0, 0)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_effect_container.add_child(overlay)
	
	var tween = create_tween()
	tween.tween_property(overlay, "color:a", 0.7, 1.5)
