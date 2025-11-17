
--  Identify and handle missing data:

SELECT 
    COUNT(*) AS Counts
FROM
    p_card.pan_number;

SELECT 
    COUNT(*) AS Counts
FROM
    p_card.pan_number
WHERE
    Pan_Number IS NOT NULL;

-- Check for duplicates:

SELECT 
    Pan_Number, COUNT(*)
FROM
    p_card.pan_number
GROUP BY Pan_Number
HAVING COUNT(*) > 1;

--  Handle leading/trailing spaces:

SELECT 
    *
FROM
    p_card.pan_number
WHERE
    Pan_Number != TRIM(Pan_Number);

--  Correct letter case:

SELECT * 
FROM p_card.pan_number 
WHERE BINARY Pan_Number != BINARY UPPER(Pan_Number);


-- Created Function for Validation

DELIMITER $$
CREATE FUNCTION validate(pan varchar(12))
RETURNS varchar(10)
DETERMINISTIC 
BEGIN
	DECLARE i INT DEFAULT 1;
    DECLARE ch CHAR(1);
    DECLARE prev_ch CHAR(1);
    
-- Step 1: Length check

    IF CHAR_LENGTH(pan)!=10 THEN 
		RETURN 'INVALID';
	END IF;
    
-- Step 2: First 5 letters uppercase & no repeat

    SET prev_ch='';
    WHILE i<=5 DO
		SET ch=SUBSTRING(pan,i,1);
        IF ch NOT BETWEEN 'A' AND 'Z' THEN
			RETURN 'INVALID';
		END IF;
        
        IF prev_ch=ch THEN
			RETURN 'INVALID';
		END IF;
        SET prev_ch=ch;
        SET i=i+1;
	END WHILE;
    
 -- Step 3: Not fully sequential 
 
    IF (ASCII(SUBSTRING(pan,2,1))=ASCII(SUBSTRING(pan,1,1))+1 AND
		ASCII(SUBSTRING(pan,3,1))=ASCII(SUBSTRING(pan,2,1))+1 AND
        ASCII(SUBSTRING(pan,4,1))=ASCII(SUBSTRING(pan,3,1))+1 AND
        ASCII(SUBSTRING(pan,5,1))=ASCII(SUBSTRING(pan,4,1))+1) THEN
        RETURN 'INVALID';
	END IF;

 -- Step 4: Next 4 digits & not repeated

    SET prev_ch='';
    SET i=6;
    WHILE i<=9 DO
		SET ch=SUBSTRING(pan,i,1);
        IF ch NOT BETWEEN '0' AND '9' THEN
			RETURN 'INVALID';
		END IF;
        
        IF prev_ch=ch THEN
			RETURN 'INVALID';
		END IF;
        SET prev_ch=ch;
        SET i=i+1;
	END WHILE;
 
 -- Step 5: Not fully sequential digits
 
    IF (ORD(SUBSTRING(pan,7,1))=ORD(SUBSTRING(pan,6,1))+1 AND
		ORD(SUBSTRING(pan,8,1))=ORD(SUBSTRING(pan,7,1))+1 AND
        ORD(SUBSTRING(pan,9,1))=ORD(SUBSTRING(pan,8,1))+1)  THEN
        RETURN 'INVALID';
	END IF;

 -- Step 6: Last char uppercase

    IF SUBSTRING(pan,10,1) NOT BETWEEN 'A' AND 'Z' THEN
		RETURN 'INVALID';
	END IF;
    
    RETURN 'VALID';

END$$
DELIMITER ;

-- DROP FUNCTION IF EXISTS validate;

-- Show Table with Valid and Invalid

SELECT 
    Pan_Number, VALIDATE(Pan_Number) as V_IV
FROM
    (SELECT DISTINCT
        UPPER(TRIM(Pan_Number)) AS Pan_Number
    FROM
        p_card.pan_number) AS r;

-- Total records

SELECT COUNT(*) AS Total_Record
FROM (
    SELECT DISTINCT UPPER(TRIM(Pan_Number)) AS Pan_Number
    FROM p_card.pan_number
) AS cleaned_data;

-- Count by validation

SELECT 
    V_IV, COUNT(V_IV) AS Total_Record
    
FROM (
    SELECT VALIDATE(UPPER(TRIM(Pan_Number))) AS V_IV
    FROM p_card.pan_number
) AS Validated_data
GROUP BY V_IV
ORDER BY COUNT(*);







