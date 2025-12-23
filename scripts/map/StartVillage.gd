# ============================================================
# StartVillage.gd
# 最初の村マップ
# ============================================================
extends Node2D

@onready var player: CharacterBody2D = $Player

func _ready():
	GameManager.set_state(GameManager.GameState.FIELD)
	GameManager.current_map = scene_file_path
	
	# プレイヤー位置を復元
	if GameManager.player_position != Vector2.ZERO:
		player.global_position = GameManager.player_position
	
	# BGM再生
	# AudioManager.play_bgm("res://assets/audio/bgm/village.ogg")
	
	# フェードイン
	SceneManager.instant_fade_in()

func _process(delta):
	# デバッグ用：Bキーで戦闘テスト
	if Input.is_action_just_pressed("ui_end"):  # End key
		_start_test_battle()

func _start_test_battle():
	SceneManager.change_scene("res://scenes/battle/battle.tscn")
