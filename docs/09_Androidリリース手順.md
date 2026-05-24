# Google Playストアへのリリース手順

QR Walletアプリを Google Play Store に公開するための手順。

---

## 前提条件

| 項目 | 内容 |
|---|---|
| Google Play Console アカウント | 登録料 $25（一回のみ） |
| Flutter SDK | 3.0以上 |
| JDK | 11以上 |

---

## 手順概要

```
1. 署名キー（Keystore）を作成
2. アプリの署名設定
3. リリースビルドを作成（AAB形式）
4. Google Play Console でアプリを登録
5. 審査提出・公開
```

---

## 1. 署名キー（Keystore）を作成

Keystoreはアプリの身元証明。**一度作ったら絶対に紛失しないこと**（失うと以降のアップデートが不可能になる）。

**Windows（PowerShell）：**

```powershell
keytool -genkey -v -keystore "$env:USERPROFILE\upload-keystore.jks" `
  -storetype JKS `
  -keyalg RSA `
  -keysize 2048 `
  -validity 10000 `
  -alias upload
```

**Mac / Linux（bash）：**

```bash
keytool -genkey -v -keystore ~/upload-keystore.jks \
  -storetype JKS \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias upload
```

対話形式で以下を入力する：

| 項目 | 入力例 |
|---|---|
| キーストアのパスワード | （任意の強いパスワード） |
| 名前（名、姓） | Yoshiyuki Endo |
| 組織単位名 | （空白でOK） |
| 組織名 | （空白でOK） |
| 市区町村 | Tokyo |
| 都道府県 | Tokyo |
| 国コード | JP |

生成されたファイルの保存先：

| OS | パス |
|---|---|
| Windows | `C:\Users\ユーザー名\upload-keystore.jks` |
| Mac / Linux | `/Users/ユーザー名/upload-keystore.jks` |

安全な場所に保管しておく。

---

## 2. アプリの署名設定

### 2-1. key.properties ファイルを作成

`android/key.properties`（**Gitに追加しないこと**）：

```properties
storePassword=<キーストアのパスワード>
keyPassword=<キーのパスワード>
keyAlias=upload
storeFile=<upload-keystore.jks の絶対パス>
```

例：

Windowsの場合：

```properties
storePassword=myStorePassword
keyPassword=myKeyPassword
keyAlias=upload
storeFile=C:\\Users\\ユーザー名\\upload-keystore.jks
```

Mac / Linuxの場合：

```properties
storePassword=myStorePassword
keyPassword=myKeyPassword
keyAlias=upload
storeFile=/Users/ユーザー名/upload-keystore.jks
```

### 2-2. .gitignore に追加

`android/.gitignore` に以下を追加：

```
key.properties
*.jks
*.keystore
```

### 2-3. build.gradle を編集

`android/app/build.gradle` を開き、以下を追記・修正する：

ファイル先頭付近（`android {` の前）に追加：

```groovy
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}
```

`android { ... }` ブロック内の `buildTypes` の前に追加：

```groovy
signingConfigs {
    release {
        keyAlias keystoreProperties['keyAlias']
        keyPassword keystoreProperties['keyPassword']
        storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
        storePassword keystoreProperties['storePassword']
    }
}
```

`buildTypes` の `release` を修正：

```groovy
buildTypes {
    release {
        signingConfig signingConfigs.release
    }
}
```

---

## 3. バージョン番号を設定

`pubspec.yaml` のバージョンを更新する：

```yaml
version: 1.0.0+1
#         ^^^^^  ← バージョン名（ユーザーに見える）
#               ^ ← バージョンコード（内部管理用、毎リリースで増やす）
```

---

## 4. リリースビルドを作成（AAB形式）

Google Play への提出は AAB（Android App Bundle）形式が推奨。

```bash
flutter build appbundle --release
```

生成先：

```
build/app/outputs/bundle/release/app-release.aab
```

---

## 5. Google Play Console でアプリを登録

### 5-1. アプリを作成

1. [Google Play Console](https://play.google.com/console) にログイン
2. **アプリを作成** をクリック
3. 以下を入力：

| 項目 | 入力値 |
|---|---|
| アプリ名 | QR Wallet |
| デフォルトの言語 | 日本語 |
| アプリまたはゲーム | アプリ |
| 無料または有料 | 無料 |

### 5-2. ストア掲載情報を入力

左メニュー **ストア掲載情報** から以下を入力：

| 項目 | 内容 |
|---|---|
| 簡単な説明 | QRコードを読み取り・保存・整理するアプリ（80文字以内） |
| 詳細な説明 | 機能説明（4000文字以内） |
| スクリーンショット | 最低2枚（スマホ画面のキャプチャ） |
| アイコン | 512 × 512px PNG |
| フィーチャーグラフィック | 1024 × 500px |

### 5-3. コンテンツのレーティングを設定

左メニュー **コンテンツのレーティング** → アンケートに回答する。

### 5-4. ターゲット層を設定

左メニュー **ターゲット層** → 対象年齢を選択する。

---

## 6. AABをアップロードして審査提出

1. 左メニュー **製品版** → **新しいリリースを作成**
2. **App Bundle** セクションで `app-release.aab` をアップロード
3. **リリースノート** を入力（例：「初回リリース」）
4. **保存** → **審査のために提出**

審査は通常 **1〜3日** で完了する。

---

## 7. アップデートのリリース手順

バージョンアップ時は以下を実施：

1. `pubspec.yaml` のバージョンコードを増やす（例: `1.0.0+1` → `1.0.1+2`）
2. `flutter build appbundle --release` を再実行
3. Google Play Console で **新しいリリースを作成** し、新しいAABをアップロード

---

## 注意事項

- `upload-keystore.jks` と `key.properties` は **絶対にGitHubにプッシュしない**
- Keystoreを紛失すると、同じパッケージ名でのアップデートが永久に不可能になる
- Google Playの審査ポリシーに違反するとアカウント停止になることがある
