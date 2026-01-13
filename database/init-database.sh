#!/bin/bash

# 데이터베이스 초기화 스크립트
# 사용법: ./init-database.sh

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}📊 데이터베이스 초기화 스크립트${NC}"
echo ""

# RDS 엔드포인트 입력
read -p "RDS 엔드포인트를 입력하세요 (예: your-db.region.rds.amazonaws.com): " RDS_ENDPOINT
if [ -z "$RDS_ENDPOINT" ]; then
    echo -e "${RED}❌ RDS 엔드포인트가 입력되지 않았습니다.${NC}"
    exit 1
fi

# 데이터베이스 이름 입력
read -p "데이터베이스 이름을 입력하세요 (기본값: boarddb): " DB_NAME
DB_NAME=${DB_NAME:-boarddb}

# 사용자 이름 입력
read -p "데이터베이스 사용자 이름을 입력하세요 (기본값: admin): " DB_USER
DB_USER=${DB_USER:-admin}

# 비밀번호 입력
read -sp "데이터베이스 비밀번호를 입력하세요: " DB_PASSWORD
echo ""

if [ -z "$DB_PASSWORD" ]; then
    echo -e "${RED}❌ 비밀번호가 입력되지 않았습니다.${NC}"
    exit 1
fi

# SQL 파일 경로
SQL_FILE="$(dirname "$0")/schema.sql"

if [ ! -f "$SQL_FILE" ]; then
    echo -e "${RED}❌ SQL 파일을 찾을 수 없습니다: $SQL_FILE${NC}"
    exit 1
fi

echo ""
echo -e "${YELLOW}⚠️  다음 작업을 수행합니다:${NC}"
echo "   - 데이터베이스: $DB_NAME"
echo "   - 호스트: $RDS_ENDPOINT"
echo "   - 사용자: $DB_USER"
echo ""
read -p "계속하시겠습니까? (y/N): " CONFIRM

if [ "$CONFIRM" != "y" ] && [ "$CONFIRM" != "Y" ]; then
    echo "취소되었습니다."
    exit 0
fi

echo ""
echo -e "${GREEN}🔄 테이블 생성 중...${NC}"

# MySQL 클라이언트로 SQL 실행
mysql -h "$RDS_ENDPOINT" -u "$DB_USER" -p"$DB_PASSWORD" "$DB_NAME" < "$SQL_FILE"

if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}✅ 데이터베이스 초기화가 완료되었습니다!${NC}"
    echo ""
    echo "생성된 테이블 확인:"
    mysql -h "$RDS_ENDPOINT" -u "$DB_USER" -p"$DB_PASSWORD" "$DB_NAME" -e "SHOW TABLES;"
    echo ""
    echo "posts 테이블 구조 확인:"
    mysql -h "$RDS_ENDPOINT" -u "$DB_USER" -p"$DB_PASSWORD" "$DB_NAME" -e "DESCRIBE posts;"
else
    echo ""
    echo -e "${RED}❌ 데이터베이스 초기화 중 오류가 발생했습니다.${NC}"
    echo "연결 정보와 권한을 확인하세요."
    exit 1
fi
