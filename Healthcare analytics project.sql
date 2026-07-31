CREATE DATABASE hospital_management;
USE hospital_management;
SELECT * FROM patients;

-- Total number of registered patients.

SELECT COUNT(*) AS total_patients
from patients;

SELECT * FROM patients
limit 10;

-- Provide the second patient row.
SELECT * FROM patients
LIMIT 1 
OFFSET 1;

-- How many patients are recently registered(in last 30 days)?

SELECT *
FROM patients
WHERE registration_date >= (SELECT MAX(registration_date) - INTERVAL 30 DAY FROM patients)
ORDER BY registration_date DESC;

SELECT MAX(registration_date) - INTERVAL 30 DAY FROM patients;

-- Insights >> only one patient registered
-- very low recent acquistion rate
-- reduced amrketing, bad reviews, if this pattern continues there will be no new patient in future
-- no efficient utilisation of resources


-- How many doctors are available in hospital?
SELECT COUNT(*) FROM doctors;

-- Workforce of the hospital is 10

SELECT * FROM doctors;

-- What are distinct specialisation in the hospital?
SELECT DISTINCT specialization FROM doctors;

SELECT * FROM doctors;
-- Sort the doctors based on experience and provide first and last name of doctor together

SELECT CONCAT(first_name, ' ', last_name) AS doctor_name,
specialization, years_experience
FROM doctors
ORDER BY years_experience DESC;


SELECT * FROM doctors;

-- Find the doctors name ending with 'is' based on first name.
SELECT first_name
FROM doctors 
WHERE first_name LIKE '%is';

SELECT * FROM doctors;

-- Phone number
SELECT * FROM doctors_1;

-- Count dictinct phone no.
SELECT DISTINCT(`phone number`)
FROM doctors_1;


SELECT * FROM appointments;

-- What is total no of rows ?
SELECT COUNT(*) FROM appointments;

-- What is the appointment status distribution?
SELECT * FROM appointments;

SELECT status, COUNT(*)
FROM appointments
GROUP BY status;

-- Provide me the status types whose count is more than 50.
SELECT status, COUNT(*)
FROM appointments
GROUP BY status
HAVING COUNT(*) > 50; -- having is used with groupby and not where

-- Find all the appointments in the last 7 days?

SELECT *
FROM appointments
WHERE appointment_date >= (SELECT MAX(appointment_date) - INTERVAL 7 DAY FROM appointments)
ORDER BY appointment_date DESC;


-- Find date wise count of status?

SELECT appointment_date, status, COUNT(*)
FROM appointments
GROUP BY appointment_date, status
ORDER BY appointment_date DESC;

SELECT COUNT(*)
FROM treatments;

SELECT *
FROM treatments;

-- Most common treatment_type.
SELECT treatment_type, COUNT(*) AS treatment_count
FROM treatments
GROUP BY treatment_type
ORDER BY treatment_count DESC;

-- Find minimum cost, maximum cost, average cost of the treatment.

SELECT MIN(cost) AS min_cost, MAX(cost) AS max_cost, ROUND(AVG(cost), 1) AS avg_cost
FROM treatments;

SELECT * FROM treatments;

-- Cast, round is a temporaray change

SELECT CAST(cost AS SIGNED) FROM TREATMENTS;

SELECT CAST(10.389 AS DECIMAL(10, 2));


SELECT * FROM billing;

SELECT COUNT(*) FROM billing;

-- Payment status distribution.
SELECT payment_status, COUNT(*) AS bill_count
FROM billing
GROUP BY payment_status;


-- Patients and doctor >> segmentation

SELECT * FROM patients;

-- How many patients are registered from each address?
SELECT address, COUNT(*) AS patient_count
FROM patients
GROUP BY address
ORDER BY patient_count DESC;

-- These resgions are residential area, localized demand, strongs referral network/residential clusters
-- Targeted outreach

-- What is age distribution of patients?

SELECT patient_id, first_name, gender,
TIMESTAMPDIFF(YEAR, date_of_birth, curdate()) AS age
FROM patients;

-- Age group segmentation
-- 18-35
-- 36-55
-- 56+

-- Age_group, patient_count

SELECT 
CASE
WHEN TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) < 18 THEN 'UNDER 18'
WHEN TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) BETWEEN 18 AND 35 THEN 'Adults'
WHEN TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) BETWEEN 36 AND 55 THEN 'Matured'
ELSE 'SENIORS'
END AS age_group,
COUNT(*) AS patient_count
FROM patients
GROUP BY age_group
ORDER BY patient_count DESC;


SELECT * FROM patients;

-- Which email domains are most commonly used by patients?
SELECT SUBSTRING_INDEX(email, '@', -1) AS email_domain,
COUNT(*) AS patient_count
FROM patients
GROUP BY email_domain;

-- Which month had higher patient registeration?

SELECT YEAR(registration_date) AS year,
MONTH(registration_date) AS month,
COUNT(*) AS patient_count
FROM patients
GROUP BY year, month;

SELECT * FROM patients;

-- Which medical specialisation are most in demand based on appointment volume?

SELECT d.specialization,
COUNT(a.appointment_id) AS total_appointments
FROM appointments a
JOIN doctors d
ON a.doctor_id = d.doctor_id
GROUP BY d.specialization;

-- Are critical specialization supported by senior experienced doctor or junior doctor?
-- > 15 years--senior

SELECT specialization,
COUNT(*) AS total_doctors,
SUM(CASE WHEN years_experience >= 15 THEN 1 ELSE 0 END) AS senior_doctors,
SUM(CASE WHEN years_experience < 15 THEN 1 ELSE 0 END) AS junior_doctors
FROM doctors
GROUP BY specialization;

-- Make a table/master data>> appointments with patient details and doctor specialzation

SELECT 
a.appointment_id,
CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
d.specialization,
a.appointment_date,
a.appointment_time,
a.reason_for_visit,
a.status
FROM appointments a
JOIN patients p
ON a.patient_id=p.patient_id
JOIN doctors d
ON a.doctor_id = d.doctor_id
ORDER BY a.appointment_date DESC LIMIT 5;

-- Which doctors are overloaded and which have available capacity based on appointment volume?

SELECT
CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
d.specialization,
COUNT(a.appointment_id) AS total_appointments
FROM doctors d
LEFT JOIN appointments a
ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, doctor_name, d.specialization
ORDER BY total_appointments;

-- Build a big master data where we can see the entire journey of a patient >> from appointment>treatment>billing


SELECT
p.patient_id,
CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
a.appointment_id,
a.appointment_date,
a.status AS appointment_status,
t.treatment_id,
t.treatment_type,
t.cost AS treatment_cost,
b.bill_id,
b.amount AS billed_amount,
b.payment_status
FROM patients p
JOIN appointments a
ON p.patient_id = a.patient_id
LEFT JOIN treatments t
ON a.appointment_id = t.appointment_id
LEFT JOIN billing b
ON t.treatment_id = b.treatment_id
ORDER BY p.patient_id, a.appointment_date;

-- Finances
-- What is total revenue generated by company?
SELECT SUM(amount) AS total_revenue
FROM billing
WHERE payment_status = 'Paid';

-- Which patients contribute the most revenue?

SELECT
p.patient_id,
CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
SUM(b.amount) AS total_spent
FROM patients p
JOIN billing b
ON p.patient_id = b.patient_id
WHERE b.payment_status = 'Paid'
GROUP BY p.patient_id, patient_name
ORDER BY total_spent DESC;

-- RFM Segmentation 
-- Recency, Frequency and Monetary
-- Create RFM metrcis per patient using: last_visit, total_visit, paid_spend
-- Label "champions", "Loyal high value", "risk"

WITH rfm AS (
SELECT
p.patient_id,
CONCAT(p.first_name,' ',p.last_name) AS patient_name,
MAX(a.appointment_date) AS last_visit,
COUNT(DISTINCT a.appointment_id) AS frequency,
COALESCE(SUM(CASE WHEN b.payment_status='Paid' THEN b.amount END),0) AS monetary
FROM patients p
LEFT JOIN appointments a ON a.patient_id = p.patient_id
LEFT JOIN billing b ON b.patient_id = p.patient_id
GROUP BY p.patient_id, patient_name
),
scored AS (
SELECT
*,
DATEDIFF(CURDATE(), last_visit) AS recency_days,
NTILE(4) OVER (ORDER BY DATEDIFF(CURDATE(), last_visit) ASC) AS r_score, -- lower recency better
NTILE(4) OVER (ORDER BY frequency DESC) AS f_score,
NTILE(4) OVER (ORDER BY monetary DESC) AS m_score
FROM rfm
)
SELECT
patient_id, patient_name,
recency_days, frequency, monetary,
r_score, f_score, m_score,
CONCAT(r_score,f_score,m_score) AS rfm_code,
CASE
WHEN r_score >=3 AND f_score >=3 AND m_score >=3 THEN 'Champions'
WHEN f_score >=3 AND m_score >=3 THEN 'Loyal High Value'
WHEN r_score <=2 AND f_score <=2 THEN 'At Risk / Inactive'
WHEN f_score >=3 THEN 'Frequent Visitors'
WHEN m_score >=3 THEN 'High Spenders'
ELSE 'Regular'
END AS segment
FROM scored
ORDER BY monetary DESC, frequency DESC;

-- Outlier detection
-- Are there treatments with unusually high cost that require review?

SELECT treatment_id,
treatment_type,
cost
FROM treatments
WHERE cost > (SELECT AVG(cost) + 2 *STDDEV(cost) FROM treatments);

-- Rank doctors by total appointment.
SELECT
CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
d.specialization,
COUNT(a.appointment_id) AS total_appointments
FROM doctors d
JOIN appointments a
ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, doctor_name, d.specialization
ORDER BY total_appointments DESC LIMIT 5;

-- Rank patients by total spending (VIP patients).

SELECT
p.patient_id,
CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
SUM(b.amount) AS total_spent,
RANK() OVER(ORDER BY SUM(b.amount) DESC) as spending_rank
FROM patients p
JOIN billing b
ON p.patient_id = b.patient_id
WHERE b.payment_status = 'Paid'
GROUP BY p.patient_id, patient_name;

-- Select treatement by frequency.
SELECT
treatment_type,
COUNT(*) AS treatment_count,
RANK() OVER (ORDER BY COUNT(*) DESC) AS frequency_rank
FROM treatments
GROUP BY treatment_type;


-- Count the number of pateinets from the patients  table.
SELECT COUNT(*) FROM patients;

-- Count the rows in appointments table.
SELECT COUNT(*) FROM appointments;

SELECT * FROM appointments;

-- Are there appointment statuses that indicate patient disengagement risk?
SELECT status,
count(*) AS appointment_count
FROM appointments
GROUP BY status;

-- No show+cancelled > scheduled+completed >> high patient disengagement risk

-- Which patients are repeatedly missing appointments and may need intervention.
-- 40 percent > no_show and total_appointments>3

/*
WITH patient_status_summary AS (
    SELECT
        p.patient_id,
        p.patient_name,
        COUNT(a.appointment_id) AS total_appointments,
        SUM(CASE WHEN a.status = 'No-show' THEN 1 ELSE 0 END) AS no_show_count,
        ROUND(
            SUM(CASE WHEN a.status = 'No-show' THEN 1 ELSE 0 END) * 100.0
            / COUNT(a.appointment_id), 2
        ) AS no_show_rate
    FROM patients p
    JOIN appointments a
        ON p.patient_id = a.patient_id
    GROUP BY p.patient_id, p.patient_name
)
SELECT *
FROM patient_status_summary
WHERE total_appointments >= 3
  AND no_show_rate >= 40
ORDER BY no_show_rate DESC, no_show_count DESC;
*/


-- Are there treatement with unusually high cost that require review? (>1.5 STDDEV)?
SELECT treatment_id,
treatment_type,
cost
FROM treatments
WHERE cost > (SELECT AVG(cost) + 1.5 *STDDEV(cost) FROM treatments);

-- Rank doctors by total appointments.
SELECT d.first_name AS doctor_name, d.specialization, COUNT(a.appointment_id) AS total_appointments
FROM doctors d
JOIN appointments a
ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, doctor_name, d.specialization
ORDER BY total_appointments DESC 
LIMIT 5;

-- Rank patients by total spending.

SELECT p.patient_id,
p.first_name AS patient_name,
SUM(b.amount) AS total_spent,
RANK() OVER (ORDER BY SUM(b.amount) DESC) AS spending_rank
FROM patients p
join billing b
on p.patient_id = b.patient_id
where b.payment_status = 'Paid'
group by p.patient_id, patient_name;

-- Monthly appointment trend.

SELECT 
YEAR(appointment_date) AS year,
MONTH(appointment_date) AS month,
COUNT(*) AS appointment_count
FROM appointments
GROUP BY year, month
ORDER BY year, month;

-- Appointments by day of week.
SELECT DAYNAME(appointment_date) AS day_of_week,
COUNT(*) AS appointment_count
FROM appointments
GROUP BY day_of_week;

-- Monthly revenue trend.
SELECT 
YEAR(bill_date) AS year,
MONTH(bill_date) AS month,
SUM(amount) AS total_revenue
FROM billing
WHERE payment_status = 'Paid'
GROUP BY year, month
ORDER BY year, month;

-- Appointmnet sequence per patient.

SELECT
patient_id,
appointment_id,
appointment_date,
ROW_NUMBER() OVER (PARTITION BY patient_id ORDER BY appointment_date) AS visit_number
FROM appointments;

-- What is gap between patient visits?
SELECT
patient_id,
appointment_id,
DATEDIFF(appointment_date, LAG(appointment_date) OVER (PARTITION BY patient_id ORDER BY appointment_date)) AS days_between_visits
FROM appointments;