package com.heritage.model;

import jakarta.persistence.*;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@Entity
@Table(name = "monuments")
public class Monument {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 200)
    private String name;

    @Column(nullable = false, unique = true)
    private String slug;

    @Column(name = "short_description", length = 500)
    private String shortDescription;

    @Column(name = "full_description", columnDefinition = "LONGTEXT")
    private String fullDescription;

    @Column(name = "location_name")
    private String locationName;

    private String state;
    private String city;

    private Double latitude;
    private Double longitude;

    @Column(name = "built_year")
    private Integer builtYear;

    @Column(name = "built_by")
    private String builtBy;

    private String dynasty;

    @Column(name = "architectural_style")
    private String architecturalStyle;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "category_id")
    private Category category;

    @Column(name = "entry_fee_indian", precision = 10, scale = 2)
    private BigDecimal entryFeeIndian;

    @Column(name = "entry_fee_foreign", precision = 10, scale = 2)
    private BigDecimal entryFeeForeign;

    @Column(name = "visiting_hours")
    private String visitingHours;

    @Column(name = "best_time_to_visit")
    private String bestTimeToVisit;

    @Column(name = "cover_image_url", length = 500)
    private String coverImageUrl;

    @Column(name = "unesco_status")
    private Boolean unescoStatus = false;

    @Column(name = "is_published")
    private Boolean isPublished = true;

    @Column(name = "views_count")
    private Integer viewsCount = 0;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "created_by")
    private User createdBy;

    @Column(name = "created_at")
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }
}
