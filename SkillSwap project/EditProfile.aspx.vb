
Imports System.Data.SqlClient
Imports System.Configuration
Imports System.Security.Cryptography
Imports System.Text.RegularExpressions

Public Class EditProfile
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load

        If Session("UserID") Is Nothing Then
            Response.Redirect("Login.aspx")
            Return
        End If

        If Not IsPostBack Then
            LoadProfile()
        End If

    End Sub

    Private Sub LoadProfile()

        Try
            Using con As New SqlConnection(
                ConfigurationManager.ConnectionStrings("SkillSwapConnection").ConnectionString)

                Dim query As String =
                    "SELECT FullName, Email, Major, Bio FROM Users WHERE UserId = @UserId"

                Using cmd As New SqlCommand(query, con)

                    cmd.Parameters.AddWithValue("@UserId", Convert.ToInt32(Session("UserID")))
                    con.Open()

                    Using reader As SqlDataReader = cmd.ExecuteReader()

                        If reader.Read() Then

                            txtFullName.Text = reader("FullName").ToString()
                            txtEmail.Text = reader("Email").ToString()
                            txtMajor.Text = reader("Major").ToString()

                            If Not IsDBNull(reader("Bio")) Then
                                txtBio.Text = reader("Bio").ToString()
                            End If

                        Else
                            ShowMessage("Profile information was not found.", False)
                        End If

                    End Using
                End Using
            End Using

        Catch ex As Exception

            ShowMessage("Unable to load your profile. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", False)

        End Try

    End Sub

    Protected Sub btnSave_Click(sender As Object, e As EventArgs)

        Dim userId As Integer = Convert.ToInt32(Session("UserID"))

        Dim fullName As String = txtFullName.Text.Trim()
        Dim email As String = txtEmail.Text.Trim()
        Dim major As String = txtMajor.Text.Trim()
        Dim bio As String = txtBio.Text.Trim()

        Dim currentPassword As String = txtCurrentPassword.Text
        Dim newPassword As String = txtNewPassword.Text
        Dim confirmPassword As String = txtConfirmPassword.Text

        ' Required fields
        If String.IsNullOrWhiteSpace(fullName) OrElse
           String.IsNullOrWhiteSpace(email) OrElse
           String.IsNullOrWhiteSpace(major) Then

            ShowMessage("Please fill in your name, email, and major.", False)
            Return

        End If

        ' Email validation
        Try
            Dim address As New System.Net.Mail.MailAddress(email)

            If address.Address <> email Then
                ShowMessage("Please enter a valid email address.", False)
                Return
            End If

        Catch
            ShowMessage("Please enter a valid email address.", False)
            Return
        End Try

        ' Check password fields
        Dim changingPassword As Boolean =
    newPassword.Length > 0 OrElse
    confirmPassword.Length > 0

        If changingPassword Then

            If String.IsNullOrWhiteSpace(currentPassword) OrElse
               String.IsNullOrWhiteSpace(newPassword) OrElse
               String.IsNullOrWhiteSpace(confirmPassword) Then

                ShowMessage("Please complete all password fields.", False)
                Return

            End If

            If newPassword.Length < 8 OrElse
               Not Regex.IsMatch(newPassword, "[A-Z]") OrElse
               Not Regex.IsMatch(newPassword, "[a-z]") OrElse
               Not Regex.IsMatch(newPassword, "[0-9]") OrElse
               Not Regex.IsMatch(newPassword, "[^a-zA-Z0-9]") Then

                ShowMessage("Password must contain at least 8 characters, uppercase, lowercase, number, and symbol.", False)
                Return

            End If

            If newPassword <> confirmPassword Then

                ShowMessage("New password and confirmation do not match.", False)
                Return

            End If

        End If

        Try

            Using con As New SqlConnection(
                ConfigurationManager.ConnectionStrings("SkillSwapConnection").ConnectionString)

                con.Open()

                ' Check duplicate email
                Dim emailQuery As String =
                    "SELECT COUNT(*) FROM Users WHERE Email = @Email AND UserId <> @UserId"

                Using emailCmd As New SqlCommand(emailQuery, con)

                    emailCmd.Parameters.AddWithValue("@Email", email)
                    emailCmd.Parameters.AddWithValue("@UserId", userId)

                    Dim emailExists As Integer =
                        Convert.ToInt32(emailCmd.ExecuteScalar())

                    If emailExists > 0 Then

                        ShowMessage("This email is already used by another account.", False)
                        Return

                    End If

                End Using

                Dim newPasswordHash As String = Nothing

                If changingPassword Then

                    ' Get saved password
                    Dim passwordQuery As String =
                        "SELECT PasswordHash FROM Users WHERE UserId = @UserId"

                    Dim savedHash As String = ""

                    Using passwordCmd As New SqlCommand(passwordQuery, con)

                        passwordCmd.Parameters.AddWithValue("@UserId", userId)

                        Dim result As Object = passwordCmd.ExecuteScalar()

                        If result IsNot Nothing AndAlso result IsNot DBNull.Value Then
                            savedHash = result.ToString()
                        End If

                    End Using

                    ' Verify current password
                    If Not VerifyPassword(currentPassword, savedHash) Then

                        ShowMessage("Your current password is incorrect.", False)
                        Return

                    End If

                    newPasswordHash = HashPassword(newPassword)

                End If

                ' Update user information
                Dim updateQuery As String =
                    "UPDATE Users SET FullName = @FullName, " &
                    "Email = @Email, Major = @Major, Bio = @Bio"

                If changingPassword Then
                    updateQuery &= ", PasswordHash = @PasswordHash"
                End If

                updateQuery &= " WHERE UserId = @UserId"

                Using cmd As New SqlCommand(updateQuery, con)

                    cmd.Parameters.AddWithValue("@FullName", fullName)
                    cmd.Parameters.AddWithValue("@Email", email)
                    cmd.Parameters.AddWithValue("@Major", major)

                    If String.IsNullOrWhiteSpace(bio) Then
                        cmd.Parameters.AddWithValue("@Bio", DBNull.Value)
                    Else
                        cmd.Parameters.AddWithValue("@Bio", bio)
                    End If

                    If changingPassword Then
                        cmd.Parameters.AddWithValue("@PasswordHash", newPasswordHash)
                    End If

                    cmd.Parameters.AddWithValue("@UserId", userId)

                    Dim rowsAffected As Integer = cmd.ExecuteNonQuery()

                    If rowsAffected > 0 Then

                        Session("UserName") = fullName

                        Response.Redirect("MyProfile.aspx", False)
                        Context.ApplicationInstance.CompleteRequest()
                        Return

                    Else

                        ShowMessage("No changes were saved.", False)

                    End If

                End Using

            End Using

        Catch ex As Exception

            ShowMessage("Unable to save your changes. Please try again. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", False)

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

    Private Function VerifyPassword(password As String, savedHash As String) As Boolean

        Try

            Dim parts() As String = savedHash.Split(":"c)

            If parts.Length <> 3 Then Return False

            Dim iterations As Integer = Convert.ToInt32(parts(0))
            Dim salt As Byte() = Convert.FromBase64String(parts(1))
            Dim originalHash As Byte() = Convert.FromBase64String(parts(2))

            Using pbkdf2 As New Rfc2898DeriveBytes(password, salt, iterations)

                Dim newHash As Byte() = pbkdf2.GetBytes(originalHash.Length)

                If newHash.Length <> originalHash.Length Then Return False

                Dim difference As Integer = 0

                For i As Integer = 0 To originalHash.Length - 1
                    difference = difference Or (newHash(i) Xor originalHash(i))
                Next

                Return difference = 0

            End Using

        Catch
            Return False
        End Try

    End Function

    Private Sub ShowMessage(message As String, success As Boolean)

        lblMessage.Text = message

        If success Then
            lblMessage.ForeColor = Drawing.Color.Green
        Else
            lblMessage.ForeColor = Drawing.Color.Red
        End If

    End Sub

End Class
