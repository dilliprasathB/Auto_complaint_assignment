CREATE DATABASE Auto_Complaint_Assignment;

USE Auto_Complaint_Assignment;
CREATE TABLE Customers(
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100),
    phone VARCHAR(15),
    email VARCHAR(100),
    address VARCHAR(255),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Departments(
    department_id INT PRIMARY KEY AUTO_INCREMENT,
    department_name VARCHAR(100),
    description VARCHAR(255)
);

CREATE TABLE Employees(
    employee_id INT PRIMARY KEY AUTO_INCREMENT,
    employee_name VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(15),
    department_id INT,
    joining_date DATE,
    status VARCHAR(20),

    FOREIGN KEY(department_id)
    REFERENCES Departments(department_id)
);

CREATE TABLE Complaint_Priority(
    priority_id INT PRIMARY KEY AUTO_INCREMENT,
    priority_name VARCHAR(30)
);

CREATE TABLE Complaint_Status(
    status_id INT PRIMARY KEY AUTO_INCREMENT,
    status_name VARCHAR(30)
);

CREATE TABLE Complaint_Categories(
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100),
    department_id INT,

    FOREIGN KEY(department_id)
    REFERENCES Departments(department_id)
);

CREATE TABLE Complaints(
    complaint_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    category_id INT,
    priority_id INT,
    status_id INT,

    complaint_title VARCHAR(200),
    complaint_description TEXT,

    complaint_date DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(customer_id)
    REFERENCES Customers(customer_id),

    FOREIGN KEY(category_id)
    REFERENCES Complaint_Categories(category_id),

    FOREIGN KEY(priority_id)
    REFERENCES Complaint_Priority(priority_id),

    FOREIGN KEY(status_id)
    REFERENCES Complaint_Status(status_id)
);

CREATE TABLE Complaint_Assignments(
    assignment_id INT PRIMARY KEY AUTO_INCREMENT,

    complaint_id INT,
    employee_id INT,

    assigned_date DATETIME,
    resolution_date DATETIME,

    FOREIGN KEY(complaint_id)
    REFERENCES Complaints(complaint_id),

    FOREIGN KEY(employee_id)
    REFERENCES Employees(employee_id)
);

CREATE TABLE Complaint_Escalations(
    escalation_id INT PRIMARY KEY AUTO_INCREMENT,

    complaint_id INT,
    escalated_to_department INT,

    escalation_date DATETIME,
    reason VARCHAR(255),

    FOREIGN KEY(complaint_id)
    REFERENCES Complaints(complaint_id),

    FOREIGN KEY(escalated_to_department)
    REFERENCES Departments(department_id)
);

CREATE TABLE Complaint_Comments(
    comment_id INT PRIMARY KEY AUTO_INCREMENT,

    complaint_id INT,
    employee_id INT,

    comment_text TEXT,
    comment_date DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(complaint_id)
    REFERENCES Complaints(complaint_id),

    FOREIGN KEY(employee_id)
    REFERENCES Employees(employee_id)
);

CREATE TABLE Audit_Log(
    audit_id INT PRIMARY KEY AUTO_INCREMENT,

    complaint_id INT,

    action_performed VARCHAR(100),
    old_status VARCHAR(50),
    new_status VARCHAR(50),

    action_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Customer_Feedback(
    feedback_id INT PRIMARY KEY AUTO_INCREMENT,

    complaint_id INT,
    customer_id INT,

    rating INT,
    feedback_text TEXT,

    feedback_date DATE,

    FOREIGN KEY(complaint_id)
    REFERENCES Complaints(complaint_id),

    FOREIGN KEY(customer_id)
    REFERENCES Customers(customer_id)
);

CREATE TABLE SLA_Rules(
    sla_id INT PRIMARY KEY AUTO_INCREMENT,

    priority_id INT,

    resolution_hours INT,

    FOREIGN KEY(priority_id)
    REFERENCES Complaint_Priority(priority_id)
);

CREATE TABLE Resolution_History(
    history_id INT PRIMARY KEY AUTO_INCREMENT,

    complaint_id INT,
    employee_id INT,

    resolution_note TEXT,

    resolved_date DATETIME,

    FOREIGN KEY(complaint_id)
    REFERENCES Complaints(complaint_id),

    FOREIGN KEY(employee_id)
    REFERENCES Employees(employee_id)
);

CREATE TABLE Employee_Performance(
    performance_id INT PRIMARY KEY AUTO_INCREMENT,

    employee_id INT,

    total_assigned INT DEFAULT 0,
    total_resolved INT DEFAULT 0,

    last_updated DATETIME,

    FOREIGN KEY(employee_id)
    REFERENCES Employees(employee_id)
);

CREATE TABLE Notification_Log(
    notification_id INT PRIMARY KEY AUTO_INCREMENT,

    complaint_id INT,

    notification_type VARCHAR(100),

    notification_date DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(complaint_id)
    REFERENCES Complaints(complaint_id)
);

-- 1. Find customers who raised more complaints than the average number of complaints per customer using a subquery
select cu.customer_name,c.customer_id,count(c.complaint_id)
from complaints as c
join customers as cu on c.customer_id=cu.customer_id
group by cu.customer_name,c.customer_id
having count(c.complaint_id) >
(select avg(count_complaint) as avg_complaints
from 
(select count(*) as count_complaint from complaints)t);


-- Display the top 5 employees who resolved the highest number of complaints using a window function.
select * from 
(select e.employee_name,e.employee_id,e.department_id,count(ca.resolution_date) as total_resolve,
row_number() over( order by count(ca.resolution_date) desc ) as top5
from employees as e
join complaint_assignments as ca on e.employee_id=ca.employee_id
WHERE ca.resolution_date IS NOT NULL
group by e.employee_name,e.employee_id,e.department_id)t
where top5<=5;
