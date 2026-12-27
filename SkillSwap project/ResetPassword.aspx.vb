Imports System.Data.SqlClient
Imports System.Configuration
Imports System.Security.Cryptography
Public Class ResetPassword
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load

        If Session("ResetUserID") Is Nothing Then
            Response.Redirect("ForgotPassword.aspx")
        End If

    End Sub

    Protected Sub btnReset_Click(sender As Object, e As EventArgs) Handles btnReset.Click

        Dim password As String = txtNewPassword.Text
        Dim confirmPassword As String = txtConfirmPassword.Text

        If password = "" Or confirmPassword = "" Then
            ShowMessage("Please fill in all fields.", "text-danger")
            Return
        End If

        If password.Length < 8 OrElse
           Not System.Text.RegularExpressions.Regex.IsMatch(password, "[A-Z]") OrElse
           Not System.Text.RegularExpressions.Regex.IsMatch(password, "[a-z]") OrElse
           Not System.Text.RegularExpressions.Regex.IsMatch(password, "[0-9]") OrElse
           Not System.Text.RegularExpressions.Regex.IsMatch(password, "[^a-zA-Z0-9]") Then

            ShowMessage("Password does not meet the requirements.", "text-danger")
            Return
        End If

        If password <> confirmPassword Then
            ShowMessage("Passwords do not match.", "text-danger")
            Return
        End If

        Try
            Dim userId As Integer = Convert.ToInt32(Session("ResetUserID"))
            Dim hashedPassword As String = HashPassword(password)

            Dim connectionString As String =
                ConfigurationManager.ConnectionStrings("SkillSwapConnection").ConnectionString

            Using con As New SqlConnection(connectionString)

                Dim query As String =
                    "UPDATE Users SET PasswordHash = @PasswordHash WHERE UserId = @UserId"

                Using cmd As New SqlCommand(query, con)

                    cmd.Parameters.AddWithValue("@PasswordHash", hashedPassword)
                    cmd.Parameters.AddWithValue("@UserId", userId)

                    con.Open()
                    cmd.ExecuteNonQuery()

                End Using
            End Using

            Session.Remove("ResetUserID")

            Response.Redirect("Login.aspx")

        Catch ex As Exception
            ShowMessage("Something went wrong. Please try again. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", "text-danger")
        End Try

    End Sub

    Private Function HashPassword(password As String) As String

        Dim salt(15) As Byte

        Using generator As RandomNumberGenerator = RandomNumberGenerator.Create()
            generator.GetBytes(salt)
        End Using

        Using pbkdf2 As New Rfc2898DeriveBytes(password, salt, 100000)

            Dim hash As Byte() = pbkdf2.GetBytes(32)

            Return "100000:" &
                   Convert.ToBase64String(salt) & ":" &
                   Convert.ToBase64String(hash)

        End Using

    End Function

    Private Sub ShowMessage(message As String, cssClass As String)

        lblMessage.Text = message
        lblMessage.CssClass = "d-block text-center mb-3 " & cssClass

    End Sub

End Class