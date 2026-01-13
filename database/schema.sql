-- 게시판 데이터베이스 스키마
-- MySQL 8.0 이상 버전용

-- 데이터베이스 생성 (필요한 경우)
-- CREATE DATABASE IF NOT EXISTS boarddb CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
-- USE boarddb;

-- 게시글 테이블
CREATE TABLE IF NOT EXISTS posts (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '게시글 ID',
    title VARCHAR(200) NOT NULL COMMENT '제목',
    content TEXT NOT NULL COMMENT '내용',
    author VARCHAR(50) NOT NULL COMMENT '작성자',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '작성일시',
    updated_at DATETIME NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '수정일시',
    view_count BIGINT NOT NULL DEFAULT 0 COMMENT '조회수',
    INDEX idx_created_at (created_at DESC) COMMENT '작성일시 인덱스',
    INDEX idx_view_count (view_count DESC) COMMENT '조회수 인덱스',
    INDEX idx_author (author) COMMENT '작성자 인덱스',
    FULLTEXT INDEX ft_title_content (title, content) COMMENT '제목+내용 전체텍스트 검색 인덱스'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='게시글 테이블';

-- 초기 데이터 삽입 (선택사항)
-- INSERT INTO posts (title, content, author, view_count) VALUES
-- ('환영합니다', '게시판에 오신 것을 환영합니다!', '관리자', 0),
-- ('사용 가이드', '게시판 사용 방법을 안내합니다.', '관리자', 0);
