Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration

Public Class MySessions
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

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load

        If Session("UserID") Is Nothing Then
            Response.Redirect("Login.aspx")
            Return
        End If

        If Not IsPostBack Then

            If Request.QueryString("sent") = "1" Then
                ShowMessage("Your request was sent. You will see here when the teacher accepts it.", True)
            ElseIf Request.QueryString("reviewed") = "1" Then
                ' FIX (reviews): message after LeaveReview.aspx saves a review
                ShowMessage("Thank you! Your review was saved.", True)
            End If

            LoadSessions()

        End If

    End Sub

    Private Sub LoadSessions()

        Dim query As String =
            "SELECT se.SessionId, sk.Name AS SkillName, se.Status, se.Duration, se.Mode, " &
            "ISNULL(' - ' + se.LinkOrPlace, '') AS Place, " &
            "CONVERT(VARCHAR(11), se.SessionDate, 106) AS DateText, " &
            "LEFT(CONVERT(VARCHAR(8), se.StartTime, 108), 5) AS TimeText, " &
            "CASE WHEN se.TeacherId = @Me THEN 'Teaching' ELSE 'Learning' END AS MyRole, " &
            "CASE WHEN se.TeacherId = @Me THEN l.FullName ELSE t.FullName END AS OtherName, " &
            "CASE WHEN se.Status = 'Pending' AND se.TeacherId = @Me THEN 1 ELSE 0 END AS CanRespond, " &
            "CASE WHEN se.Status = 'Accepted' THEN 1 ELSE 0 END AS CanComplete, " &
            "CASE WHEN se.Status = 'Pending' AND se.LearnerId = @Me THEN 1 ELSE 0 END AS CanCancel, " &
            "CASE WHEN se.Status = 'Completed' AND NOT EXISTS (SELECT 1 FROM Reviews r WHERE r.SessionId = se.SessionId AND r.ReviewerId = @Me) " &
            "THEN 1 ELSE 0 END AS CanReview " &
            "FROM Sessions se " &
            "JOIN Skills sk ON sk.SkillId = se.SkillId " &
            "JOIN Users t ON t.UserId = se.TeacherId " &
            "JOIN Users l ON l.UserId = se.LearnerId " &
            "WHERE se.TeacherId = @Me OR se.LearnerId = @Me " &
            "ORDER BY CASE se.Status WHEN 'Pending' THEN 1 WHEN 'Accepted' THEN 2 ELSE 3 END, " &
            "se.SessionDate DESC, se.StartTime"

        Try

            Dim table As New DataTable()

            Using con As New SqlConnection(ConnStr)

                Using cmd As New SqlCommand(query, con)

                    cmd.Parameters.AddWithValue("@Me", MyId)

                    Using da As New SqlDataAdapter(cmd)
                        da.Fill(table)
                    End Using

                End Using

            End Using

            rptSessions.DataSource = table
            rptSessions.DataBind()

            pnlEmpty.Visible = (table.Rows.Count = 0)

        Catch ex As Exception

            ShowMessage("Unable to load your sessions. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", False)

        End Try

    End Sub

    Protected Sub rptSessions_ItemCommand(
        source As Object,
        e As RepeaterCommandEventArgs
    ) Handles rptSessions.ItemCommand

        Dim sessionId As Integer

        If Not Integer.TryParse(e.CommandArgument.ToString(), sessionId) Then
            Return
        End If

        Try

            Using con As New SqlConnection(ConnStr)

                con.Open()

                Dim teacherId As Integer
                Dim learnerId As Integer
                Dim duration As Integer
                Dim status As String
                Dim sessionDate As DateTime
                Dim startTime As TimeSpan

                ' Get session information and verify ownership.
                Using cmd As New SqlCommand(
                    "SELECT TeacherId, LearnerId, Status, SessionDate, StartTime, Duration " &
                    "FROM Sessions " &
                    "WHERE SessionId = @Id AND (TeacherId = @Me OR LearnerId = @Me)", con)

                    cmd.Parameters.AddWithValue("@Id", sessionId)
                    cmd.Parameters.AddWithValue("@Me", MyId)

                    Using reader As SqlDataReader = cmd.ExecuteReader()

                        If Not reader.Read() Then
                            ShowMessage("Session not found.", False)
                            Return
                        End If

                        teacherId = Convert.ToInt32(reader("TeacherId"))
                        learnerId = Convert.ToInt32(reader("LearnerId"))
                        status = reader("Status").ToString()
                        sessionDate = Convert.ToDateTime(reader("SessionDate"))
                        startTime = CType(reader("StartTime"), TimeSpan)
                        duration = Convert.ToInt32(reader("Duration"))

                    End Using

                End Using

                Dim newStatus As String = ""

                Select Case e.CommandName

                    Case "Accept"

                        If status <> "Pending" OrElse teacherId <> MyId Then
                            Return
                        End If

                        ' Check for another accepted session at the same time.
                        Using cmd As New SqlCommand(
                            "SELECT COUNT(*) FROM Sessions " &
                            "WHERE SessionId <> @Id " &
                            "AND Status = 'Accepted' " &
                            "AND SessionDate = @Date " &
                            "AND (TeacherId IN (@T, @L) OR LearnerId IN (@T, @L)) " &
                            "AND @Start < DATEADD(MINUTE, Duration, StartTime) " &
                            "AND StartTime < DATEADD(MINUTE, @Duration, @Start)", con)

                            cmd.Parameters.AddWithValue("@Id", sessionId)
                            cmd.Parameters.Add("@Date", SqlDbType.Date).Value = sessionDate.Date
                            cmd.Parameters.AddWithValue("@T", teacherId)
                            cmd.Parameters.AddWithValue("@L", learnerId)
                            cmd.Parameters.Add("@Start", SqlDbType.Time).Value = startTime
                            cmd.Parameters.AddWithValue("@Duration", duration)

                            If Convert.ToInt32(cmd.ExecuteScalar()) > 0 Then

                                ShowMessage(
                                    "This time is already booked by another accepted session.",
                                    False
                                )

                                Return

                            End If

                        End Using

                        newStatus = "Accepted"

                    Case "Decline"

                        If status <> "Pending" OrElse teacherId <> MyId Then
                            Return
                        End If

                        newStatus = "Declined"

                    Case "Complete"

                        If status <> "Accepted" Then
                            Return
                        End If

                        If teacherId <> MyId AndAlso learnerId <> MyId Then
                            Return
                        End If

                        newStatus = "Completed"

                    Case "Cancel"

                        If status <> "Pending" OrElse learnerId <> MyId Then
                            Return
                        End If

                        newStatus = "Cancelled"

                    Case Else

                        Return

                End Select

                ' Update session status.
                Using cmd As New SqlCommand(
                    "UPDATE Sessions SET Status = @Status WHERE SessionId = @Id", con)

                    cmd.Parameters.AddWithValue("@Status", newStatus)
                    cmd.Parameters.AddWithValue("@Id", sessionId)

                    cmd.ExecuteNonQuery()

                End Using

                ' Notify the other student.
                Dim otherId As Integer =
                    If(teacherId = MyId, learnerId, teacherId)

                Using cmd As New SqlCommand(
                    "INSERT INTO Notifications (UserId, Message) " &
                    "VALUES (@User, @Message)", con)

                    cmd.Parameters.AddWithValue("@User", otherId)

                    cmd.Parameters.AddWithValue(
                        "@Message",
                        Convert.ToString(Session("UserName")) &
                        " changed your session on " &
                        sessionDate.ToString("dd MMM yyyy") &
                        " to " & newStatus & "."
                    )

                    cmd.ExecuteNonQuery()

                End Using

                ShowMessage("Session " & newStatus.ToLower() & ".", True)

            End Using

            LoadSessions()

        Catch ex As Exception

            ShowMessage("Unable to update the session. Please try again. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", False)

        End Try

    End Sub

    Private Sub ShowMessage(message As String, success As Boolean)

        lblMessage.Text = message

        lblMessage.CssClass =
            "ss-msg " & If(success, "text-success", "text-danger")

    End Sub

End Class