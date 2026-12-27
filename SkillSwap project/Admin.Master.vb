Public Class Admin
    Inherits System.Web.UI.MasterPage

    ' PHASE 3: every admin page checks the role here.
    ' Students (or visitors who type the URL) are sent back to Login.
    Protected Sub Page_Init(sender As Object, e As EventArgs) Handles Me.Init
        If Session("UserID") Is Nothing OrElse Convert.ToString(Session("Role")) <> "Admin" Then
            Response.Redirect("~/Login.aspx")
        End If
    End Sub

    Protected Sub lnkLogout_Click(sender As Object, e As EventArgs)
        Session.Clear()
        Session.Abandon()
        Response.Redirect("~/Login.aspx")
    End Sub

End Class
