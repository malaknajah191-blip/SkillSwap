Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration

Public Class Availability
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
            LoadSlots()
        End If
    End Sub

    Private Sub LoadSlots()
        Try
            Dim query As String =
                "SELECT AvailabilityId, DayOfWeek, " &
                "LEFT(CONVERT(VARCHAR(8), StartTime, 108), 5) + ' - ' + LEFT(CONVERT(VARCHAR(8), EndTime, 108), 5) AS TimeRange " &
                "FROM Availability WHERE UserId = @Me " &
                "ORDER BY CASE DayOfWeek WHEN 'Saturday' THEN 1 WHEN 'Sunday' THEN 2 WHEN 'Monday' THEN 3 " &
                "WHEN 'Tuesday' THEN 4 WHEN 'Wednesday' THEN 5 WHEN 'Thursday' THEN 6 ELSE 7 END, StartTime"

            Dim table As New DataTable()
            Using con As New SqlConnection(ConnStr)
                Using cmd As New SqlCommand(query, con)
                    cmd.Parameters.AddWithValue("@Me", MyId)
                    Using da As New SqlDataAdapter(cmd)
                        da.Fill(table)
                    End Using
                End Using
            End Using

            rptSlots.DataSource = table
            rptSlots.DataBind()
            lblEmpty.Visible = (table.Rows.Count = 0)

        Catch ex As Exception
            ShowMessage("Unable to load your availability. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", False)
        End Try
    End Sub

    Protected Sub btnAdd_Click(sender As Object, e As EventArgs) Handles btnAdd.Click
        Dim startTime As TimeSpan
        Dim endTime As TimeSpan

        If Not TimeSpan.TryParse(txtStart.Text, startTime) OrElse Not TimeSpan.TryParse(txtEnd.Text, endTime) Then
            ShowMessage("Please enter a start and an end time.", False)
            Return
        End If

        If endTime <= startTime Then
            ShowMessage("The end time must be after the start time.", False)
            Return
        End If

        Try
            Using con As New SqlConnection(ConnStr)
                con.Open()

                ' Do not allow two slots that overlap on the same day
                Dim overlapQuery As String =
                    "SELECT COUNT(*) FROM Availability WHERE UserId = @Me AND DayOfWeek = @Day " &
                    "AND @Start < EndTime AND StartTime < @End"
                Using checkCmd As New SqlCommand(overlapQuery, con)
                    checkCmd.Parameters.AddWithValue("@Me", MyId)
                    checkCmd.Parameters.AddWithValue("@Day", ddlDay.SelectedValue)
                    checkCmd.Parameters.Add("@Start", SqlDbType.Time).Value = startTime
                    checkCmd.Parameters.Add("@End", SqlDbType.Time).Value = endTime
                    If Convert.ToInt32(checkCmd.ExecuteScalar()) > 0 Then
                        ShowMessage("This slot overlaps another slot on the same day.", False)
                        Return
                    End If
                End Using

                Dim insertQuery As String =
                    "INSERT INTO Availability (UserId, DayOfWeek, StartTime, EndTime) VALUES (@Me, @Day, @Start, @End)"
                Using cmd As New SqlCommand(insertQuery, con)
                    cmd.Parameters.AddWithValue("@Me", MyId)
                    cmd.Parameters.AddWithValue("@Day", ddlDay.SelectedValue)
                    cmd.Parameters.Add("@Start", SqlDbType.Time).Value = startTime
                    cmd.Parameters.Add("@End", SqlDbType.Time).Value = endTime
                    cmd.ExecuteNonQuery()
                End Using
            End Using

            txtStart.Text = ""
            txtEnd.Text = ""
            ShowMessage("Time slot added.", True)
            LoadSlots()

        Catch ex As Exception
            ShowMessage("Unable to add the time slot. Please try again. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", False)
        End Try
    End Sub

    Protected Sub rptSlots_ItemCommand(source As Object, e As RepeaterCommandEventArgs) Handles rptSlots.ItemCommand
        If e.CommandName <> "Remove" Then Return
        Try
            Using con As New SqlConnection(ConnStr)
                Using cmd As New SqlCommand("DELETE FROM Availability WHERE AvailabilityId = @Id AND UserId = @Me", con)
                    cmd.Parameters.AddWithValue("@Id", Convert.ToInt32(e.CommandArgument))
                    cmd.Parameters.AddWithValue("@Me", MyId)
                    con.Open()
                    cmd.ExecuteNonQuery()
                End Using
            End Using
            ShowMessage("Time slot removed.", True)
            LoadSlots()
        Catch ex As Exception
            ShowMessage("Unable to remove the time slot. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", False)
        End Try
    End Sub

    Private Sub ShowMessage(message As String, success As Boolean)
        lblMessage.Text = message
        lblMessage.CssClass = "ss-msg " & If(success, "text-success", "text-danger")
    End Sub

End Class
