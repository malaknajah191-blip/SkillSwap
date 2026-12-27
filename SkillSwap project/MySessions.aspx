<%@ Page Title="My Sessions" Language="vb" AutoEventWireup="false" MasterPageFile="~/Student.Master" CodeBehind="MySessions.aspx.vb" Inherits="SkillSwap_project.MySessions" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">

    <style>

        .ss-page {
            width: 100%;
            max-width: 1200px;
            margin: 35px auto;
            padding: 0 35px 45px;
            color: #26352d;
        }

        .ss-header {
            background: linear-gradient(120deg, #12372A, #315B45);
            border-radius: 18px;
            padding: 30px 34px;
            color: #fff;
            margin-bottom: 26px;
            box-shadow: 0 12px 30px rgba(18,55,42,.13);
        }

        .ss-header h1 {
            font-size: 28px;
            font-weight: 700;
            margin: 0 0 6px;
        }

        .ss-header p {
            margin: 0;
            color: #DCE6DE;
            font-size: 15px;
        }

        .ss-card {
            background: #fff;
            border: 1px solid #E2E9E3;
            border-radius: 14px;
            padding: 22px 24px;
            margin-bottom: 18px;
        }

        .ss-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
            gap: 16px;
        }

        .ss-item {
            background: #fff;
            border: 1px solid #E2E9E3;
            border-radius: 14px;
            padding: 18px 20px;
            display: flex;
            flex-direction: column;
            gap: 6px;
        }

        .ss-item-title {
            font-size: 17px;
            font-weight: 700;
            color: #1D2A25;
        }

        .ss-muted {
            color: #6B7280;
            font-size: 14px;
        }

        .ss-row {
            display: flex;
            flex-wrap: wrap;
            gap: 12px;
            align-items: flex-end;
        }

        .ss-btn {
            background: #12372A;
            color: #fff !important;
            border: none;
            border-radius: 8px;
            padding: 10px 20px;
            min-height: 44px;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            cursor: pointer;
        }

        .ss-btn:hover {
            background: #24594A;
        }

        .ss-btn-light {
            background: #EAF0EA;
            color: #12372A !important;
            border: none;
            border-radius: 8px;
            padding: 8px 16px;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            cursor: pointer;
        }

        .ss-btn-light:hover {
            background: #DCE8DC;
        }

        .ss-btn-danger {
            background: #FBEAEA;
            color: #A23B32 !important;
            border: none;
            border-radius: 8px;
            padding: 8px 16px;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            cursor: pointer;
        }

        .ss-btn-danger:hover {
            background: #F5DADA;
        }

        .ss-tag {
            display: inline-block;
            background: #E6EDE6;
            color: #2E5C45;
            border-radius: 12px;
            padding: 3px 10px;
            font-size: 12.5px;
            font-weight: 600;
        }

        .ss-empty {
            text-align: center;
            color: #6B7280;
            padding: 30px 10px;
        }

        .ss-msg {
            display: block;
            margin-bottom: 16px;
            font-weight: 600;
        }

        .ss-actions {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            margin-top: 8px;
        }

        .status {
            display: inline-block;
            border-radius: 12px;
            padding: 3px 10px;
            font-size: 12.5px;
            font-weight: 700;
        }

        .status-Pending {
            background: #FFF4D6;
            color: #8A6200;
        }

        .status-Accepted {
            background: #E1F2E6;
            color: #1E6B3A;
        }

        .status-Declined,
        .status-Cancelled {
            background: #FBEAEA;
            color: #A23B32;
        }

        .status-Completed {
            background: #E6EEF0;
            color: #3F5A63;
        }

        @media (max-width: 700px) {

            .ss-page {
                padding: 0 16px 30px;
            }

            .ss-grid {
                grid-template-columns: 1fr;
            }

        }

    </style>

</asp:Content>


<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="ss-page">

        <div class="ss-header">

            <h1>
                <i class="fa-regular fa-calendar-check"></i>
                My Sessions
            </h1>

            <p>
                Sessions you teach and sessions you learn.
                Accept or decline requests sent to you.
            </p>

        </div>

        <asp:Label ID="lblMessage" runat="server" CssClass="ss-msg" />

        <div class="ss-grid">

            <asp:Repeater ID="rptSessions" runat="server">

                <ItemTemplate>

                    <div class="ss-item">

                        <div class="ss-row"
                            style="justify-content: space-between; align-items: center;">

                            <span class="ss-tag">
                                <%#: Eval("MyRole") %>
                            </span>

                            <span class='status status-<%# Eval("Status") %>'>
                                <%#: Eval("Status") %>
                            </span>

                        </div>

                        <div class="ss-item-title">
                            <%#: Eval("SkillName") %>
                        </div>

                        <div>
                            <i class="fa-regular fa-user"></i>
                            with
                            <strong><%#: Eval("OtherName") %></strong>
                        </div>

                        <div class="ss-muted">

                            <i class="fa-regular fa-calendar"></i>

                            <%#: Eval("DateText") %>

                            &middot;

                            <%#: Eval("TimeText") %>

                            &middot;

                            <%#: Eval("Duration") %> min

                        </div>

                        <div class="ss-muted">

                            <i class="fa-solid fa-location-dot"></i>

                            <%#: Eval("Mode") %>

                            <%#: Eval("Place") %>

                        </div>

                        <div class="ss-actions">

                            <!-- Open Chat -->
                            <%-- FIX: the closing > of this link was missing, so the Open Chat button was broken --%>
                            <a class="ss-btn-light"
                               href='<%# "Messages.aspx?sessionId=" & Eval("SessionId") %>'>

                                <i class="fa-regular fa-comments"></i>
                                Open Chat

                            </a>

                            <!-- Accept -->
                            <asp:LinkButton
                                runat="server"
                                CssClass="ss-btn"
                                CommandName="Accept"
                                CommandArgument='<%# Eval("SessionId") %>'
                                Visible='<%# Convert.ToInt32(Eval("CanRespond")) = 1 %>'>

                                <i class="fa-solid fa-check"></i>
                                Accept

                            </asp:LinkButton>

                            <!-- Decline -->
                            <asp:LinkButton
                                runat="server"
                                CssClass="ss-btn-danger"
                                CommandName="Decline"
                                CommandArgument='<%# Eval("SessionId") %>'
                                Visible='<%# Convert.ToInt32(Eval("CanRespond")) = 1 %>'>

                                <i class="fa-solid fa-xmark"></i>
                                Decline

                            </asp:LinkButton>

                            <!-- Complete -->
                            <asp:LinkButton
                                runat="server"
                                CssClass="ss-btn-light"
                                CommandName="Complete"
                                CommandArgument='<%# Eval("SessionId") %>'
                                Visible='<%# Convert.ToInt32(Eval("CanComplete")) = 1 %>'>

                                <i class="fa-solid fa-flag-checkered"></i>
                                Mark completed

                            </asp:LinkButton>

                            <!-- Cancel -->
                            <asp:LinkButton
                                runat="server"
                                CssClass="ss-btn-danger"
                                CommandName="Cancel"
                                CommandArgument='<%# Eval("SessionId") %>'
                                Visible='<%# Convert.ToInt32(Eval("CanCancel")) = 1 %>'
                                OnClientClick="return confirm('Cancel this request?');">

                                <i class="fa-solid fa-ban"></i>
                                Cancel request

                            </asp:LinkButton>

                            <!-- FIX (reviews): Leave a review after a completed session -->
                            <asp:HyperLink
                                runat="server"
                                CssClass="ss-btn"
                                NavigateUrl='<%# "LeaveReview.aspx?session=" & Eval("SessionId") %>'
                                Visible='<%# Convert.ToInt32(Eval("CanReview")) = 1 %>'>

                                <i class="fa-regular fa-star"></i>
                                Leave a review

                            </asp:HyperLink>

                        </div>

                    </div>

                </ItemTemplate>

            </asp:Repeater>

        </div>

        <asp:Panel
            ID="pnlEmpty"
            runat="server"
            CssClass="ss-card ss-empty"
            Visible="false">

            You have no sessions yet.

            <a href="Search.aspx">Explore skills</a>

            to request your first session.

        </asp:Panel>

    </div>

</asp:Content>
