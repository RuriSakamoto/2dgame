# ============================================================
# Ending.gd
# エンディング画面の制御
# ============================================================
extends Control

# ============================================================
# エンディング内容
# ============================================================
var ending_texts: Dictionary = {
	0: {  # TRUE_END
		"title": "真実の終焉",
		"lines": [
			"全ての謎を解き明かし、",
			"真実に辿り着いた勇者。",
			"",
			"世界は完全な平和を取り戻し、",
			"人々は再び笑顔を取り戻した。",
			"",
			"そして勇者は...",
			"新たな冒険へと旅立つのであった。"
		],
		"color": Color(1, 0.9, 0.5)
	},
	1: {  # GOOD_END
		"title": "希望の光",
		"lines": [
			"魔王を倒し、",
			"世界に平和が訪れた。",
			"",
			"しかし、まだ解けていない謎がある...",
			"",
			"それでも、人々の笑顔が",
			"勇者の心を温かく包んだ。"
		],
		"color": Color(0.5, 0.8, 1)
	},
	2: {  # NORMAL_END
		"title": "新たな旅立ち",
		"lines": [
			"戦いは終わった。",
			"",
			"だが、これは終わりではない。",
			"新たな冒険の始まりなのだ。",
			"",
			"勇者の旅は続く..."
		],
		"color": Color(0.8, 0.8, 0.8)
	},
	3: {  # BAD_END
		"title": "闇の勝利",
		"lines": [
			"勇者は闇に敗れた。",
			"",
			"世界は永遠の暗闇に包まれ、",
			"希望の光は失われた。",
			"",
			"...Game Over..."
		],
		"color": Color(0.8, 0.3, 0.3)
	},
	4: {  # SECRET_END
		"title": "???",
		"lines": [
			"誰も知らない結末。",
			"",
			"勇者は全ての秘密を集め、",
			"隠された真実を見つけた。",
			"",
			"それは、世界の始まりの物語...",
			"",
			"続きは、あなた自身の目で確かめてほしい。"
		],
		"color": Color(0.8, 0.5, 1)
	}
}

var current_ending: int = 2
var current_line: int = 0
var is_animating: bool = false
var can_skip: bool = false

# ============================================================
# ノード参照
# ============================================================
@onready var background: ColorRect = $Background
@onready var title_label: Label = $TitleLabel
@onready var text_container: VBoxContainer = $TextContainer
@onready var continue_hint: Label = $ContinueHint
@onready var credits_container: VBoxContainer = $CreditsContainer

# ============================================================
# 初期化
# ============================================================
func _ready():
	# エンディングタイプを取得
	current_ending = GameManager.get_flag("current_ending")
	if current_ending == null or current_ending == false:
		current_ending = 2  # デフォルトはノーマルエンド
	
	_setup_ending()
	_start_ending_sequence()

func _setup_ending():
	var ending_data = ending_texts.get(current_ending, ending_texts[2])
	
	# タイトル設定
	title_label.text = ending_data.title
	title_label.add_theme_color_override("font_color", ending_data.color)
	title_label.modulate.a = 0
	
	# テキストコンテナクリア
	for child in text_container.get_children():
		child.queue_free()
	
	# テキストを準備
	for line in ending_data.lines:
		var label = Label.new()
		label.text = line
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 18)
		label.add_theme_color_override("font_color", Color.WHITE)
		label.modulate.a = 0
		text_container.add_child(label)
	
	continue_hint.modulate.a = 0
	credits_container.modulate.a = 0

# ============================================================
# エンディングシーケンス
# ============================================================
func _start_ending_sequence():
	is_animating = true
	
	# BGM停止
	AudioManager.stop_bgm()
	
	await get_tree().create_timer(1.0).timeout
	
	# タイトルフェードイン
	var tween = create_tween()
	tween.tween_property(title_label, "modulate:a", 1.0, 1.0)
	await tween.finished
	
	await get_tree().create_timer(1.5).timeout
	
	# テキストを1行ずつ表示
	for i in range(text_container.get_child_count()):
		var label = text_container.get_child(i)
		tween = create_tween()
		tween.tween_property(label, "modulate:a", 1.0, 0.5)
		await tween.finished
		await get_tree().create_timer(0.3).timeout
	
	await get_tree().create_timer(2.0).timeout
	
	# クレジット表示
	_show_credits()

func _show_credits():
	# クレジットのフェードイン
	var tween = create_tween()
	tween.tween_property(credits_container, "modulate:a", 1.0, 1.0)
	await tween.finished
	
	await get_tree().create_timer(3.0).timeout
	
	# 続けるヒント表示
	tween = create_tween()
	tween.set_loops()
	tween.tween_property(continue_hint, "modulate:a", 1.0, 0.5)
	tween.tween_property(continue_hint, "modulate:a", 0.3, 0.5)
	
	is_animating = false
	can_skip = true

# ============================================================
# 入力処理
# ============================================================
func _process(delta):
	if Input.is_action_just_pressed("confirm"):
		if can_skip:
			_go_to_title()
		elif is_animating:
			# スキップ（高速化）は実装しない方が演出として良い

func _go_to_title():
	AudioManager.play_confirm()
	
	# プレイデータをリセット
	GameManager.new_game()
	
	# タイトルへ
	SceneManager.return_to_title()
