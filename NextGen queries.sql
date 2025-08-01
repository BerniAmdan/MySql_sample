SELECT *
FROM employee;

SELECT *
FROM department;

SELECT *
FROM salary;

ALTER TABLE salary
RENAME COLUMN depaartment_id TO department_id

SELECT *
FROM performance;

SELECT *
FROM attendance;

SELECT *
FROM turnover;


--EMPLOYEE RETENTION ANALYSIS
--1. Who are the top 5 highest serving employees?
SELECT CONCAT(first_name,' ',last_name) AS Fullname, 
	   MAX(hire_date) AS hire_date, 
	   ROUND((CURRENT_DATE - hire_date)/365.25,1) AS Years_Employed
FROM employee
GROUP BY Fullname, Years_Employed
ORDER BY hire_date
LIMIT 5;

--2. What is the turnover rate for each department?
WITH leavers AS (
	SELECT 
		e.department_id, COUNT(*) AS leavers
	FROM turnover t
	JOIN employee e ON e.employee_id = t.employee_id
	WHERE t.turnover_date BETWEEN '2024-01-01' AND '2025-12-31'
	GROUP BY e.department_id
	),
headcount AS (
	SELECT department_id, COUNT(*) AS total_headcount
	FROM employee
	WHERE hire_date BETWEEN '2015-01-01' AND '2024-12-31'
	GROUP BY department_id
)
SELECT
	d.department_name,
	h.total_headcount,
	COALESCE(l.leavers, 0) AS leavers,
	ROUND(COALESCE(l.leavers::numeric, 0)/ NULLIF(h.total_headcount, 0), 2) AS turnover_rate
FROM headcount h
JOIN department d ON h.department_id = d.department_id
LEFT JOIN leavers l ON h.department_id = l.department_id
ORDER BY turnover_rate DESC;

--3. Which employees are at risk of leaving based on their performance?
SELECT DISTINCT(p.employee_id), CONCAT(e.first_name, ' ',e.last_name) AS Fullname, 
ROUND(AVG(p.performance_score), 2) AS AVG_Score,
	CASE
		WHEN ROUND(AVG(p.performance_score), 2) < 3.5 THEN 'High Risk'
		WHEN ROUND(AVG(p.performance_score), 2) < 4.0 THEN 'Moderate'
	ELSE 'Low Risk'
	END AS risk_level
FROM performance p
LEFT JOIN employee e ON e.employee_id = p.employee_id
GROUP BY p.employee_id,Fullname
HAVING 
	CASE
		WHEN ROUND(AVG(p.performance_score), 2) < 3.5 THEN 'High Risk'
		WHEN ROUND(AVG(p.performance_score), 2) < 4.0 THEN 'Moderate'
	ELSE 'Low Risk'
	END = 'High Risk';

--4. What are the main reasons employees are leaving the company?
SELECT DISTINCT (reason_for_leaving) AS Reason, 
	COUNT(reason_for_leaving) AS Total_leavers,
	ROUND(COUNT(reason_for_leaving) * 100 /
	SUM(COUNT(reason_for_leaving)) OVER (),2) AS percentage
FROM turnover
GROUP BY Reason
ORDER BY total_leavers DESC;


--PERFORMANCE ANALYSIS
--1. How many employees have left the company?
SELECT COUNT(*) leavers
FROM turnover;
 
--2. How many employees have a performance score of 5.0/below 3.5?
SELECT COUNT(DISTINCT employee_id) AS total_employees
FROM performance
WHERE performance_score = 5.0 OR performance_score < 3.5;


--3. Which department has the most employees with a performance of 5.0/ below 3.5?
SELECT d.department_name, 
	COUNT(DISTINCT p.employee_id) AS total_employees
FROM department d
JOIN performance p ON p.department_id = d.department_id
WHERE performance_score = 5.0 OR performance_score < 3.5
GROUP BY d.department_name
ORDER BY total_employees DESC;

--4. What is the average performance score by department?
SELECT d.department_name, 
	ROUND(AVG(p.performance_score), 2) AS AVG_Score
FROM department d
JOIN performance p ON d.department_id = p.department_id
GROUP BY d.department_name
ORDER BY AVG_Score DESC;

--5. What is the percentage of Absent by department?
SELECT e.department_id,d.department_name,
	COUNT(CASE WHEN a.attendance_status = 'Present' THEN 1 END) AS Present,
	COUNT(CASE WHEN a.attendance_status = 'Absent' THEN 1 END) AS Absent,
	ROUND(COUNT(CASE WHEN a.attendance_status = 'Absent' then 1 END) * 100.0
	/ COUNT(a.attendance_status), 2) AS Absent_percentage
FROM department d
JOIN employee e ON e.department_id = d.department_id
JOIN attendance a ON e.employee_id = a.employee_id
GROUP BY e.department_id,d.department_name
ORDER BY absent_percentage DESC;
	
--SALARY ANALYSIS
--1. What is the total salary expense for company?
SELECT COUNT(*) AS No_Of_Employees, 
	TO_CHAR(SUM(s.salary_amount), '£999,999,999.00') AS Total_Salary
FROM employee 
JOIN salary s ON s.employee_id = employee.employee_id;

--2. What is the average salary for job title?
SELECT DISTINCT(e.job_title) AS Job_title, 
	TO_CHAR(AVG(s.salary_amount), '£99,999.00') AS AVG_Salary
FROM employee e
LEFT JOIN salary s ON e.employee_id = s.employee_id
GROUP BY Job_title
ORDER BY AVG_Salary DESC;

--3. How many employees earn above 80,000?
SELECT COUNT(*) AS Salary_Over_80K
FROM salary 
WHERE salary_amount > 80000;

--4.How many employees per department earn above 80,000?
SELECT d.department_name,COUNT(*) AS Employees_Earning_Over_80K
FROM salary s
RIGHT JOIN department d ON d.department_id = s.department_id
WHERE s.salary_amount > 80000
GROUP BY d.department_name
ORDER BY employees_earning_over_80k DESC;

--5. How does performance correlate with salary across department?
SELECT d.department_name, ROUND(AVG(p.performance_score), 2) AS AVG_Score,
	TO_CHAR(AVG(s.salary_amount), '£99,999.00') AS AVG_Salary
FROM department d
LEFT JOIN performance p ON d.department_id = p.department_id
LEFT JOIN salary s ON s.employee_id = p.employee_id
GROUP BY d.department_name
ORDER BY AVG_Salary DESC;


