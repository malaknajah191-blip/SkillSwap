
Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration

Public Class Notifications
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("UserID") Is Nothing Then
            Response.Redirect("Login.aspx")
            Return
        End If

        If Not IsPostBack Then
            LoadNotifications()
        End If
    End Sub

    Private Sub LoadNotifications()
        Try
            Dim table As New DataTable()

            Using con As New SqlConnection(ConfigurationManager.ConnectionStrings("SkillSwapConnection").ConnectionString)
                con.Open()

                Dim query As String =
                    "SELECT TOP 50 NotificationId, Message, IsRead, SessionId, " &
                    "CONVERT(VARCHAR(11), CreatedAt, 106) + ' ' + " &
                    "LEFT(CONVERT(VARCHAR(8), CreatedAt, 108), 5) AS WhenText " &
                    "FROM Notifications WHERE UserId = @Me " &
                    "ORDER BY CreatedAt DESC, NotificationId DESC"

                Using cmd As New SqlCommand(query, con)
                    cmd.Parameters.AddWithValue("@Me", Convert.ToInt32(Session("UserID")))
                    Using da As New SqlDataAdapter(cmd)
                        da.Fill(table)
                    End Using
                End Using

                Using cmd As New SqlCommand(
                    "UPDATE Notifications SET IsRead = 1 WHERE UserId = @Me AND IsRead = 0", con)
                    cmd.Parameters.AddWithValue("@Me", Convert.ToInt32(Session("UserID")))
                    cmd.ExecuteNonQuery()
                End Using

                ' FIX: the old code set IsRead = True on every row before showing them, so new
                ' notifications were never highlighted. The rows keep their real value now.
            End Using

            rptNotes.DataSource = table
            rptNotes.DataBind()
            pnlEmpty.Visible = (table.Rows.Count = 0)

        Catch ex As Exception
            lblMessage.Text = "Unable to load notifications. (" & Server.HtmlEncode(ex.Message) & ")"
        End Try
    End Sub

End Class
