# 데이터베이스 스키마

## 테이블 생성 방법

### 1. RDS MySQL에 직접 연결하여 실행

```bash
# MySQL 클라이언트로 RDS 연결
mysql -h your-rds-endpoint.region.rds.amazonaws.com -u admin -p boarddb

# SQL 파일 실행
source schema.sql
```

또는:

```bash
mysql -h your-rds-endpoint.region.rds.amazonaws.com -u admin -p boarddb < schema.sql
```

### 2. AWS RDS Query Editor 사용

1. AWS 콘솔 → RDS → 데이터베이스 선택
2. "Query Editor" 클릭
3. `schema.sql` 파일의 내용을 복사하여 실행

### 3. 애플리케이션에서 자동 생성 (개발 환경)

`application-prod.properties`에서:
```properties
spring.jpa.hibernate.ddl-auto=update
```

이 설정으로 애플리케이션 시작 시 자동으로 테이블이 생성됩니다.

## 테이블 구조

### posts 테이블

| 컬럼명 | 타입 | 제약조건 | 설명 |
|--------|------|----------|------|
| id | BIGINT | PRIMARY KEY, AUTO_INCREMENT | 게시글 ID |
| title | VARCHAR(200) | NOT NULL | 제목 |
| content | TEXT | NOT NULL | 내용 |
| author | VARCHAR(50) | NOT NULL | 작성자 |
| created_at | DATETIME | NOT NULL, DEFAULT CURRENT_TIMESTAMP | 작성일시 |
| updated_at | DATETIME | NULL, ON UPDATE CURRENT_TIMESTAMP | 수정일시 |
| view_count | BIGINT | NOT NULL, DEFAULT 0 | 조회수 |

## 인덱스

1. **idx_created_at**: 작성일시 기준 정렬 최적화
2. **idx_view_count**: 조회수 기준 정렬 최적화
3. **idx_author**: 작성자 검색 최적화
4. **ft_title_content**: 제목+내용 전체텍스트 검색 인덱스

## 주의사항

- 프로덕션 환경에서는 `ddl-auto=none` 또는 `ddl-auto=validate` 사용 권장
- 테이블 생성 후에는 `schema.sql`을 사용하여 수동으로 관리하는 것이 안전합니다
- 백업을 정기적으로 수행하세요
