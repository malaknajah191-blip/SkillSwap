Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration

' FIX (Matches): the queries used the table name User_Skills, but the database table is UserSkills (10 places).
Public Class Matches
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("UserID") Is Nothing Then
            Response.Redirect("Login.aspx")
            Return
        End If

        If Not IsPostBack Then
            LoadMatches()
        End If
    End Sub

    Private Sub LoadMatches()
        ' TheyTeach = skills the other student teaches that I want to learn
        ' ITeach    = skills I teach that the other student wants to learn
        Dim query As String =
            "WITH M AS ( " &
            "  SELECT u.UserId, u.FullName, ISNULL(u.Major, '') AS Major, " &
            "    (SELECT COUNT(*) FROM UserSkills t JOIN UserSkills l ON l.SkillId = t.SkillId AND l.UserId = @Me AND l.Type = 'Learn' " &
            "       WHERE t.UserId = u.UserId AND t.Type = 'Teach') AS TheyTeachCount, " &
            "    (SELECT COUNT(*) FROM UserSkills t JOIN UserSkills l ON l.SkillId = t.SkillId AND l.UserId = u.UserId AND l.Type = 'Learn' " &
            "       WHERE t.UserId = @Me AND t.Type = 'Teach') AS ITeachCount, " &
            "    ISNULL(STUFF((SELECT ', ' + s.Name FROM UserSkills t JOIN UserSkills l ON l.SkillId = t.SkillId AND l.UserId = @Me AND l.Type = 'Learn' " &
            "       JOIN Skills s ON s.SkillId = t.SkillId WHERE t.UserId = u.UserId AND t.Type = 'Teach' FOR XML PATH('')), 1, 2, ''), '') AS TheyTeach, " &
            "    ISNULL(STUFF((SELECT ', ' + s.Name FROM UserSkills t JOIN UserSkills l ON l.SkillId = t.SkillId AND l.UserId = u.UserId AND l.Type = 'Learn' " &
            "       JOIN Skills s ON s.SkillId = t.SkillId WHERE t.UserId = @Me AND t.Type = 'Teach' FOR XML PATH('')), 1, 2, ''), '') AS ITeach, " &
            "    (SELECT TOP 1 t.SkillId FROM UserSkills t JOIN UserSkills l ON l.SkillId = t.SkillId AND l.UserId = @Me AND l.Type = 'Learn' " &
            "       WHERE t.UserId = u.UserId AND t.Type = 'Teach') AS FirstSkillId " &
            "  FROM Users u WHERE u.UserId <> @Me AND u.IsActive = 1 AND u.Role = 'Student' ) " &
            "SELECT *, CASE WHEN TheyTeachCount > 0 AND ITeachCount > 0 THEN 1 ELSE 0 END AS IsPerfect " &
            "FROM M WHERE TheyTeachCount > 0 OR ITeachCount > 0 " &
            "ORDER BY IsPerfect DESC, TheyTeachCount + ITeachCount DESC, FullName"

        Try
            Dim table As New DataTable()
            Using con As New SqlConnection(ConfigurationManager.ConnectionStrings("SkillSwapConnection").ConnectionString)
                Using cmd As New SqlCommand(query, con)
                    cmd.Parameters.AddWithValue("@Me", Convert.ToInt32(Session("UserID")))
                    Using da As New SqlDataAdapter(cmd)
                        da.Fill(table)
                    End Using
                End Using
            End Using

            rptMatches.DataSource = table
            rptMatches.DataBind()

            If table.Rows.Count = 0 Then
                lblMessage.Text = "No matches yet. Add the skills you teach and want to learn on the My Skills page."
            Else
                lblMessage.Text = table.Rows.Count.ToString() & " student(s) match your skills."
            End If

        Catch ex As Exception
            lblMessage.Text = "Unable to load matches. Please try again. (" & ex.Message.Replace("<", "").Replace(">", "") & ")"
        End Try
    End Sub

End Class
