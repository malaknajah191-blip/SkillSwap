Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration

' PHASE 3: new admin page. Access is checked in Admin.Master (Role = Admin).
Public Class AdminSkills
    Inherits System.Web.UI.Page

    Private ReadOnly Property ConnStr As String
        Get
            Return ConfigurationManager.ConnectionStrings("SkillSwapConnection").ConnectionString
        End Get
    End Property

    Private Function GetTable(query As String, ParamArray parameters() As SqlParameter) As DataTable
        Dim table As New DataTable()
        Using con As New SqlConnection(ConnStr)
            Using cmd As New SqlCommand(query, con)
                cmd.Parameters.AddRange(parameters)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(table)
                End Using
            End Using
        End Using
        Return table
    End Function

    Private Sub ShowMessage(message As String, success As Boolean)
        lblMessage.Text = Server.HtmlEncode(message)
        lblMessage.CssClass = "ss-msg " & If(success, "text-success", "text-danger")
    End Sub

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Not IsPostBack Then LoadSkills()
    End Sub

    Private Sub LoadSkills()
        Try
            rptSkills.DataSource = GetTable(
                "SELECT s.SkillId, s.Name, s.Category, " &
                "(SELECT COUNT(*) FROM UserSkills us WHERE us.SkillId = s.SkillId AND us.Type = 'Teach') AS Teachers, " &
                "(SELECT COUNT(*) FROM UserSkills us WHERE us.SkillId = s.SkillId AND us.Type = 'Learn') AS Learners, " &
                "(SELECT COUNT(*) FROM Sessions se WHERE se.SkillId = s.SkillId) AS SessionCount " &
                "FROM Skills s ORDER BY s.Category, s.Name")
            rptSkills.DataBind()
            rptCategories.DataSource = GetTable("SELECT DISTINCT Category FROM Skills ORDER BY Category")
            rptCategories.DataBind()
        Catch ex As Exception
            ShowMessage("Unable to load skills. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", False)
        End Try
    End Sub

    Protected Sub btnSave_Click(sender As Object, e As EventArgs) Handles btnSave.Click
        Dim name As String = txtName.Text.Trim()
        Dim category As String = txtCategory.Text.Trim()
        Dim skillId As Integer = Convert.ToInt32(hfSkillId.Value)

        If name = "" OrElse category = "" Then
            ShowMessage("Please enter a skill name and a category.", False)
            Return
        End If

        Try
            Using con As New SqlConnection(ConnStr)
                con.Open()
                ' Skill names must be unique
                Using cmd As New SqlCommand("SELECT COUNT(*) FROM Skills WHERE Name = @Name AND SkillId <> @Id", con)
                    cmd.Parameters.AddWithValue("@Name", name)
                    cmd.Parameters.AddWithValue("@Id", skillId)
                    If Convert.ToInt32(cmd.ExecuteScalar()) > 0 Then
                        ShowMessage("A skill with this name already exists.", False)
                        Return
                    End If
                End Using

                Dim query As String = If(skillId = 0,
                    "INSERT INTO Skills (Name, Category) VALUES (@Name, @Category)",
                    "UPDATE Skills SET Name = @Name, Category = @Category WHERE SkillId = @Id")
                Using cmd As New SqlCommand(query, con)
                    cmd.Parameters.AddWithValue("@Name", name)
                    cmd.Parameters.AddWithValue("@Category", category)
                    cmd.Parameters.AddWithValue("@Id", skillId)
                    cmd.ExecuteNonQuery()
                End Using
            End Using
            ShowMessage(If(skillId = 0, "Skill added.", "Skill updated."), True)
            ResetForm()
        Catch ex As Exception
            ShowMessage("Unable to save the skill. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", False)
        End Try
        LoadSkills()
    End Sub

    Protected Sub btnCancel_Click(sender As Object, e As EventArgs) Handles btnCancel.Click
        ResetForm()
        lblMessage.Text = ""
    End Sub

    Private Sub ResetForm()
        hfSkillId.Value = "0"
        txtName.Text = ""
        txtCategory.Text = ""
        lblFormTitle.Text = "Add a skill"
        btnSave.Text = "Add skill"
        btnCancel.Visible = False
    End Sub

    Protected Sub rptSkills_ItemCommand(source As Object, e As RepeaterCommandEventArgs) Handles rptSkills.ItemCommand
        Dim skillId As Integer = Convert.ToInt32(e.CommandArgument)
        Try
            If e.CommandName = "EditSkill" Then
                Dim table As DataTable = GetTable("SELECT Name, Category FROM Skills WHERE SkillId = @Id", New SqlParameter("@Id", skillId))
                If table.Rows.Count = 1 Then
                    hfSkillId.Value = skillId.ToString()
                    txtName.Text = table.Rows(0)("Name").ToString()
                    txtCategory.Text = table.Rows(0)("Category").ToString()
                    lblFormTitle.Text = "Edit skill"
                    btnSave.Text = "Save changes"
                    btnCancel.Visible = True
                    lblMessage.Text = ""
                End If

            ElseIf e.CommandName = "DeleteSkill" Then
                Using con As New SqlConnection(ConnStr)
                    con.Open()
                    ' A skill that students use or that has sessions cannot be deleted (it would break their data)
                    Using cmd As New SqlCommand(
                        "SELECT (SELECT COUNT(*) FROM UserSkills WHERE SkillId = @Id) + (SELECT COUNT(*) FROM Sessions WHERE SkillId = @Id)", con)
                        cmd.Parameters.AddWithValue("@Id", skillId)
                        If Convert.ToInt32(cmd.ExecuteScalar()) > 0 Then
                            ShowMessage("This skill is used by students or sessions, so it cannot be deleted. You can rename it instead.", False)
                            Return
                        End If
                    End Using
                    Using cmd As New SqlCommand("DELETE FROM Skills WHERE SkillId = @Id", con)
                        cmd.Parameters.AddWithValue("@Id", skillId)
                        cmd.ExecuteNonQuery()
                    End Using
                End Using
                ShowMessage("Skill deleted.", True)
                LoadSkills()
            End If
        Catch ex As Exception
            ShowMessage("Unable to update the skill. (" & ex.Message.Replace("<", "").Replace(">", "") & ")", False)
        End Try
    End Sub

End Class
