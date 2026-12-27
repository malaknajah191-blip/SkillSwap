<%@ Page Title="Reports" Language="vb" AutoEventWireup="false" MasterPageFile="~/Admin.Master" CodeBehind="AdminReports.aspx.vb" Inherits="SkillSwap_project.AdminReports" %>
<%-- PHASE 3: new admin page --%>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="ss-page">
        <div class="ss-header">
            <h1><i class="fa-solid fa-flag"></i> Reports</h1>
            <p>Reports students sent about other users. Mark them resolved, or block the reported student.</p>
        </div>

        <asp:Label ID="lblMessage" runat="server" CssClass="ss-msg" />

        <div class="ss-card">
            <div class="ss-row" style="margin-bottom: 14px;">
                <div class="ss-field" style="flex: 0 1 220px;">
                    <label for="<%= ddlStatus.ClientID %>">Show</label>
                    <asp:DropDownList ID="ddlStatus" runat="server" CssClass="ss-input" AutoPostBack="true">
                        <asp:ListItem Value="Open" Text="Open reports" Selected="True" />
                        <asp:ListItem Value="Resolved" Text="Resolved reports" />
                        <asp:ListItem Value="" Text="All reports" />
                    </asp:DropDownList>
                </div>
            </div>
            <table class="ss-table">
                <tr><th>Date</th><th>Reported by</th><th>Reported student</th><th>Reason</th><th>Status</th><th></th></tr>
                <asp:Repeater ID="rptReports" runat="server">
                    <ItemTemplate>
                        <tr>
                            <td><%#: Eval("DateText") %></td>
                            <td><%#: Eval("ReporterName") %></td>
                            <td><strong><%#: Eval("ReportedName") %></strong><%# If(Convert.ToBoolean(Eval("ReportedActive")), "", " <span class='status status-Blocked'>Blocked</span>") %></td>
                            <td><%#: Eval("Reason") %></td>
                            <td><span class='status status-<%# Eval("Status") %>'><%#: Eval("Status") %></span></td>
                            <td>
                                <asp:LinkButton runat="server" CssClass="ss-btn-light" CommandName="Resolve" CommandArgument='<%# Eval("ReportId") %>'
                                    Visible='<%# Eval("Status").ToString() = "Open" %>'><i class="fa-solid fa-check"></i> Resolve</asp:LinkButton>
                                <asp:LinkButton runat="server" CssClass="ss-btn-danger" CommandName="BlockUser" CommandArgument='<%# Eval("ReportId") %>'
                                    Visible='<%# Convert.ToBoolean(Eval("ReportedActive")) %>' OnClientClick="return confirm('Block the reported student and resolve this report?');"><i class="fa-solid fa-ban"></i> Block student</asp:LinkButton>
                            </td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </table>
            <asp:Panel ID="pnlEmpty" runat="server" CssClass="ss-empty" Visible="false">No reports to show.</asp:Panel>
        </div>
    </div>

</asp:Content>
