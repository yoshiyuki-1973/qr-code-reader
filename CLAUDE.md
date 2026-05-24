# CLAUDE.md - QR Wallet（QRコードリーダー）

共通ルールは `ポートフォリオ/CLAUDE.md` を参照。本ファイルにはプロジェクト固有の情報のみ記載する。

## プロジェクト概要

QRコードの読み取り・保存・管理を行うFlutterモバイルアプリ。
自動分類（URL, WiFi, 電話, メール等9種類）、タグ管理、お気に入り機能を備える。

## 技術スタック

| 項目 | 技術 |
|---|---|
| 言語 | Dart 3.0+ |
| フレームワーク | Flutter 3.0+ |
| ローカルDB | Hive（NoSQL） |
| QR読み取り | mobile_scanner |
| QR生成 | qr_flutter |
| ID生成 | uuid |
| 共有 | share_plus |
| テスト | flutter_test |
| UIデザイン | Material Design 3 |

## ディレクトリ構成

```
qr-code-reader/
├── lib/
│   ├── models/        # データモデル（QrEntry）
│   ├── screens/       # 画面（Home, Scan, History, Detail, Fullscreen）
│   └── services/      # ビジネスロジック（TagRules）
├── test/              # テストコード
└── docs/              # ドキュメント
```

## 開発コマンド

```bash
flutter test
flutter run
flutter build apk    # Android
flutter build ios    # iOS
```

## データモデル

- **QrEntry**: id, rawValue, systemType, title, memo, systemTags, userTags, favorite, createdAt, lastUsedAt
- **ストレージ**: Hive Box（ローカルのみ）

## ライセンス

Public（MIT License）
