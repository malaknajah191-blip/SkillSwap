
Public Class Home
    Inherits System.Web.UI.Page

    Protected Sub btnSearch_Click(sender As Object, e As EventArgs) Handles btnSearch.Click

        Dim searchText As String = txtSearch.Text.Trim()

        If String.IsNullOrWhiteSpace(searchText) Then
            Response.Redirect("Search.aspx")
            Return
        End If

        Response.Redirect("Search.aspx?q=" & Server.UrlEncode(searchText))

    End Sub

End Class
