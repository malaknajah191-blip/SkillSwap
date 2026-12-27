Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration

' PHASE 3: new admin page. Access is checked in Admin.Master (Role = Admin).
Public Class AdminUsers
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
        If Not IsPostBack Then LoadUsers()
    End Sub

    Protected Sub btnSearch_Click(sender As Object, e As EventArgs) Handles btnSearch.Click
        LoadUsers()
    End Sub

    Private Sub LoadUsers()
        Try
            Dim term As String = txtSearch.Text.Trim()
            Dim table As DataTable = GetTable(
                "SELECT u.UserId, u.FullName, u.Email, ISNULL(u.Major, '') AS Major, u.IsActive, " &
                "CASE WHEN u.IsActive = 1 THEN 'Active' ELSE 'Blocked' END AS StatusText, " &
                "CONVERT(VARCHAR(11), u.CreatedAt, 106) AS JoinedText, " &
                "(SELECT COUNT(*) FROM Sessions se WHERE se.TeacherId = u.UserId OR se.LearnerId = u.UserId) AS SessionCount " &
                "FROM Users u WHERE u.Role = 'Student' " &
                "AND (@Term = '' OR u.FullName LIKE @Like OR u.Email LIKE @Like OR u.Major LIKE @Like) " &
                "ORDER BY u.IsActive, u.FullName",
                New SqlParameter("@Term", term), New SqlParameter("@Like", "%" & term & "%"))
            rptUsers.DataSource = table
            rptUsers.DataBind()
            pnlEmpty.Visible = (table.Rows.Count = 0)
        Catch ex As Exception
            ShowMessage("Unable to load users. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", False)
        End Try
    End Sub

    Protected Sub rptUsers_ItemCommand(source As Object, e As RepeaterCommandEventArgs) Handles rptUsers.ItemCommand
        Dim userId As Integer = Convert.ToInt32(e.CommandArgument)
        Dim active As Integer
        Select Case e.CommandName
            Case "Block" : active = 0
            Case "Activate" : active = 1
            Case Else : Return
        End Select

        Try
            Using con As New SqlConnection(ConnStr)
                con.Open()
                ' Only students can be blocked, never an admin account
                Using cmd As New SqlCommand("UPDATE Users SET IsActive = @Active WHERE UserId = @Id AND Role = 'Student'", con)
                    cmd.Parameters.AddWithValue("@Active", active)
                    cmd.Parameters.AddWithValue("@Id", userId)
                    cmd.ExecuteNonQuery()
                End Using
                If active = 0 Then
                    ' A blocked student's pending requests are cancelled
                    Using cmd As New SqlCommand(
                        "UPDATE Sessions SET Status = 'Cancelled' WHERE Status = 'Pending' AND (TeacherId = @Id OR LearnerId = @Id)", con)
                        cmd.Parameters.AddWithValue("@Id", userId)
                        cmd.ExecuteNonQuery()
                    End Using
                End If
            End Using
            ShowMessage(If(active = 0, "The student was blocked.", "The student was activated."), True)
        Catch ex As Exception
            ShowMessage("Unable to update the user. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", False)
        End Try
        LoadUsers()
    End Sub

End Class
