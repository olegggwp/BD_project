-- ДАЙ ВСЕ ВИНО() Список вин в порядке убывания средней оценки
SELECT w.id, w.name, ws.average_rate
FROM wines w
JOIN wine_stats ws ON w.id = ws.wine_id
ORDER BY ws.average_rate DESC;

-- ЧТО ПИШУТ(wine_id) Все отзывы на конкретное вино
SELECT r.user_id, u.name AS user_name, r.review_text, r.review_rating
FROM reviews r
JOIN users u ON r.user_id = u.id
WHERE r.wine_id = :wine_id;

-- КАК ХВАЛЯТ(wine_id) Все отзывы на конкретное вино с оценкой 5
SELECT r.user_id, u.name AS user_name, r.review_text, r.review_rating
FROM reviews r
JOIN users u ON r.user_id = u.id
WHERE r.wine_id = :wine_id AND r.review_rating = 5;


-- ЗА ЧТО РУГАЮТ(wine_id) Все отзывы на конкретное вино с оценкой <= 2
SELECT r.user_id, u.name AS user_name, r.review_text, r.review_rating
FROM reviews r
JOIN users u ON r.user_id = u.id
WHERE r.wine_id = :wine_id AND r.review_rating <= 2;


-- НАСКОЛЬКО ОН СОМЕЛЬЕ(user_id) Число отзывов данного пользователя
SELECT COUNT(*) AS review_count
FROM reviews
WHERE user_id = :user_id;


-- ЧТО ОН ГОВОРИТ(user_id)
SELECT r.wine_id, w.name AS wine_name, r.review_text, r.review_rating, ws.average_rate, ws.cnt_reviews
FROM reviews r
JOIN wines w ON r.wine_id = w.id
JOIN wine_stats ws ON r.wine_id = ws.wine_id
WHERE r.user_id = :user_id;

-- ЕГО ВИШЛИСТ(user_id) Вишлист данного пользователя
SELECT uw.wishlist_item_id, w.id AS wine_id, w.name AS wine_name, wi.note, wi.date
FROM user_wine_wishlist uw
JOIN wishlist_items wi ON uw.wishlist_item_id = wi.id
JOIN wines w ON uw.wine_id = w.id
WHERE uw.user_id = :user_id;

