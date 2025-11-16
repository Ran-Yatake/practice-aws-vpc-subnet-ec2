# VPC・サブネット・EC2 練習プロジェクト

このプロジェクトは、AWS VPCとサブネットの作成、EC2インスタンスの設置、そしてインターネットからのアクセスを練習するためのものです。シンプルなSpring Bootアプリケーションが含まれています。

## 📋 目次

1. [プロジェクト概要](#プロジェクト概要)
2. [ローカル開発環境のセットアップ](#ローカル開発環境のセットアップ)
3. [AWS環境の構築手順](#aws環境の構築手順)
4. [アプリケーションのデプロイ](#アプリケーションのデプロイ)
5. [動作確認](#動作確認)
6. [トラブルシューティング](#トラブルシューティング)

## 🎯 プロジェクト概要

### 含まれる内容
- シンプルなSpring Boot 3.2.0 Webアプリケーション
- Java 17ベースの開発環境
- Docker対応
- DevContainer設定（VSCode用）

### アプリケーションの機能
- **ルートページ** (`/`): HTMLでの簡単な情報表示
- **APIエンドポイント** (`/api/hello`): JSONレスポンス
- **ヘルスチェック** (`/api/health`): アプリケーションの状態確認

## 💻 ローカル開発環境のセットアップ

### 前提条件
- Visual Studio Code
- Docker Desktop
- Dev Containers拡張機能

### 手順

1. **VSCodeでプロジェクトを開く**
   ```bash
   code vpc-subnet-ec2-practice
   ```

2. **DevContainerで開く**
   - VSCodeで `F1` キーを押す
   - "Dev Containers: Reopen in Container" を選択
   - コンテナのビルドと起動を待つ（初回は数分かかります）

3. **アプリケーションをローカルで起動**
   ```bash
   chmod +x run-local.sh
   ./run-local.sh
   ```
   または
   ```bash
   ./mvnw spring-boot:run
   ```

4. **ブラウザでアクセス**
   - http://localhost:8080

## ☁️ AWS環境の構築手順

### ステップ1: VPCの作成

1. **AWSマネジメントコンソールにログイン**
   - https://console.aws.amazon.com/

2. **VPCダッシュボードを開く**
   - サービス検索で「VPC」と入力して選択
   - または: https://console.aws.amazon.com/vpc/

3. **VPCを作成**
   - 左メニューから「VPC」を選択
   - 「VPCを作成」ボタンをクリック
   
   **設定値:**
   ```
   作成するリソース: VPCのみ
   名前タグ: my-practice-vpc
   IPv4 CIDR ブロック: 10.0.0.0/16
   IPv6 CIDR ブロック: IPv6 CIDR ブロックなし
   テナンシー: デフォルト
   ```
   
   - 「VPCを作成」をクリック
   - ✅ VPC IDをメモしておく（例: vpc-xxxxxxxxx）

### ステップ2: インターネットゲートウェイの作成

1. **インターネットゲートウェイを作成**
   - 左メニューから「インターネットゲートウェイ」を選択
   - 「インターネットゲートウェイの作成」をクリック
   
   **設定値:**
   ```
   名前タグ: my-practice-igw
   ```
   
   - 「インターネットゲートウェイの作成」をクリック

2. **VPCにアタッチ**
   - 作成したインターネットゲートウェイを選択
   - 「アクション」→「VPCにアタッチ」を選択
   - 先ほど作成した `my-practice-vpc` を選択
   - 「インターネットゲートウェイのアタッチ」をクリック

### ステップ3: サブネットの作成

1. **パブリックサブネットを作成**
   - 左メニューから「サブネット」を選択
   - 「サブネットを作成」をクリック
   
   **設定値:**
   ```
   VPC ID: my-practice-vpc（先ほど作成したVPC）
   
   サブネット名: my-public-subnet
   アベイラビリティーゾーン: ap-northeast-1a（お好みで選択）
   IPv4 CIDR ブロック: 10.0.1.0/24
   ```
   
   - 「サブネットを作成」をクリック

2. **サブネットのパブリックIP自動割り当てを有効化**
   - 作成した `my-public-subnet` を選択
   - 「アクション」→「サブネット設定を編集」を選択
   - 「パブリック IPv4 アドレスの自動割り当てを有効化」にチェック
   - 「保存」をクリック

### ステップ4: ルートテーブルの設定

1. **ルートテーブルを確認**
   - 左メニューから「ルートテーブル」を選択
   - VPCに自動作成されたルートテーブルを見つける

2. **ルートテーブル名を変更（任意）**
   - ルートテーブルを選択
   - 名前をクリックして `my-public-route-table` に変更

3. **インターネットゲートウェイへのルートを追加**
   - ルートテーブルを選択
   - 下部の「ルート」タブをクリック
   - 「ルートを編集」をクリック
   - 「ルートを追加」をクリック
   
   **設定値:**
   ```
   送信先: 0.0.0.0/0
   ターゲット: インターネットゲートウェイ → my-practice-igw
   ```
   
   - 「変更を保存」をクリック

4. **サブネットの関連付けを確認**
   - 「サブネットの関連付け」タブをクリック
   - `my-public-subnet` が関連付けられていることを確認
   - 関連付けられていない場合は「サブネットの関連付けを編集」から追加

### ステップ5: セキュリティグループの作成

1. **セキュリティグループを作成**
   - 左メニューから「セキュリティグループ」を選択
   - 「セキュリティグループを作成」をクリック
   
   **基本的な詳細:**
   ```
   セキュリティグループ名: my-spring-app-sg
   説明: Security group for Spring Boot application
   VPC: my-practice-vpc
   ```

2. **インバウンドルールを設定**
   
   **ルール1 - SSH接続用:**
   ```
   タイプ: SSH
   プロトコル: TCP
   ポート範囲: 22
   ソース: マイIP（自動的にあなたのIPアドレスが入ります）
   説明: SSH access
   ```
   
   **ルール2 - Webアプリケーション用:**
   ```
   タイプ: カスタムTCP
   プロトコル: TCP
   ポート範囲: 8080
   ソース: 0.0.0.0/0（どこからでもアクセス可能）
   説明: Spring Boot application
   ```
   
   - 「セキュリティグループを作成」をクリック

### ステップ6: キーペアの作成

1. **EC2ダッシュボードを開く**
   - サービス検索で「EC2」と入力して選択

2. **キーペアを作成**
   - 左メニューの「ネットワーク&セキュリティ」→「キーペア」を選択
   - 「キーペアを作成」をクリック
   
   **設定値:**
   ```
   名前: my-ec2-key
   キーペアのタイプ: RSA
   プライベートキーファイル形式: .pem（Mac/Linuxの場合）または .ppk（Windowsの場合）
   ```
   
   - 「キーペアを作成」をクリック
   - ⚠️ **重要**: ダウンロードされた `.pem` ファイルは安全な場所に保存してください

3. **キーファイルの権限を設定（Mac/Linux）**
   ```bash
   chmod 400 ~/Downloads/my-ec2-key.pem
   ```

### ステップ7: EC2インスタンスの起動

1. **インスタンスを起動**
   - EC2ダッシュボードで「インスタンスを起動」をクリック

2. **名前とタグ**
   ```
   名前: my-spring-app-server
   ```

3. **AMI（Amazon Machine Image）を選択**
   ```
   Amazon Linux 2023 AMI（無料利用枠の対象）
   アーキテクチャ: 64ビット (x86)
   ```

4. **インスタンスタイプを選択**
   ```
   インスタンスタイプ: t2.micro（無料利用枠の対象）
   ```

5. **キーペア**
   ```
   キーペア名: my-ec2-key（先ほど作成したもの）
   ```

6. **ネットワーク設定**
   - 「編集」をクリック
   
   **設定値:**
   ```
   VPC: my-practice-vpc
   サブネット: my-public-subnet
   パブリックIPの自動割り当て: 有効化
   ファイアウォール（セキュリティグループ）: 既存のセキュリティグループを選択
   セキュリティグループ: my-spring-app-sg
   ```

7. **ストレージ設定**
   ```
   デフォルト設定のまま（8 GiB gp3）
   ```

8. **高度な詳細（オプション）**
   - 必要に応じて設定しますが、今回はデフォルトのままでOK

9. **起動**
   - 右側の「概要」で設定を確認
   - 「インスタンスを起動」をクリック
   - ✅ インスタンスIDをメモしておく（例: i-xxxxxxxxx）

10. **インスタンスの状態を確認**
    - 「インスタンスに移動」をクリック
    - インスタンスの状態が「実行中」になるまで待つ（1〜2分）
    - ✅ パブリックIPv4アドレスをメモしておく（例: 13.231.xxx.xxx）

## 🚀 アプリケーションのデプロイ

### 方法1: 手動デプロイ（推奨 - 学習用）

#### 1. EC2インスタンスに接続

```bash
# ダウンロードしたキーファイルを使用してSSH接続
ssh -i ~/Downloads/my-ec2-key.pem ec2-user@<EC2のパブリックIP>

# 例:
# ssh -i ~/Downloads/my-ec2-key.pem ec2-user@13.231.xxx.xxx
```

初回接続時に「Are you sure you want to continue connecting?」と聞かれたら `yes` と入力してください。

#### 2. 必要なソフトウェアのインストール

```bash
# システムを最新に更新
sudo yum update -y

# Dockerをインストール
sudo yum install -y docker

# Dockerサービスを開始
sudo service docker start

# ec2-userをdockerグループに追加（sudoなしでDockerコマンドを実行できるようにする）
sudo usermod -a -G docker ec2-user

# Gitをインストール
sudo yum install -y git

# 一度ログアウトして再ログインする（グループ変更を反映するため）
exit
```

もう一度SSH接続します:
```bash
ssh -i ~/Downloads/my-ec2-key.pem ec2-user@<EC2のパブリックIP>
```

#### 3. アプリケーションファイルをアップロード

**オプションA: ローカルマシンから直接アップロード**

ローカルマシンで実行（別のターミナルウィンドウで）:
```bash
# プロジェクトディレクトリに移動
cd /path/to/vpc-subnet-ec2-practice

# ファイルをEC2にアップロード
scp -i ~/Downloads/my-ec2-key.pem -r \
  pom.xml src Dockerfile \
  ec2-user@<EC2のパブリックIP>:~/app/

# Mavenラッパーもアップロード
scp -i ~/Downloads/my-ec2-key.pem -r \
  .mvn mvnw \
  ec2-user@<EC2のパブリックIP>:~/app/
```

**オプションB: GitHubからクローン**

EC2インスタンス上で実行:
```bash
# GitHubリポジトリからクローン（リポジトリがある場合）
git clone <your-repository-url> ~/app
cd ~/app
```

#### 4. アプリケーションをビルド＆実行

EC2インスタンス上で実行:
```bash
# アプリケーションディレクトリに移動
cd ~/app

# Dockerイメージをビルド
docker build -t simple-spring-app .

# コンテナを起動
docker run -d \
  --name simple-spring-app \
  -p 8080:8080 \
  --restart unless-stopped \
  simple-spring-app
```

#### 5. 起動確認

```bash
# コンテナが起動しているか確認
docker ps

# ログを確認
docker logs simple-spring-app

# ヘルスチェック
curl http://localhost:8080/api/health
```

### 方法2: デプロイスクリプトを使用

EC2インスタンス上で実行:
```bash
# デプロイスクリプトに実行権限を付与
chmod +x ~/app/deploy.sh

# スクリプトを実行
cd ~/app
./deploy.sh
```

## ✅ 動作確認

### 1. ブラウザでアクセス

```
http://<EC2のパブリックIP>:8080
```

例: `http://13.231.xxx.xxx:8080`

### 2. APIエンドポイントのテスト

```bash
# ローカルマシンから
curl http://<EC2のパブリックIP>:8080/api/hello

# 期待されるレスポンス:
# {"message":"Hello from Spring Boot on EC2!","timestamp":"2025-11-12 10:30:00","status":"success"}
```

### 3. ヘルスチェック

```bash
curl http://<EC2のパブリックIP>:8080/api/health

# 期待されるレスポンス:
# {"message":"Application is running healthy","timestamp":"2025-11-12 10:30:00","status":"healthy"}
```

## 🛠️ トラブルシューティング

### 問題1: ブラウザでアクセスできない

**チェック項目:**

1. **セキュリティグループの確認**
   - EC2コンソール → インスタンス → セキュリティ → セキュリティグループをクリック
   - インバウンドルールに「ポート8080、ソース0.0.0.0/0」があるか確認

2. **インスタンスの状態確認**
   - インスタンスが「実行中」になっているか
   - ステータスチェックが「2/2」になっているか

3. **アプリケーションの状態確認**
   ```bash
   # EC2にSSH接続して確認
   docker ps
   docker logs simple-spring-app
   ```

4. **ポートがリッスンしているか確認**
   ```bash
   sudo netstat -tlnp | grep 8080
   ```

### 問題2: SSH接続ができない

**チェック項目:**

1. **キーファイルの権限**
   ```bash
   chmod 400 ~/Downloads/my-ec2-key.pem
   ```

2. **セキュリティグループのSSHルール**
   - ポート22が自分のIPアドレスからアクセス可能になっているか

3. **正しいユーザー名を使用しているか**
   - Amazon Linux 2023の場合: `ec2-user`
   - Ubuntu の場合: `ubuntu`

### 問題3: Dockerコマンドでpermission denied

**解決方法:**
```bash
# ec2-userをdockerグループに追加
sudo usermod -a -G docker ec2-user

# ログアウトして再ログイン
exit
ssh -i ~/Downloads/my-ec2-key.pem ec2-user@<EC2のパブリックIP>
```

### 問題4: コンテナが起動しない

**確認方法:**
```bash
# ログを確認
docker logs simple-spring-app

# コンテナの状態を確認
docker ps -a

# イメージが正しくビルドされているか確認
docker images
```

### 問題5: ビルドエラーが発生する

**解決方法:**
```bash
# Mavenラッパーに実行権限がない場合
chmod +x mvnw

# キャッシュをクリアして再ビルド
docker build --no-cache -t simple-spring-app .
```

## 📚 参考コマンド集

### Docker関連

```bash
# コンテナの停止
docker stop simple-spring-app

# コンテナの削除
docker rm simple-spring-app

# イメージの削除
docker rmi simple-spring-app

# ログの表示（リアルタイム）
docker logs -f simple-spring-app

# コンテナ内でコマンド実行
docker exec -it simple-spring-app sh
```

### システム管理

```bash
# ディスク使用量の確認
df -h

# メモリ使用量の確認
free -h

# 実行中のプロセス確認
top

# ポートの確認
sudo netstat -tlnp
```

## 🧹 リソースのクリーンアップ

練習が終わったら、以下の順序でリソースを削除してください（料金が発生し続けるのを防ぐため）:

1. **EC2インスタンスの削除**
   - EC2コンソール → インスタンス → インスタンスを選択
   - 「インスタンスの状態」→「インスタンスを終了」

2. **セキュリティグループの削除**
   - VPCコンソール → セキュリティグループ → 該当のグループを選択
   - 「アクション」→「セキュリティグループを削除」

3. **サブネットの削除**
   - VPCコンソール → サブネット → 該当のサブネットを選択
   - 「アクション」→「サブネットを削除」

4. **ルートテーブルの削除（必要に応じて）**
   - デフォルトのルートテーブルは削除できません

5. **インターネットゲートウェイの削除**
   - まずVPCからデタッチ: 「アクション」→「VPCからデタッチ」
   - その後削除: 「アクション」→「インターネットゲートウェイを削除」

6. **VPCの削除**
   - VPCコンソール → VPC → 該当のVPCを選択
   - 「アクション」→「VPCを削除」

## 📖 学習のポイント

このプロジェクトを通じて学べること:

- ✅ VPCの基本的な構成要素の理解
- ✅ パブリックサブネットの設定方法
- ✅ インターネットゲートウェイの役割
- ✅ ルートテーブルの設定方法
- ✅ セキュリティグループによるファイアウォール設定
- ✅ EC2インスタンスの起動と管理
- ✅ Dockerを使ったアプリケーションのデプロイ
- ✅ Spring Bootアプリケーションの基本

## 🎓 次のステップ

さらに学習を進めたい場合:

1. **プライベートサブネットの追加**
   - データベース用のプライベートサブネットを作成
   - NATゲートウェイの設定

2. **ロードバランサーの追加**
   - Application Load Balancerの設定
   - 複数のEC2インスタンスへの負荷分散

3. **Auto Scalingの設定**
   - 自動的にインスタンス数を増減させる設定

4. **RDSデータベースの追加**
   - Spring BootアプリケーションからRDSに接続

5. **CI/CDパイプラインの構築**
   - GitHub Actionsを使った自動デプロイ

## 📝 ライセンス

このプロジェクトは学習目的で作成されています。自由に使用・改変してください。

## 🤝 貢献

改善の提案やバグ報告は大歓迎です！

---

**作成日**: 2025年11月12日  
**対象**: AWS初学者〜中級者
