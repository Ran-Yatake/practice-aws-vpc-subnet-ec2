#!/bin/bash

# EC2デプロイスクリプト
# このスクリプトをEC2インスタンス上で実行してください

set -e

echo "=========================================="
echo "Spring Boot アプリケーションのデプロイ"
echo "=========================================="

# システムの更新
echo "[1/7] システムを更新中..."
sudo yum update -y

# Dockerのインストール
echo "[2/7] Dockerをインストール中..."
sudo yum install -y docker
sudo service docker start
sudo usermod -a -G docker ec2-user

# Docker Composeのインストール
echo "[3/7] Docker Composeをインストール中..."
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Gitのインストール
echo "[4/7] Gitをインストール中..."
sudo yum install -y git

# アプリケーションのクローン（リポジトリがある場合）
# echo "[5/7] アプリケーションをクローン中..."
# git clone <your-repository-url> /home/ec2-user/app
# cd /home/ec2-user/app

# または、ファイルを直接アップロードした場合
echo "[5/7] アプリケーションディレクトリに移動..."
cd /home/ec2-user/app

# Dockerイメージのビルド
echo "[6/7] Dockerイメージをビルド中..."
sudo docker build -t simple-spring-app .

# コンテナの起動
echo "[7/7] コンテナを起動中..."
sudo docker stop simple-spring-app 2>/dev/null || true
sudo docker rm simple-spring-app 2>/dev/null || true
sudo docker run -d \
  --name simple-spring-app \
  -p 8080:8080 \
  --restart unless-stopped \
  simple-spring-app

echo ""
echo "=========================================="
echo "✅ デプロイが完了しました！"
echo "=========================================="
echo ""
echo "アプリケーションにアクセス:"
echo "http://$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4):8080"
echo ""
echo "コンテナのログを確認:"
echo "sudo docker logs -f simple-spring-app"
echo ""
echo "コンテナの状態を確認:"
echo "sudo docker ps"
echo ""
