-- SECTION A – DDL (Database Design)
-- Create database company_db.
-- Create tables: departments, employees, projects, employee_project with proper Primary Keys and Foreign Keys.
 -- Add NOT NULL, UNIQUE and CHECK constraints wherever applicable.
-- Add an index on employee salary column.

CREATE DATABASE company_db;                             -- Create database company_db.
USE company_db;

-- Create tables: departments, employees, projects, employee_project with proper Primary Keys and Foreign Keys.
 -- Add NOT NULL, UNIQUE and CHECK constraints wherever applicable.
 
CREATE TABLE Department (
    department_id INTEGER PRIMARY KEY,
    departmrnt_name VARCHAR(30) NOT NULL
);

SELECT * FROM Department;
 
CREATE TABLE Employee (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(50),
    department_id INT NOT NULL,
    designation TEXT,
    salary INT,
    hire_date VARCHAR(50),
    FOREIGN KEY (department_id)
        REFERENCES Department(department_id)
);

SELECT * FROM Employee;

CREATE TABLE Project (
    assignment_id INT PRIMARY KEY NOT NULL,
    employee_id INT,
    project_id INT,
    hours_worked INT NOT NULL,
    FOREIGN KEY (employee_id)
        REFERENCES department (department_id)
        ON DELETE CASCADE
);
 
SELECT * FROM Project;

CREATE TABLE Emp_Project (
    project_id INT PRIMARY KEY,
    project_name VARCHAR(50),
    department_id INT NOT NULL,
    budget MIDDLEINT,
    FOREIGN KEY (department_id)
        REFERENCES Department (Department_id)
        ON DELETE CASCADE
);

SELECT * FROM Emp_Project;

-- Add an index For smooth retrival of records on salary column

CREATE INDEX emp_salary ON Employee (salary);

SHOW INDEX FROM Employee;

-- SECTION B – DML (Data Manipulation)
-- Insert at least 5 new employees manually.
-- Update salary of employees in IT department by 10%.
-- Delete employees who have salary less than 30000.

-- Insert 5 new employees manually.
INSERT INTO Employee (employee_id, employee_name, department_id, designation , salary , hire_date)
VALUES
(101, "Rahul Rastogi",  1 , "Trainee" , 18000, 05-05-2025),
(102, "Rajat Kholi",  2 , "Trainee" , 18000, 05-05-2025),
(103, "Ram Raj",  3 , "Trainee" , 18000, 05-05-2025),
(104, "Sundar Topi",  4 , "Trainee" , 18000, 05-05-2025),
(105, "Rohan Rotke",  5 , "Trainee" , 18000, 05-05-2025);

SELECT * FROM Employee; 

-- Updated salary of employees in IT department by 10%.

UPDATE Employee 
SET 
    salary = salary + salary * 0.10
WHERE
    department_id = (SELECT 
            department_id
        FROM
            Department
        WHERE
            departmrnt_name = 'IT');                   

SELECT * FROM Employee;

-- Deleted employees who have salary less than 30000.

DELETE FROM Employee 
WHERE
    salary < 30000;
    
SELECT * FROM Employee;   

-- SECTION C – DQL (Queries)
-- Display all employees hired after 2022.
-- Find average salary department-wise.
-- Find total hours worked per project.
-- Find highest paid employee in each department.

-- Sucsessfully Displayed all employees hired after 2022.

 SELECT 
    *
FROM
    Employee
WHERE
    YEAR(hire_date) > 2022;
    
-- Average salary department-wise.

SELECT 
    d.department_id,
    d.departmrnt_name, 
    (
        SELECT ROUND(AVG(s.salary),2)
        FROM Employee s
        WHERE s.department_id = d.department_id
    ) AS average_salary
FROM department d;

-- Total hours worked per project.

SELECT 
    p.project_id,
    (
        SELECT SUM(hw.hours_worked)
        FROM Project hw
        WHERE hw.project_id = p.project_id
    ) AS total_hours
FROM project p ORDER BY project_id ASC;

-- Highest paid employee in each department.

SELECT 
    e.employee_id,
    e.employee_name,
    e.salary,
    d.department_id,
    d.departmrnt_name
FROM Employee e
LEFT JOIN Department d
ON e.department_id = d.Department_id
WHERE salary = (
    SELECT MAX(salary)
    FROM Employee 
    WHERE department_id = e.department_id 
);

-- SECTION D – JOINS
-- Display employee name with department name.
-- Show project name with total hours worked using JOIN.
-- List employees who are not assigned to any project.

-- Displayed employee name with department name.

SELECT 
    e.employee_name, d.departmrnt_name
FROM
    Employee e
        INNER JOIN
    Department d ON e.department_id = d.department_id;

-- Showed project name with total hours worked using JOIN.

SELECT 
    p.project_name, SUM(hw.hours_worked) AS Total_hours
FROM
    emp_project p
        LEFT JOIN
    project hw ON p.project_id = hw.project_id
GROUP BY Project_name ORDER By Total_hours DESC;

-- List of employees who are not assigned to any project.

SELECT 
	e.employee_id,
    e.employee_name
FROM Employee e
LEFT JOIN project ep
ON e.employee_id = ep.employee_id
WHERE ep.project_id IS NULL;

-- SECTION E – VIEWS
-- Create a view showing department-wise total salary expense.
-- Create a view for employees earning above average salary.

-- Created a view showing department-wise total salary expense.

CREATE VIEW dept_salary AS
SELECT 
    d.department_id,
    d.departmrnt_name,
    SUM(s.salary) AS total_salary
FROM Employee s
JOIN Department d
ON s.department_id = d.department_id
GROUP BY d.department_id, d.department_id;

SELECT * FROM dept_salary;

-- Created a view for employees earning above average salary.

CREATE VIEW earning_emp AS
SELECT *
FROM Employee
WHERE salary > (
    SELECT AVG(salary)
    FROM Employee
);

SELECT * FROM earning_emp;

-- SECTION F – STORED PROCEDURES & FUNCTIONS
-- Create a stored procedure to get employees by department_id.
-- Create a stored procedure to increase salary by given percentage.
-- Create a function to calculate annual salary.

-- Create a stored procedure to get employees by department_id.

DELIMITER $$
CREATE PROCEDURE get_emp (IN Man INT)
BEGIN 
SELECT * FROM Employee
WHERE department_id = Man; 
END $$ 
DELIMITER ;

CALL get_emp();

-- Create a stored procedure to increase salary by given percentage.

DELIMITER $$

CREATE PROCEDURE increase_sal(
    IN p_employee_id INT, 
    IN p_percent FLOAT
)
BEGIN
    UPDATE Employee
    SET salary = salary * (1 + p_percent / 100)
    WHERE employee_id = p_employee_id;
END $$

DELIMITER ;

CALL increase_sal (3,5);

SELECT  * FROM Employee;

-- SECTION G – WINDOW FUNCTIONS
-- • 20. Rank employees based on salary within each department.
-- • 21. Find second highest salary in each department.
-- • 22. Calculate running total of salaries department-wise.

-- Rank employees based on salary within each department.

SELECT e.*, RANK() OVER(PARTITION BY e.department_id ORDER BY salary DESC) AS rank_by_salary 
FROM
employee e LEFT JOIN department d on e.department_id = d.department_id;

-- Find second highest salary in each department.

SELECT * FROM (SELECT *, RANK() OVER(PARTITION BY department_id ORDER BY salary DESC) AS rank_by_salary 
FROM
Employee ) temp where rank_by_salary = 2;

-- Calculate running total of salaries department-wise.

SELECT e.*, SUM(e.salary) OVER(PARTITION BY e.department_id ORDER BY e.salary DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW ) AS running_total_salary 
FROM
Employee e LEFT JOIN Department d ON 
e.department_id = d.department_id ;




