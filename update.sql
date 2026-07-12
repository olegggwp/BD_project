CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- READ COMMITTED
CREATE OR REPLACE FUNCTION RegisterUser(
    IN p_name VARCHAR,
    IN p_email VARCHAR,
    IN p_password TEXT
)
RETURNS BOOLEAN
LANGUAGE plpgsql
AS $$
DECLARE
    password_hash TEXT;
    user_exists BOOLEAN;
BEGIN
    SELECT EXISTS (
        SELECT 1
        FROM users
        WHERE email = p_email
    )
    INTO user_exists;

    IF user_exists THEN
        RETURN FALSE;
    END IF;

    password_hash := crypt(p_password, gen_salt('bf'));

    INSERT INTO users (name, email, passHash)
    VALUES (p_name, p_email, password_hash);

    RETURN TRUE;
END;
$$;

-- READ COMMITTED
CREATE OR REPLACE FUNCTION ValidateUser(
    p_email TEXT,
    p_password TEXT
)
RETURNS BOOLEAN
LANGUAGE sql
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM users
        WHERE email = p_email
          AND passHash = crypt(p_password, passHash)
    );
$$;



CREATE OR REPLACE FUNCTION update_wine_stats_after_review()
RETURNS TRIGGER AS $$
DECLARE
    new_cnt INTEGER;
    new_sum INTEGER;
    new_avg REAL;
    wine_exists BOOLEAN;
BEGIN
    SELECT EXISTS (
        SELECT 1 FROM wine_stats WHERE wine_id = NEW.wine_id
    ) INTO wine_exists;

    IF wine_exists THEN
        new_cnt := (SELECT cnt_reviews FROM wine_stats WHERE wine_id = NEW.wine_id) + 1;
        new_sum := (SELECT sum_reviews FROM wine_stats WHERE wine_id = NEW.wine_id) + NEW.review_rating;
        new_avg := new_sum::REAL / new_cnt;

        UPDATE wine_stats
        SET
            cnt_reviews = new_cnt,
            sum_reviews = new_sum,
            average_rate = new_avg
        WHERE wine_id = NEW.wine_id;
    ELSE
        INSERT INTO wine_stats (wine_id, cnt_reviews, sum_reviews, average_rate)
        VALUES (NEW.wine_id, 1, NEW.review_rating, NEW.review_rating);
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION update_wine_stats_after_review_delete()
RETURNS TRIGGER AS $$
DECLARE
    old_cnt INTEGER;
    old_sum INTEGER;
    old_avg REAL;
    wine_exists BOOLEAN;
BEGIN
    SELECT EXISTS (
        SELECT 1 FROM wine_stats WHERE wine_id = OLD.wine_id
    ) INTO wine_exists;

    IF wine_exists THEN
        old_cnt := (SELECT cnt_reviews FROM wine_stats WHERE wine_id = OLD.wine_id);
        old_sum := (SELECT sum_reviews FROM wine_stats WHERE wine_id = OLD.wine_id);

        IF old_cnt > 1 THEN
            UPDATE wine_stats
            SET
                cnt_reviews = old_cnt - 1,
                sum_reviews = old_sum - OLD.review_rating,
                average_rate = (old_sum - OLD.review_rating)::REAL / (old_cnt - 1)
            WHERE wine_id = OLD.wine_id;
        ELSE
            UPDATE wine_stats
            SET
                cnt_reviews = 0,
                sum_reviews = 0,
                average_rate = 3
            WHERE wine_id = OLD.wine_id;
        END IF;
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;



CREATE OR REPLACE TRIGGER trigger_update_wine_stats_after_review
AFTER INSERT ON reviews
FOR EACH ROW
EXECUTE FUNCTION update_wine_stats_after_review();

CREATE OR REPLACE TRIGGER trigger_update_wine_stats_after_review_delete
AFTER DELETE ON reviews
FOR EACH ROW
EXECUTE FUNCTION update_wine_stats_after_review_delete();


-- добавить вино в вишлист
-- READ COMMITED
CREATE OR REPLACE FUNCTION add_wine_to_wishlist(
    p_email TEXT,
    p_password TEXT,
    p_wine_id INTEGER,
    p_note TEXT DEFAULT ''
) RETURNS VOID AS $$
DECLARE
    v_user_id INTEGER;
    v_wine_exists BOOLEAN;
    v_wishlist_item_id INTEGER;
BEGIN
    IF NOT ValidateUser(p_email, p_password) THEN
        RAISE EXCEPTION 'Неправильный email или пароль';
    END IF;

    v_user_id := (SELECT id FROM users WHERE email = p_email);

    INSERT INTO wishlist_items (note, date)
    VALUES (p_note, CURRENT_DATE)
    RETURNING id INTO v_wishlist_item_id;

    INSERT INTO user_wine_wishlist (user_id, wine_id, wishlist_item_id)
    VALUES (v_user_id, p_wine_id, v_wishlist_item_id);
END;
$$ LANGUAGE plpgsql;

-- ДОБАВИТЬ В ВИШЛИСТ(:email, :password, :wine_id, :text)
SELECT add_wine_to_wishlist(:email, :password, :wine_id, :text);


-- ДОБАВИТЬ ОТЗЫВ(:email, :password, :wine_id, :text, :review_rating)
WITH user_check AS (
    SELECT id AS user_id
    FROM users
    WHERE email = :email
      AND passHash = crypt(:password, passHash)
)
INSERT INTO reviews (user_id, wine_id, review_text, review_rating)
SELECT uc.user_id, :wine_id, :text, :review_rating
FROM user_check uc
WHERE uc.user_id IS NOT NULL;


-- ЗАРЕГИСТРИРОВАТЬ ПОЛЬЗОВАТЕЛЯ
SELECT RegisterUser(:name, :email, :password);s