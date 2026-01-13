#!/bin/bash

# AWS EC2에서 애플리케이션 실행 스크립트
# 사용법: ./start-app.sh

# 환경 변수 파일 경로
ENV_FILE="/opt/board-app/.env"
JAR_FILE="/opt/board-app/basic-0.0.1-SNAPSHOT.jar"

# 환경 변수 파일 확인
if [ ! -f "$ENV_FILE" ]; then
    echo "❌ 환경 변수 파일을 찾을 수 없습니다: $ENV_FILE"
    echo "다음 내용으로 파일을 생성하세요:"
    echo ""
    echo "SPRING_PROFILES_ACTIVE=prod"
    echo "SPRING_DATASOURCE_URL=jdbc:mysql://your-rds-endpoint.region.rds.amazonaws.com:3306/boarddb?useSSL=true&serverTimezone=Asia/Seoul&characterEncoding=UTF-8"
    echo "SPRING_DATASOURCE_USERNAME=admin"
    echo "SPRING_DATASOURCE_PASSWORD=your-password"
    exit 1
fi

# JAR 파일 확인
if [ ! -f "$JAR_FILE" ]; then
    echo "❌ JAR 파일을 찾을 수 없습니다: $JAR_FILE"
    exit 1
fi

# 환경 변수 로드
echo "📋 환경 변수 로드 중..."
source "$ENV_FILE"

# 필수 환경 변수 확인
if [ -z "$SPRING_DATASOURCE_URL" ]; then
    echo "❌ SPRING_DATASOURCE_URL 환경 변수가 설정되지 않았습니다."
    exit 1
fi

if [ -z "$SPRING_DATASOURCE_USERNAME" ]; then
    echo "❌ SPRING_DATASOURCE_USERNAME 환경 변수가 설정되지 않았습니다."
    exit 1
fi

if [ -z "$SPRING_DATASOURCE_PASSWORD" ]; then
    echo "❌ SPRING_DATASOURCE_PASSWORD 환경 변수가 설정되지 않았습니다."
    exit 1
fi

# 애플리케이션 실행
echo "🚀 애플리케이션 시작 중..."
echo "📊 프로파일: $SPRING_PROFILES_ACTIVE"
echo "🔗 데이터베이스: ${SPRING_DATASOURCE_URL%%\?*}"
echo ""

java -jar "$JAR_FILE"
