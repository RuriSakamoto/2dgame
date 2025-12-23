# Fantasy RPG - Godot 4 プロジェクト基盤

Ib風・Undertale風の2DドットRPGの開発基盤です。

## プロジェクト構成

```
rpg_project/
├── project.godot          # プロジェクト設定
├── autoload/              # グローバルスクリプト（シングルトン）
│   ├── GameManager.gd     # ゲーム全体の状態管理
│   ├── SaveManager.gd     # セーブ/ロード管理
│   ├── SceneManager.gd    # シーン遷移（フェード付き）
│   ├── AudioManager.gd    # BGM/SE管理
│   └── DialogManager.gd   # Ib風会話システム
│
├── scripts/
│   ├── character/
│   │   ├── Player.gd      # プレイヤー操作
│   │   └── NPC.gd         # NPC基底クラス
│   └── data/              # リソースクラス
│       ├── CharacterData.gd
│       ├── ItemData.gd
│       ├── EnemyData.gd
│       ├── SkillData.gd
│       └── QuestData.gd
│
├── scenes/                # シーンファイル（.tscn）
│   ├── title/
│   ├── map/
│   ├── battle/
│   └── ui/
│
├── resources/             # データリソース（.tres）
│   ├── characters/
│   ├── items/
│   ├── enemies/
│   └── skills/
│
└── assets/                # アセットファイル
    ├── sprites/
    │   ├── characters/
    │   ├── enemies/
    │   ├── tilesets/
    │   └── ui/
    ├── audio/
    │   ├── bgm/
    │   └── se/
    └── fonts/
```

## 仕様

### 基本設定
- 解像度: 640×480（ウィンドウ: 1280×960）
- タイルサイズ: 32×32
- キャラサイズ: 32×32

### 入力設定
| キー | アクション |
|------|------------|
| W / ↑ | 上移動 |
| S / ↓ | 下移動 |
| A / ← | 左移動 |
| D / → | 右移動 |
| Z / Enter | 決定 |
| X / Esc | キャンセル |
| C | メニュー |

## Autoloadの使い方

### GameManager
```gdscript
# パーティ操作
GameManager.add_party_member(character_data)
GameManager.get_party_member("hero")

# インベントリ
GameManager.add_item("potion", 3)
GameManager.has_item("key_item")

# ゴールド
GameManager.add_gold(100)
GameManager.spend_gold(50)

# クエスト
GameManager.start_quest("quest_001")
GameManager.is_quest_active("quest_001")

# ストーリーフラグ（エンディング分岐用）
GameManager.set_flag("rescued_npc", true)
GameManager.get_flag("rescued_npc")
```

### SaveManager
```gdscript
# セーブ（スロット1〜3）
SaveManager.save_game(1)

# ロード
SaveManager.load_game(1)

# セーブデータ確認
if SaveManager.has_save(1):
    var info = SaveManager.get_slot_info(1)
```

### SceneManager
```gdscript
# 通常のシーン遷移（フェード付き）
SceneManager.change_scene("res://scenes/map/town.tscn")

# マップ移動（位置指定）
SceneManager.change_map("res://scenes/map/dungeon.tscn", Vector2(100, 200), "down")

# 戦闘へ遷移
SceneManager.change_to_battle(battle_data)

# 演出
SceneManager.shake_screen(0.3, 5.0)  # 画面揺れ
SceneManager.flash_screen(Color.WHITE, 0.2)  # フラッシュ
```

### AudioManager
```gdscript
# BGM
AudioManager.play_bgm("res://assets/audio/bgm/field.ogg")
AudioManager.stop_bgm()

# SE
AudioManager.play_se("res://assets/audio/se/confirm.wav")

# 音量調整（0.0〜1.0）
AudioManager.bgm_volume = 0.5
AudioManager.se_volume = 0.8
```

### DialogManager
```gdscript
# 会話表示
var dialog = [
    {"name": "村人", "text": "こんにちは！"},
    {"name": "村人", "text": "今日はいい天気ですね。"}
]
DialogManager.show_dialog(dialog)
await DialogManager.dialog_finished

# 選択肢付き
var dialog_with_choice = [
    {"name": "村人", "text": "手伝ってくれますか？", "choices": ["はい", "いいえ"]}
]
DialogManager.show_dialog(dialog_with_choice)
await DialogManager.dialog_finished
var choice = DialogManager.get_last_choice()  # 0 or 1
```

## Phase 2 実装済み

### タイトル画面
- はじめから / つづきから / オプション / おわる
- セーブデータがない場合は「つづきから」無効化

### フィールドメニュー（Cキー）
- アイテム
- 装備
- スキル
- ステータス
- クエスト
- システム（セーブ/オプション/タイトルへ）

### 戦闘システム
- ターン制コマンドバトル
- ドラクエ式表示（敵のみ表示）
- コマンド：たたかう/スキル/アイテム/ぼうぎょ/にげる
- ダメージ計算（攻撃力/防御力/クリティカル）
- 経験値/ゴールド獲得
- レベルアップ処理

### サブ画面
- セーブ/ロード画面（3スロット）
- オプション画面（BGM/SE音量、フルスクリーン）
- ゲームオーバー画面

---

## Phase 3 実装済み

### ワールドマップ
- 拠点選択式のマップ移動
- ロケーション解放システム（フラグ連動）
- ダンジョン/町の区別表示

### エンカウントシステム
- シンボルエンカウント対応
- 敵シンボルAI（巡回/追跡/帰還）
- プレイヤー検知範囲設定
- 戦闘後のリスポーン

### ショップシステム
- 購入/売却切り替え
- 数量選択（1個/10個単位）
- 在庫管理
- ショップNPC連携

### スキル/魔法
- SkillDatabase（スキルデータ管理）
- 物理/魔法/回復/補助/状態異常スキル
- 4属性（火/水/風/土）
- 戦闘中スキル選択メニュー

### アイテム
- ItemDatabase（アイテムデータ管理）
- 消費アイテム/装備/大事なもの
- 戦闘中アイテム使用
- 装備ステータス反映

### マップオブジェクト
- セーブポイント（HP/MP回復付き）
- 宝箱（アイテム/ゴールド）
- ワープポイント（マップ遷移）
- 敵シンボル

---

## Phase 4 実装済み

### マルチエンディングシステム
- EndingManager（エンディング判定）
- 5種類のエンディング（トゥルー/グッド/ノーマル/バッド/シークレット）
- 選択履歴の記録
- 条件判定による分岐
- エンディング画面演出

### カットイン演出
- CutinManager（演出制御）
- スキルカットイン
- ボス登場カットイン
- 対決（VS）カットイン
- レベルアップカットイン
- アイテム入手カットイン

### エフェクト演出
- EffectManager（エフェクト制御）
- ダメージ数値表示（ポップアップ）
- MISS表示
- 属性エフェクト
- 画面フラッシュ
- 回復エフェクト

### データベース
- EnemyDatabase（15種以上の敵）
  - 序盤：スライム、ゴブリン、コウモリ
  - 中盤：ダークウルフ、スケルトン、オーク
  - 終盤：ダークナイト、ドラゴン
  - ボス：盗賊の首領、魔王
- CharacterDatabase（4人のパーティメンバー）
  - 主人公（バランス型）
  - リーナ（魔法特化）
  - ガルド（物理特化）
  - セラ（回復特化）
- 成長率、習得スキル、初期装備設定

### サンプルダンジョン
- 森の道（最初のダンジョン）
- シンボルエンカウント配置
- ボス戦イベント

## プロジェクト構成（最終）

```
rpg_project/
├── autoload/              # シングルトン（12個）
│   ├── GameManager.gd
│   ├── SaveManager.gd
│   ├── SceneManager.gd
│   ├── AudioManager.gd
│   ├── DialogManager.gd
│   ├── SkillDatabase.gd
│   ├── ItemDatabase.gd
│   ├── EnemyDatabase.gd
│   ├── CharacterDatabase.gd
│   ├── EndingManager.gd
│   ├── CutinManager.gd
│   └── EffectManager.gd
│
├── scripts/
│   ├── battle/           # 戦闘関連
│   ├── character/        # キャラクター
│   ├── data/             # データクラス
│   ├── map/              # マップ
│   └── ui/               # UI
│
├── scenes/
│   ├── battle/
│   ├── ending/
│   ├── map/
│   ├── title/
│   └── ui/
│
└── assets/               # アセット（要配置）
```

## 次のステップ（自分で追加）

- [ ] グラフィックアセットの追加
- [ ] BGM/SEの追加
- [ ] ストーリーテキストの作成
- [ ] マップの作成（TileMap使用）
- [ ] NPCの配置と会話の作成
- [ ] ゲームバランスの調整

## セットアップ手順

1. Godot 4.2以上をインストール
2. このフォルダをGodotで開く
3. 初回は「プロジェクト」→「プロジェクト設定の再読み込み」を推奨

## 注意事項

- Autoloadスクリプトは自動的に読み込まれます
- シーンファイル（.tscn）は別途作成が必要です
- アセット（画像・音声）は各自で配置してください
