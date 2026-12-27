/* =========================================================
   SkillSwap – database schema and SAMPLE DATA (SQL Server)
   All people, e-mails and reviews below are invented test data.
   Run in SQL Server Management Studio (SSMS): open this file, press Execute (F5).
   WARNING: it drops and re-creates the SkillSwap tables, so all
   existing data in SkillSwapDB is replaced with this sample data.
   ========================================================= */

IF DB_ID('SkillSwapDB') IS NULL
    CREATE DATABASE SkillSwapDB;
GO
USE SkillSwapDB;
GO

/* ---------- Drop old tables (child tables first) ---------- */
IF OBJECT_ID('dbo.Messages','U')      IS NOT NULL DROP TABLE dbo.Messages;
IF OBJECT_ID('dbo.Reports','U')       IS NOT NULL DROP TABLE dbo.Reports;
IF OBJECT_ID('dbo.Notifications','U') IS NOT NULL DROP TABLE dbo.Notifications;
IF OBJECT_ID('dbo.Reviews','U')       IS NOT NULL DROP TABLE dbo.Reviews;
IF OBJECT_ID('dbo.Sessions','U')      IS NOT NULL DROP TABLE dbo.Sessions;
IF OBJECT_ID('dbo.Availability','U')  IS NOT NULL DROP TABLE dbo.Availability;
IF OBJECT_ID('dbo.UserSkills','U')    IS NOT NULL DROP TABLE dbo.UserSkills;
IF OBJECT_ID('dbo.Skills','U')        IS NOT NULL DROP TABLE dbo.Skills;
IF OBJECT_ID('dbo.Users','U')         IS NOT NULL DROP TABLE dbo.Users;
GO

/* ---------- Tables ---------- */
CREATE TABLE dbo.Users (
    UserId       INT IDENTITY(1,1) PRIMARY KEY,
    FullName     NVARCHAR(100) NOT NULL,
    Email        NVARCHAR(150) NOT NULL UNIQUE,
    PasswordHash VARCHAR(255)  NOT NULL,      -- FIX (T01/T03): long enough for PBKDF2 hashes of new accounts
    Major        NVARCHAR(100) NULL,
    Bio          NVARCHAR(500) NULL,
    PhotoPath    NVARCHAR(255) NULL,
    Role         NVARCHAR(10)  NOT NULL DEFAULT 'Student' CHECK (Role IN ('Student','Admin')),
    IsActive     BIT           NOT NULL DEFAULT 1,
    CreatedAt    DATETIME      NOT NULL DEFAULT GETDATE()
);

CREATE TABLE dbo.Skills (
    SkillId  INT IDENTITY(1,1) PRIMARY KEY,
    Name     NVARCHAR(100) NOT NULL UNIQUE,
    Category NVARCHAR(50)  NOT NULL
);

CREATE TABLE dbo.UserSkills (
    UserId  INT NOT NULL REFERENCES dbo.Users(UserId),
    SkillId INT NOT NULL REFERENCES dbo.Skills(SkillId),
    Type    NVARCHAR(5)  NOT NULL CHECK (Type IN ('Teach','Learn')),
    Level   NVARCHAR(15) NOT NULL CHECK (Level IN ('Beginner','Intermediate','Advanced')),
    PRIMARY KEY (UserId, SkillId, Type)
);

CREATE TABLE dbo.Availability (
    AvailabilityId INT IDENTITY(1,1) PRIMARY KEY,
    UserId    INT NOT NULL REFERENCES dbo.Users(UserId),
    DayOfWeek NVARCHAR(10) NOT NULL CHECK (DayOfWeek IN ('Saturday','Sunday','Monday','Tuesday','Wednesday','Thursday','Friday')),
    StartTime TIME NOT NULL,
    EndTime   TIME NOT NULL,
    CHECK (EndTime > StartTime)
);

CREATE TABLE dbo.Sessions (
    SessionId   INT IDENTITY(1,1) PRIMARY KEY,
    TeacherId   INT NOT NULL REFERENCES dbo.Users(UserId),
    LearnerId   INT NOT NULL REFERENCES dbo.Users(UserId),
    SkillId     INT NOT NULL REFERENCES dbo.Skills(SkillId),
    SessionDate DATE NOT NULL,
    StartTime   TIME NOT NULL,
    Duration    INT  NOT NULL CHECK (Duration BETWEEN 15 AND 240),   -- minutes
    Mode        NVARCHAR(10)  NOT NULL CHECK (Mode IN ('Online','Campus')),
    LinkOrPlace NVARCHAR(255) NULL,
    Status      NVARCHAR(10)  NOT NULL DEFAULT 'Pending'
                CHECK (Status IN ('Pending','Accepted','Declined','Completed','Cancelled')),
    CreatedAt   DATETIME NOT NULL DEFAULT GETDATE(),
    CHECK (TeacherId <> LearnerId)
);

/* FIX: the Messages page needs this table (it was missing from the script) */
CREATE TABLE dbo.Messages (
    MessageId   INT IDENTITY(1,1) PRIMARY KEY,
    SessionId   INT NOT NULL REFERENCES dbo.Sessions(SessionId),
    SenderId    INT NOT NULL REFERENCES dbo.Users(UserId),
    ReceiverId  INT NOT NULL REFERENCES dbo.Users(UserId),
    MessageText NVARCHAR(1000) NOT NULL,
    IsRead      BIT NOT NULL DEFAULT 0,
    CreatedAt   DATETIME NOT NULL DEFAULT GETDATE(),
    CHECK (SenderId <> ReceiverId)
);

CREATE TABLE dbo.Reviews (
    ReviewId   INT IDENTITY(1,1) PRIMARY KEY,
    SessionId  INT NOT NULL REFERENCES dbo.Sessions(SessionId),
    ReviewerId INT NOT NULL REFERENCES dbo.Users(UserId),
    RevieweeId INT NOT NULL REFERENCES dbo.Users(UserId),
    Stars      INT NOT NULL CHECK (Stars BETWEEN 1 AND 5),
    Comment    NVARCHAR(500) NULL,
    CreatedAt  DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT UQ_Review_OnePerSession UNIQUE (SessionId, ReviewerId),
    CHECK (ReviewerId <> RevieweeId)
);

CREATE TABLE dbo.Notifications (
    NotificationId INT IDENTITY(1,1) PRIMARY KEY,
    UserId    INT NOT NULL REFERENCES dbo.Users(UserId),
    Message   NVARCHAR(300) NOT NULL,
    SessionId INT NULL REFERENCES dbo.Sessions(SessionId),   -- FIX: used by the Messages page
    IsRead    BIT NOT NULL DEFAULT 0,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE()
);

CREATE TABLE dbo.Reports (
    ReportId   INT IDENTITY(1,1) PRIMARY KEY,
    ReporterId INT NOT NULL REFERENCES dbo.Users(UserId),
    ReportedId INT NOT NULL REFERENCES dbo.Users(UserId),
    Reason     NVARCHAR(500) NOT NULL,
    Status     NVARCHAR(10)  NOT NULL DEFAULT 'Open' CHECK (Status IN ('Open','Resolved')),
    CreatedAt  DATETIME NOT NULL DEFAULT GETDATE(),
    CHECK (ReporterId <> ReportedId)
);
GO

/* =========================================================
   SAMPLE DATA
   Test logins:  admin@university.edu  /  Admin@123
                 any student e-mail    /  Test@123
   ========================================================= */
DECLARE @StudentPw VARCHAR(64) = CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', 'Test@123'), 2);
DECLARE @AdminPw   VARCHAR(64) = CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', 'Admin@123'), 2);

/* ---------- Users (1 admin + 24 students) ---------- */
SET IDENTITY_INSERT dbo.Users ON;
INSERT INTO dbo.Users (UserId, FullName, Email, PasswordHash, Major, Bio, Role) VALUES
(1, N'SkillSwap Admin', N'admin@university.edu', @AdminPw, NULL, N'Platform administrator.', 'Admin'),
(2, N'Sara Haddad', N'sara.haddad@university.edu', @StudentPw, N'Graphic Design', N'I love making posters and social media designs.', 'Student'),
(3, N'Omar Khalil', N'omar.khalil@university.edu', @StudentPw, N'Computer Science', N'Python developer who wants to get better at design.', 'Student'),
(4, N'Lina Mansour', N'lina.mansour@university.edu', @StudentPw, N'English Literature', N'Native-level English speaker, happy to practise conversation.', 'Student'),
(5, N'Yazan Odeh', N'yazan.odeh@university.edu', @StudentPw, N'Accounting', N'Excel is my favourite tool.', 'Student'),
(6, N'Rania Saleh', N'rania.saleh@university.edu', @StudentPw, N'Software Engineering', N'Front-end developer and UI enthusiast.', 'Student'),
(7, N'Khaled Nasser', N'khaled.nasser@university.edu', @StudentPw, N'Journalism', N'Photographer for the university magazine.', 'Student'),
(8, N'Dana Awad', N'dana.awad@university.edu', @StudentPw, N'Business', N'I give presentations every week.', 'Student'),
(9, N'Hamza Qasem', N'hamza.qasem@university.edu', @StudentPw, N'French Language', N'French tutor at a language centre.', 'Student'),
(10, N'Noor Zaid', N'noor.zaid@university.edu', @StudentPw, N'Computer Information Systems', N'Database and SQL lover.', 'Student'),
(11, N'Faris Jaber', N'faris.jaber@university.edu', @StudentPw, N'German Language', N'Lived in Berlin for two years.', 'Student'),
(12, N'Mais Hamdan', N'mais.hamdan@university.edu', @StudentPw, N'Mathematics', N'I enjoy explaining maths step by step.', 'Student'),
(13, N'Tareq Salem', N'tareq.salem@university.edu', @StudentPw, N'Computer Science', N'Java and C# programmer.', 'Student'),
(14, N'Hala Bakr', N'hala.bakr@university.edu', @StudentPw, N'Arabic Language', N'Writing and editing are my passion.', 'Student'),
(15, N'Zaid Rashed', N'zaid.rashed@university.edu', @StudentPw, N'Media Production', N'I edit videos for YouTube channels.', 'Student'),
(16, N'Aseel Darwish', N'aseel.darwish@university.edu', @StudentPw, N'Architecture', N'I use Figma and Photoshop daily.', 'Student'),
(17, N'Mohammad Tamimi', N'mohammad.tamimi@university.edu', @StudentPw, N'Electrical Engineering', N'MATLAB and Python for data.', 'Student'),
(18, N'Leen Abbadi', N'leen.abbadi@university.edu', @StudentPw, N'Marketing', N'Social media content creator.', 'Student'),
(19, N'Ahmad Shawabkeh', N'ahmad.shawabkeh@university.edu', @StudentPw, N'Computer Science', N'Web developer working on freelance projects.', 'Student'),
(20, N'Ruba Nimer', N'ruba.nimer@university.edu', @StudentPw, N'Translation', N'I speak English, French and Arabic.', 'Student'),
(21, N'Sami Hijazi', N'sami.hijazi@university.edu', @StudentPw, N'Data Science', N'Statistics and Python for data analysis.', 'Student'),
(22, N'Jana Qudah', N'jana.qudah@university.edu', @StudentPw, N'Computer Information Systems', N'Learning to build websites.', 'Student'),
(23, N'Basel Atieh', N'basel.atieh@university.edu', @StudentPw, N'Business Information Technology', N'PowerPoint and Excel for business reports.', 'Student'),
(24, N'Yara Hussein', N'yara.hussein@university.edu', @StudentPw, N'Software Engineering', N'C# and SQL Server developer.', 'Student'),
(25, N'Wael Masri', N'wael.masri@university.edu', @StudentPw, N'Physics', N'Calculus and physics tutor.', 'Student');
SET IDENTITY_INSERT dbo.Users OFF;

/* ---------- Skills ---------- */
SET IDENTITY_INSERT dbo.Skills ON;
INSERT INTO dbo.Skills (SkillId, Name, Category) VALUES
(1, N'Canva', N'Design'),
(2, N'Photoshop', N'Design'),
(3, N'Figma (UI design)', N'Design'),
(4, N'Video Editing', N'Design'),
(5, N'Python', N'Programming'),
(6, N'Java', N'Programming'),
(7, N'C#', N'Programming'),
(8, N'Web Development (HTML/CSS)', N'Programming'),
(9, N'SQL', N'Programming'),
(10, N'VB.NET', N'Programming'),
(11, N'English Conversation', N'Languages'),
(12, N'French', N'Languages'),
(13, N'German', N'Languages'),
(14, N'Arabic Writing', N'Languages'),
(15, N'Excel', N'Office'),
(16, N'PowerPoint', N'Office'),
(17, N'Photography', N'Media'),
(18, N'Statistics', N'Academic'),
(19, N'Calculus', N'Academic'),
(20, N'Public Speaking', N'Soft Skills');
SET IDENTITY_INSERT dbo.Skills OFF;

/* ---------- UserSkills (Teach / Learn) ---------- */
INSERT INTO dbo.UserSkills (UserId, SkillId, Type, Level) VALUES
(2, 1, 'Teach', 'Advanced'),   -- Sara Haddad teaches Canva
(2, 2, 'Teach', 'Intermediate'),   -- Sara Haddad teaches Photoshop
(2, 5, 'Learn', 'Beginner'),   -- Sara Haddad wants Python
(3, 5, 'Teach', 'Advanced'),   -- Omar Khalil teaches Python
(3, 9, 'Teach', 'Intermediate'),   -- Omar Khalil teaches SQL
(3, 1, 'Learn', 'Beginner'),   -- Omar Khalil wants Canva
(4, 11, 'Teach', 'Advanced'),   -- Lina Mansour teaches English Conversation
(4, 20, 'Teach', 'Intermediate'),   -- Lina Mansour teaches Public Speaking
(4, 15, 'Learn', 'Beginner'),   -- Lina Mansour wants Excel
(5, 15, 'Teach', 'Advanced'),   -- Yazan Odeh teaches Excel
(5, 18, 'Teach', 'Intermediate'),   -- Yazan Odeh teaches Statistics
(5, 11, 'Learn', 'Intermediate'),   -- Yazan Odeh wants English Conversation
(6, 8, 'Teach', 'Advanced'),   -- Rania Saleh teaches Web Development (HTML/CSS)
(6, 3, 'Teach', 'Intermediate'),   -- Rania Saleh teaches Figma (UI design)
(6, 17, 'Learn', 'Beginner'),   -- Rania Saleh wants Photography
(7, 17, 'Teach', 'Advanced'),   -- Khaled Nasser teaches Photography
(7, 4, 'Teach', 'Intermediate'),   -- Khaled Nasser teaches Video Editing
(7, 8, 'Learn', 'Beginner'),   -- Khaled Nasser wants Web Development (HTML/CSS)
(8, 16, 'Teach', 'Advanced'),   -- Dana Awad teaches PowerPoint
(8, 20, 'Teach', 'Advanced'),   -- Dana Awad teaches Public Speaking
(8, 12, 'Learn', 'Beginner'),   -- Dana Awad wants French
(9, 12, 'Teach', 'Advanced'),   -- Hamza Qasem teaches French
(9, 16, 'Learn', 'Intermediate'),   -- Hamza Qasem wants PowerPoint
(10, 9, 'Teach', 'Advanced'),   -- Noor Zaid teaches SQL
(10, 10, 'Teach', 'Intermediate'),   -- Noor Zaid teaches VB.NET
(10, 13, 'Learn', 'Beginner'),   -- Noor Zaid wants German
(11, 13, 'Teach', 'Advanced'),   -- Faris Jaber teaches German
(11, 9, 'Learn', 'Beginner'),   -- Faris Jaber wants SQL
(12, 19, 'Teach', 'Advanced'),   -- Mais Hamdan teaches Calculus
(12, 18, 'Teach', 'Advanced'),   -- Mais Hamdan teaches Statistics
(12, 6, 'Learn', 'Beginner'),   -- Mais Hamdan wants Java
(13, 6, 'Teach', 'Advanced'),   -- Tareq Salem teaches Java
(13, 7, 'Teach', 'Intermediate'),   -- Tareq Salem teaches C#
(13, 19, 'Learn', 'Intermediate'),   -- Tareq Salem wants Calculus
(14, 14, 'Teach', 'Advanced'),   -- Hala Bakr teaches Arabic Writing
(14, 4, 'Learn', 'Beginner'),   -- Hala Bakr wants Video Editing
(15, 4, 'Teach', 'Advanced'),   -- Zaid Rashed teaches Video Editing
(15, 2, 'Teach', 'Intermediate'),   -- Zaid Rashed teaches Photoshop
(15, 14, 'Learn', 'Intermediate'),   -- Zaid Rashed wants Arabic Writing
(16, 3, 'Teach', 'Advanced'),   -- Aseel Darwish teaches Figma (UI design)
(16, 2, 'Teach', 'Advanced'),   -- Aseel Darwish teaches Photoshop
(16, 5, 'Learn', 'Beginner'),   -- Aseel Darwish wants Python
(16, 15, 'Learn', 'Beginner'),   -- Aseel Darwish wants Excel
(17, 5, 'Teach', 'Intermediate'),   -- Mohammad Tamimi teaches Python
(17, 18, 'Teach', 'Intermediate'),   -- Mohammad Tamimi teaches Statistics
(17, 3, 'Learn', 'Beginner'),   -- Mohammad Tamimi wants Figma (UI design)
(18, 1, 'Teach', 'Advanced'),   -- Leen Abbadi teaches Canva
(18, 17, 'Teach', 'Intermediate'),   -- Leen Abbadi teaches Photography
(18, 16, 'Learn', 'Beginner'),   -- Leen Abbadi wants PowerPoint
(19, 8, 'Teach', 'Intermediate'),   -- Ahmad Shawabkeh teaches Web Development (HTML/CSS)
(19, 6, 'Teach', 'Intermediate'),   -- Ahmad Shawabkeh teaches Java
(19, 20, 'Learn', 'Beginner'),   -- Ahmad Shawabkeh wants Public Speaking
(20, 12, 'Teach', 'Intermediate'),   -- Ruba Nimer teaches French
(20, 11, 'Teach', 'Advanced'),   -- Ruba Nimer teaches English Conversation
(20, 1, 'Learn', 'Beginner'),   -- Ruba Nimer wants Canva
(21, 18, 'Teach', 'Advanced'),   -- Sami Hijazi teaches Statistics
(21, 5, 'Teach', 'Advanced'),   -- Sami Hijazi teaches Python
(21, 13, 'Learn', 'Beginner'),   -- Sami Hijazi wants German
(22, 15, 'Teach', 'Intermediate'),   -- Jana Qudah teaches Excel
(22, 10, 'Teach', 'Beginner'),   -- Jana Qudah teaches VB.NET
(22, 8, 'Learn', 'Intermediate'),   -- Jana Qudah wants Web Development (HTML/CSS)
(23, 16, 'Teach', 'Intermediate'),   -- Basel Atieh teaches PowerPoint
(23, 15, 'Teach', 'Intermediate'),   -- Basel Atieh teaches Excel
(23, 9, 'Learn', 'Beginner'),   -- Basel Atieh wants SQL
(24, 7, 'Teach', 'Advanced'),   -- Yara Hussein teaches C#
(24, 9, 'Teach', 'Intermediate'),   -- Yara Hussein teaches SQL
(24, 17, 'Learn', 'Beginner'),   -- Yara Hussein wants Photography
(25, 19, 'Teach', 'Advanced'),   -- Wael Masri teaches Calculus
(25, 7, 'Learn', 'Beginner');   -- Wael Masri wants C#

/* ---------- Availability ---------- */
INSERT INTO dbo.Availability (UserId, DayOfWeek, StartTime, EndTime) VALUES
(2, 'Sunday', '10:00', '12:00'),
(2, 'Tuesday', '14:00', '16:00'),
(3, 'Sunday', '10:00', '12:00'),
(3, 'Wednesday', '12:00', '14:00'),
(4, 'Monday', '09:00', '11:00'),
(4, 'Thursday', '13:00', '15:00'),
(5, 'Monday', '09:00', '11:00'),
(6, 'Tuesday', '11:00', '13:00'),
(6, 'Wednesday', '15:00', '17:00'),
(7, 'Tuesday', '11:00', '13:00'),
(8, 'Sunday', '13:00', '15:00'),
(9, 'Sunday', '13:00', '15:00'),
(9, 'Thursday', '10:00', '12:00'),
(10, 'Monday', '12:00', '14:00'),
(11, 'Monday', '12:00', '14:00'),
(12, 'Wednesday', '10:00', '12:00'),
(13, 'Wednesday', '10:00', '12:00'),
(13, 'Thursday', '14:00', '16:00'),
(14, 'Tuesday', '09:00', '11:00'),
(15, 'Tuesday', '09:00', '11:00'),
(16, 'Sunday', '15:00', '17:00'),
(17, 'Sunday', '15:00', '17:00'),
(18, 'Monday', '14:00', '16:00'),
(19, 'Wednesday', '13:00', '15:00'),
(20, 'Thursday', '09:00', '11:00'),
(21, 'Monday', '10:00', '12:00'),
(22, 'Wednesday', '13:00', '15:00'),
(23, 'Tuesday', '13:00', '15:00'),
(24, 'Thursday', '11:00', '13:00'),
(25, 'Thursday', '11:00', '13:00');

/* ---------- Sessions (Completed, Accepted, Pending, Declined, Cancelled) ---------- */
SET IDENTITY_INSERT dbo.Sessions ON;
INSERT INTO dbo.Sessions (SessionId, TeacherId, LearnerId, SkillId, SessionDate, StartTime, Duration, Mode, LinkOrPlace, Status) VALUES
(1, 2, 3, 1, '2026-12-06', '10:00', 60, 'Campus', N'Library, Room 2', 'Completed'),
(2, 3, 2, 5, '2026-12-08', '14:00', 60, 'Online', N'https://meet.google.com/abc-defg-hij', 'Completed'),
(3, 4, 5, 11, '2026-12-07', '09:00', 60, 'Campus', N'Faculty of Arts, Café', 'Completed'),
(4, 5, 4, 15, '2026-12-10', '13:00', 90, 'Online', N'https://zoom.us/j/1234567890', 'Completed'),
(5, 6, 7, 8, '2026-12-09', '11:00', 120, 'Campus', N'IT Lab 3', 'Completed'),
(6, 7, 6, 17, '2026-12-13', '11:00', 60, 'Campus', N'University main garden', 'Completed'),
(7, 12, 13, 19, '2026-12-14', '10:00', 60, 'Online', N'https://meet.google.com/klm-nopq-rst', 'Completed'),
(8, 8, 9, 16, '2026-12-20', '13:00', 60, 'Campus', N'Business Faculty, Room 105', 'Accepted'),
(9, 9, 8, 12, '2026-12-24', '10:00', 60, 'Online', N'https://meet.google.com/uvw-xyza-bcd', 'Accepted'),
(10, 10, 11, 9, '2026-12-21', '12:00', 90, 'Campus', N'IT Lab 1', 'Accepted'),
(11, 13, 12, 6, '2026-12-23', '10:00', 60, 'Online', N'https://zoom.us/j/9876543210', 'Pending'),
(12, 15, 14, 4, '2026-12-22', '09:00', 60, 'Campus', N'Media Studio', 'Pending'),
(13, 21, 17, 18, '2026-12-21', '10:00', 60, 'Online', N'https://meet.google.com/efg-hijk-lmn', 'Pending'),
(14, 16, 17, 3, '2026-12-20', '15:00', 60, 'Campus', N'Architecture Building, Studio 4', 'Declined'),
(15, 18, 20, 1, '2026-12-12', '14:00', 60, 'Online', N'https://zoom.us/j/5556667778', 'Cancelled');
SET IDENTITY_INSERT dbo.Sessions OFF;

/* ---------- Reviews (only for Completed sessions, one per person per session) ---------- */
INSERT INTO dbo.Reviews (SessionId, ReviewerId, RevieweeId, Stars, Comment) VALUES
(1, 3, 2, 5, N'Sara explained Canva templates very clearly. Great session!'),
(1, 2, 3, 5, N'Omar was a quick learner and very polite.'),
(2, 2, 3, 5, N'Omar is patient and explains Python step by step.'),
(2, 3, 2, 4, N'Sara learned fast and asked good questions.'),
(3, 5, 4, 4, N'Lina helped me speak with more confidence.'),
(3, 4, 5, 5, N'Yazan was motivated and well prepared.'),
(4, 4, 5, 5, N'Yazan showed me useful Excel shortcuts and formulas.'),
(4, 5, 4, 4, N'Lina practised a lot, great student.'),
(5, 7, 6, 4, N'Rania''s HTML and CSS tips were very practical.'),
(5, 6, 7, 5, N'Khaled did all the exercises, nice work.'),
(6, 6, 7, 5, N'Khaled taught me how to use light in portraits.'),
(6, 7, 6, 4, N'Rania was creative and fun to teach.'),
(7, 13, 12, 5, N'Mais made calculus much easier to understand.');

/* ---------- Notifications ---------- */
INSERT INTO dbo.Notifications (UserId, Message, IsRead) VALUES
(13, N'Mais Hamdan sent you a session request for Java.', 0),
(15, N'Hala Bakr sent you a session request for Video Editing.', 0),
(21, N'Mohammad Tamimi sent you a session request for Statistics.', 0),
(8, N'Hamza Qasem accepted your French session request for 24 Dec.', 1),
(9, N'Dana Awad accepted your PowerPoint session request for 20 Dec.', 1),
(17, N'Aseel Darwish declined your Figma session request.', 1),
(12, N'Please leave a review for your Calculus session with Tareq Salem.', 0);

/* ---------- Reports ---------- */
INSERT INTO dbo.Reports (ReporterId, ReportedId, Reason, Status) VALUES
(20, 18, N'Cancelled the session at the last minute without a message.', 'Open');
GO

/* ---------- Quick check: row counts ---------- */
SELECT 'Users' AS TableName, COUNT(*) AS RowsCount FROM dbo.Users
UNION ALL SELECT 'Skills', COUNT(*) FROM dbo.Skills
UNION ALL SELECT 'UserSkills', COUNT(*) FROM dbo.UserSkills
UNION ALL SELECT 'Availability', COUNT(*) FROM dbo.Availability
UNION ALL SELECT 'Sessions', COUNT(*) FROM dbo.Sessions
UNION ALL SELECT 'Reviews', COUNT(*) FROM dbo.Reviews
UNION ALL SELECT 'Notifications', COUNT(*) FROM dbo.Notifications
UNION ALL SELECT 'Reports', COUNT(*) FROM dbo.Reports;
GO
