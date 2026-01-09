CREATE DATABASE worldofbooks_scraper
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE worldofbooks_scraper;
CREATE TABLE navigation (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  title VARCHAR(255) NOT NULL,
  slug VARCHAR(255) NOT NULL UNIQUE,
  last_scraped_at DATETIME,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
CREATE TABLE category (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  navigation_id BIGINT NOT NULL,
  parent_id BIGINT NULL,
  title VARCHAR(255) NOT NULL,
  slug VARCHAR(255) NOT NULL,
  product_count INT DEFAULT 0,
  last_scraped_at DATETIME,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  CONSTRAINT fk_category_navigation
    FOREIGN KEY (navigation_id) REFERENCES navigation(id)
    ON DELETE CASCADE,

  CONSTRAINT fk_category_parent
    FOREIGN KEY (parent_id) REFERENCES category(id)
    ON DELETE SET NULL,

  UNIQUE KEY uq_category_slug (slug)
);
CREATE TABLE product (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  source_id VARCHAR(255) NOT NULL,
  title VARCHAR(500) NOT NULL,
  author VARCHAR(255),
  price DECIMAL(10,2),
  currency CHAR(3) DEFAULT 'GBP',
  image_url TEXT,
  source_url TEXT NOT NULL,
  last_scraped_at DATETIME,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  UNIQUE KEY uq_product_source (source_id),
  UNIQUE KEY uq_product_url (source_url),
  INDEX idx_product_last_scraped (last_scraped_at)
);
CREATE TABLE product_category (
  product_id BIGINT NOT NULL,
  category_id BIGINT NOT NULL,

  PRIMARY KEY (product_id, category_id),

  CONSTRAINT fk_pc_product
    FOREIGN KEY (product_id) REFERENCES product(id)
    ON DELETE CASCADE,

  CONSTRAINT fk_pc_category
    FOREIGN KEY (category_id) REFERENCES category(id)
    ON DELETE CASCADE
);
CREATE TABLE product_detail (
  product_id BIGINT PRIMARY KEY,
  description LONGTEXT,
  specs JSON,
  publisher VARCHAR(255),
  publication_date DATE,
  isbn VARCHAR(50),
  ratings_avg DECIMAL(3,2),
  reviews_count INT DEFAULT 0,
  last_scraped_at DATETIME,

  CONSTRAINT fk_product_detail
    FOREIGN KEY (product_id) REFERENCES product(id)
    ON DELETE CASCADE
);
CREATE TABLE review (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  product_id BIGINT NOT NULL,
  author VARCHAR(255),
  rating TINYINT CHECK (rating BETWEEN 1 AND 5),
  text LONGTEXT,
  created_at DATETIME,

  CONSTRAINT fk_review_product
    FOREIGN KEY (product_id) REFERENCES product(id)
    ON DELETE CASCADE,

  INDEX idx_review_product (product_id)
);
CREATE TABLE product_recommendation (
  product_id BIGINT NOT NULL,
  recommended_product_id BIGINT NOT NULL,

  PRIMARY KEY (product_id, recommended_product_id),

  CONSTRAINT fk_pr_main
    FOREIGN KEY (product_id) REFERENCES product(id)
    ON DELETE CASCADE,

  CONSTRAINT fk_pr_recommended
    FOREIGN KEY (recommended_product_id) REFERENCES product(id)
    ON DELETE CASCADE
);
CREATE TABLE scrape_job (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  target_url TEXT NOT NULL,
  target_type ENUM('navigation','category','product') NOT NULL,
  status ENUM('pending','running','completed','failed') DEFAULT 'pending',
  started_at DATETIME,
  finished_at DATETIME,
  error_log TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  INDEX idx_scrape_status (status)
);
CREATE TABLE view_history (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  user_id BIGINT NULL,
  session_id VARCHAR(255),
  path_json JSON,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
