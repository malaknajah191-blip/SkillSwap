<%@ Page Title="Manage Users" Language="vb" AutoEventWireup="false" MasterPageFile="~/Admin.Master" CodeBehind="AdminUsers.aspx.vb" Inherits="SkillSwap_project.AdminUsers" %>
<%-- PHASE 3: new admin page --%>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="ss-page">
        <div class="ss-header">
            <h1><i class="fa-solid fa-users"></i> Manage Users</h1>
            <p>Search students and block or activate their accounts. Blocked students cannot log in.</p>
        </div>

        <asp:Label ID="lblMessage" runat="server" CssClass="ss-msg" />

        <asp:Panel runat="server" CssClass="ss-card" DefaultButton="btnSearch">
            <div class="ss-row">
                <div class="ss-field">
                    <label for="<%= txtSearch.ClientID %>">Name, email or major</label>
                    <asp:TextBox ID="txtSearch" runat="server" CssClass="ss-input" MaxLength="100" />
                </div>
                <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="ss-btn" />
            </div>
        </asp:Panel>

        <div class="ss-card">
            <table class="ss-table">
                <tr><th>Name</th><th>Email</th><th>Major</th><th>Joined</th><th>Sessions</th><th>Status</th><th></th></tr>
                <asp:Repeater ID="rptUsers" runat="server">
                    <ItemTemplate>
                        <tr>
                            <td><strong><%#: Eval("FullName") %></strong></td>
                            <td><%#: Eval("Email") %></td>
                            <td><%#: Eval("Major") %></td>
                            <td><%#: Eval("JoinedText") %></td>
                            <td><%#: Eval("SessionCount") %></td>
                            <td><span class='status status-<%# Eval("StatusText") %>'><%#: Eval("StatusText") %></span></td>
                            <td>
                                <asp:LinkButton runat="server" CssClass="ss-btn-danger" CommandName="Block" CommandArgument='<%# Eval("UserId") %>'
                                    Visible='<%# Convert.ToBoolean(Eval("IsActive")) %>' OnClientClick="return confirm('Block this student?');"><i class="fa-solid fa-ban"></i> Block</asp:LinkButton>
                                <asp:LinkButton runat="server" CssClass="ss-btn-light" CommandName="Activate" CommandArgument='<%# Eval("UserId") %>'
                                    Visible='<%# Not Convert.ToBoolean(Eval("IsActive")) %>'><i class="fa-solid fa-check"></i> Activate</asp:LinkButton>
                            </td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </table>
            <asp:Panel ID="pnlEmpty" runat="server" CssClass="ss-empty" Visible="false">No students found.</asp:Panel>
        </div>
    </div>

</asp:Content>
