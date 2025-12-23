# ============================================================
# SavePoint.gd
# マップ上のセーブポイント
# インタラクトでセーブ画面を開く、HP/MP回復オプション
# ============================================================
extends Area2D

# ============================================================
# 設定
# ============================================================
@export var restore_hp_mp: bool = true  # HP/MPを全回復するか
@export var save_point_name: String = "セーブポイント"
@export var glow_color: Color = Color(0.5, 0.8, 1.0, 0.8)

# ============================================================
# 状態
# ============================================================
var player_in_range: bool = false
var is_active: bool = true

# ============================================================
# ノード参照
# ============================================================
@onready var sprite: Sprite2D = $Sprite2D
@onready var glow: PointLight2D = $Glow
@onready var interaction_hint: Label = $InteractionHint
@onready var animation_player: AnimationPlayer = $AnimationPlayer

# ============================================================
# 初期化
# ============================================================
func _ready():
	add_to_group("save_points")
	add_to_group("interactable")
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	if interaction_hint:
		interaction_hint.visible = false
	
	# 光のアニメーション
	_start_glow_animation()

func _start_glow_animation():
	if sprite:
		var tween = create_tween()
		tween.set_loops()
		tween.tween_property(sprite, "modulate:a", 0.6, 1.0)
		tween.tween_property(sprite, "modulate:a", 1.0, 1.0)

# ============================================================
# 更新
# ============================================================
func _process(delta):
	if player_in_range and is_active:
		if Input.is_action_just_pressed("confirm"):
			_activate()

# ============================================================
# プレイヤー検知
# ============================================================
func _on_body_entered(body):
	if body.is_in_group("player") or body.name == "Player":
		player_in_range = true
		if interaction_hint:
			interaction_hint.visible = true

func _on_body_exited(body):
	if body.is_in_group("player") or body.name == "Player":
		player_in_range = false
		if interaction_hint:
			interaction_hint.visible = false

# ============================================================
# インタラクション（Player.gdから呼ばれる）
# ============================================================
func interact(player):
	_activate()

# ============================================================
# セーブポイント起動
# ============================================================
func _activate():
	if not is_active:
		return
	
	is_active = false
	AudioManager.play_confirm()
	
	# HP/MP回復
	if restore_hp_mp:
		_restore_party()
	
	# セーブ画面を開く
	var dialog = [
		{"name": "", "text": save_point_name + "だ。\n記録を残しますか？", "choices": ["はい", "いいえ"]}
	]
	
	DialogManager.show_dialog(dialog)
	await DialogManager.dialog_finished
	
	if DialogManager.get_last_choice() == 0:
		_open_save_screen()
	else:
		is_active = true

# ============================================================
# パーティ回復
# ============================================================
func _restore_party():
	for member in GameManager.party:
		member.current_hp = member.max_hp
		member.current_mp = member.max_mp
		member.status_effects = []
	
	# 回復演出
	AudioManager.play_heal()
	SceneManager.flash_screen(Color(0.5, 0.8, 1.0, 0.5), 0.3)
	
	await get_tree().create_timer(0.5).timeout
	
	DialogManager.show_message("HPとMPが全回復した！")
	await DialogManager.dialog_finished

# ============================================================
# セーブ画面を開く
# ============================================================
func _open_save_screen():
	var save_screen = preload("res://scenes/ui/save_load_screen.tscn").instantiate()
	save_screen.mode = "save"
	save_screen.closed.connect(_on_save_screen_closed)
	get_tree().current_scene.add_child(save_screen)

func _on_save_screen_closed():
	is_active = true
