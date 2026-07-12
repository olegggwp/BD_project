CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    passHash VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL
);

CREATE TABLE regions (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    annotation TEXT NOT NULL DEFAULT ''
);

CREATE TABLE wineries (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    info TEXT NOT NULL DEFAULT '',
    region_id INTEGER NOT NULL,
    FOREIGN KEY (region_id) REFERENCES regions(id)
);

CREATE TABLE grapes (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    annotation TEXT NOT NULL DEFAULT ''
);

-- CREATE TABLE wines (
--     id SERIAL PRIMARY KEY,
--     name VARCHAR(200) NOT NULL,
--     annotation TEXT NOT NULL DEFAULT '',
--     winery_id INTEGER NOT NULL,
--     FOREIGN KEY (winery_id) REFERENCES wineries(id)
-- );
CREATE TABLE wines (
    id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    annotation TEXT NOT NULL DEFAULT '',
    winery_id INTEGER NOT NULL,
    wine_type VARCHAR(20) NOT NULL CHECK (wine_type IN ('игристое', 'крепленое', 'портвейн')),
    color VARCHAR(20) CHECK (color IS NULL OR color IN ('белое', 'красное', 'розовое')),
    sugar REAL,
    gas_percent REAL CHECK (gas_percent >= 0 AND gas_percent <= 100),
    additional_alcohol_source TEXT,
    exposure_region_id INTEGER,
    container_type TEXT,
    FOREIGN KEY (winery_id) REFERENCES wineries(id),
    FOREIGN KEY (exposure_region_id) REFERENCES regions(id)
);



CREATE TABLE reviews (
    user_id INTEGER NOT NULL,
    wine_id INTEGER NOT NULL,
    review_text TEXT NOT NULL DEFAULT '',
    review_rating INTEGER NOT NULL CHECK (review_rating >= 1 AND review_rating <= 5),
    PRIMARY KEY (user_id, wine_id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (wine_id) REFERENCES wines(id)
);

CREATE TABLE wishlist_items (
    id SERIAL PRIMARY KEY,
    note TEXT NOT NULL DEFAULT '',
    date DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE user_wine_wishlist (
    user_id INTEGER NOT NULL,
    wine_id INTEGER NOT NULL,
    wishlist_item_id INTEGER NOT NULL UNIQUE,
    PRIMARY KEY (user_id, wine_id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (wine_id) REFERENCES wines(id),
    FOREIGN KEY (wishlist_item_id) REFERENCES wishlist_items(id)
);

CREATE TABLE wine_grape (
    wine_id INTEGER NOT NULL,
    grape_id INTEGER NOT NULL,
    PRIMARY KEY (wine_id, grape_id),
    FOREIGN KEY (wine_id) REFERENCES wines(id),
    FOREIGN KEY (grape_id) REFERENCES grapes(id)
);

CREATE TABLE wine_stats (
    wine_id INTEGER PRIMARY KEY NOT NULL,
    average_rate REAL NOT NULL DEFAULT 3 CHECK (average_rate >= 1 AND average_rate <= 5),
    cnt_reviews INTEGER NOT NULL DEFAULT 0 CHECK (cnt_reviews >= 0),
    sum_reviews INTEGER NOT NULL DEFAULT 0 CHECK (cnt_reviews >= 0),
    FOREIGN KEY (wine_id) REFERENCES wines(id)
);
