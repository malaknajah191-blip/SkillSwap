Imports System.Data.SqlClient
Imports System.Configuration

Public Class ForgotPassword
    Inherits System.Web.UI.Page

    Protected Sub btnVerify_Click(sender As Object, e As EventArgs) Handles btnVerify.Click

        Dim fullName As String = txtFullName.Text.Trim()
        Dim email As String = txtEmail.Text.Trim().ToLower()

        If fullName = "" Or email = "" Then
            ShowMessage("Please fill in all fields.", "text-danger")
            Return
        End If

        Try
            Dim connectionString As String =
                ConfigurationManager.ConnectionStrings("SkillSwapConnection").ConnectionString

            Using con As New SqlConnection(connectionString)

                Dim query As String =
                    "SELECT UserId FROM Users WHERE FullName = @FullName AND Email = @Email"

                Using cmd As New SqlCommand(query, con)

                    cmd.Parameters.AddWithValue("@FullName", fullName)
                    cmd.Parameters.AddWithValue("@Email", email)

                    con.Open()

                    Dim result As Object = cmd.ExecuteScalar()

                    If result IsNot Nothing Then

                        Session("ResetUserID") = Convert.ToInt32(result)

                        Response.Redirect("ResetPassword.aspx")

                    Else
                        ShowMessage("Name or email is incorrect.", "text-danger")
                    End If

                End Using
            End Using

        Catch ex As Exception
            ShowMessage("Something went wrong. Please try again. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", "text-danger")
        End Try

    End Sub

    Private Sub ShowMessage(message As String, cssClass As String)

        lblMessage.Text = message
        lblMessage.CssClass = "d-block text-center mb-3 " & cssClass

    End Sub

End Class