package com.example.demo.service;

import com.example.demo.entity.Post;
import com.example.demo.repository.PostRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class PostService {
    
    private final PostRepository postRepository;
    
    public List<Post> getAllPosts(String sortBy) {
        return switch (sortBy != null ? sortBy : "latest") {
            case "popular" -> postRepository.findAllByOrderByViewCountDescIdDesc();
            case "views" -> postRepository.findAllByOrderByViewCountDesc();
            default -> postRepository.findAllByOrderByIdDesc();
        };
    }
    
    public List<Post> searchPosts(String keyword, String searchType, String sortBy) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return getAllPosts(sortBy);
        }
        
        keyword = keyword.trim();
        List<Post> results = switch (searchType) {
            case "title" -> postRepository.findByTitleContainingOrderByIdDesc(keyword);
            case "content" -> postRepository.findByContentContainingOrderByIdDesc(keyword);
            case "author" -> postRepository.findByAuthorContainingOrderByIdDesc(keyword);
            case "titleContent" -> postRepository.findByTitleOrContentContainingOrderByIdDesc(keyword);
            default -> postRepository.findAllByOrderByIdDesc();
        };
        
        // 검색 결과도 정렬 적용
        if ("popular".equals(sortBy) || "views".equals(sortBy)) {
            results.sort((a, b) -> {
                int viewCompare = b.getViewCount().compareTo(a.getViewCount());
                return viewCompare != 0 ? viewCompare : b.getId().compareTo(a.getId());
            });
        }
        
        return results;
    }
    
    public Optional<Post> getPostById(Long id) {
        return postRepository.findById(id);
    }
    
    @Transactional
    public void incrementViewCount(Long id) {
        Post post = postRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("게시글을 찾을 수 없습니다."));
        post.setViewCount(post.getViewCount() + 1);
        postRepository.save(post);
    }
    
    @Transactional
    public Post savePost(Post post) {
        return postRepository.save(post);
    }
    
    @Transactional
    public Post updatePost(Long id, String title, String content) {
        Post post = postRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("게시글을 찾을 수 없습니다."));
        post.setTitle(title);
        post.setContent(content);
        return postRepository.save(post);
    }
    
    @Transactional
    public void deletePost(Long id) {
        postRepository.deleteById(id);
    }
}
