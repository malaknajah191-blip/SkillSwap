
Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration

Public Class Messages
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

    Public ReadOnly Property SelectedSessionId As Integer
        Get
            Dim id As Integer
            Integer.TryParse(Request.QueryString("sessionId"), id)
            Return id
        End Get
    End Property

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("UserID") Is Nothing Then
            Response.Redirect("Login.aspx")
            Return
        End If

        If Not IsPostBack Then
            LoadConversationList()

            If SelectedSessionId > 0 Then
                LoadConversation()
            Else
                pnlConversation.Visible = False
                pnlNoSelection.Visible = True
            End If
        End If
    End Sub

    Private Sub LoadConversationList()
        Dim query As String =
            "SELECT se.SessionId, sk.Name AS SkillName, " &
            "CASE WHEN se.TeacherId = @Me THEN l.FullName ELSE t.FullName END AS OtherName, " &
            "ISNULL(lastMsg.MessageText, 'Start a conversation') AS LastMessage, " &
            "ISNULL(unread.UnreadCount, 0) AS UnreadCount " &
            "FROM Sessions se " &
            "JOIN Skills sk ON sk.SkillId = se.SkillId " &
            "JOIN Users t ON t.UserId = se.TeacherId " &
            "JOIN Users l ON l.UserId = se.LearnerId " &
            "OUTER APPLY (SELECT TOP 1 MessageText FROM Messages m " &
            "WHERE m.SessionId = se.SessionId ORDER BY m.CreatedAt DESC, m.MessageId DESC) lastMsg " &
            "OUTER APPLY (SELECT COUNT(*) AS UnreadCount FROM Messages m " &
            "WHERE m.SessionId = se.SessionId AND m.ReceiverId = @Me AND m.IsRead = 0) unread " &
            "WHERE (se.TeacherId = @Me OR se.LearnerId = @Me) " &
            "AND (se.Status IN ('Pending', 'Accepted') OR EXISTS (SELECT 1 FROM Messages m WHERE m.SessionId = se.SessionId)) " &
            "ORDER BY ISNULL((SELECT MAX(m.CreatedAt) FROM Messages m WHERE m.SessionId = se.SessionId), se.CreatedAt) DESC"
        ' FIX (messages): before, only sessions that already had a message were listed, so a new
        ' conversation could never be started from this page. Active sessions are now listed too.

        Dim table As New DataTable()

        ' FIX (messages): this had no Try, so any database problem crashed the whole page
        Try
            Using con As New SqlConnection(ConnStr)
                Using cmd As New SqlCommand(query, con)
                    cmd.Parameters.AddWithValue("@Me", MyId)
                    Using da As New SqlDataAdapter(cmd)
                        da.Fill(table)
                    End Using
                End Using
            End Using
        Catch ex As Exception
            ShowMessage("Unable to load your conversations. (" & ex.Message & ")", False)
            pnlConversation.Visible = True
        End Try

        rptConversations.DataSource = table
        rptConversations.DataBind()
    End Sub

    Private Sub LoadConversation()
        Try
            Using con As New SqlConnection(ConnStr)
                con.Open()

                Dim otherId As Integer
                Dim status As String

                Using cmd As New SqlCommand(
                    "SELECT se.TeacherId, se.LearnerId, se.Status, sk.Name AS SkillName, " &
                    "CASE WHEN se.TeacherId = @Me THEN l.FullName ELSE t.FullName END AS OtherName " &
                    "FROM Sessions se " &
                    "JOIN Skills sk ON sk.SkillId = se.SkillId " &
                    "JOIN Users t ON t.UserId = se.TeacherId " &
                    "JOIN Users l ON l.UserId = se.LearnerId " &
                    "WHERE se.SessionId = @Id AND (se.TeacherId = @Me OR se.LearnerId = @Me)", con)

                    cmd.Parameters.AddWithValue("@Id", SelectedSessionId)
                    cmd.Parameters.AddWithValue("@Me", MyId)

                    Using reader As SqlDataReader = cmd.ExecuteReader()
                        If Not reader.Read() Then
                            pnlConversation.Visible = False
                            pnlNoSelection.Visible = True
                            Return
                        End If

                        If Convert.ToInt32(reader("TeacherId")) = MyId Then
                            otherId = Convert.ToInt32(reader("LearnerId"))
                        Else
                            otherId = Convert.ToInt32(reader("TeacherId"))
                        End If

                        status = reader("Status").ToString()
                        lblOtherName.Text = Server.HtmlEncode(reader("OtherName").ToString())
                        lblSkillName.Text = Server.HtmlEncode(reader("SkillName").ToString())
                    End Using
                End Using

                Using cmd As New SqlCommand(
                    "UPDATE Messages SET IsRead = 1 " &
                    "WHERE SessionId = @Id AND ReceiverId = @Me AND IsRead = 0", con)
                    cmd.Parameters.AddWithValue("@Id", SelectedSessionId)
                    cmd.Parameters.AddWithValue("@Me", MyId)
                    cmd.ExecuteNonQuery()
                End Using

                Dim table As New DataTable()

                Using cmd As New SqlCommand(
                    "SELECT MessageText, " &
                    "CASE WHEN SenderId = @Me THEN 'mine' ELSE 'theirs' END AS BubbleClass, " &
                    "CONVERT(VARCHAR(11), CreatedAt, 106) + ' ' + " &
                    "LEFT(CONVERT(VARCHAR(8), CreatedAt, 108), 5) AS TimeText " &
                    "FROM Messages " &
                    "WHERE SessionId = @Id " &
                    "AND ((SenderId = @Me AND ReceiverId = @Other) " &
                    "OR (SenderId = @Other AND ReceiverId = @Me)) " &
                    "ORDER BY CreatedAt, MessageId", con)

                    cmd.Parameters.AddWithValue("@Id", SelectedSessionId)
                    cmd.Parameters.AddWithValue("@Me", MyId)
                    cmd.Parameters.AddWithValue("@Other", otherId)

                    Using da As New SqlDataAdapter(cmd)
                        da.Fill(table)
                    End Using
                End Using

                rptMessages.DataSource = table
                rptMessages.DataBind()
                pnlNoMessages.Visible = (table.Rows.Count = 0)

                Dim canSend As Boolean =
                    (status = "Pending" OrElse status = "Accepted")

                pnlCompose.Visible = canSend
                pnlReadOnly.Visible = Not canSend
                pnlConversation.Visible = True
                pnlNoSelection.Visible = False
            End Using

        Catch ex As Exception
            ShowMessage("Unable to load this conversation. (" & ex.Message & ")", False)
            pnlConversation.Visible = True
        End Try
    End Sub

    Protected Sub btnSend_Click(sender As Object, e As EventArgs)
        Dim messageText As String = txtMessage.Text.Trim()

        If String.IsNullOrWhiteSpace(messageText) Then
            ShowMessage("Please write a message first.", False)
            Return
        End If

        Try
            Using con As New SqlConnection(ConnStr)
                con.Open()

                Dim otherId As Integer
                Dim status As String

                Using cmd As New SqlCommand(
                    "SELECT TeacherId, LearnerId, Status FROM Sessions " &
                    "WHERE SessionId = @Id AND (TeacherId = @Me OR LearnerId = @Me)", con)

                    cmd.Parameters.AddWithValue("@Id", SelectedSessionId)
                    cmd.Parameters.AddWithValue("@Me", MyId)

                    Using reader As SqlDataReader = cmd.ExecuteReader()
                        If Not reader.Read() Then
                            ShowMessage("You cannot access this conversation.", False)
                            Return
                        End If

                        If Convert.ToInt32(reader("TeacherId")) = MyId Then
                            otherId = Convert.ToInt32(reader("LearnerId"))
                        Else
                            otherId = Convert.ToInt32(reader("TeacherId"))
                        End If

                        status = reader("Status").ToString()
                    End Using
                End Using

                If status <> "Pending" AndAlso status <> "Accepted" Then
                    ShowMessage("This session no longer accepts new messages.", False)
                    Return
                End If

                Using cmd As New SqlCommand(
                    "INSERT INTO Messages (SessionId, SenderId, ReceiverId, MessageText) " &
                    "VALUES (@SessionId, @Sender, @Receiver, @Message)", con)

                    cmd.Parameters.AddWithValue("@SessionId", SelectedSessionId)
                    cmd.Parameters.AddWithValue("@Sender", MyId)
                    cmd.Parameters.AddWithValue("@Receiver", otherId)
                    cmd.Parameters.Add("@Message", SqlDbType.NVarChar, -1).Value = messageText
                    cmd.ExecuteNonQuery()
                End Using

                Using cmd As New SqlCommand(
                    "INSERT INTO Notifications (UserId, Message, SessionId) " &
                    "VALUES (@User, @Message, @SessionId)", con)

                    cmd.Parameters.AddWithValue("@User", otherId)
                    cmd.Parameters.AddWithValue("@Message",
                        Convert.ToString(Session("UserName")) & " sent you a message.")
                    cmd.Parameters.AddWithValue("@SessionId", SelectedSessionId)
                    cmd.ExecuteNonQuery()
                End Using
            End Using

            Response.Redirect("Messages.aspx?sessionId=" & SelectedSessionId, False)
            Context.ApplicationInstance.CompleteRequest()

        Catch ex As Exception
            ShowMessage("Unable to send the message. Please try again. (" & ex.Message & ")", False)
        End Try
    End Sub

    Private Sub ShowMessage(message As String, success As Boolean)
        lblMessage.Text = Server.HtmlEncode(message)
        lblMessage.CssClass = "msg-notice " &
            If(success, "text-success", "text-danger")
    End Sub

End Class
