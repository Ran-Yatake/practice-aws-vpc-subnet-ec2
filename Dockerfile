# ベースイメージとしてJava 17を使用
FROM eclipse-temurin:17-jdk-alpine AS builder

# 作業ディレクトリを設定
WORKDIR /app

# pom.xmlとソースコードをコピー
COPY pom.xml .
COPY src ./src

# Mavenラッパーをコピー
COPY .mvn .mvn
COPY mvnw .

# 実行権限を付与
RUN chmod +x mvnw

# アプリケーションをビルド
RUN ./mvnw clean package -DskipTests

# 実行用の軽量イメージ
FROM eclipse-temurin:17-jre-alpine

WORKDIR /app

# ビルドしたJARファイルをコピー
COPY --from=builder /app/target/*.jar app.jar

# ポート8080を公開
EXPOSE 8080

# ヘルスチェック
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
  CMD wget --quiet --tries=1 --spider http://localhost:8080/actuator/health || exit 1

# アプリケーションを実行
ENTRYPOINT ["java", "-jar", "app.jar"]
