Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration

' PHASE 3: new admin page. Access is checked in Admin.Master (Role = Admin).
Public Class AdminDashboard
    Inherits System.Web.UI.Page

    Private ReadOnly Property ConnStr As String
        Get
            Return ConfigurationManager.ConnectionStrings("SkillSwapConnection").ConnectionString
        End Get
    End Property

    Private Function GetTable(query As String, ParamArray parameters() As SqlParameter) As DataTable
        Dim table As New DataTable()
        Using con As New SqlConnection(ConnStr)
            Using cmd As New SqlCommand(query, con)
                cmd.Parameters.AddRange(parameters)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(table)
                End Using
            End Using
        End Using
        Return table
    End Function

    Private Sub ShowMessage(message As String, success As Boolean)
        lblMessage.Text = Server.HtmlEncode(message)
        lblMessage.CssClass = "ss-msg " & If(success, "text-success", "text-danger")
    End Sub

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Not IsPostBack Then
            lblAdminName.Text = Server.HtmlEncode(Convert.ToString(Session("UserName")))
            LoadStats()
        End If
    End Sub

    Private Sub LoadStats()
        Try
            Dim stats As DataTable = GetTable(
                "SELECT " &
                "(SELECT COUNT(*) FROM Users WHERE Role = 'Student') AS Students, " &
                "(SELECT COUNT(*) FROM Users WHERE Role = 'Student' AND IsActive = 0) AS Blocked, " &
                "(SELECT COUNT(*) FROM Skills) AS Skills, " &
                "(SELECT COUNT(*) FROM Sessions) AS Sessions, " &
                "(SELECT COUNT(*) FROM Sessions WHERE Status = 'Completed') AS Completed, " &
                "(SELECT COUNT(*) FROM Reviews) AS Reviews, " &
                "(SELECT AVG(CAST(Stars AS DECIMAL(4,2))) FROM Reviews) AS AvgRating, " &
                "(SELECT COUNT(*) FROM Reports WHERE Status = 'Open') AS OpenReports")
            Dim row As DataRow = stats.Rows(0)
            lblStudents.Text = row("Students").ToString()
            lblBlocked.Text = row("Blocked").ToString()
            lblSkills.Text = row("Skills").ToString()
            lblSessions.Text = row("Sessions").ToString()
            lblCompleted.Text = row("Completed").ToString()
            lblReviews.Text = row("Reviews").ToString()
            lblOpenReports.Text = row("OpenReports").ToString()
            If Not IsDBNull(row("AvgRating")) Then
                lblAvgRating.Text = Convert.ToDecimal(row("AvgRating")).ToString("0.0")
            End If

            rptLatest.DataSource = GetTable(
                "SELECT TOP 8 sk.Name AS SkillName, t.FullName AS TeacherName, l.FullName AS LearnerName, se.Status, " &
                "CONVERT(VARCHAR(11), se.SessionDate, 106) AS DateText " &
                "FROM Sessions se JOIN Skills sk ON sk.SkillId = se.SkillId " &
                "JOIN Users t ON t.UserId = se.TeacherId JOIN Users l ON l.UserId = se.LearnerId " &
                "ORDER BY se.CreatedAt DESC")
            rptLatest.DataBind()

        Catch ex As Exception
            ShowMessage("Unable to load the dashboard. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", False)
        End Try
    End Sub

End Class
