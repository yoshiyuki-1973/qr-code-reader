# QR Wallet

QRコードを読み取り、保存し、タグで整理し、いつでも再表示できるQRウォレットアプリです。

## アプリ概要

QR Walletは、スキャンしたQRコードを管理するためのFlutterアプリです。

### 主な機能

- **QRスキャン** — カメラでQRコードを読み取り
- **自動分類** — URL, WiFi, 電話, メール等を自動判定してタグ付け
- **保存・管理** — ローカルDBに保存し、検索・フィルタで整理
- **QR再表示** — 保存したQRコードをいつでも再生成・全画面表示
- **タグ管理** — システムタグ(自動) + ユーザータグ(手動)
- **お気に入り** — よく使うQRコードをお気に入り登録
- **共有** — QRコードの内容を他のアプリに共有

## セットアップ

### 前提条件

- Flutter SDK 3.0以上
- Dart SDK 3.0以上
- Android Studio または Xcode (実機/エミュレータ用)

### インストール

```bash
git clone <repository-url>
cd qr-code-reader
flutter pub get
```

## 依存関係

| パッケージ | 用途 |
|---|---|
| `hive` / `hive_flutter` | ローカルデータベース |
| `mobile_scanner` | QRコードスキャン |
| `qr_flutter` | QRコード生成・表示 |
| `share_plus` | QRコード共有 |
| `uuid` | ユニークID生成 |
| `path_provider` | ファイルパス取得 |

## 起動方法

### デバッグ実行

```bash
flutter run
```

### ビルド

```bash
# Android
flutter build apk

# iOS
flutter build ios
```

### テスト実行

```bash
flutter test
```

## プロジェクト構成

```
lib/
├── main.dart                 # アプリエントリポイント
├── models/
│   └── qr_entry.dart         # データモデル + Hive TypeAdapter
├── services/
│   └── tag_rules.dart        # QR解析・タグ生成ルール
└── screens/
    ├── home_shell.dart        # Bottom Navigation
    ├── scan_screen.dart       # QRスキャン画面
    ├── history_screen.dart    # 履歴一覧画面
    ├── detail_screen.dart     # QR詳細画面
    └── qr_fullscreen.dart     # QR全画面表示
```
