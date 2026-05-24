# 要件定義

## 1. アプリ概要

QRコードを読み取り、保存し、タグで整理し、いつでも再表示できるQRウォレットアプリ。
QRスキャナーではなく、QR管理アプリとして設計する。

## 2. 機能要件

### 2.1 QRスキャン
- カメラでQRコードを読み取る
- mobile_scannerを使用
- 読み取った文字列(rawValue)を取得

### 2.2 QR解析・自動タグ付与
| プレフィックス | systemType | systemTags |
|---|---|---|
| http / https | url | url, web |
| WIFI: | wifi | wifi, network |
| tel: | phone | phone |
| mailto: | email | email |
| SMSTO: | sms | sms |
| geo: | location | location, map |
| BEGIN:VCARD | contact | contact |
| BEGIN:VEVENT | event | event, calendar |
| その他 | text | text |

システムタグは削除不可。

### 2.3 QR保存
- ローカルDB (Hive) に保存
- rawValueが同じQRは重複保存しない
- 保存項目: id, rawValue, systemType, title, memo, systemTags, userTags, favorite, createdAt, lastUsedAt

### 2.4 QR履歴
- 検索機能 (rawValue, title, memo, tags)
- タイプフィルタ (all, url, wifi, event, contact, phone, email, location, text)
- タグ表示

### 2.5 QR再表示
- qr_flutterでQRを再生成して表示
- Full Screen表示
- QR共有 (share_plus)

### 2.6 タグ機能
- System Tags: 自動付与、削除不可、Chip表示
- User Tags: 手動追加/削除可能、InputChip表示
- タグ追加: ダイアログ入力

### 2.7 お気に入り
- Favorite toggle (星アイコン)

### 2.8 QR削除
- 履歴から削除可能

## 3. 非機能要件

- 高速スキャン
- ワンタップ保存
- QR全画面表示
- データはローカルのみ（クラウド同期なし）

## 4. 技術スタック

- Flutter / Dart
- Hive (ローカルDB)
- mobile_scanner (QRスキャン)
- qr_flutter (QR表示)
- share_plus (共有)
