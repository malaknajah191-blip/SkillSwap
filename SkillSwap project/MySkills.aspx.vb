
Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration
Imports System.Collections.Generic

' FIX (My Skills): the queries used the table name User_Skills, but the database table is UserSkills (4 places).
Public Class MySkills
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
            LoadMySkills()
        End If

    End Sub

    Private Sub LoadMySkills()

        rptTeach.DataSource = GetSkills("Teach")
        rptTeach.DataBind()
        lblNoTeach.Visible = (rptTeach.Items.Count = 0)

        rptLearn.DataSource = GetSkills("Learn")
        rptLearn.DataBind()
        lblNoLearn.Visible = (rptLearn.Items.Count = 0)

    End Sub

    Private Function GetSkills(skillType As String) As DataTable

        Dim table As New DataTable()

        Try

            Using con As New SqlConnection(ConnStr)

                Dim query As String =
                    "SELECT s.SkillId, s.Name, us.Level " &
                    "FROM UserSkills us " &
                    "JOIN Skills s ON s.SkillId = us.SkillId " &
                    "WHERE us.UserId = @Me AND us.Type = @Type " &
                    "ORDER BY s.Name"

                Using cmd As New SqlCommand(query, con)

                    cmd.Parameters.AddWithValue("@Me", MyId)
                    cmd.Parameters.AddWithValue("@Type", skillType)

                    Using da As New SqlDataAdapter(cmd)
                        da.Fill(table)
                    End Using

                End Using

            End Using

        Catch ex As Exception

            ShowMessage("Unable to load your skills. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", False)

        End Try

        Return table

    End Function

    Protected Sub btnAdd_Click(sender As Object, e As EventArgs) Handles btnAdd.Click

        Dim skillName As String = txtSkillName.Text.Trim()
        Dim category As String = ddlCategory.SelectedValue
        Dim skillType As String = ddlType.SelectedValue
        Dim level As String = ddlLevel.SelectedValue

        If String.IsNullOrWhiteSpace(skillName) Then
            ShowMessage("Please enter a skill name.", False)
            Return
        End If

        If skillName.Length > 100 Then
            ShowMessage("Skill name cannot exceed 100 characters.", False)
            Return
        End If

        Dim validCategories As String() = {
            "Programming", "Design", "Languages",
            "Photography", "Other"
        }

        Dim validLevels As String() = {
            "Beginner", "Intermediate", "Advanced"
        }

        If Not validCategories.Contains(category) Then
            ShowMessage("Please choose a valid category.", False)
            Return
        End If

        If skillType <> "Teach" AndAlso skillType <> "Learn" Then
            ShowMessage("Please choose a valid skill type.", False)
            Return
        End If

        If Not validLevels.Contains(level) Then
            ShowMessage("Please choose a valid level.", False)
            Return
        End If

        Try

            Using con As New SqlConnection(ConnStr)

                con.Open()

                Using tran As SqlTransaction = con.BeginTransaction()

                    Try

                        Dim skillId As Integer = 0

                        ' Find existing skill
                        Dim findQuery As String =
                            "SELECT TOP 1 SkillId FROM Skills " &
                            "WHERE LOWER(LTRIM(RTRIM(Name))) = LOWER(@Name) " &
                            "AND Category = @Category"

                        Using findCmd As New SqlCommand(findQuery, con, tran)

                            findCmd.Parameters.Add("@Name", SqlDbType.NVarChar, 100).Value = skillName
                            findCmd.Parameters.Add("@Category", SqlDbType.NVarChar, 100).Value = category

                            Dim result As Object = findCmd.ExecuteScalar()

                            If result IsNot Nothing AndAlso result IsNot DBNull.Value Then

                                skillId = Convert.ToInt32(result)

                            Else

                                ' Insert new skill
                                Dim insertSkillQuery As String =
                                    "INSERT INTO Skills (Name, Category) " &
                                    "OUTPUT INSERTED.SkillId " &
                                    "VALUES (@Name, @Category)"

                                Using insertSkillCmd As New SqlCommand(insertSkillQuery, con, tran)

                                    insertSkillCmd.Parameters.Add("@Name", SqlDbType.NVarChar, 100).Value = skillName
                                    insertSkillCmd.Parameters.Add("@Category", SqlDbType.NVarChar, 100).Value = category

                                    skillId = Convert.ToInt32(insertSkillCmd.ExecuteScalar())

                                End Using

                            End If

                        End Using

                        ' Check duplicate for current user
                        Dim checkQuery As String =
                            "SELECT COUNT(*) FROM UserSkills " &
                            "WHERE UserId = @Me AND SkillId = @Skill AND Type = @Type"

                        Using checkCmd As New SqlCommand(checkQuery, con, tran)

                            checkCmd.Parameters.AddWithValue("@Me", MyId)
                            checkCmd.Parameters.AddWithValue("@Skill", skillId)
                            checkCmd.Parameters.AddWithValue("@Type", skillType)

                            If Convert.ToInt32(checkCmd.ExecuteScalar()) > 0 Then

                                tran.Rollback()
                                ShowMessage("You already added this skill.", False)
                                Return

                            End If

                        End Using

                        ' Link skill to current user
                        Dim insertUserSkillQuery As String =
                            "INSERT INTO UserSkills (UserId, SkillId, Type, Level) " &
                            "VALUES (@Me, @Skill, @Type, @Level)"

                        Using insertUserSkillCmd As New SqlCommand(insertUserSkillQuery, con, tran)

                            insertUserSkillCmd.Parameters.AddWithValue("@Me", MyId)
                            insertUserSkillCmd.Parameters.AddWithValue("@Skill", skillId)
                            insertUserSkillCmd.Parameters.AddWithValue("@Type", skillType)
                            insertUserSkillCmd.Parameters.AddWithValue("@Level", level)

                            insertUserSkillCmd.ExecuteNonQuery()

                        End Using

                        tran.Commit()

                    Catch

                        If tran.Connection IsNot Nothing Then
                            tran.Rollback()
                        End If

                        Throw

                    End Try

                End Using

            End Using

            txtSkillName.Text = ""

            ShowMessage("Skill added successfully!", True)
            LoadMySkills()

        Catch ex As Exception

            ShowMessage("Unable to add the skill. Please try again. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", False)

        End Try

    End Sub

    Protected Sub Skills_ItemCommand(source As Object, e As RepeaterCommandEventArgs) _
        Handles rptTeach.ItemCommand, rptLearn.ItemCommand

        If e.CommandName <> "Remove" Then Return

        Dim parts() As String = e.CommandArgument.ToString().Split("|"c)

        If parts.Length <> 2 Then Return

        Dim skillId As Integer
        Dim skillType As String = parts(1)

        If Not Integer.TryParse(parts(0), skillId) Then Return

        If skillType <> "Teach" AndAlso skillType <> "Learn" Then Return

        Try

            Using con As New SqlConnection(ConnStr)

                Dim query As String =
                    "DELETE FROM UserSkills " &
                    "WHERE UserId = @Me AND SkillId = @Skill AND Type = @Type"

                Using cmd As New SqlCommand(query, con)

                    cmd.Parameters.AddWithValue("@Me", MyId)
                    cmd.Parameters.AddWithValue("@Skill", skillId)
                    cmd.Parameters.AddWithValue("@Type", skillType)

                    con.Open()

                    Dim affected As Integer = cmd.ExecuteNonQuery()

                    If affected > 0 Then
                        ShowMessage("Skill removed successfully.", True)
                    Else
                        ShowMessage("Skill was not found.", False)
                    End If

                End Using

            End Using

            LoadMySkills()

        Catch ex As Exception

            ShowMessage("Unable to remove the skill. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", False)

        End Try

    End Sub

    Private Sub ShowMessage(message As String, success As Boolean)

        lblMessage.Text = message
        lblMessage.CssClass = "ss-msg " &
            If(success, "text-success", "text-danger")

    End Sub

End Class
