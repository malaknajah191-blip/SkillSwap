<%@ Page Title="Admin Dashboard" Language="vb" AutoEventWireup="false" MasterPageFile="~/Admin.Master" CodeBehind="AdminDashboard.aspx.vb" Inherits="SkillSwap_project.AdminDashboard" %>
<%-- PHASE 3: new admin page --%>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="ss-page">
        <div class="ss-header">
            <h1><i class="fa-solid fa-gauge"></i> Admin Dashboard</h1>
            <p>Welcome, <asp:Label ID="lblAdminName" runat="server" />. Here is what is happening on SkillSwap.</p>
        </div>

        <asp:Label ID="lblMessage" runat="server" CssClass="ss-msg" />

        <div class="ss-stats">
            <div class="ss-stat"><i class="fa-solid fa-user-graduate"></i><div><div class="ss-stat-num"><asp:Label ID="lblStudents" runat="server" Text="0" /></div><div class="ss-muted">Students (<asp:Label ID="lblBlocked" runat="server" Text="0" /> blocked)</div></div></div>
            <div class="ss-stat"><i class="fa-solid fa-layer-group"></i><div><div class="ss-stat-num"><asp:Label ID="lblSkills" runat="server" Text="0" /></div><div class="ss-muted">Skills</div></div></div>
            <div class="ss-stat"><i class="fa-regular fa-calendar-check"></i><div><div class="ss-stat-num"><asp:Label ID="lblSessions" runat="server" Text="0" /></div><div class="ss-muted">Sessions (<asp:Label ID="lblCompleted" runat="server" Text="0" /> completed)</div></div></div>
            <div class="ss-stat"><i class="fa-regular fa-star"></i><div><div class="ss-stat-num"><asp:Label ID="lblAvgRating" runat="server" Text="–" /></div><div class="ss-muted">Average rating (<asp:Label ID="lblReviews" runat="server" Text="0" /> reviews)</div></div></div>
            <div class="ss-stat"><i class="fa-solid fa-flag"></i><div><div class="ss-stat-num"><asp:Label ID="lblOpenReports" runat="server" Text="0" /></div><div class="ss-muted">Open reports</div></div></div>
        </div>

        <div class="ss-card">
            <h2>Latest sessions</h2>
            <table class="ss-table">
                <tr><th>Skill</th><th>Teacher</th><th>Learner</th><th>Date</th><th>Status</th></tr>
                <asp:Repeater ID="rptLatest" runat="server">
                    <ItemTemplate>
                        <tr>
                            <td><%#: Eval("SkillName") %></td>
                            <td><%#: Eval("TeacherName") %></td>
                            <td><%#: Eval("LearnerName") %></td>
                            <td><%#: Eval("DateText") %></td>
                            <td><span class='status status-<%# Eval("Status") %>'><%#: Eval("Status") %></span></td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </table>
        </div>
    </div>

</asp:Content>
