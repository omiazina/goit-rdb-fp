/* =========================================================
   FINAL SQL PROJECT: PANDEMIC DATA
   DB: MySQL
   ========================================================= */

/* -------------------------
   1. Створення схеми
   ------------------------- */
CREATE SCHEMA pandemic;
USE pandemic;

SELECT * FROM pandemic.infectious_cases;

SELECT COUNT(*) AS total_rows
FROM infectious_cases;

/* ---------------------------------------------------------
   2. Нормалізація даних (до 3НФ)
   --------------------------------------------------------- */

/* 2.1 Таблиця сутностей (Entity + Code) */
CREATE TABLE entities (
    entity_id INT AUTO_INCREMENT PRIMARY KEY,
    entity VARCHAR(255) NOT NULL,
    code VARCHAR(10)
);

/* 2.2 Заповнення таблиці сутностей */
INSERT INTO entities (entity, code)
    SELECT DISTINCT Entity, Code
    FROM infectious_cases;

/* 2.3 Нормалізована таблиця випадків */
CREATE TABLE infectious_cases_norm (
    case_id INT AUTO_INCREMENT PRIMARY KEY,
    entity_id INT,
    Year INT,
    Number_yaws VARCHAR(50),
    polio_cases VARCHAR(50),
    cases_guinea_worm VARCHAR(50),
    Number_rabies VARCHAR(50),
    Number_malaria VARCHAR(50),
    Number_hiv VARCHAR(50),
    Number_tuberculosis VARCHAR(50),
    Number_smallpox VARCHAR(50),
    Number_cholera_cases VARCHAR(50),
    FOREIGN KEY (entity_id) REFERENCES entities(entity_id)
);

/* 2.4 Заповнення нормалізованої таблиці */
INSERT INTO infectious_cases_norm
SELECT
    NULL,
    e.entity_id,
    ic.Year,
    ic.Number_yaws,
    ic.polio_cases,
    ic.cases_guinea_worm,
    ic.Number_rabies,
    ic.Number_malaria,
    ic.Number_hiv,
    ic.Number_tuberculosis,
    ic.Number_smallpox,
    ic.Number_cholera_cases
FROM infectious_cases ic
JOIN entities e
  ON ic.Entity = e.entity
 AND (ic.Code = e.code OR (ic.Code IS NULL AND e.code IS NULL));

/* ---------------------------------------------------------
   3. Аналіз даних: Number_rabies
   --------------------------------------------------------- */
SELECT
    e.entity,
    e.code,
    AVG(CAST(ic.Number_rabies AS DECIMAL(12,4))) AS avg_rabies,
    MIN(CAST(ic.Number_rabies AS DECIMAL(12,4))) AS min_rabies,
    MAX(CAST(ic.Number_rabies AS DECIMAL(12,4))) AS max_rabies,
    SUM(CAST(ic.Number_rabies AS DECIMAL(12,4))) AS sum_rabies
FROM infectious_cases_norm ic
JOIN entities e ON ic.entity_id = e.entity_id
WHERE ic.Number_rabies <> ''
GROUP BY e.entity, e.code
ORDER BY avg_rabies DESC
LIMIT 10;


/* ---------------------------------------------------------
   4. Побудова колонок з датами та різницею в роках
   --------------------------------------------------------- */
SELECT
    Year,
    STR_TO_DATE(CONCAT(Year, '-01-01'), '%Y-%m-%d') AS year_start_date,
    CURDATE() AS today_date,
    TIMESTAMPDIFF(
        YEAR,
        STR_TO_DATE(CONCAT(Year, '-01-01'), '%Y-%m-%d'),
        CURDATE()
    ) AS year_diff
FROM infectious_cases;

/* ---------------------------------------------------------
   5. Власна SQL-функція
   --------------------------------------------------------- */
DELIMITER //

CREATE FUNCTION years_difference(input_year INT)
RETURNS INT
DETERMINISTIC
BEGIN
    RETURN TIMESTAMPDIFF(
        YEAR,
        STR_TO_DATE(CONCAT(input_year, '-01-01'), '%Y-%m-%d'),
        CURDATE()
    );
END//

DELIMITER ;

SELECT
    Year,
    years_difference(Year) AS years_diff
FROM infectious_cases_norm;


