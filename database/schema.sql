/*
 * Human Resource Management System (HRMS)
 * Project #4 - Employee, Payroll, and Attendance Management
 * SQL Server 2008, VB.NET
 * Created: 2011
 */

USE master;
GO
CREATE DATABASE HRMS_DB;
GO
USE HRMS_DB;
GO

-- Departments Table
CREATE TABLE dbo.Departments (
    DepartmentID INT IDENTITY(1,1) PRIMARY KEY,
    DepartmentCode VARCHAR(10) UNIQUE NOT NULL,
    DepartmentName VARCHAR(100) NOT NULL,
    ManagerID INT NULL,
    IsActive BIT DEFAULT 1
);

-- Employees Table
CREATE TABLE dbo.Employees (
    EmployeeID INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeCode VARCHAR(20) UNIQUE NOT NULL,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    DateOfBirth DATE,
    Gender CHAR(1),
    Email VARCHAR(100),
    Phone VARCHAR(20),
    Address VARCHAR(255),
    City VARCHAR(50),
    State VARCHAR(50),
    ZipCode VARCHAR(10),
    DepartmentID INT NOT NULL,
    JobTitle VARCHAR(100),
    HireDate DATE NOT NULL,
    TerminationDate DATE NULL,
    EmploymentStatus VARCHAR(20) DEFAULT 'Active', -- Active, Terminated, On Leave
    BasicSalary DECIMAL(18,2),
    SupervisorID INT NULL,
    CreatedDate DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (DepartmentID) REFERENCES dbo.Departments(DepartmentID),
    FOREIGN KEY (SupervisorID) REFERENCES dbo.Employees(EmployeeID)
);

-- Attendance Table
CREATE TABLE dbo.Attendance (
    AttendanceID INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeID INT NOT NULL,
    AttendanceDate DATE NOT NULL,
    CheckInTime DATETIME,
    CheckOutTime DATETIME,
    WorkHours AS DATEDIFF(HOUR, CheckInTime, CheckOutTime),
    Status VARCHAR(20) DEFAULT 'Present', -- Present, Absent, Late, Half Day, On Leave
    Remarks VARCHAR(255),
    FOREIGN KEY (EmployeeID) REFERENCES dbo.Employees(EmployeeID),
    UNIQUE (EmployeeID, AttendanceDate)
);

-- Leave Types Table
CREATE TABLE dbo.LeaveTypes (
    LeaveTypeID INT IDENTITY(1,1) PRIMARY KEY,
    LeaveTypeName VARCHAR(50) NOT NULL,
    MaxDaysPerYear INT DEFAULT 0,
    IsPaid BIT DEFAULT 1
);

-- Leave Requests Table
CREATE TABLE dbo.LeaveRequests (
    LeaveRequestID INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeID INT NOT NULL,
    LeaveTypeID INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    TotalDays AS DATEDIFF(DAY, StartDate, EndDate) + 1,
    Reason VARCHAR(500),
    Status VARCHAR(20) DEFAULT 'Pending', -- Pending, Approved, Rejected
    ApprovedBy INT NULL,
    ApprovalDate DATETIME NULL,
    RequestDate DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (EmployeeID) REFERENCES dbo.Employees(EmployeeID),
    FOREIGN KEY (LeaveTypeID) REFERENCES dbo.LeaveTypes(LeaveTypeID),
    FOREIGN KEY (ApprovedBy) REFERENCES dbo.Employees(EmployeeID)
);

-- Payroll Table
CREATE TABLE dbo.Payroll (
    PayrollID INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeID INT NOT NULL,
    PayPeriodStart DATE NOT NULL,
    PayPeriodEnd DATE NOT NULL,
    BasicSalary DECIMAL(18,2) NOT NULL,
    Allowances DECIMAL(18,2) DEFAULT 0,
    Deductions DECIMAL(18,2) DEFAULT 0,
    GrossSalary AS (BasicSalary + Allowances),
    NetSalary AS (BasicSalary + Allowances - Deductions),
    PaymentDate DATE,
    PaymentStatus VARCHAR(20) DEFAULT 'Pending', -- Pending, Processed, Paid
    ProcessedBy VARCHAR(50),
    ProcessedDate DATETIME,
    FOREIGN KEY (EmployeeID) REFERENCES dbo.Employees(EmployeeID)
);

-- Performance Reviews Table
CREATE TABLE dbo.PerformanceReviews (
    ReviewID INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeID INT NOT NULL,
    ReviewDate DATE NOT NULL,
    ReviewPeriodStart DATE,
    ReviewPeriodEnd DATE,
    ReviewerID INT NOT NULL,
    Rating INT CHECK (Rating BETWEEN 1 AND 5),
    Comments VARCHAR(MAX),
    FOREIGN KEY (EmployeeID) REFERENCES dbo.Employees(EmployeeID),
    FOREIGN KEY (ReviewerID) REFERENCES dbo.Employees(EmployeeID)
);

-- Create Indexes
CREATE INDEX IX_Employees_Department ON dbo.Employees(DepartmentID);
CREATE INDEX IX_Attendance_Date ON dbo.Attendance(AttendanceDate);
CREATE INDEX IX_Payroll_Employee ON dbo.Payroll(EmployeeID);

-- Insert Sample Leave Types
INSERT INTO dbo.LeaveTypes (LeaveTypeName, MaxDaysPerYear, IsPaid)
VALUES 
('Annual Leave', 20, 1),
('Sick Leave', 10, 1),
('Casual Leave', 5, 1),
('Unpaid Leave', 0, 0);

PRINT 'HRMS Database created successfully';
GO
