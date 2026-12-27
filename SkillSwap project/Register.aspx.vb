Imports System.Data.SqlClient
Imports System.Configuration
Imports System.Security.Cryptography
Public Class Register
    Inherits System.Web.UI.Page


    Protected Sub btnRegister_Click(sender As Object, e As EventArgs) Handles btnRegister.Click

        Dim fullName As String = txtFullName.Text.Trim()
        Dim email As String = txtEmail.Text.Trim().ToLower()
        Dim major As String = txtMajor.Text.Trim()
        Dim password As String = txtPassword.Text
        Dim confirmPassword As String = txtConfirmPassword.Text

        ' Check empty fields
        If fullName = "" Or email = "" Or major = "" Or
           password = "" Or confirmPassword = "" Then

            ShowMessage("Please fill in all fields.", "text-danger")
            Return
        End If

        ' Check password length
        If password.Length < 8 Then
            ShowMessage("Password must be at least 8 characters.", "text-danger")
            Return
        End If

        If Not System.Text.RegularExpressions.Regex.IsMatch(password, "[A-Z]") Then
            ShowMessage("Password must contain at least one uppercase letter.", "text-danger")
            Return
        End If

        If Not System.Text.RegularExpressions.Regex.IsMatch(password, "[a-z]") Then
            ShowMessage("Password must contain at least one lowercase letter.", "text-danger")
            Return
        End If

        If Not System.Text.RegularExpressions.Regex.IsMatch(password, "[0-9]") Then
            ShowMessage("Password must contain at least one number.", "text-danger")
            Return
        End If

        If Not System.Text.RegularExpressions.Regex.IsMatch(password, "[^a-zA-Z0-9]") Then
            ShowMessage("Password must contain at least one special character.", "text-danger")
            Return
        End If

        ' Check password confirmation
        If password <> confirmPassword Then
            ShowMessage("Passwords do not match.", "text-danger")
            Return
        End If

        Try
            Dim connectionString As String =
                ConfigurationManager.ConnectionStrings("SkillSwapConnection").ConnectionString

            Using con As New SqlConnection(connectionString)

                con.Open()

                ' Check if email already exists
                Dim checkQuery As String =
                    "SELECT COUNT(*) FROM Users WHERE Email = @Email"

                Using checkCmd As New SqlCommand(checkQuery, con)

                    checkCmd.Parameters.AddWithValue("@Email", email)

                    Dim emailExists As Integer =
                        Convert.ToInt32(checkCmd.ExecuteScalar())

                    If emailExists > 0 Then
                        ShowMessage("This email is already registered.", "text-danger")
                        Return
                    End If

                End Using

                ' Hash password
                Dim hashedPassword As String = HashPassword(password)

                ' Insert new user
                Dim insertQuery As String =
    "INSERT INTO Users (FullName, Email, PasswordHash, Major) " &
    "VALUES (@FullName, @Email, @PasswordHash, @Major); " &
    "SELECT SCOPE_IDENTITY();"

                Using cmd As New SqlCommand(insertQuery, con)

                    cmd.Parameters.AddWithValue("@FullName", fullName)
                    cmd.Parameters.AddWithValue("@Email", email)
                    cmd.Parameters.AddWithValue("@PasswordHash", hashedPassword)
                    cmd.Parameters.AddWithValue("@Major", major)

                    Dim newUserId As Integer = Convert.ToInt32(cmd.ExecuteScalar())

                    Session("UserID") = newUserId
                    Session("UserName") = fullName

                End Using

            End Using
            ' FIX: redirect without ending the thread inside Try, so no false error message is shown
            Response.Redirect("Home.aspx", False)
            Context.ApplicationInstance.CompleteRequest()

        Catch ex As Exception

            ShowMessage(Server.HtmlEncode(ex.Message), "text-danger")

        End Try
    End Sub

    ' Hash password before saving it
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

    ' Display messages
    Private Sub ShowMessage(message As String, cssClass As String)

        lblMessage.Text = message
        lblMessage.CssClass = "d-block text-center mb-3 " & cssClass

    End Sub

    ' Clear registration fields
    Private Sub ClearFields()

        txtFullName.Text = ""
        txtEmail.Text = ""
        txtMajor.Text = ""
        txtPassword.Text = ""
        txtConfirmPassword.Text = ""

    End Sub

End Class