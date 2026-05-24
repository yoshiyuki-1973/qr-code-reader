# 詳細設計

## 1. モデル層

### QrEntry (lib/models/qr_entry.dart)
- HiveObjectを継承
- QrEntryAdapter (typeId: 0) で手動シリアライズ
- 10フィールド: id, rawValue, systemType, title, memo, systemTags, userTags, favorite, createdAt, lastUsedAt

## 2. サービス層

### TagRules (lib/services/tag_rules.dart)
- `static QrAnalysisResult analyze(String rawValue)`
- rawValueの先頭文字列でパターンマッチ
- 判定順序: URL → WiFi → tel → mailto → SMS → geo → vCard → vEvent → text (fallback)
- 前後の空白はtrimして判定

### QrAnalysisResult
- systemType: String
- systemTags: List<String>

## 3. 画面層

### main.dart
- Hive初期化 (initFlutter)
- QrEntryAdapter登録
- qr_entriesボックスを開く
- MaterialApp (Material 3, Indigo theme)

### HomeShell (lib/screens/home_shell.dart)
- NavigationBar (Scan / History)
- IndexedStack不使用 (画面切り替え時にリビルド)

### ScanScreen (lib/screens/scan_screen.dart)
- MobileScannerController管理
- Flash toggle / Camera switch
- onDetect: 重複チェック → 保存ダイアログ → DetailScreenへ遷移
- _isProcessingフラグで連続スキャン防止

### HistoryScreen (lib/screens/history_screen.dart)
- 検索: TextField → _searchQueryでフィルタ
- タイプフィルタ: FilterChip横スクロール
- リスト: ValueListenableBuilder + ListView.builder
- ソート: createdAt降順

### DetailScreen (lib/screens/detail_screen.dart)
- QrImageView (200x200) + Full Screenボタン
- タイトル/メモ編集 (ダイアログ)
- System Tags (Chip, 削除不可)
- User Tags (InputChip, 削除可能)
- お気に入りtoggle (星アイコン)
- QR共有 (share_plus)
- 削除 (確認ダイアログ付き)

### QrFullscreen (lib/screens/qr_fullscreen.dart)
- SystemChrome.setEnabledSystemUIMode(immersiveSticky)
- 白背景 + QrImageView最大表示
- タップで戻る

## 4. 重複チェックロジック

```
for entry in box.values:
  if entry.rawValue == scannedRawValue:
    → 既存エントリのlastUsedAtを更新
    → DetailScreenに遷移
    → "既に保存されています" SnackBar表示
```

## 5. テスト

### tag_rules_test.dart
- 全9パターン + エッジケース (空白trim, 空文字)

### qr_entry_test.dart
- デフォルト値での作成
- 全フィールド指定での作成
- TypeAdapter typeId検証
