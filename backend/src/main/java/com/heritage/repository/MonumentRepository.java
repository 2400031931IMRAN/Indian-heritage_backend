package com.heritage.repository;

import com.heritage.model.Monument;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface MonumentRepository extends JpaRepository<Monument, Long> {

    Optional<Monument> findBySlug(String slug);

    Page<Monument> findByIsPublishedTrue(Pageable pageable);

    Page<Monument> findByCategoryIdAndIsPublishedTrue(Long categoryId, Pageable pageable);

    List<Monument> findByUnescoStatusTrueAndIsPublishedTrue();

    @Query("SELECT m FROM Monument m WHERE m.isPublished = true AND " +
           "(LOWER(m.name) LIKE LOWER(CONCAT('%', :query, '%')) OR " +
           "LOWER(m.state) LIKE LOWER(CONCAT('%', :query, '%')) OR " +
           "LOWER(m.city) LIKE LOWER(CONCAT('%', :query, '%')) OR " +
           "LOWER(m.dynasty) LIKE LOWER(CONCAT('%', :query, '%')))")
    Page<Monument> searchMonuments(@Param("query") String query, Pageable pageable);

    @Query("SELECT m FROM Monument m WHERE m.isPublished = true ORDER BY m.viewsCount DESC")
    List<Monument> findTopByViews(Pageable pageable);

    @Modifying
    @Query("UPDATE Monument m SET m.viewsCount = m.viewsCount + 1 WHERE m.id = :id")
    void incrementViewCount(@Param("id") Long id);

    List<Monument> findByStateAndIsPublishedTrue(String state);
}
