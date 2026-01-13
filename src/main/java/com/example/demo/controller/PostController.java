package com.example.demo.controller;

import com.example.demo.entity.Post;
import com.example.demo.service.PostService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller
@RequestMapping("/posts")
@RequiredArgsConstructor
public class PostController {

    private final PostService postService;
    
    // 게시글 목록 (검색 기능 포함)
    @GetMapping
    public String list(@RequestParam(required = false) String keyword,
                       @RequestParam(required = false, defaultValue = "titleContent") String searchType,
                       @RequestParam(required = false, defaultValue = "latest") String sortBy,
                       Model model) {
        if (keyword != null && !keyword.trim().isEmpty()) {
            model.addAttribute("posts", postService.searchPosts(keyword, searchType, sortBy));
            model.addAttribute("keyword", keyword);
            model.addAttribute("searchType", searchType);
        } else {
            model.addAttribute("posts", postService.getAllPosts(sortBy));
        }
        model.addAttribute("sortBy", sortBy);
        return "post/list";
    }
    
    // 글쓰기 폼
    @GetMapping("/write")
    public String writeForm(Model model) {
        model.addAttribute("post", new Post());
        return "post/write";
    }
    
    // 글쓰기 처리
    @PostMapping("/write")
    public String write(@ModelAttribute Post post, RedirectAttributes redirectAttributes) {
        postService.savePost(post);
        redirectAttributes.addFlashAttribute("message", "게시글이 작성되었습니다.");
        return "redirect:/posts";
    }
    
    // 게시글 읽기
    @GetMapping("/{id}")
    public String read(@PathVariable Long id, Model model) {
        postService.incrementViewCount(id);
        Post post = postService.getPostById(id)
                .orElseThrow(() -> new RuntimeException("게시글을 찾을 수 없습니다."));
        model.addAttribute("post", post);
        return "post/read";
    }
    
    // 수정하기 폼
    @GetMapping("/{id}/edit")
    public String editForm(@PathVariable Long id, Model model) {
        Post post = postService.getPostById(id)
                .orElseThrow(() -> new RuntimeException("게시글을 찾을 수 없습니다."));
        model.addAttribute("post", post);
        return "post/edit";
    }
    
    // 수정하기 처리
    @PostMapping("/{id}/edit")
    public String edit(@PathVariable Long id, 
                       @RequestParam String title,
                       @RequestParam String content,
                       RedirectAttributes redirectAttributes) {
        postService.updatePost(id, title, content);
        redirectAttributes.addFlashAttribute("message", "게시글이 수정되었습니다.");
        return "redirect:/posts/" + id;
    }
    
    // 삭제하기
    @PostMapping("/{id}/delete")
    public String delete(@PathVariable Long id, RedirectAttributes redirectAttributes) {
        postService.deletePost(id);
        redirectAttributes.addFlashAttribute("message", "게시글이 삭제되었습니다.");
        return "redirect:/posts";
    }
}
