1. List the highest salary paid for each job.

2. Get position of 'o' in name 'John' from employee table

3.  What is the difference between DELETE and TRUNCATE ?
DELETE is a DML command and TRUNCATE is a DDL command.

b) TRUNCATE re-set the memory blocks after execution and much faster than DELETE in most of the circumstances.

4. What will be the result of the query below? Explain your answer and provide a version that behaves correctly.

select case when null = null then 'Yup' else 'Nope' end as Result;

ANS: This query will actually yield “Nope”, seeming to imply that null is not equal to itself! The reason for this is that the proper way to compare a value to null in SQL is with the is operator, not with =.

Accordingly, the correct version of the above query that yields the expected result (i.e., “Yup”) would be as follows:

select case when null is null then 'Yup' else 'Nope' end as Result;
--================
create table
Table Name : Employee
Employee_id	First_name	Last_name	Salary	Joining_date			Department
1			John		Abraham		1000000	01-JAN-13 12.00.00 AM	Banking
2			Michael		Clarke		800000	01-JAN-13 12.00.00 AM	Insurance
3			Roy			Thomas		700000	01-FEB-13 12.00.00 AM	Banking
4			Tom			Jose		600000	01-FEB-13 12.00.00 AM	Insurance
5			Jerry		Pinto		650000	01-FEB-13 12.00.00 AM	Insurance
6			Philip		Mathew		750000	01-JAN-13 12.00.00 AM	Services
7			TestName1	123			650000	01-JAN-13 12.00.00 AM	Services
8			TestName2	Lname%		600000	01-FEB-13 12.00.00 AM	Insurance
Table Name : Incentives
Employee_ref_id	Incentive_date	Incentive_amount
1				01-FEB-13		5000
2				01-FEB-13		3000
3				01-FEB-13		4000
1				01-JAN-13		4500
2				01-JAN-13		3500

1. Get employee details from employee table whose first name starts with 'J'
2.Get employee details from employee table whose first name contains 'o'
3. Get employee details from employee table whose first name starts with 'J' and name contains 4 letters
4. Get department,no of employees in a department,total salary with respect to a department from employee table order by total salary descending
5.  Get Employee ID's of those employees who didn't receive incentives without using sub query ?

6. Select Banking as 'Bank Dept', Insurance as 'Insurance Dept' and Services as 'Services Dept' from employee table
7.  Delete employee data from employee table who got incentives in incentive table
8.  Update incentive table where employee name is 'John'
9. Select first_name, incentive amount from employee and incentives table for those employees who have incentives

10. Select first_name, incentive amount from employee and incentives table for those employees who have incentives and incentive amount greater than 3000

11. Select first_name, incentive amount from employee and incentives table for all employes even if they didn't get incentives

12.  Select TOP 2 salary from employee table
13.  Select First_Name,LAST_NAME from employee table as separate rows

14. 