
Imports System.Data.SqlClient
Imports System.Configuration

Public Class Student
    Inherits System.Web.UI.MasterPage

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load

        If Session("UserID") Is Nothing Then
            Response.Redirect("Login.aspx")
            Return
        End If

    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender

        LoadNotificationCount()
        LoadMessageCount()

    End Sub

    Private Sub LoadNotificationCount()

        Try
            Using con As New SqlConnection(
                ConfigurationManager.ConnectionStrings("SkillSwapConnection").ConnectionString)

                Dim query As String =
                    "SELECT COUNT(*) FROM Notifications WHERE UserId = @Me AND IsRead = 0"

                Using cmd As New SqlCommand(query, con)

                    cmd.Parameters.AddWithValue("@Me", Convert.ToInt32(Session("UserID")))
                    con.Open()

                    Dim count As Integer = Convert.ToInt32(cmd.ExecuteScalar())

                    lblNotificationCount.Visible = (count > 0)

                    If count > 99 Then
                        lblNotificationCount.Text = "99+"
                    Else
                        lblNotificationCount.Text = count.ToString()
                    End If

                End Using
            End Using

        Catch ex As Exception
            lblNotificationCount.Visible = False
        End Try

    End Sub

    Private Sub LoadMessageCount()

        Try
            Using con As New SqlConnection(
                ConfigurationManager.ConnectionStrings("SkillSwapConnection").ConnectionString)

                Dim query As String =
                    "SELECT COUNT(*) FROM Messages WHERE ReceiverId = @Me AND IsRead = 0"

                Using cmd As New SqlCommand(query, con)

                    cmd.Parameters.AddWithValue("@Me", Convert.ToInt32(Session("UserID")))
                    con.Open()

                    Dim count As Integer = Convert.ToInt32(cmd.ExecuteScalar())

                    lblMessageCount.Visible = (count > 0)

                    If count > 99 Then
                        lblMessageCount.Text = "99+"
                    Else
                        lblMessageCount.Text = count.ToString()
                    End If

                End Using
            End Using

        Catch ex As Exception
            lblMessageCount.Visible = False
        End Try

    End Sub

    Protected Sub lnkLogout_Click(sender As Object, e As EventArgs)

        Session.Clear()
        Session.Abandon()

        Response.Redirect("Login.aspx")

    End Sub

End Class
