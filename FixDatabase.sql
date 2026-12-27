/* SkillSwap - fix an EXISTING SkillSwapDB without losing data.
   Run once in SSMS (open this file, press Execute).
   Safe to run more than once: each step checks first.
   (Or re-run SkillSwap_SampleData.sql to rebuild everything with the sample data.) */
USE SkillSwapDB;
GO

/* 1. T01/T03: new accounts save a 76-character PBKDF2 hash; VARCHAR(64) was too short */
ALTER TABLE dbo.Users ALTER COLUMN PasswordHash VARCHAR(255) NOT NULL;
GO

/* 2. T16/T23: the code now uses the table name UserSkills everywhere.
      If this database has the table under the name User_Skills, rename it. */
IF OBJECT_ID('dbo.User_Skills','U') IS NOT NULL AND OBJECT_ID('dbo.UserSkills','U') IS NULL
    EXEC sp_rename 'dbo.User_Skills', 'UserSkills';
GO

/* 3. The Messages page needs a Messages table */
IF OBJECT_ID('dbo.Messages','U') IS NULL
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
GO

/* 4. The Messages page saves the session with each notification */
IF COL_LENGTH('dbo.Notifications','SessionId') IS NULL
    ALTER TABLE dbo.Notifications ADD SessionId INT NULL REFERENCES dbo.Sessions(SessionId);
GO

/* Check: should show 255, UserSkills and Messages */
SELECT CHARACTER_MAXIMUM_LENGTH AS PasswordHashLength FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Users' AND COLUMN_NAME = 'PasswordHash';
SELECT name FROM sys.tables WHERE name IN ('User_Skills','UserSkills','Messages');
