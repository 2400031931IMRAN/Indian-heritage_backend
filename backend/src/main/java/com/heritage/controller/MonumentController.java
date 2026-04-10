package com.heritage.controller;

import com.heritage.model.Monument;
import com.heritage.service.MonumentService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/monuments")
@RequiredArgsConstructor
@CrossOrigin(origins = "${app.cors.allowed-origins}")
public class MonumentController {

    private final MonumentService monumentService;

    @GetMapping
    public ResponseEntity<Map<String, Object>> getAllMonuments(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "12") int size,
            @RequestParam(defaultValue = "createdAt") String sortBy) {

        Page<Monument> monuments = monumentService.getAllMonuments(page, size, sortBy);
        Map<String, Object> response = new HashMap<>();
        response.put("monuments", monuments.getContent());
        response.put("totalPages", monuments.getTotalPages());
        response.put("totalElements", monuments.getTotalElements());
        response.put("currentPage", page);
        return ResponseEntity.ok(response);
    }

    @GetMapping("/{slug}")
    public ResponseEntity<Monument> getMonumentBySlug(@PathVariable String slug) {
        return monumentService.getMonumentBySlug(slug)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @GetMapping("/category/{categoryId}")
    public ResponseEntity<Page<Monument>> getByCategory(
            @PathVariable Long categoryId,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "9") int size) {
        return ResponseEntity.ok(monumentService.getMonumentsByCategory(categoryId, page, size));
    }

    @GetMapping("/search")
    public ResponseEntity<Page<Monument>> searchMonuments(
            @RequestParam String query,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "9") int size) {
        return ResponseEntity.ok(monumentService.searchMonuments(query, page, size));
    }

    @GetMapping("/unesco")
    public ResponseEntity<List<Monument>> getUnescoSites() {
        return ResponseEntity.ok(monumentService.getUnescoSites());
    }

    @GetMapping("/popular")
    public ResponseEntity<List<Monument>> getPopularMonuments(
            @RequestParam(defaultValue = "6") int limit) {
        return ResponseEntity.ok(monumentService.getTopMonuments(limit));
    }

    @GetMapping("/state/{state}")
    public ResponseEntity<List<Monument>> getByState(@PathVariable String state) {
        return ResponseEntity.ok(monumentService.getMonumentsByState(state));
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'CONTENT_CREATOR')")
    public ResponseEntity<Monument> createMonument(@RequestBody Monument monument) {
        return ResponseEntity.ok(monumentService.saveMonument(monument));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'CONTENT_CREATOR')")
    public ResponseEntity<Monument> updateMonument(@PathVariable Long id, @RequestBody Monument monument) {
        monument.setId(id);
        return ResponseEntity.ok(monumentService.saveMonument(monument));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Void> deleteMonument(@PathVariable Long id) {
        monumentService.deleteMonument(id);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/stats")
    public ResponseEntity<Map<String, Object>> getStats() {
        Map<String, Object> stats = new HashMap<>();
        stats.put("totalMonuments", monumentService.countMonuments());
        stats.put("unescoCount", monumentService.getUnescoSites().size());
        return ResponseEntity.ok(stats);
    }
}
