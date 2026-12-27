<%@ Page Title="Explore Skills" Language="vb" AutoEventWireup="false" MasterPageFile="~/Student.Master" CodeBehind="Search.aspx.vb" Inherits="SkillSwap_project.Search" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">

    <style>
        .ss-page { width: 100%; max-width: 1200px; margin: 35px auto; padding: 0 35px 45px; color: #26352d; }
        .ss-header { background: linear-gradient(120deg, #12372A, #315B45); border-radius: 18px; padding: 30px 34px; color: #fff; margin-bottom: 26px; box-shadow: 0 12px 30px rgba(18,55,42,.13); }
        .ss-header h1 { font-size: 28px; font-weight: 700; margin: 0 0 6px; }
        .ss-header p { margin: 0; color: #DCE6DE; font-size: 15px; }
        .ss-card { background: #fff; border: 1px solid #E2E9E3; border-radius: 14px; padding: 22px 24px; margin-bottom: 18px; }
        .ss-card h2 { font-size: 19px; font-weight: 700; color: #12372A; margin: 0 0 14px; }
        .ss-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(320px, 1fr)); gap: 16px; }
        .ss-item { background: #fff; border: 1px solid #E2E9E3; border-radius: 14px; padding: 18px 20px; display: flex; flex-direction: column; gap: 6px; }
        .ss-item-title { font-size: 17px; font-weight: 700; color: #1D2A25; }
        .ss-muted { color: #6B7280; font-size: 14px; }
        .ss-row { display: flex; flex-wrap: wrap; gap: 12px; align-items: flex-end; }
        .ss-field { display: flex; flex-direction: column; gap: 6px; flex: 1 1 180px; }
        .ss-field label { font-weight: 600; font-size: 14px; }
        .ss-input { min-height: 44px; border: 1px solid #D9DEDB; border-radius: 8px; padding: 8px 12px; font-size: 15px; width: 100%; background: #fff; }
        .ss-btn { background: #12372A; color: #fff !important; border: none; border-radius: 8px; padding: 10px 20px; min-height: 44px; font-weight: 600; text-decoration: none; display: inline-flex; align-items: center; justify-content: center; gap: 8px; cursor: pointer; }
        .ss-btn:hover { background: #24594A; }
        .ss-btn-light { background: #EAF0EA; color: #12372A !important; border: none; border-radius: 8px; padding: 8px 16px; font-weight: 600; text-decoration: none; display: inline-flex; align-items: center; gap: 6px; cursor: pointer; }
        .ss-btn-danger { background: #FBEAEA; color: #A23B32 !important; border: none; border-radius: 8px; padding: 8px 16px; font-weight: 600; text-decoration: none; display: inline-flex; align-items: center; gap: 6px; cursor: pointer; }
        .ss-tag { display: inline-block; background: #E6EDE6; color: #2E5C45; border-radius: 12px; padding: 3px 10px; font-size: 12.5px; font-weight: 600; }
        .ss-tag-gold { background: #F1F0E4; color: #6B5E3C; }
        .ss-empty { text-align: center; color: #6B7280; padding: 30px 10px; }
        .ss-msg { display: block; margin-bottom: 16px; font-weight: 600; }
        .ss-actions { display: flex; flex-wrap: wrap; gap: 8px; margin-top: 8px; }
        .status { display: inline-block; border-radius: 12px; padding: 3px 10px; font-size: 12.5px; font-weight: 700; }
        .status-Pending { background: #FFF4D6; color: #8A6200; }
        .status-Accepted { background: #E1F2E6; color: #1E6B3A; }
        .status-Declined, .status-Cancelled { background: #FBEAEA; color: #A23B32; }
        .status-Completed { background: #E6EEF0; color: #3F5A63; }
        @media (max-width: 700px) { .ss-page { padding: 0 16px 30px; } .ss-grid { grid-template-columns: 1fr; } }
    </style>

</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="ss-page">
        <div class="ss-header">
            <h1><i class="fa-solid fa-magnifying-glass"></i> Explore Skills</h1>
            <p>Find students who can teach the skill you want to learn.</p>
        </div>

        <div class="ss-card">
            <div class="ss-row">
                <div class="ss-field" style="flex: 4 1 300px;">
                    <label for="<%= txtSearch.ClientID %>">Skill or category</label>
                    <asp:TextBox ID="txtSearch" runat="server" CssClass="ss-input" placeholder="e.g. Canva, Python, Design" MaxLength="100" />
                </div>
                <asp:Button ID="btnSearch" runat="server" Text="Search Skills" CssClass="ss-btn" />
            </div>
        </div>

        <asp:Label ID="lblMessage" runat="server" CssClass="ss-msg ss-muted" />

        <div class="ss-grid">
            <asp:Repeater ID="rptResults" runat="server">
                <ItemTemplate>
                    <div class="ss-item">
                        <span class="ss-tag"><%#: Eval("Category") %></span>
                        <div class="ss-item-title"><%#: Eval("SkillName") %></div>
                        <div><i class="fa-regular fa-user"></i> <strong><%#: Eval("FullName") %></strong></div>
                        <div class="ss-muted"><%#: Eval("Major") %> &middot; Level: <%#: Eval("Level") %></div>
                        <div class="ss-actions">
                            <a class="ss-btn" href='<%# "RequestSession.aspx?teacher=" & Eval("UserId") & "&skill=" & Eval("SkillId") %>'>
                                <i class="fa-regular fa-calendar-plus"></i> Request session
                            </a>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </div>

</asp:Content>
