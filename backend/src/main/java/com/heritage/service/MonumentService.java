package com.heritage.service;

import com.heritage.model.Monument;
import com.heritage.repository.MonumentRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
public class MonumentService {

    private final MonumentRepository monumentRepository;

    public Page<Monument> getAllMonuments(int page, int size, String sortBy) {
        Pageable pageable = PageRequest.of(page, size, Sort.by(sortBy).descending());
        return monumentRepository.findByIsPublishedTrue(pageable);
    }

    public Optional<Monument> getMonumentBySlug(String slug) {
        Optional<Monument> monument = monumentRepository.findBySlug(slug);
        monument.ifPresent(m -> monumentRepository.incrementViewCount(m.getId()));
        return monument;
    }

    public Optional<Monument> getMonumentById(Long id) {
        return monumentRepository.findById(id);
    }

    public Page<Monument> getMonumentsByCategory(Long categoryId, int page, int size) {
        Pageable pageable = PageRequest.of(page, size);
        return monumentRepository.findByCategoryIdAndIsPublishedTrue(categoryId, pageable);
    }

    public Page<Monument> searchMonuments(String query, int page, int size) {
        Pageable pageable = PageRequest.of(page, size);
        return monumentRepository.searchMonuments(query, pageable);
    }

    public List<Monument> getUnescoSites() {
        return monumentRepository.findByUnescoStatusTrueAndIsPublishedTrue();
    }

    public List<Monument> getTopMonuments(int limit) {
        Pageable pageable = PageRequest.of(0, limit);
        return monumentRepository.findTopByViews(pageable);
    }

    public List<Monument> getMonumentsByState(String state) {
        return monumentRepository.findByStateAndIsPublishedTrue(state);
    }

    @Transactional
    public Monument saveMonument(Monument monument) {
        return monumentRepository.save(monument);
    }

    @Transactional
    public void deleteMonument(Long id) {
        monumentRepository.deleteById(id);
    }

    public long countMonuments() {
        return monumentRepository.count();
    }
}
