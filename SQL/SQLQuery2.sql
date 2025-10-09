USE RHEANIELE_DB
CREATE PROCEDURE RegisterUser
    @firstname NVARCHAR(50),
    @lastname NVARCHAR(50),
    @age INT,
    @gender NVARCHAR(10),
    @phone NVARCHAR(20),
    @address NVARCHAR(50),
    @email NVARCHAR(50),
    @status NVARCHAR(10),
    @role NVARCHAR(50),
    @picture NVARCHAR(100),
    @DepartmentID INT  
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ProfileID NVARCHAR(20);
    DECLARE @Username NVARCHAR(50);
    DECLARE @Password NVARCHAR(50);

    SET @ProfileID = 'ST-' + CAST(ABS(CHECKSUM(NEWID())) % 1000000 AS NVARCHAR(10));
    SET @Username = @ProfileID;
    SET @Password = @ProfileID;

    INSERT INTO PROFILES (ProfileID, FirstName, LastName, Age, Gender, Phone, [Address], Email, [Status], Picture, DepartmentID)
    VALUES (@ProfileID, @firstname, @lastname, @age, @gender, @phone, @address, @email, @status, @picture, @DepartmentID);

    -- Get Role_ID from role name
    DECLARE @RoleID INT;
    SELECT @RoleID = Role_ID FROM ROLES WHERE RoleName = @role;

    -- Insert into Signup (temp plain password)
    INSERT INTO SIGNUP (Username, [Password], Role_ID, ProfileID)
    VALUES (@Username, @Password, @RoleID, @ProfileID);

    SELECT @Username AS GeneratedUsername, @Password AS GeneratedPassword;
END
GO


CREATE PROCEDURE LoginUsers
    @Username NVARCHAR(50),
    @Password NVARCHAR(64)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT u.ID AS SignupID,
           p.ProfileID,
           p.FirstName,
           p.LastName,
           p.Age,
           p.Gender,
           p.Phone,
           p.[Address],
           p.Email,
           p.[Status],
           p.Picture,
           r.RoleName,
           u.Role_ID
    FROM SIGNUP u
    INNER JOIN PROFILES p ON u.ProfileID = p.ProfileID
    INNER JOIN ROLES r ON u.Role_ID = r.Role_ID
    WHERE u.Username = @Username
      AND u.[Password] = @Password;
END
GO


CREATE PROCEDURE RegisterTeacher
    @firstname NVARCHAR(50),
    @lastname NVARCHAR(50),
    @age INT,
    @gender NVARCHAR(10),
    @phone NVARCHAR(20),
    @address NVARCHAR(50),
    @email NVARCHAR(50),
    @departmentID INT,
    @hireDate NVARCHAR(50),
    @picture NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ProfileID NVARCHAR(20);
    DECLARE @Username NVARCHAR(50);
    DECLARE @Password NVARCHAR(50);
    DECLARE @RoleID INT;

    SET @ProfileID = 'TE-' + CAST(ABS(CHECKSUM(NEWID())) % 1000000 AS NVARCHAR(10));
    SET @Username = @ProfileID;
    SET @Password = @ProfileID;

    -- Get RoleID for Teacher
    SELECT @RoleID = Role_ID FROM ROLES WHERE RoleName = 'Teacher';

    -- Insert into PROFILES
    INSERT INTO PROFILES (ProfileID, FirstName, LastName, Age, Gender, Phone, [Address], Email, [Status], Picture)
    VALUES (@ProfileID, @firstname, @lastname, @age, @gender, @phone, @address, @email, 'Active', @picture);

    -- Insert into SIGNUP
    INSERT INTO SIGNUP (Username, [Password], Role_ID, ProfileID)
    VALUES (@Username, @Password, @RoleID, @ProfileID);

    -- Insert into Instructors
    INSERT INTO Instructors (ProfileID, DepartmentID, HireDate)
    VALUES (@ProfileID, @departmentID, @hireDate);

    -- Return credentials
    SELECT @Username AS GeneratedUsername, @Password AS GeneratedPassword;
END
GO

CREATE PROCEDURE AddCourse
    @CourseName NVARCHAR(100),
    @CourseCode NVARCHAR(50),
    @Credits INT,
    @Description NVARCHAR(255) = NULL,
    @Status NVARCHAR(20) = 'Active',
    @SectionName NVARCHAR(50) = NULL,
    @InstructorID INT = NULL,
    @DepartmentID INT = NULL,
    @MaxCapacity INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Insert course
    INSERT INTO Courses (CourseName, CourseCode, Credits, [Description], [Status], InstructorID, DepartmentID)
    VALUES (@CourseName, @CourseCode, @Credits, @Description, @Status, @InstructorID, @DepartmentID);

    DECLARE @NewCourseID INT = SCOPE_IDENTITY();

    -- If SectionName is provided, insert into Sections
    IF @SectionName IS NOT NULL
    BEGIN
        INSERT INTO Sections (SectionName, CourseID, DepartmentID, InstructorID, MaxCapacity)
        VALUES (@SectionName, @NewCourseID, @DepartmentID, @InstructorID, @MaxCapacity);
    END

    -- Return new CourseID
    SELECT @NewCourseID AS NewCourseID;
END

GO

CREATE PROCEDURE AddSection
    @SectionName NVARCHAR(50),
    @CourseID INT,
    @InstructorID INT,
    @DepartmentID INT,
    @MaxCapacity INT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Sections (SectionName, CourseID, DepartmentID, InstructorID, MaxCapacity)
    VALUES (@SectionName, @CourseID, @DepartmentID, @InstructorID, @MaxCapacity);

    UPDATE Courses
    SET InstructorID = @InstructorID,
        DepartmentID = @DepartmentID
    WHERE CourseID = @CourseID;
END
GO

CREATE PROCEDURE EnrollStudent
    @StudentID INT,
    @CourseID INT,
    @SectionID INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Prevent duplicate enrollment
    IF EXISTS (SELECT 1 
               FROM Enrollments 
               WHERE StudentID = @StudentID AND CourseID = @CourseID AND SectionID = @SectionID)
    BEGIN
        RAISERROR('Student is already enrolled in this subject and section.', 16, 1);
        RETURN;
    END

    INSERT INTO Enrollments (StudentID, CourseID, SectionID)
    VALUES (@StudentID, @CourseID, @SectionID);
END;
