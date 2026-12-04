show databases;
show tables;
select * from admissions;
select * from doctors;
select * from patients;
select * from province_names;

#Q1. First name, last name, gender of patients whose gender is 'M'
SELECT first_name, last_name, gender
FROM patients
WHERE gender = 'M';


#Q2. First name and last name of patients who do NOT have allergies
SELECT first_name, last_name
FROM patients
WHERE allergies IS NULL;

#Q3. First name of patients that start with 'C'
SELECT first_name
FROM patients
WHERE first_name LIKE 'C%';

#Q4. First name and last name of patients with weight 100 to 120 (inclusive)
SELECT first_name, last_name, weight
FROM patients
WHERE weight BETWEEN 100 AND 120;
 
 
#Q5. Replace NULL allergies with 'NKA'
UPDATE patients
SET allergies = 'NKA'
WHERE allergies IS NULL;
SELECT allergies, COUNT(*) AS total_patients
FROM patients
GROUP BY allergies
ORDER BY total_patients DESC;

 
 
#Q6. First name and last name joined into one column (full name)
SELECT CONCAT(first_name, ' ', last_name) AS full_name
FROM patients;
 
 
#Q7. First name, last name and full province name of each patient
SELECT p.first_name, p.last_name, n.province_name
FROM patients AS p
JOIN province_names AS n
ON p.province_id = n.province_id;
 
 
#Q8. How many patients were born in 2010
SELECT COUNT(*) AS total_patients
FROM patients
WHERE YEAR(birth_date) = 2010;
 
 
#Q9. Patient with the greatest height
SELECT first_name, last_name, height
FROM patients
WHERE height = (SELECT MAX(height) FROM patients);
 
 
#Q10. All columns for patient_id 1, 45, 534, 879, 1000
SELECT *
FROM patients
WHERE patient_id IN (1, 45, 534, 879, 1000);
 
 
#Q11. Total number of admissions
SELECT COUNT(*) AS total_admissions
FROM admissions;
 
 
#Q12. Admissions where admitted and discharged on the same day
SELECT *
FROM admissions
WHERE admission_date = discharge_date;
 
 
#Q13. Total admissions for patient_id 579
SELECT COUNT(*) AS total_admissions
FROM admissions
WHERE patient_id = 579;
 
 
#Q14. Unique cities in province_id 'NS'
SELECT DISTINCT city
FROM patients
WHERE province_id = 'NS';
 
 
#Q15. Patients with height > 160 AND weight > 70
SELECT first_name, last_name, birth_date
FROM patients
WHERE height > 160
  AND weight > 70;
 
 
#Q16. Unique birth years, ascending
SELECT DISTINCT YEAR(birth_date) AS birth_year
FROM patients
ORDER BY birth_year ASC;
 
 
#Q17. First names that occur only once
SELECT first_name
FROM patients
GROUP BY first_name
HAVING COUNT(*) = 1;
 
 
#Q18. First name starts AND ends with 's' and is at least 6 characters long
SELECT patient_id, first_name
FROM patients
WHERE first_name LIKE 's%s'
  AND CHAR_LENGTH(first_name) >= 6;
 
 
#Q19. Patients whose diagnosis is 'Dementia'
SELECT DISTINCT p.patient_id, p.first_name, p.last_name
FROM patients AS p
JOIN admissions AS a
  ON p.patient_id = a.patient_id
WHERE a.diagnosis = 'Dementia';
 
 
#Q20. Every first name ordered by length, then alphabetically
SELECT first_name
FROM patients
ORDER BY CHAR_LENGTH(first_name) ASC, first_name ASC;
 
 
#Q21/Q22(Same Questions).Male and female totals in the same row
SELECT
    SUM(CASE WHEN gender = 'M' THEN 1 ELSE 0 END) AS male_patients,
    SUM(CASE WHEN gender = 'F' THEN 1 ELSE 0 END) AS female_patients
FROM patients;
 
 
#Q23. Patients admitted multiple times for the same diagnosis
SELECT patient_id, diagnosis
FROM admissions
GROUP BY patient_id, diagnosis
HAVING COUNT(*) > 1;
 
 
#Q24. Patients per city, most to least, then city A-Z
SELECT city, COUNT(*) AS total_patients
FROM patients
GROUP BY city
ORDER BY total_patients DESC, city ASC;
 
 
#Q25. Every person with role Patient or Doctor
SELECT first_name, last_name, 'Patient' AS role
FROM patients
UNION ALL
SELECT first_name, last_name, 'Doctor' AS role
FROM doctors;
 
 
#Q26. Allergies by popularity, NULLs removed
SELECT allergies, COUNT(*) AS total_patients
FROM patients
WHERE allergies IS NOT NULL
GROUP BY allergies
ORDER BY total_patients DESC;
 
 
#Q27. Patients born in the 1970s, earliest first
SELECT first_name, last_name, birth_date
FROM patients
WHERE birth_date >= '1970-01-01'
  AND birth_date <  '1980-01-01'
ORDER BY birth_date ASC;
 
 
#Q28. Full name as LASTNAME,firstname ordered by first_name descending
SELECT CONCAT(UPPER(last_name), ',', LOWER(first_name)) AS full_name
FROM patients
ORDER BY first_name DESC;
 
 
#Q29. Provinces where total height >= 7000
SELECT province_id, SUM(height) AS total_height
FROM patients
GROUP BY province_id
HAVING SUM(height) >= 7000;
 
 
#Q30. Difference between largest and smallest weight, last name 'Maroni'
SELECT MAX(weight) - MIN(weight) AS weight_difference
FROM patients
WHERE last_name = 'Maroni';
 
 
#Q31. All days 1-31 with number of admissions, most to least
select 
 day(admission_date) as day_of_month,
 count(*) as total_admissions
 from admissions
 group by day(admission_date)
 order by total_admissions desc,
 day_of_month asc;
 # query that display all 31 days
 WITH RECURSIVE days AS (
SELECT 1 AS day_of_month

UNION ALL

SELECT day_of_month + 1
FROM days
WHERE day_of_month < 31
)
SELECT
d.day_of_month,
COUNT(a.admission_date) AS total_admissions
FROM days AS d
LEFT JOIN admissions AS a
ON DAY(a.admission_date) = d.day_of_month
GROUP BY d.day_of_month
ORDER BY total_admissions DESC,
d.day_of_month ASC;

#Q32. Patients grouped into weight groups (100-109 -> 100, 110-119 -> 110 ...)
SELECT
    FLOOR(weight / 10) * 10 AS weight_group,
    COUNT(*) AS total_patients
FROM patients
WHERE weight IS NOT NULL
GROUP BY FLOOR(weight / 10) * 10
ORDER BY weight_group DESC;
 
 
#Q33. isObese as 0/1  (BMI = weight kg / (height m)^2, obese if BMI >= 30)
SELECT
    patient_id,
    weight,
    height,
    CASE
        WHEN height > 0
             AND weight / POWER(height / 100.0, 2) >= 30
        THEN 1
        ELSE 0
    END AS isObese
FROM patients;
 
 
#Q34. Patients with 'Epilepsy' whose attending doctor's first name is 'Lisa'
SELECT DISTINCT
    p.patient_id,
    p.first_name,
    p.last_name,
    d.specialty
FROM patients AS p
JOIN admissions AS a
  ON p.patient_id = a.patient_id
JOIN doctors AS d
  ON a.attending_doctor_id = d.doctor_id
WHERE a.diagnosis = 'Epilepsy'
  AND d.first_name = 'Lisa';