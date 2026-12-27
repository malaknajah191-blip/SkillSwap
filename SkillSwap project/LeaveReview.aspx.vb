Imports System.Data.SqlClient
Imports System.Configuration

' PHASE 3: new page (reviews and ratings module)
Public Class LeaveReview
    Inherits System.Web.UI.Page

    Private ReadOnly Property ConnStr As String
        Get
            Return ConfigurationManager.ConnectionStrings("SkillSwapConnection").ConnectionString
        End Get
    End Property

    Private ReadOnly Property MyId As Integer
        Get
            Return Convert.ToInt32(Session("UserID"))
        End Get
    End Property

    Private sessionId As Integer
    Private otherId As Integer
    Private skillName As String = ""

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("UserID") Is Nothing Then
            Response.Redirect("Login.aspx")
            Return
        End If

        If Not Integer.TryParse(Request.QueryString("session"), sessionId) Then
            ShowError("Please choose a completed session from My Sessions.")
            Return
        End If

        ' Checked on every load (also on submit) so the rules cannot be skipped
        If Not LoadSession() Then Return
    End Sub

    ' The session must exist, include this user, be Completed and not reviewed yet by this user
    Private Function LoadSession() As Boolean
        Try
            Using con As New SqlConnection(ConnStr)
                con.Open()
                Dim query As String =
                    "SELECT se.TeacherId, se.LearnerId, se.Status, sk.Name AS SkillName, " &
                    "CONVERT(VARCHAR(11), se.SessionDate, 106) AS DateText, " &
                    "CASE WHEN se.TeacherId = @Me THEN l.FullName ELSE t.FullName END AS OtherName, " &
                    "(SELECT COUNT(*) FROM Reviews r WHERE r.SessionId = se.SessionId AND r.ReviewerId = @Me) AS AlreadyReviewed " &
                    "FROM Sessions se JOIN Skills sk ON sk.SkillId = se.SkillId " &
                    "JOIN Users t ON t.UserId = se.TeacherId JOIN Users l ON l.UserId = se.LearnerId " &
                    "WHERE se.SessionId = @Id AND (se.TeacherId = @Me OR se.LearnerId = @Me)"
                Using cmd As New SqlCommand(query, con)
                    cmd.Parameters.AddWithValue("@Id", sessionId)
                    cmd.Parameters.AddWithValue("@Me", MyId)
                    Using reader As SqlDataReader = cmd.ExecuteReader()
                        If Not reader.Read() Then
                            ShowError("Session not found.")
                            Return False
                        End If
                        If reader("Status").ToString() <> "Completed" Then
                            ShowError("You can only review a session after it is marked as completed.")
                            Return False
                        End If
                        If Convert.ToInt32(reader("AlreadyReviewed")) > 0 Then
                            ShowError("You have already reviewed this session.")
                            Return False
                        End If
                        Dim teacherId As Integer = Convert.ToInt32(reader("TeacherId"))
                        otherId = If(teacherId = MyId, Convert.ToInt32(reader("LearnerId")), teacherId)
                        skillName = reader("SkillName").ToString()
                        lblSkill.Text = Server.HtmlEncode(skillName)
                        lblOther.Text = Server.HtmlEncode(reader("OtherName").ToString())
                        lblDate.Text = Server.HtmlEncode(reader("DateText").ToString())
                    End Using
                End Using
            End Using
            Return True
        Catch ex As Exception
            ShowError("Unable to load the session. (" & ex.Message.Replace("<", "").Replace(">", "") & ")")
            Return False
        End Try
    End Function

    Protected Sub btnSubmit_Click(sender As Object, e As EventArgs) Handles btnSubmit.Click
        If Not pnlForm.Visible Then Return

        Dim stars As Integer
        If Not Integer.TryParse(rblStars.SelectedValue, stars) OrElse stars < 1 OrElse stars > 5 Then
            ShowMessage("Please choose a rating from 1 to 5 stars.", False)
            Return
        End If

        Dim comment As String = txtComment.Text.Trim()
        If comment.Length > 500 Then
            ShowMessage("The comment can be at most 500 characters.", False)
            Return
        End If

        Try
            Using con As New SqlConnection(ConnStr)
                con.Open()
                Using cmd As New SqlCommand(
                    "INSERT INTO Reviews (SessionId, ReviewerId, RevieweeId, Stars, Comment) VALUES (@Session, @Me, @Other, @Stars, @Comment)", con)
                    cmd.Parameters.AddWithValue("@Session", sessionId)
                    cmd.Parameters.AddWithValue("@Me", MyId)
                    cmd.Parameters.AddWithValue("@Other", otherId)
                    cmd.Parameters.AddWithValue("@Stars", stars)
                    If comment = "" Then
                        cmd.Parameters.AddWithValue("@Comment", DBNull.Value)
                    Else
                        cmd.Parameters.AddWithValue("@Comment", comment)
                    End If
                    cmd.ExecuteNonQuery()
                End Using

                ' Tell the other student
                Using cmd As New SqlCommand("INSERT INTO Notifications (UserId, Message) VALUES (@User, @Message)", con)
                    cmd.Parameters.AddWithValue("@User", otherId)
                    cmd.Parameters.AddWithValue("@Message",
                        Convert.ToString(Session("UserName")) & " gave you " & stars.ToString() & " star(s) for your " & skillName & " session.")
                    cmd.ExecuteNonQuery()
                End Using
            End Using

            Response.Redirect("MySessions.aspx?reviewed=1", False)
            Context.ApplicationInstance.CompleteRequest()

        Catch ex As SqlException When ex.Number = 2627 OrElse ex.Number = 2601
            ShowError("You have already reviewed this session.")   ' UNIQUE (SessionId, ReviewerId)
        Catch ex As Exception
            ShowMessage("Unable to save your review. Please try again. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", False)
        End Try
    End Sub

    Private Sub ShowError(message As String)
        pnlForm.Visible = False
        ShowMessage(message & " ", False)
        lblMessage.Text &= "<a href=""MySessions.aspx"">Back to My Sessions</a>"
    End Sub

    Private Sub ShowMessage(message As String, success As Boolean)
        lblMessage.Text = Server.HtmlEncode(message)
        lblMessage.CssClass = "ss-msg " & If(success, "text-success", "text-danger")
    End Sub

End Class
