
Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration

Public Class MyProfile
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("UserID") Is Nothing Then
            Response.Redirect("Login.aspx")
            Return
        End If

        If Not IsPostBack Then
            LoadProfile()
            LoadReviews()   ' FIX (reviews)
        End If
    End Sub

    Private Sub LoadProfile()
        Try
            Using con As New SqlConnection(
                ConfigurationManager.ConnectionStrings("SkillSwapConnection").ConnectionString)

                Dim query As String =
                    "SELECT FullName, Email, Major, Bio, Role " &
                    "FROM Users WHERE UserId = @UserId"

                Using cmd As New SqlCommand(query, con)
                    cmd.Parameters.AddWithValue("@UserId", Convert.ToInt32(Session("UserID")))
                    con.Open()

                    Using reader As SqlDataReader = cmd.ExecuteReader()
                        If reader.Read() Then

                            Dim fullName As String = reader("FullName").ToString()
                            Dim major As String = reader("Major").ToString()
                            Dim bio As String = ""

                            If Not IsDBNull(reader("Bio")) Then
                                bio = reader("Bio").ToString()
                            End If

                            lblFullName.Text = Server.HtmlEncode(fullName)
                            lblNameInfo.Text = Server.HtmlEncode(fullName)
                            lblEmail.Text = Server.HtmlEncode(reader("Email").ToString())
                            lblMajor.Text = Server.HtmlEncode(major)
                            lblMajorInfo.Text = Server.HtmlEncode(major)

                            If String.IsNullOrWhiteSpace(bio) Then
                                lblBio.Text = "No bio added yet."
                            Else
                                lblBio.Text = Server.HtmlEncode(bio)
                            End If

                            lblRole.Text = Server.HtmlEncode(reader("Role").ToString())

                            If Not String.IsNullOrWhiteSpace(fullName) Then
                                lblInitial.Text = Server.HtmlEncode(
                                    fullName.Substring(0, 1).ToUpper())
                            End If

                        Else
                            lblMessage.Text = "Profile information was not found."
                        End If
                    End Using
                End Using
            End Using

        Catch ex As Exception
            lblMessage.Text = "Unable to load profile information. (" & ex.Message.Replace("<", "").Replace(">", "") & ")"
        End Try
    End Sub

    ' FIX (reviews): average rating and the latest reviews this student received
    Private Sub LoadReviews()
        Try
            Dim table As New DataTable()
            Using con As New SqlConnection(
                ConfigurationManager.ConnectionStrings("SkillSwapConnection").ConnectionString)
                Dim query As String =
                    "SELECT TOP 10 r.Stars, ISNULL(r.Comment, '') AS Comment, u.FullName AS ReviewerName, sk.Name AS SkillName, " &
                    "CONVERT(VARCHAR(11), r.CreatedAt, 106) AS DateText " &
                    "FROM Reviews r JOIN Users u ON u.UserId = r.ReviewerId " &
                    "JOIN Sessions se ON se.SessionId = r.SessionId JOIN Skills sk ON sk.SkillId = se.SkillId " &
                    "WHERE r.RevieweeId = @Me ORDER BY r.CreatedAt DESC"
                Using cmd As New SqlCommand(query, con)
                    cmd.Parameters.AddWithValue("@Me", Convert.ToInt32(Session("UserID")))
                    Using da As New SqlDataAdapter(cmd)
                        da.Fill(table)
                    End Using
                End Using

                Using cmd As New SqlCommand(
                    "SELECT COUNT(*) AS Total, AVG(CAST(Stars AS DECIMAL(4,2))) AS Average FROM Reviews WHERE RevieweeId = @Me", con)
                    cmd.Parameters.AddWithValue("@Me", Convert.ToInt32(Session("UserID")))
                    con.Open()
                    Using reader As SqlDataReader = cmd.ExecuteReader()
                        If reader.Read() AndAlso Convert.ToInt32(reader("Total")) > 0 Then
                            Dim total As Integer = Convert.ToInt32(reader("Total"))
                            Dim average As Decimal = Convert.ToDecimal(reader("Average"))
                            lblAvgRating.Text = average.ToString("0.0")
                            lblAvgStars.Text = New String("★"c, CInt(Math.Round(average)))
                            lblReviewCount.Text = total.ToString() & If(total = 1, " review", " reviews")
                        End If
                    End Using
                End Using
            End Using

            rptReviews.DataSource = table
            rptReviews.DataBind()

        Catch ex As Exception
            lblReviewCount.Text = "Unable to load reviews. (" & ex.Message.Replace("<", "").Replace(">", "") & ")"
        End Try
    End Sub

End Class
