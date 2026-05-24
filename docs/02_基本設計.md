# 基本設計

## 1. アーキテクチャ

シンプルな画面駆動型アーキテクチャを採用。
状態管理はStatefulWidget + Hive ValueListenableで実現。

```
[UI Layer]
  ├── HomeShell (BottomNavigation)
  │   ├── ScanScreen
  │   └── HistoryScreen
  ├── DetailScreen
  └── QrFullscreen

[Service Layer]
  └── TagRules (QR解析)

[Data Layer]
  ├── QrEntry (データモデル)
  └── Hive Box (ローカルストレージ)
```

## 2. 画面遷移

```
HomeShell
├── [Tab 0] ScanScreen
│   └── → DetailScreen (スキャン後)
├── [Tab 1] HistoryScreen
│   └── → DetailScreen (タップ)
└── DetailScreen
    └── → QrFullscreen (全画面表示)
```

## 3. データフロー

### スキャン → 保存
1. MobileScannerがQRコードを検出
2. rawValueを取得
3. 重複チェック (Hive Box内を検索)
4. TagRules.analyzeでsystemType/systemTagsを判定
5. QrEntryを生成しHive Boxに保存
6. DetailScreenに遷移

### 履歴表示
1. Hive Box.listenableで変更を監視
2. フィルタ (type) / 検索 (query) を適用
3. createdAt降順でソート
4. ListViewで表示

## 4. データベース設計

### Hive Box: qr_entries
- Key: auto-increment int (Hive管理)
- Value: QrEntry (TypeAdapter typeId: 0)

### QrEntry フィールド
| フィールド | 型 | 説明 |
|---|---|---|
| id | String | UUID v4 |
| rawValue | String | QRコードの生データ |
| systemType | String | 自動判定タイプ |
| title | String | ユーザー設定タイトル |
| memo | String | ユーザーメモ |
| systemTags | List<String> | 自動タグ (削除不可) |
| userTags | List<String> | ユーザータグ (追加/削除可) |
| favorite | bool | お気に入りフラグ |
| createdAt | DateTime | 作成日時 |
| lastUsedAt | DateTime? | 最終使用日時 |
