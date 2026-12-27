Imports System.Data.SqlClient
Imports System.Configuration

' FIX: brings an existing SkillSwapDB up to date automatically when the website starts,
' so nobody has to remember to run FixDatabase.sql. Every step checks first, so it is safe
' to run every time. If the database cannot be reached, the site still starts normally.
Public Module DatabaseSetup

    Private ReadOnly Steps As String() = {
        "IF COL_LENGTH('dbo.Users', 'PasswordHash') < 255 " &
        "ALTER TABLE dbo.Users ALTER COLUMN PasswordHash VARCHAR(255) NOT NULL",
        "IF OBJECT_ID('dbo.User_Skills', 'U') IS NOT NULL AND OBJECT_ID('dbo.UserSkills', 'U') IS NULL " &
        "EXEC sp_rename 'dbo.User_Skills', 'UserSkills'",
        "IF OBJECT_ID('dbo.Messages', 'U') IS NULL " &
        "CREATE TABLE dbo.Messages (" &
        "MessageId INT IDENTITY(1,1) PRIMARY KEY, " &
        "SessionId INT NOT NULL REFERENCES dbo.Sessions(SessionId), " &
        "SenderId INT NOT NULL REFERENCES dbo.Users(UserId), " &
        "ReceiverId INT NOT NULL REFERENCES dbo.Users(UserId), " &
        "MessageText NVARCHAR(1000) NOT NULL, " &
        "IsRead BIT NOT NULL DEFAULT 0, " &
        "CreatedAt DATETIME NOT NULL DEFAULT GETDATE(), " &
        "CHECK (SenderId <> ReceiverId))",
        "IF COL_LENGTH('dbo.Notifications', 'SessionId') IS NULL " &
        "ALTER TABLE dbo.Notifications ADD SessionId INT NULL REFERENCES dbo.Sessions(SessionId)"
    }

    Public Sub EnsureSchema()
        Try
            Using con As New SqlConnection(
                ConfigurationManager.ConnectionStrings("SkillSwapConnection").ConnectionString)
                con.Open()
                For Each sql As String In Steps
                    Try
                        Using cmd As New SqlCommand(sql, con)
                            cmd.ExecuteNonQuery()
                        End Using
                    Catch ex As Exception
                        System.Diagnostics.Debug.WriteLine("DatabaseSetup step failed: " & ex.Message)
                    End Try
                Next
            End Using
        Catch ex As Exception
            System.Diagnostics.Debug.WriteLine("DatabaseSetup could not connect: " & ex.Message)
        End Try
    End Sub

End Module
