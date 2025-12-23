# ============================================================
# AudioManager.gd
# BGMとSE（効果音）を管理するシングルトン
# ============================================================
extends Node

# ============================================================
# 設定
# ============================================================
const BGM_FADE_DURATION = 1.0  # BGMフェード時間
const MAX_SE_PLAYERS = 8       # 同時再生可能なSE数

# ============================================================
# 音量（0.0 〜 1.0）
# ============================================================
var bgm_volume: float = 0.8:
	set(value):
		bgm_volume = clamp(value, 0.0, 1.0)
		_update_bgm_volume()

var se_volume: float = 0.8:
	set(value):
		se_volume = clamp(value, 0.0, 1.0)
		_update_se_volume()

# ============================================================
# ノード参照
# ============================================================
var _bgm_player: AudioStreamPlayer
var _se_players: Array[AudioStreamPlayer] = []
var _current_bgm_path: String = ""

# ============================================================
# 初期化
# ============================================================
func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_audio_players()
	_load_volume_settings()

func _setup_audio_players():
	# BGMプレイヤー
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = "BGM"
	add_child(_bgm_player)
	
	# SEプレイヤー（複数）
	for i in MAX_SE_PLAYERS:
		var se_player = AudioStreamPlayer.new()
		se_player.bus = "SE"
		add_child(se_player)
		_se_players.append(se_player)

# ============================================================
# BGM再生
# ============================================================
func play_bgm(path: String, fade_in: bool = true) -> void:
	if path == _current_bgm_path and _bgm_player.playing:
		return  # 同じBGMが再生中なら何もしない
	
	if _bgm_player.playing and fade_in:
		# 現在のBGMをフェードアウトしてから新しいBGMを再生
		await _fade_out_bgm()
	
	var stream = load(path)
	if stream == null:
		push_error("Failed to load BGM: " + path)
		return
	
	_current_bgm_path = path
	_bgm_player.stream = stream
	_bgm_player.volume_db = _volume_to_db(bgm_volume) if not fade_in else -80.0
	_bgm_player.play()
	
	if fade_in:
		await _fade_in_bgm()

# ============================================================
# BGM停止
# ============================================================
func stop_bgm(fade_out: bool = true) -> void:
	if not _bgm_player.playing:
		return
	
	if fade_out:
		await _fade_out_bgm()
	
	_bgm_player.stop()
	_current_bgm_path = ""

# ============================================================
# BGM一時停止/再開
# ============================================================
func pause_bgm() -> void:
	_bgm_player.stream_paused = true

func resume_bgm() -> void:
	_bgm_player.stream_paused = false

# ============================================================
# BGMフェードイン
# ============================================================
func _fade_in_bgm() -> void:
	var tween = create_tween()
	tween.tween_property(_bgm_player, "volume_db", _volume_to_db(bgm_volume), BGM_FADE_DURATION)
	await tween.finished

# ============================================================
# BGMフェードアウト
# ============================================================
func _fade_out_bgm() -> void:
	var tween = create_tween()
	tween.tween_property(_bgm_player, "volume_db", -80.0, BGM_FADE_DURATION)
	await tween.finished

# ============================================================
# SE再生
# ============================================================
func play_se(path: String, pitch: float = 1.0) -> void:
	var stream = load(path)
	if stream == null:
		push_error("Failed to load SE: " + path)
		return
	
	# 空いているプレイヤーを探す
	var player = _get_available_se_player()
	if player == null:
		return  # 全てのプレイヤーが使用中
	
	player.stream = stream
	player.volume_db = _volume_to_db(se_volume)
	player.pitch_scale = pitch
	player.play()

# ============================================================
# よく使うSE（ショートカット）
# ============================================================
func play_confirm() -> void:
	play_se("res://assets/audio/se/confirm.wav")

func play_cancel() -> void:
	play_se("res://assets/audio/se/cancel.wav")

func play_cursor() -> void:
	play_se("res://assets/audio/se/cursor.wav")

func play_buzzer() -> void:
	play_se("res://assets/audio/se/buzzer.wav")

func play_damage() -> void:
	play_se("res://assets/audio/se/damage.wav")

func play_heal() -> void:
	play_se("res://assets/audio/se/heal.wav")

# ============================================================
# 空いているSEプレイヤーを取得
# ============================================================
func _get_available_se_player() -> AudioStreamPlayer:
	for player in _se_players:
		if not player.playing:
			return player
	# 全て使用中の場合、最初のプレイヤーを強制使用
	return _se_players[0]

# ============================================================
# 全SE停止
# ============================================================
func stop_all_se() -> void:
	for player in _se_players:
		player.stop()

# ============================================================
# 音量をデシベルに変換
# ============================================================
func _volume_to_db(volume: float) -> float:
	if volume <= 0:
		return -80.0
	return linear_to_db(volume)

# ============================================================
# BGM音量更新
# ============================================================
func _update_bgm_volume() -> void:
	if _bgm_player:
		_bgm_player.volume_db = _volume_to_db(bgm_volume)

# ============================================================
# SE音量更新
# ============================================================
func _update_se_volume() -> void:
	# SEは再生時に設定されるので、現在再生中のものは変更しない
	pass

# ============================================================
# 音量設定の保存
# ============================================================
func save_volume_settings() -> void:
	var config = SaveManager.load_config()
	config["bgm_volume"] = bgm_volume
	config["se_volume"] = se_volume
	SaveManager.save_config(config)

# ============================================================
# 音量設定の読み込み
# ============================================================
func _load_volume_settings() -> void:
	var config = SaveManager.load_config()
	bgm_volume = config.get("bgm_volume", 0.8)
	se_volume = config.get("se_volume", 0.8)

# ============================================================
# 現在のBGM取得
# ============================================================
func get_current_bgm() -> String:
	return _current_bgm_path

# ============================================================
# BGM再生中か
# ============================================================
func is_bgm_playing() -> bool:
	return _bgm_player.playing
