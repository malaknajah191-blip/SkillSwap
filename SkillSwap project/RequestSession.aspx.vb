Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration

' FIX (T23): the queries used the table name User_Skills, but the database table is UserSkills (1 places).
Public Class RequestSession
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

    Private teacherId As Integer
    Private skillId As Integer

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("UserID") Is Nothing Then
            Response.Redirect("Login.aspx")
            Return
        End If

        If Not Integer.TryParse(Request.QueryString("teacher"), teacherId) OrElse
           Not Integer.TryParse(Request.QueryString("skill"), skillId) OrElse
           teacherId = MyId Then
            ShowError("Please choose a skill from Explore Skills or My Matches first.")
            Return
        End If

        If Not IsPostBack Then
            If Not LoadDetails() Then
                ShowError("This student does not teach this skill.")
            End If
        End If
    End Sub

    ' Shows the teacher's name, the skill and the teacher's free times
    Private Function LoadDetails() As Boolean
        Try
            Using con As New SqlConnection(ConnStr)
                con.Open()

                Dim query As String =
                    "SELECT u.FullName, s.Name FROM UserSkills us " &
                    "JOIN Users u ON u.UserId = us.UserId JOIN Skills s ON s.SkillId = us.SkillId " &
                    "WHERE us.UserId = @Teacher AND us.SkillId = @Skill AND us.Type = 'Teach' AND u.IsActive = 1"
                Using cmd As New SqlCommand(query, con)
                    cmd.Parameters.AddWithValue("@Teacher", teacherId)
                    cmd.Parameters.AddWithValue("@Skill", skillId)
                    Using reader As SqlDataReader = cmd.ExecuteReader()
                        If Not reader.Read() Then Return False
                        lblTeacher.Text = Server.HtmlEncode(reader("FullName").ToString())
                        lblSkill.Text = Server.HtmlEncode(reader("Name").ToString())
                    End Using
                End Using

                Dim timesQuery As String =
                    "SELECT DayOfWeek + ' ' + LEFT(CONVERT(VARCHAR(8), StartTime, 108), 5) + '-' + LEFT(CONVERT(VARCHAR(8), EndTime, 108), 5) AS Slot " &
                    "FROM Availability WHERE UserId = @Teacher " &
                    "ORDER BY CASE DayOfWeek WHEN 'Saturday' THEN 1 WHEN 'Sunday' THEN 2 WHEN 'Monday' THEN 3 " &
                    "WHEN 'Tuesday' THEN 4 WHEN 'Wednesday' THEN 5 WHEN 'Thursday' THEN 6 ELSE 7 END, StartTime"
                Using cmd As New SqlCommand(timesQuery, con)
                    cmd.Parameters.AddWithValue("@Teacher", teacherId)
                    Dim slots As New List(Of String)
                    Using reader As SqlDataReader = cmd.ExecuteReader()
                        While reader.Read()
                            slots.Add(reader("Slot").ToString())
                        End While
                    End Using
                    lblTeacherTimes.Text = If(slots.Count = 0, "not added yet", Server.HtmlEncode(String.Join(", ", slots)))
                End Using
            End Using

            txtDate.Attributes("min") = DateTime.Today.ToString("yyyy-MM-dd")
            Return True

        Catch ex As Exception
            ShowError("Unable to load the session details. (" & Server.HtmlEncode(ex.Message) & ")")
            Return False
        End Try
    End Function

    Protected Sub btnSend_Click(sender As Object, e As EventArgs) Handles btnSend.Click
        Dim sessionDate As DateTime
        Dim startTime As TimeSpan
        Dim duration As Integer = Convert.ToInt32(ddlDuration.SelectedValue)

        If Not DateTime.TryParse(txtDate.Text, sessionDate) OrElse Not TimeSpan.TryParse(txtTime.Text, startTime) Then
            ShowMessage("Please choose a date and a start time.", False)
            Return
        End If

        If sessionDate.Date < DateTime.Today OrElse
           (sessionDate.Date = DateTime.Today AndAlso startTime < DateTime.Now.TimeOfDay) Then
            ShowMessage("Please choose a time in the future.", False)
            Return
        End If

        ' FIX (availability test): the session must end before midnight
        Dim endTime As TimeSpan = startTime.Add(TimeSpan.FromMinutes(duration))
        If endTime > New TimeSpan(23, 59, 59) Then
            ShowMessage("The session must end before midnight. Please choose an earlier time.", False)
            Return
        End If

        Try
            Using con As New SqlConnection(ConnStr)
                con.Open()

                ' FIX (availability test): the whole session must fit inside one of the
                ' teacher's free times on that day of the week. Before, any day and time was accepted.
                ' DayOfWeek.ToString() gives English names (Monday, Tuesday...) like the Availability table.
                Dim dayName As String = sessionDate.DayOfWeek.ToString()
                Dim availabilityQuery As String =
                    "SELECT " &
                    "(SELECT COUNT(*) FROM Availability WHERE UserId = @Teacher) AS TotalSlots, " &
                    "(SELECT COUNT(*) FROM Availability WHERE UserId = @Teacher AND DayOfWeek = @Day " &
                    " AND StartTime <= @Start AND EndTime >= @End) AS MatchingSlots"
                Using availCmd As New SqlCommand(availabilityQuery, con)
                    availCmd.Parameters.AddWithValue("@Teacher", teacherId)
                    availCmd.Parameters.AddWithValue("@Day", dayName)
                    availCmd.Parameters.Add("@Start", SqlDbType.Time).Value = startTime
                    availCmd.Parameters.Add("@End", SqlDbType.Time).Value = endTime
                    Using reader As SqlDataReader = availCmd.ExecuteReader()
                        reader.Read()
                        If Convert.ToInt32(reader("TotalSlots")) = 0 Then
                            ShowMessage("This student has not added any available times yet, so a session cannot be booked.", False)
                            Return
                        End If
                        If Convert.ToInt32(reader("MatchingSlots")) = 0 Then
                            ShowMessage("The teacher is not available on " & dayName & " from " & startTime.ToString("hh\:mm") &
                                        " to " & endTime.ToString("hh\:mm") & ". Please choose a day and time inside the free times shown above.", False)
                            Return
                        End If
                    End Using
                End Using

                ' No double booking: neither student may have a pending or accepted session that overlaps this time
                Dim conflictQuery As String =
                    "SELECT COUNT(*) FROM Sessions " &
                    "WHERE Status IN ('Pending', 'Accepted') AND SessionDate = @Date " &
                    "AND (TeacherId IN (@Teacher, @Learner) OR LearnerId IN (@Teacher, @Learner)) " &
                    "AND @Start < DATEADD(MINUTE, Duration, StartTime) AND StartTime < DATEADD(MINUTE, @Duration, @Start)"
                Using checkCmd As New SqlCommand(conflictQuery, con)
                    checkCmd.Parameters.Add("@Date", SqlDbType.Date).Value = sessionDate.Date
                    checkCmd.Parameters.AddWithValue("@Teacher", teacherId)
                    checkCmd.Parameters.AddWithValue("@Learner", MyId)
                    checkCmd.Parameters.Add("@Start", SqlDbType.Time).Value = startTime
                    checkCmd.Parameters.AddWithValue("@Duration", duration)
                    If Convert.ToInt32(checkCmd.ExecuteScalar()) > 0 Then
                        ShowMessage("You or the teacher already have a session at this time. Please choose another time.", False)
                        Return
                    End If
                End Using

                Dim insertQuery As String =
                    "INSERT INTO Sessions (TeacherId, LearnerId, SkillId, SessionDate, StartTime, Duration, Mode, LinkOrPlace, Status) " &
                    "VALUES (@Teacher, @Learner, @Skill, @Date, @Start, @Duration, @Mode, @Place, 'Pending')"
                Using cmd As New SqlCommand(insertQuery, con)
                    cmd.Parameters.AddWithValue("@Teacher", teacherId)
                    cmd.Parameters.AddWithValue("@Learner", MyId)
                    cmd.Parameters.AddWithValue("@Skill", skillId)
                    cmd.Parameters.Add("@Date", SqlDbType.Date).Value = sessionDate.Date
                    cmd.Parameters.Add("@Start", SqlDbType.Time).Value = startTime
                    cmd.Parameters.AddWithValue("@Duration", duration)
                    cmd.Parameters.AddWithValue("@Mode", ddlMode.SelectedValue)
                    If txtPlace.Text.Trim() = "" Then
                        cmd.Parameters.AddWithValue("@Place", DBNull.Value)
                    Else
                        cmd.Parameters.AddWithValue("@Place", txtPlace.Text.Trim())
                    End If
                    cmd.ExecuteNonQuery()
                End Using

                ' Tell the teacher
                Dim noteQuery As String = "INSERT INTO Notifications (UserId, Message) VALUES (@Teacher, @Message)"
                Using cmd As New SqlCommand(noteQuery, con)
                    cmd.Parameters.AddWithValue("@Teacher", teacherId)
                    cmd.Parameters.AddWithValue("@Message",
                        Convert.ToString(Session("UserName")) & " sent you a session request for " & sessionDate.ToString("dd MMM yyyy") &
                        " at " & startTime.ToString("hh\:mm") & ".")
                    cmd.ExecuteNonQuery()
                End Using
            End Using

            Response.Redirect("MySessions.aspx?sent=1", False)
            Context.ApplicationInstance.CompleteRequest()

        Catch ex As Exception
            ShowMessage("Unable to send the request. Please try again. (" & Server.HtmlEncode(ex.Message) & ")", False)
        End Try
    End Sub

    Private Sub ShowError(message As String)
        pnlForm.Visible = False
        ShowMessage(message, False)
    End Sub

    Private Sub ShowMessage(message As String, success As Boolean)
        lblMessage.Text = message
        lblMessage.CssClass = "ss-msg " & If(success, "text-success", "text-danger")
    End Sub

End Class
