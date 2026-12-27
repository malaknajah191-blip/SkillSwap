Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration

' PHASE 3: new admin page. Access is checked in Admin.Master (Role = Admin).
Public Class AdminReports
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
        If Not IsPostBack Then LoadReports()
    End Sub

    Protected Sub ddlStatus_SelectedIndexChanged(sender As Object, e As EventArgs) Handles ddlStatus.SelectedIndexChanged
        LoadReports()
    End Sub

    Private Sub LoadReports()
        Try
            Dim table As DataTable = GetTable(
                "SELECT r.ReportId, r.Reason, r.Status, CONVERT(VARCHAR(11), r.CreatedAt, 106) AS DateText, " &
                "a.FullName AS ReporterName, b.FullName AS ReportedName, b.IsActive AS ReportedActive " &
                "FROM Reports r JOIN Users a ON a.UserId = r.ReporterId JOIN Users b ON b.UserId = r.ReportedId " &
                "WHERE (@Status = '' OR r.Status = @Status) ORDER BY r.CreatedAt DESC",
                New SqlParameter("@Status", ddlStatus.SelectedValue))
            rptReports.DataSource = table
            rptReports.DataBind()
            pnlEmpty.Visible = (table.Rows.Count = 0)
        Catch ex As Exception
            ShowMessage("Unable to load reports. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", False)
        End Try
    End Sub

    Protected Sub rptReports_ItemCommand(source As Object, e As RepeaterCommandEventArgs) Handles rptReports.ItemCommand
        Dim reportId As Integer = Convert.ToInt32(e.CommandArgument)
        Try
            Using con As New SqlConnection(ConnStr)
                con.Open()
                If e.CommandName = "BlockUser" Then
                    Using cmd As New SqlCommand(
                        "UPDATE Users SET IsActive = 0 WHERE Role = 'Student' AND UserId = (SELECT ReportedId FROM Reports WHERE ReportId = @Id)", con)
                        cmd.Parameters.AddWithValue("@Id", reportId)
                        cmd.ExecuteNonQuery()
                    End Using
                ElseIf e.CommandName <> "Resolve" Then
                    Return
                End If
                Using cmd As New SqlCommand("UPDATE Reports SET Status = 'Resolved' WHERE ReportId = @Id", con)
                    cmd.Parameters.AddWithValue("@Id", reportId)
                    cmd.ExecuteNonQuery()
                End Using
            End Using
            ShowMessage(If(e.CommandName = "BlockUser", "The student was blocked and the report resolved.", "Report marked as resolved."), True)
        Catch ex As Exception
            ShowMessage("Unable to update the report. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", False)
        End Try
        LoadReports()
    End Sub

End Class
