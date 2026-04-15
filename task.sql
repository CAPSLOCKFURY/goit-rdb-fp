CREATE SCHEMA IF NOT EXISTS pandemic;

USE pandemic;

-- p2
CREATE TABLE IF NOT EXISTS entities (
                                        id INT AUTO_INCREMENT PRIMARY KEY,
                                        entity VARCHAR(255) NOT NULL,
                                        code VARCHAR(50)
);

INSERT INTO entities (entity, code)
SELECT DISTINCT Entity, Code
FROM infectious_cases;

CREATE TABLE IF NOT EXISTS normalized_cases (
                                                id INT AUTO_INCREMENT PRIMARY KEY,
                                                entity_id INT NOT NULL,
                                                year INT,
                                                number_yaws DOUBLE,
                                                polio_cases DOUBLE,
                                                cases_guinea_worm DOUBLE,
                                                number_rabies DOUBLE,
                                                number_malaria DOUBLE,
                                                number_hiv DOUBLE,
                                                number_tuberculosis DOUBLE,
                                                number_smallpox DOUBLE,
                                                number_cholera_cases DOUBLE,
                                                FOREIGN KEY (entity_id) REFERENCES entities(id)
);

INSERT INTO normalized_cases (
    entity_id, year, number_yaws, polio_cases, cases_guinea_worm,
    number_rabies, number_malaria, number_hiv, number_tuberculosis,
    number_smallpox, number_cholera_cases
)
SELECT
    e.id,
    ic.Year,
    NULLIF(ic.Number_yaws, ''),
    NULLIF(ic.polio_cases, ''),
    NULLIF(ic.cases_guinea_worm, ''),
    NULLIF(ic.Number_rabies, ''),
    NULLIF(ic.Number_malaria, ''),
    NULLIF(ic.Number_hiv, ''),
    NULLIF(ic.Number_tuberculosis, ''),
    NULLIF(ic.Number_smallpox, ''),
    NULLIF(ic.Number_cholera_cases, '')
FROM infectious_cases ic
         JOIN entities e
              ON ic.Entity = e.entity AND (ic.Code = e.code OR (ic.Code IS NULL AND e.code IS NULL) OR (ic.Code = '' AND e.code = ''));

-- p2_2
SELECT COUNT(*) FROM infectious_cases;

-- p3
SELECT
    Entity,
    Code,
    AVG(Number_rabies) AS avg_rabies,
    MIN(Number_rabies) AS min_rabies,
    MAX(Number_rabies) AS max_rabies,
    SUM(Number_rabies) AS sum_rabies
FROM infectious_cases
WHERE Number_rabies != '' AND Number_rabies IS NOT NULL
GROUP BY Entity, Code
ORDER BY avg_rabies DESC
LIMIT 10;

-- p4
SELECT
    Year,
    MAKEDATE(Year, 1) AS start_of_year,
    CURDATE() AS today_date,
    TIMESTAMPDIFF(YEAR, MAKEDATE(Year, 1), CURDATE()) AS years_difference
FROM infectious_cases;


-- p5
DELIMITER //

CREATE FUNCTION GetYearDifference(input_year INT)
    RETURNS INT
    DETERMINISTIC
BEGIN
    DECLARE diff INT;
    SET diff = TIMESTAMPDIFF(YEAR, MAKEDATE(input_year, 1), CURDATE());
    RETURN diff;
END //

DELIMITER ;

SELECT
    Year,
    GetYearDifference(Year) AS years_difference_via_func
FROM infectious_cases;