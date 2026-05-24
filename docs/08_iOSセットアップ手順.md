# iOSスマホへのセットアップ手順

開発中のアプリを実機にインストールして動作確認する手順。

---

## 前提条件

| 項目 | 内容 |
|---|---|
| Flutter SDK | 3.0以上 |
| Xcode | 15以上（Mac App Storeから入手） |
| Mac | macOSが必要（WindowsからiOS実機への直接インストール不可） |
| iPhone / iPad | iOS 12以上 |
| Apple ID | 無料アカウントで可（個人チームで開発可能） |
| USBケーブル | LightningまたはUSB-C |

---

## 手順

### 1. Xcodeの初期設定

```bash
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -runFirstLaunch
```

### 2. Apple IDをXcodeに登録

1. Xcode を開く
2. メニュー **Xcode → Settings → Accounts**
3. **+** をクリックし、Apple IDでサインイン
4. 「Personal Team」が作成されることを確認

### 3. iPhoneをPCに接続・信頼

1. USBケーブルでMacとiPhoneを接続
2. iPhoneに「このコンピュータを信頼しますか？」と表示されたら **信頼** をタップ
3. iPhoneのパスコードを入力する

### 4. Bundle IDとチームを設定

```bash
open ios/Runner.xcworkspace
```

Xcodeが開いたら：

1. 左ペインで **Runner** → **Runner**（ターゲット）を選択
2. **Signing & Capabilities** タブを開く
3. **Automatically manage signing** にチェック
4. **Team** に自分のApple IDのチームを選択
5. **Bundle Identifier** を一意の値に変更（例: `com.yourname.qrwallet`）

### 5. デバイス認識を確認

```bash
flutter devices
```

iPhoneが表示されることを確認する。

```
iPhone 15 (mobile) • xxxxxxxx-xxxx • ios • iOS 17.x
```

### 6. アプリをインストールして起動

```bash
flutter run
```

- 初回はビルドに数分かかる
- 「開発者を信頼」の設定が必要な場合は下記を実施する

#### iPhoneで「開発者を信頼」する手順

iPhoneで初めてサイドロードするアプリを開くと、次のエラーが出ることがある。

> 「信頼されていないデベロッパ」

この場合：

1. iPhoneの **設定 → 一般 → VPNとデバイス管理**
2. 自分のApple IDのプロファイルをタップ
3. **信頼** をタップ

これで再度アプリを開くと起動できる。

---

## 無料Apple IDの制限事項

無料の「Personal Team」では以下の制限がある：

| 制限 | 内容 |
|---|---|
| 有効期間 | インストールから7日間（再ビルドで延長可） |
| 同時インストール数 | 最大3アプリ |
| デバイス数 | 1台のMacから最大3台のiOS端末 |

長期的に使うには Apple Developer Program（年間 $99）への加入が必要。

---

## トラブルシューティング

| 症状 | 対処法 |
|---|---|
| `flutter devices` でiPhoneが表示されない | ケーブルを抜き差しし、iPhoneの画面ロックを解除した状態で再接続する |
| Signing エラーが出る | Bundle IDが他のアカウントと重複していないか確認し、ユニークな値に変更する |
| ビルドエラー `No profiles for ... were found` | Xcode で `Product → Clean Build Folder` を実行し、再ビルドする |
| カメラが起動しない | iOS設定でアプリへのカメラ権限を許可する |
| 7日後にアプリが開けなくなった | Mac側で `flutter run` を再実行してアプリを再インストールする |
