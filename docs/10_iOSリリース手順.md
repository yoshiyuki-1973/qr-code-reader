# App Storeへのリリース手順

QR WalletアプリをApple App Store に公開するための手順。

---

## 前提条件

| 項目 | 内容 |
|---|---|
| Apple Developer Program | 年間 $99（個人または組織） |
| Mac | Xcodeが動作するmacOSが必要 |
| Xcode | 15以上 |
| Flutter SDK | 3.0以上 |

---

## 手順概要

```
1. Apple Developer Programに登録
2. App Store Connect でアプリを登録
3. Xcodeで証明書・プロビジョニングを設定
4. リリースビルドを作成
5. App Store Connect にアップロード
6. 審査提出・公開
```

---

## 1. Apple Developer Programに登録

1. [Apple Developer](https://developer.apple.com/programs/) にアクセス
2. **Enroll** をクリックし、Apple IDでサインイン
3. 個人の場合 **Individual / Sole Proprietor** を選択
4. 年間 $99 を支払い、登録完了まで1〜2日待つ

---

## 2. App Store Connect でアプリを登録

1. [App Store Connect](https://appstoreconnect.apple.com) にログイン
2. **マイApp** → **+** → **新規App**
3. 以下を入力：

| 項目 | 入力値 |
|---|---|
| プラットフォーム | iOS |
| 名前 | QR Wallet |
| プライマリ言語 | 日本語 |
| バンドルID | Xcodeで設定したBundle ID（例: com.yourname.qrwallet） |
| SKU | 任意の一意な文字列（例: qr-wallet-001） |
| ユーザーアクセス | フルアクセス |

---

## 3. Xcodeで署名設定

```bash
open ios/Runner.xcworkspace
```

Xcodeが開いたら：

1. 左ペインで **Runner** → **Runner** を選択
2. **Signing & Capabilities** タブを開く
3. **Automatically manage signing** にチェック
4. **Team** に Apple Developer Program のチームを選択
5. **Bundle Identifier** を App Store Connect と同じ値に設定

---

## 4. アプリ情報を設定

### バージョン番号

`pubspec.yaml` のバージョンを更新する：

```yaml
version: 1.0.0+1
#         ^^^^^  ← CFBundleShortVersionString（App Storeに表示）
#               ^ ← CFBundleVersion（内部管理用、毎リリースで増やす）
```

### アプリ名（日本語表示）

`ios/Runner/Info.plist` の `CFBundleName` を確認・修正：

```xml
<key>CFBundleName</key>
<string>QR Wallet</string>
```

---

## 5. リリースビルドを作成

```bash
flutter build ipa --release
```

生成先：

```
build/ios/ipa/qr_wallet.ipa
```

---

## 6. App Store Connect にアップロード

### 方法A：Xcodeからアップロード（推奨）

```bash
open ios/Runner.xcworkspace
```

1. メニュー **Product → Archive**（アーカイブビルドを作成）
2. **Organizer** ウィンドウが開いたら **Distribute App** をクリック
3. **App Store Connect** を選択 → **Upload**
4. 設定はデフォルトのままで進める
5. アップロード完了まで数分待つ

### 方法B：Transporter アプリを使用

1. Mac App Store から **Transporter** をインストール
2. Apple IDでサインイン
3. `build/ios/ipa/qr_wallet.ipa` をドロップしてアップロード

---

## 7. App Store Connect でストア情報を入力

1. App Store Connect の **マイApp → QR Wallet** を開く
2. **App Store** タブから以下を入力：

| 項目 | 内容 |
|---|---|
| スクリーンショット | iPhone用を最低1枚（6.5インチと5.5インチを用意すると安心） |
| プレビュー | 任意（30秒以内の動画） |
| 説明 | アプリの説明文（4000文字以内） |
| キーワード | 検索用キーワード（100文字以内） |
| サポートURL | GitHubリポジトリや連絡先URL |
| カテゴリ | 仕事効率化 / ユーティリティ |
| 年齢制限 | 4+ |
| 価格 | 無料 |

### プライバシーポリシー

カメラを使用するアプリは**プライバシーポリシーのURLが必須**。  
GitHubのリポジトリにREADMEまたはdocsとして掲載し、そのURLを入力する。

---

## 8. ビルドを選択して審査提出

1. **ビルド** セクションにアップロードしたビルドが表示されるまで待つ（数分〜1時間）
2. ビルドを選択する
3. **審査へ提出** をクリック
4. 審査質問（App Review Information）に回答する：
   - ログインが必要か → 不要
   - 規制対象コンテンツか → なし

審査は通常 **1〜3日** で完了する。初回は1週間程度かかることもある。

---

## 9. アップデートのリリース手順

バージョンアップ時は以下を実施：

1. `pubspec.yaml` のバージョンを更新（例: `1.0.0+1` → `1.0.1+2`）
2. `flutter build ipa --release` を再実行
3. Xcodeでアーカイブ → App Store Connect にアップロード
4. App Store Connect で新しいビルドを選択し、審査提出

---

## トラブルシューティング

| 症状 | 対処法 |
|---|---|
| `No profiles for ... were found` | Xcode → Signing & Capabilities でTeamが正しく選択されているか確認 |
| アーカイブが作成できない | `Product → Clean Build Folder` を実行してから再試行 |
| ビルドがApp Store Connectに反映されない | 処理に最大1時間かかることがある。メールが届くまで待つ |
| `ITMS-90078` エラー | Bundle IDがApp Store Connectに登録されたものと一致しているか確認 |
| 審査でリジェクトされた | Rejection理由のメールを確認し、修正して再提出する |

---

## 注意事項

- プライバシーポリシーは必須（カメラを使用するため）
- App Store審査ガイドライン違反はアカウント停止につながることがある
- 個人情報の取り扱いに関しては App Store Connect の **プライバシー** セクションで回答が必要
