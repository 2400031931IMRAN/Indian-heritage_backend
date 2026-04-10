-- ============================================================
-- INDIA HERITAGE EXPLORER - MySQL Database Schema
-- ============================================================

CREATE DATABASE IF NOT EXISTS india_heritage;
USE india_heritage;

-- Users table
CREATE TABLE users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(100) NOT NULL UNIQUE,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('ADMIN', 'CULTURAL_ENTHUSIAST', 'CONTENT_CREATOR', 'TOUR_GUIDE') DEFAULT 'CULTURAL_ENTHUSIAST',
    full_name VARCHAR(200),
    profile_image_url VARCHAR(500),
    bio TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Categories for heritage content
CREATE TABLE categories (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    slug VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    icon VARCHAR(100),
    color_hex VARCHAR(7),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Monuments / Heritage Sites
CREATE TABLE monuments (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    slug VARCHAR(200) NOT NULL UNIQUE,
    short_description VARCHAR(500),
    full_description LONGTEXT,
    location_name VARCHAR(200),
    state VARCHAR(100),
    city VARCHAR(100),
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    built_year INT,
    built_by VARCHAR(200),
    dynasty VARCHAR(150),
    architectural_style VARCHAR(200),
    category_id BIGINT,
    entry_fee_indian DECIMAL(10, 2),
    entry_fee_foreign DECIMAL(10, 2),
    visiting_hours VARCHAR(200),
    best_time_to_visit VARCHAR(200),
    cover_image_url VARCHAR(500),
    unesco_status BOOLEAN DEFAULT FALSE,
    is_published BOOLEAN DEFAULT TRUE,
    views_count INT DEFAULT 0,
    created_by BIGINT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(id),
    FOREIGN KEY (created_by) REFERENCES users(id)
);

-- Monument Images Gallery
CREATE TABLE monument_images (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    monument_id BIGINT NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    caption VARCHAR(300),
    is_primary BOOLEAN DEFAULT FALSE,
    display_order INT DEFAULT 0,
    FOREIGN KEY (monument_id) REFERENCES monuments(id) ON DELETE CASCADE
);

-- Virtual Tours
CREATE TABLE virtual_tours (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    monument_id BIGINT NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    duration_minutes INT,
    difficulty_level ENUM('EASY', 'MEDIUM', 'ADVANCED') DEFAULT 'EASY',
    tour_guide_id BIGINT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (monument_id) REFERENCES monuments(id),
    FOREIGN KEY (tour_guide_id) REFERENCES users(id)
);

-- Tour Stops / Waypoints
CREATE TABLE tour_stops (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    tour_id BIGINT NOT NULL,
    stop_number INT NOT NULL,
    title VARCHAR(200),
    description TEXT,
    image_url VARCHAR(500),
    audio_url VARCHAR(500),
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    FOREIGN KEY (tour_id) REFERENCES virtual_tours(id) ON DELETE CASCADE
);

-- Cultural Articles
CREATE TABLE articles (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(300) NOT NULL,
    slug VARCHAR(300) NOT NULL UNIQUE,
    excerpt VARCHAR(500),
    content LONGTEXT NOT NULL,
    cover_image_url VARCHAR(500),
    author_id BIGINT,
    category_id BIGINT,
    tags JSON,
    is_published BOOLEAN DEFAULT FALSE,
    is_featured BOOLEAN DEFAULT FALSE,
    views_count INT DEFAULT 0,
    read_time_minutes INT,
    published_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (author_id) REFERENCES users(id),
    FOREIGN KEY (category_id) REFERENCES categories(id)
);

-- Comments
CREATE TABLE comments (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    monument_id BIGINT,
    article_id BIGINT,
    parent_id BIGINT,
    content TEXT NOT NULL,
    is_approved BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (monument_id) REFERENCES monuments(id),
    FOREIGN KEY (article_id) REFERENCES articles(id),
    FOREIGN KEY (parent_id) REFERENCES comments(id)
);

-- User Favorites / Bookmarks
CREATE TABLE user_favorites (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    monument_id BIGINT,
    article_id BIGINT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (monument_id) REFERENCES monuments(id),
    FOREIGN KEY (article_id) REFERENCES articles(id)
);

-- Tour Enrollments
CREATE TABLE tour_enrollments (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    tour_id BIGINT NOT NULL,
    enrolled_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP NULL,
    progress_percent INT DEFAULT 0,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (tour_id) REFERENCES virtual_tours(id)
);

-- Quizzes
CREATE TABLE quizzes (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    monument_id BIGINT,
    article_id BIGINT,
    title VARCHAR(200) NOT NULL,
    created_by BIGINT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (monument_id) REFERENCES monuments(id),
    FOREIGN KEY (article_id) REFERENCES articles(id),
    FOREIGN KEY (created_by) REFERENCES users(id)
);

CREATE TABLE quiz_questions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    quiz_id BIGINT NOT NULL,
    question TEXT NOT NULL,
    option_a VARCHAR(300),
    option_b VARCHAR(300),
    option_c VARCHAR(300),
    option_d VARCHAR(300),
    correct_option CHAR(1),
    explanation TEXT,
    FOREIGN KEY (quiz_id) REFERENCES quizzes(id) ON DELETE CASCADE
);

-- ============================================================
-- SEED DATA
-- ============================================================

INSERT INTO categories (name, slug, description, icon, color_hex) VALUES
('Mughal Architecture', 'mughal', 'Magnificent structures from the Mughal Empire', 'mosque', '#C9A227'),
('Ancient Temples', 'temples', 'Sacred Hindu and Buddhist temples', 'temple', '#E05A2B'),
('Forts & Palaces', 'forts-palaces', 'Majestic royal forts and palaces', 'castle', '#8B4513'),
('UNESCO World Heritage', 'unesco', 'UNESCO-recognized heritage sites', 'star', '#1A6B3A'),
('Folk & Culture', 'folk-culture', 'Indian folk arts, music, and traditions', 'music', '#7B2D8B'),
('Buddhist Heritage', 'buddhist', 'Buddhist monasteries and stupas', 'peace', '#FF9500');

INSERT INTO users (username, email, password_hash, role, full_name) VALUES
('admin', 'admin@indiaheritage.com', '$2a$10$placeholder', 'ADMIN', 'Admin User'),
('guide_raj', 'raj@indiaheritage.com', '$2a$10$placeholder', 'TOUR_GUIDE', 'Rajesh Kumar'),
('creator_priya', 'priya@indiaheritage.com', '$2a$10$placeholder', 'CONTENT_CREATOR', 'Priya Sharma');

INSERT INTO monuments (name, slug, short_description, state, city, latitude, longitude, built_year, built_by, dynasty, architectural_style, category_id, unesco_status, cover_image_url, created_by) VALUES
('Taj Mahal', 'taj-mahal', 'An ivory-white marble mausoleum on the right bank of the river Yamuna, a UNESCO World Heritage Site.', 'Uttar Pradesh', 'Agra', 27.1751, 78.0421, 1653, 'Shah Jahan', 'Mughal Empire', 'Mughal Architecture', 1, TRUE, 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/1d/Taj_Mahal_%28Edited%29.jpeg/1200px-Taj_Mahal_%28Edited%29.jpeg', 1),
('Red Fort', 'red-fort', 'Historic fortress in Old Delhi, served as the main residence of Mughal emperors.', 'Delhi', 'New Delhi', 28.6562, 77.2410, 1648, 'Shah Jahan', 'Mughal Empire', 'Mughal Architecture', 1, TRUE, 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/9b/Lal_Qila%2C_Old_Delhi_2022.jpg/1200px-Lal_Qila%2C_Old_Delhi_2022.jpg', 1),
('Hampi', 'hampi', 'Ruins of the last great Hindu kingdom of Vijayanagara, a UNESCO World Heritage Site.', 'Karnataka', 'Hampi', 15.3350, 76.4620, 1336, 'Harihara I', 'Vijayanagara Empire', 'Dravidian Architecture', 4, TRUE, 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/5e/Virupaksha_temple_Hampi.jpg/1200px-Virupaksha_temple_Hampi.jpg', 1),
('Khajuraho Temples', 'khajuraho', 'Group of Hindu & Jain temples famous for their nagara-style architectural symbolism.', 'Madhya Pradesh', 'Khajuraho', 24.8318, 79.9199, 950, 'Chandela Dynasty', 'Chandela Dynasty', 'Nagara Architecture', 2, TRUE, 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/4c/Kandariya_mahadeva.jpg/1200px-Kandariya_mahadeva.jpg', 1),
('Mehrangarh Fort', 'mehrangarh', 'One of the largest forts in India, overlooking the blue city of Jodhpur.', 'Rajasthan', 'Jodhpur', 26.2977, 73.0189, 1459, 'Rao Jodha', 'Rathore Clan', 'Rajputana Architecture', 3, FALSE, 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/72/Mehrangarh_Fort%2C_Jodhpur%2C_Rajasthan%2C_India_%28September_2019%29.jpg/1200px-Mehrangarh_Fort%2C_Jodhpur%2C_Rajasthan%2C_India_%28September_2019%29.jpg', 1);

INSERT INTO articles (title, slug, excerpt, content, author_id, category_id, is_published, is_featured, read_time_minutes) VALUES
('The Golden Legacy of Mughal Architecture', 'mughal-architecture-legacy', 'Explore how Mughal emperors transformed Indian architecture forever.', '<p>The Mughal Empire left an indelible mark on Indian architecture...</p>', 3, 1, TRUE, TRUE, 8),
('Discovering the Secrets of Hampi', 'secrets-of-hampi', 'Journey through the ruins of the Vijayanagara Empire.', '<p>Hidden among the boulders of Karnataka lies a world once magnificent...</p>', 3, 4, TRUE, FALSE, 6);
