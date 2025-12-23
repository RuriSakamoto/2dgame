# ============================================================
# ShopManager.gd
# ショップシステムの管理
# ============================================================
extends CanvasLayer

# ============================================================
# シグナル
# ============================================================
signal closed
signal item_purchased(item_id: String, quantity: int)
signal item_sold(item_id: String, quantity: int)

# ============================================================
# ショップ設定
# ============================================================
var shop_name: String = "道具屋"
var shop_items: Array[Dictionary] = []  # {item_id, price, stock}
var current_mode: String = "buy"  # "buy" or "sell"
var current_selection: int = 0
var quantity: int = 1

# ============================================================
# ノード参照
# ============================================================
@onready var panel: Panel = $Panel
@onready var shop_name_label: Label = $Panel/ShopNameLabel
@onready var mode_label: Label = $Panel/ModeLabel
@onready var gold_label: Label = $Panel/GoldLabel
@onready var item_list: VBoxContainer = $Panel/ItemList
@onready var description_label: Label = $Panel/DescriptionLabel
@onready var quantity_panel: Panel = $QuantityPanel
@onready var quantity_label: Label = $QuantityPanel/QuantityLabel
@onready var total_label: Label = $QuantityPanel/TotalLabel

# ============================================================
# 初期化
# ============================================================
func _ready():
	layer = 15
	quantity_panel.visible = false
	_update_display()
	AudioManager.play_confirm()

# ============================================================
# ショップを開く
# ============================================================
func open_shop(name: String, items: Array[Dictionary]):
	"""
	items形式:
	[
		{"item_id": "potion", "price": 50, "stock": -1},  # -1は無限在庫
		{"item_id": "antidote", "price": 30, "stock": 10}
	]
	"""
	shop_name = name
	shop_items = items
	current_mode = "buy"
	current_selection = 0
	_update_display()

# ============================================================
# 表示更新
# ============================================================
func _update_display():
	if shop_name_label:
		shop_name_label.text = shop_name
	
	if mode_label:
		mode_label.text = "【購入】" if current_mode == "buy" else "【売却】"
	
	if gold_label:
		gold_label.text = str(GameManager.gold) + " G"
	
	_update_item_list()
	_update_description()

func _update_item_list():
	if not item_list:
		return
	
	for child in item_list.get_children():
		child.queue_free()
	
	var items_to_show: Array = []
	
	if current_mode == "buy":
		items_to_show = shop_items
	else:
		# 売却モード：インベントリのアイテム
		for inv_item in GameManager.inventory:
			items_to_show.append({
				"item_id": inv_item.item_id,
				"price": _get_sell_price(inv_item.item_id),
				"quantity": inv_item.quantity
			})
	
	if items_to_show.is_empty():
		var empty_label = Label.new()
		empty_label.text = "商品がありません" if current_mode == "buy" else "売れるものがありません"
		empty_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
		item_list.add_child(empty_label)
		return
	
	for i in range(items_to_show.size()):
		var item = items_to_show[i]
		var hbox = HBoxContainer.new()
		
		# 選択マーカー + 名前
		var name_label = Label.new()
		var item_name = _get_item_name(item.item_id)
		
		if i == current_selection:
			name_label.text = "▶ " + item_name
			name_label.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
		else:
			name_label.text = "  " + item_name
		
		name_label.custom_minimum_size = Vector2(200, 0)
		name_label.add_theme_font_size_override("font_size", 16)
		hbox.add_child(name_label)
		
		# 価格
		var price_label = Label.new()
		price_label.text = str(item.price) + " G"
		price_label.custom_minimum_size = Vector2(80, 0)
		price_label.add_theme_font_size_override("font_size", 16)
		
		# 買えない場合は赤く
		if current_mode == "buy" and GameManager.gold < item.price:
			price_label.add_theme_color_override("font_color", Color(0.6, 0.4, 0.4))
		
		hbox.add_child(price_label)
		
		# 在庫/所持数
		var stock_label = Label.new()
		if current_mode == "buy":
			var stock = item.get("stock", -1)
			stock_label.text = "在庫: " + ("∞" if stock < 0 else str(stock))
		else:
			stock_label.text = "所持: " + str(item.get("quantity", 0))
		stock_label.add_theme_font_size_override("font_size", 14)
		stock_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
		hbox.add_child(stock_label)
		
		item_list.add_child(hbox)

func _update_description():
	if not description_label:
		return
	
	var items_to_show = shop_items if current_mode == "buy" else _get_inventory_items()
	
	if items_to_show.is_empty() or current_selection >= items_to_show.size():
		description_label.text = ""
		return
	
	var item = items_to_show[current_selection]
	description_label.text = _get_item_description(item.item_id)

func _get_inventory_items() -> Array:
	var items: Array = []
	for inv_item in GameManager.inventory:
		items.append({
			"item_id": inv_item.item_id,
			"price": _get_sell_price(inv_item.item_id),
			"quantity": inv_item.quantity
		})
	return items

# ============================================================
# アイテム情報取得（仮実装）
# ============================================================
func _get_item_name(item_id: String) -> String:
	# TODO: ItemDataから取得
	var names = {
		"potion": "ポーション",
		"hi_potion": "ハイポーション",
		"ether": "エーテル",
		"antidote": "毒消し",
		"phoenix_down": "フェニックスの尾",
		"iron_sword": "鉄の剣",
		"steel_sword": "鋼の剣",
		"leather_armor": "革の鎧",
		"iron_armor": "鉄の鎧"
	}
	return names.get(item_id, item_id)

func _get_item_description(item_id: String) -> String:
	# TODO: ItemDataから取得
	var descriptions = {
		"potion": "HPを50回復する",
		"hi_potion": "HPを150回復する",
		"ether": "MPを30回復する",
		"antidote": "毒状態を回復する",
		"phoenix_down": "戦闘不能を回復する",
		"iron_sword": "攻撃力+10",
		"steel_sword": "攻撃力+20",
		"leather_armor": "防御力+5",
		"iron_armor": "防御力+12"
	}
	return descriptions.get(item_id, "")

func _get_sell_price(item_id: String) -> int:
	# 売値は買値の半額
	var buy_prices = {
		"potion": 50,
		"hi_potion": 150,
		"ether": 100,
		"antidote": 30,
		"phoenix_down": 300,
		"iron_sword": 200,
		"steel_sword": 500,
		"leather_armor": 150,
		"iron_armor": 400
	}
	return int(buy_prices.get(item_id, 10) * 0.5)

# ============================================================
# 入力処理
# ============================================================
func _process(delta):
	if quantity_panel.visible:
		_handle_quantity_input()
	else:
		_handle_main_input()

func _handle_main_input():
	var items_count = shop_items.size() if current_mode == "buy" else GameManager.inventory.size()
	
	if Input.is_action_just_pressed("move_up"):
		if items_count > 0:
			AudioManager.play_cursor()
			current_selection = wrapi(current_selection - 1, 0, items_count)
			_update_display()
	elif Input.is_action_just_pressed("move_down"):
		if items_count > 0:
			AudioManager.play_cursor()
			current_selection = wrapi(current_selection + 1, 0, items_count)
			_update_display()
	elif Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right"):
		_toggle_mode()
	elif Input.is_action_just_pressed("confirm"):
		_select_item()
	elif Input.is_action_just_pressed("cancel"):
		_close()

func _handle_quantity_input():
	if Input.is_action_just_pressed("move_up"):
		_change_quantity(1)
	elif Input.is_action_just_pressed("move_down"):
		_change_quantity(-1)
	elif Input.is_action_just_pressed("move_right"):
		_change_quantity(10)
	elif Input.is_action_just_pressed("move_left"):
		_change_quantity(-10)
	elif Input.is_action_just_pressed("confirm"):
		_confirm_transaction()
	elif Input.is_action_just_pressed("cancel"):
		_cancel_quantity()

# ============================================================
# モード切替
# ============================================================
func _toggle_mode():
	AudioManager.play_cursor()
	current_mode = "sell" if current_mode == "buy" else "buy"
	current_selection = 0
	_update_display()

# ============================================================
# アイテム選択
# ============================================================
func _select_item():
	var items = shop_items if current_mode == "buy" else _get_inventory_items()
	
	if items.is_empty() or current_selection >= items.size():
		AudioManager.play_buzzer()
		return
	
	var item = items[current_selection]
	
	if current_mode == "buy":
		if GameManager.gold < item.price:
			AudioManager.play_buzzer()
			return
	else:
		if item.get("quantity", 0) <= 0:
			AudioManager.play_buzzer()
			return
	
	# 数量選択を開く
	AudioManager.play_confirm()
	quantity = 1
	quantity_panel.visible = true
	_update_quantity_display()

func _change_quantity(delta: int):
	var items = shop_items if current_mode == "buy" else _get_inventory_items()
	var item = items[current_selection]
	var max_quantity: int
	
	if current_mode == "buy":
		var stock = item.get("stock", -1)
		var affordable = GameManager.gold / item.price
		max_quantity = affordable if stock < 0 else min(affordable, stock)
	else:
		max_quantity = item.get("quantity", 0)
	
	quantity = clampi(quantity + delta, 1, max(1, max_quantity))
	AudioManager.play_cursor()
	_update_quantity_display()

func _update_quantity_display():
	var items = shop_items if current_mode == "buy" else _get_inventory_items()
	var item = items[current_selection]
	
	if quantity_label:
		quantity_label.text = "数量: " + str(quantity)
	
	if total_label:
		var total = item.price * quantity
		total_label.text = "合計: " + str(total) + " G"

func _confirm_transaction():
	var items = shop_items if current_mode == "buy" else _get_inventory_items()
	var item = items[current_selection]
	var total = item.price * quantity
	
	if current_mode == "buy":
		if GameManager.spend_gold(total):
			GameManager.add_item(item.item_id, quantity)
			
			# 在庫を減らす
			if item.get("stock", -1) > 0:
				item.stock -= quantity
			
			AudioManager.play_confirm()
			item_purchased.emit(item.item_id, quantity)
		else:
			AudioManager.play_buzzer()
	else:
		if GameManager.remove_item(item.item_id, quantity):
			GameManager.add_gold(total)
			AudioManager.play_confirm()
			item_sold.emit(item.item_id, quantity)
		else:
			AudioManager.play_buzzer()
	
	quantity_panel.visible = false
	_update_display()

func _cancel_quantity():
	AudioManager.play_cancel()
	quantity_panel.visible = false

# ============================================================
# 閉じる
# ============================================================
func _close():
	AudioManager.play_cancel()
	closed.emit()
	queue_free()
