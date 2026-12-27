Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration

' FIX (T16): the queries used the table name User_Skills, but the database table is UserSkills (1 places).
Public Class Search
    Inherits System.Web.UI.Page

    Private ReadOnly Property ConnStr As String
        Get
            Return ConfigurationManager.ConnectionStrings("SkillSwapConnection").ConnectionString
        End Get
    End Property

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("UserID") Is Nothing Then
            Response.Redirect("Login.aspx")
            Return
        End If

        If Not IsPostBack Then
            Dim q As String = Request.QueryString("q")
            If q IsNot Nothing Then txtSearch.Text = q.Trim()
            LoadResults()
        End If
    End Sub

    Protected Sub btnSearch_Click(sender As Object, e As EventArgs) Handles btnSearch.Click
        LoadResults()
    End Sub

    Private Sub LoadResults()
        Dim term As String = txtSearch.Text.Trim()
        Dim table As New DataTable()

        Try
            Using con As New SqlConnection(ConnStr)
                Dim query As String =
                    "SELECT u.UserId, u.FullName, ISNULL(u.Major, '') AS Major, " &
                    "s.SkillId, s.Name AS SkillName, s.Category, us.Level " &
                    "FROM UserSkills us " &
                    "JOIN Users u ON u.UserId = us.UserId " &
                    "JOIN Skills s ON s.SkillId = us.SkillId " &
                    "WHERE us.Type = 'Teach' AND u.IsActive = 1 AND u.UserId <> @Me " &
                    "AND (@Term = '' OR s.Name LIKE @Like OR s.Category LIKE @Like) " &
                    "ORDER BY s.Name, u.FullName"

                Using cmd As New SqlCommand(query, con)
                    cmd.Parameters.AddWithValue("@Me", Convert.ToInt32(Session("UserID")))
                    cmd.Parameters.AddWithValue("@Term", term)
                    cmd.Parameters.AddWithValue("@Like", "%" & term & "%")
                    Using da As New SqlDataAdapter(cmd)
                        da.Fill(table)
                    End Using
                End Using
            End Using

            rptResults.DataSource = table
            rptResults.DataBind()

            If table.Rows.Count = 0 Then
                lblMessage.Text = "No students teach this skill yet. Try another word."
            ElseIf term = "" Then
                lblMessage.Text = "Showing all skills offered by other students (" & table.Rows.Count.ToString() & ")."
            Else
                lblMessage.Text = table.Rows.Count.ToString() & " result(s) for """ & Server.HtmlEncode(term) & """."
            End If

        Catch ex As Exception
            lblMessage.Text = "Unable to load skills. Please try again. (" & Server.HtmlEncode(ex.Message) & ")"
        End Try
    End Sub

End Class
