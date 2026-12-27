
Imports System.Data.SqlClient
Imports System.Configuration
Imports System.Security.Cryptography

Public Class Login
    Inherits System.Web.UI.Page

    Protected Sub btnLogin_Click(sender As Object, e As EventArgs) Handles btnLogin.Click

        Dim email As String = txtEmail.Text.Trim().ToLower()
        Dim password As String = txtPassword.Text

        If email = "" Or password = "" Then
            ShowMessage("Please enter your email and password.", "text-danger")
            Return
        End If

        Try
            Dim connectionString As String =
                ConfigurationManager.ConnectionStrings("SkillSwapConnection").ConnectionString

            Using con As New SqlConnection(connectionString)

                con.Open()

                Dim query As String =
                    "SELECT UserId, FullName, PasswordHash, Role, IsActive " &
                    "FROM Users WHERE Email = @Email"

                Using cmd As New SqlCommand(query, con)

                    cmd.Parameters.AddWithValue("@Email", email)

                    Using reader As SqlDataReader = cmd.ExecuteReader()

                        If reader.Read() Then

                            Dim userId As Integer = Convert.ToInt32(reader("UserId"))
                            Dim fullName As String = reader("FullName").ToString()
                            Dim storedHash As String = reader("PasswordHash").ToString()
                            Dim role As String = reader("Role").ToString()
                            Dim isActive As Boolean = Convert.ToBoolean(reader("IsActive"))

                            If VerifyPassword(password, storedHash) Then

                                If role = "Student" AndAlso Not isActive Then
                                    ShowMessage("Your account has been blocked. Please contact the administrator.", "text-danger")
                                    Return
                                End If

                                Session("UserID") = userId
                                Session("UserName") = fullName
                                Session("Role") = role

                                If role = "Admin" Then
                                    Response.Redirect("AdminDashboard.aspx", False)
                                    Context.ApplicationInstance.CompleteRequest()

                                ElseIf role = "Student" Then
                                    Response.Redirect("Home.aspx", False)
                                    Context.ApplicationInstance.CompleteRequest()

                                Else
                                    Session.Clear()
                                    ShowMessage("Invalid account role.", "text-danger")
                                End If

                            Else
                                ShowMessage("Invalid email or password.", "text-danger")
                            End If

                        Else
                            ShowMessage("Invalid email or password.", "text-danger")
                        End If

                    End Using
                End Using
            End Using

        Catch ex As Exception
            ShowMessage("Something went wrong. Please try again. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", "text-danger")
        End Try

    End Sub

    Private Function VerifyPassword(password As String,
                                    storedHash As String) As Boolean

        Try
            ' 1. Support SHA-256 hex hashes from SkillSwap_SampleData.sql
            If Not storedHash.Contains(":") AndAlso storedHash.Length = 64 Then
                Using sha As SHA256 = SHA256.Create()
                    Dim inputBytes As Byte() = System.Text.Encoding.ASCII.GetBytes(password)
                    Dim hashBytes As Byte() = sha.ComputeHash(inputBytes)
                    Dim sb As New System.Text.StringBuilder()
                    For Each b As Byte In hashBytes
                        sb.Append(b.ToString("X2"))
                    Next
                    Return String.Equals(sb.ToString(), storedHash, StringComparison.OrdinalIgnoreCase)
                End Using
            End If

            ' 2. Support PBKDF2 format (iterations:salt:hash) for newly registered accounts
            Dim parts() As String = storedHash.Split(":"c)

            If parts.Length <> 3 Then
                Return False
            End If

            Dim iterations As Integer = Integer.Parse(parts(0))
            Dim salt As Byte() = Convert.FromBase64String(parts(1))
            Dim originalHash As Byte() = Convert.FromBase64String(parts(2))

            Using pbkdf2 As New Rfc2898DeriveBytes(password, salt, iterations)

                Dim newHash As Byte() = pbkdf2.GetBytes(originalHash.Length)
                Dim difference As Integer = 0

                For i As Integer = 0 To newHash.Length - 1
                    difference = difference Or
                        (CInt(newHash(i)) Xor CInt(originalHash(i)))
                Next

                Return difference = 0

            End Using

        Catch
            Return False
        End Try

    End Function

    Private Sub ShowMessage(message As String, cssClass As String)

        lblMessage.Text = message
        lblMessage.CssClass = "d-block text-center mb-3 " & cssClass

    End Sub

End Class
