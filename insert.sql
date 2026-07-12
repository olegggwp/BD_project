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


SELECT RegisterUser('Oleg','oleg@e.com','1234');
SELECT RegisterUser('Slava','slava@e.com','1234');
SELECT RegisterUser('Slava','oltg@e.com','poiu');
SELECT RegisterUser('Igor Sergey Ya','oleg@g.com','isya');


INSERT INTO regions (name, annotation) VALUES
('бордо', 'Французский регион, известный купажными красными винами'),
('тускани', 'Итальянский регион, родина Санджовезе'),
('напа вали', 'Калифорнийский регион с фокусом на Каберне Совиньон'),
('риота', 'Испанский регион ылвадвылаодвылвыадвылтадлвытадвылтадылвтадт');

INSERT INTO wineries (name, info, region_id) VALUES
('шате морго', 'самый крутой', 1),
('антинори', 'Семейная винодельня ', 2),
('выадовдлыа', 'ноунейм', 3),
('маркиз', 'классический производитель', 4);

INSERT INTO grapes (name, annotation) VALUES
('Cabernet Sauvignon', 'Танины, чёрная смородина, высокая структура'),
('Merlot', 'Мягкость, слива, округлость'),
('Sangiovese', 'Кислотность, вишня, травяные ноты'),
('Tempranillo', 'Красные ягоды, кожа, специи'),
('Petit Verdot', 'Цвет, танины, структура в купажах');

INSERT INTO wines (name, annotation, winery_id) VALUES
('Château Margaux 2015', 'Элегантное выдержанное красное вино', 1),
('Tignanello 2018', 'Супертосканское вино на основе Санджовезе', 2),
('Opus One 2016', 'Культовый бордоский стиль из Напы', 3),
('Barón de Chirel 2017', 'Современная интерпретация Риохи', 4),
('Experimental Blend X', 'Лимитированный экспериментальный купаж', 3);

INSERT INTO wine_grape (wine_id, grape_id) VALUES
(1, 1),
(1, 2),
(1, 5),
(2, 3),
(3, 1),
(3, 2),
(3, 5),
(4, 4),
(5, 1),
(5, 3),
(5, 4);

INSERT INTO reviews (user_id, wine_id, review_text, review_rating) VALUES
(1, 1, 'Идеальный баланс и длинное послевкусие', 5.00),
(2, 1, 'Отличное, но требует декантации', 4.50),
(1, 2, 'Яркая кислотность, гастрономичное', 4.00),
(3, 2, 'Не мой стиль, слишком резкое', 2.50),
(2, 3, 'Мощное и концентрированное вино', 4.80),
(4, 3, 'Слишком дорого для своего профиля', 3.00),
(3, 4, 'Классическая Риоха, приятно удивлён', 4.20),
(4, 5, 'Эксперимент не удался', 1.00);

SELECT add_wine_to_wishlist('oleg@e.com', '1234', 1, '');
SELECT add_wine_to_wishlist('oleg@e.com', '1234', 4, '');
SELECT add_wine_to_wishlist('oleg@e.com', '1234', 5, '');