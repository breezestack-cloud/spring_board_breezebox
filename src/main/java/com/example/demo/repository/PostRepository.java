package com.example.demo.repository;

import com.example.demo.entity.Post;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface PostRepository extends JpaRepository<Post, Long> {
    List<Post> findAllByOrderByIdDesc();
    
    // 제목으로 검색
    List<Post> findByTitleContainingOrderByIdDesc(String keyword);
    
    // 내용으로 검색
    List<Post> findByContentContainingOrderByIdDesc(String keyword);
    
    // 작성자로 검색
    List<Post> findByAuthorContainingOrderByIdDesc(String keyword);
    
    // 제목 또는 내용으로 검색
    @Query("SELECT p FROM Post p WHERE p.title LIKE %:keyword% OR p.content LIKE %:keyword% ORDER BY p.id DESC")
    List<Post> findByTitleOrContentContainingOrderByIdDesc(@Param("keyword") String keyword);
    
    // 조회수 순으로 정렬 (인기순)
    List<Post> findAllByOrderByViewCountDesc();
    
    // 조회수와 최신순 혼합 정렬
    @Query("SELECT p FROM Post p ORDER BY p.viewCount DESC, p.id DESC")
    List<Post> findAllByOrderByViewCountDescIdDesc();
}
