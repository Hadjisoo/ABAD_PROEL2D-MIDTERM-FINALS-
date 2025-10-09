CREATE DATABASE RHEANIELE_DB

USE RHEANIELE_DB

CREATE TABLE Departments 
(
    DepartmentID INT IDENTITY(1,1) PRIMARY KEY,
    DepartmentName NVARCHAR(100) NOT NULL
);

INSERT INTO Departments (DepartmentName)
VALUES ('SHS'), ('CBM'), ('CASP'), ('CCS'), ('CON');

CREATE TABLE Profiles 
(
    ProfileID NVARCHAR(20) PRIMARY KEY,
    FirstName NVARCHAR(50),
    LastName NVARCHAR(50),
    Age INT,
    Gender NVARCHAR(50),
    Phone NVARCHAR(20),
    [Address] NVARCHAR(50),
    Email NVARCHAR(50),
    [Status] NVARCHAR(20) DEFAULT 'Pending',
    Picture NVARCHAR(100),
    DepartmentID INT NULL,
    CONSTRAINT FK_Profiles_Departments FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

CREATE TABLE Roles 
(
    Role_ID INT IDENTITY(1,1) PRIMARY KEY,
    RoleName NVARCHAR(50)
);

CREATE TABLE Signup 
(
    ID INT PRIMARY KEY IDENTITY(1,1),
    Username NVARCHAR(50),
    [Password] VARCHAR(64),
    ProfileID NVARCHAR(20),
    Role_ID INT,
    CONSTRAINT FK_SIGNUP_Profiles FOREIGN KEY (ProfileID) REFERENCES PROFILES(ProfileID),
    CONSTRAINT FK_SIGNUP_Roles FOREIGN KEY (Role_ID) REFERENCES ROLES(Role_ID)
);

CREATE TABLE Logs 
(
    LogID INT PRIMARY KEY IDENTITY(1,1),
    UserName NVARCHAR(100),
    [Action] NVARCHAR(50),
    [Description] NVARCHAR(MAX),
    DateTimeStamp DATETIME DEFAULT GETDATE()
);

CREATE TABLE Instructors 
(
    InstructorID INT IDENTITY(1,1) PRIMARY KEY,
    ProfileID NVARCHAR(20),
    HireDate DATE NOT NULL DEFAULT GETDATE(),
    DepartmentID INT NOT NULL,
    FOREIGN KEY (ProfileID) REFERENCES Profiles(ProfileID),
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

CREATE TABLE Students (
    StudentID INT PRIMARY KEY IDENTITY(1,1),
    ProfileID NVARCHAR(20) FOREIGN KEY REFERENCES Profiles(ProfileID),
    EnrollmentDate DATE NOT NULL DEFAULT GETDATE()
);

CREATE TABLE Courses 
(
    CourseID INT IDENTITY(1,1) PRIMARY KEY,
    CourseName NVARCHAR(100) NOT NULL,
    CourseCode NVARCHAR(50) NOT NULL UNIQUE,
    [Description] NVARCHAR(255),
    Credits INT NOT NULL,
    InstructorID INT NULL,
    DepartmentID INT NULL,
    [Status] NVARCHAR(20) DEFAULT 'Active',
    FOREIGN KEY (InstructorID) REFERENCES Instructors(InstructorID),
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

CREATE TABLE Semesters 
(
    SemesterID INT IDENTITY(1,1) PRIMARY KEY,
    AcademicYear NVARCHAR(20) NOT NULL,
    TermName NVARCHAR(50) NOT NULL
);

CREATE TABLE Sections (
    SectionID INT IDENTITY(1,1) PRIMARY KEY,
    SectionName NVARCHAR(50) NOT NULL,
    CourseID INT NOT NULL,
    InstructorID INT NOT NULL,
    MaxCapacity INT NOT NULL DEFAULT 40,
    DepartmentID INT NOT NULL,
    FOREIGN KEY (CourseID) REFERENCES Courses(CourseID),
    FOREIGN KEY (InstructorID) REFERENCES Instructors(InstructorID),
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

CREATE TABLE Enrollments (
    EnrollmentID INT IDENTITY(1,1) PRIMARY KEY,
    StudentID NVARCHAR(20),
    CourseID INT NOT NULL,
    SemesterID INT NOT NULL,
    Grade DECIMAL(5,2) NULL,
    DateRecorded DATETIME NOT NULL DEFAULT GETDATE(),
    SectionID INT NOT NULL,
    FOREIGN KEY (StudentID) REFERENCES Profiles(ProfileID),
    FOREIGN KEY (CourseID) REFERENCES Courses(CourseID),
    FOREIGN KEY (SemesterID) REFERENCES Semesters(SemesterID),
    FOREIGN KEY (SectionID) REFERENCES Sections(SectionID)
);

INSERT INTO ROLES (RoleName) VALUES ('Admin'), ('Teacher'), ('Student');

INSERT INTO Semesters (AcademicYear, TermName)
VALUES 
('2025-2026', '1st Semester'),
('2025-2026', '2nd Semester'),
('2025-2026', 'Summer');

SELECT * FROM Logs
SELECT * FROM Signup
SELECT * FROM Profiles
SELECT * FROM Instructors
SELECT * FROM Roles
SELECT * FROM Departments
SELECT * FROM Courses
SELECT * FROM Semesters
SELECT * FROM Enrollments
SELECT * FROM Sections
SELECT * FROM Students
