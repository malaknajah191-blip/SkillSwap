<%@ Page Title="" Language="vb" AutoEventWireup="false" MasterPageFile="~/Student.Master" CodeBehind="Messages.aspx.vb" Inherits="SkillSwap_project.Messages" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .msg-page { max-width: 1250px; margin: 30px auto; padding: 0 20px 40px; color: #26352D; }
        .msg-title { color: #12372A; font-size: 28px; font-weight: 800; margin-bottom: 20px; }
        .msg-layout { display: grid; grid-template-columns: 340px 1fr; min-height: 650px; background: white; border: 1px solid #E2E9E3; border-radius: 18px; overflow: hidden; box-shadow: 0 8px 28px rgba(18,55,42,.07); }
        .msg-sidebar { background: #FAFCFA; border-right: 1px solid #E2E9E3; }
        .msg-sidebar-head { padding: 22px; background: #12372A; color: white; }
        .msg-sidebar-head h3 { margin: 0; font-size: 20px; font-weight: 700; }
        .msg-sidebar-head p { margin: 5px 0 0; color: #DCE6DE; font-size: 13px; }
        .msg-list { max-height: 590px; overflow-y: auto; }
        .msg-person { display: block; padding: 17px 18px; text-decoration: none; color: #26352D; border-bottom: 1px solid #EDF1ED; transition: .2s; }
        .msg-person:hover { background: #F0F5F0; color: #12372A; }
        .msg-person.active { background: #EAF1EA; border-left: 4px solid #315B45; }
        .msg-person-top { display: flex; justify-content: space-between; gap: 8px; align-items: center; }
        .msg-person-name { font-weight: 700; font-size: 15px; }
        .msg-skill { color: #718075; font-size: 12px; margin-top: 3px; }
        .msg-preview { color: #6B7280; font-size: 13px; margin-top: 7px; overflow: hidden; white-space: nowrap; text-overflow: ellipsis; }
        .msg-unread { background: #315B45; color: white; border-radius: 20px; min-width: 21px; padding: 2px 7px; text-align: center; font-size: 11px; }
        .msg-main { display: flex; flex-direction: column; min-width: 0; background: #F4F7F5; }
        .msg-chat-head { background: white; border-bottom: 1px solid #E2E9E3; padding: 20px 25px; }
        .msg-chat-head h3 { color: #12372A; margin: 0; font-size: 19px; font-weight: 700; }
        .msg-chat-head p { color: #718075; margin: 4px 0 0; font-size: 13px; }
        .msg-chat-body { padding: 22px; flex: 1; min-height: 430px; max-height: 510px; overflow-y: auto; display: flex; flex-direction: column; gap: 13px; }
        .msg-bubble { max-width: 72%; padding: 12px 16px; border-radius: 15px; overflow-wrap: anywhere; box-shadow: 0 1px 2px rgba(0,0,0,.04); }
        .msg-bubble.mine { align-self: flex-end; background: #12372A; color: white; border-bottom-right-radius: 4px; }
        .msg-bubble.theirs { align-self: flex-start; background: white; color: #26352D; border: 1px solid #E2E9E3; border-bottom-left-radius: 4px; }
        .msg-time { display: block; font-size: 10px; margin-top: 6px; opacity: .7; text-align: right; }
        .msg-compose { display: flex; gap: 10px; padding: 17px 20px; background: white; border-top: 1px solid #E2E9E3; }
        .msg-input { flex: 1; min-width: 0; border: 1px solid #D9DEDB; border-radius: 25px; padding: 12px 18px; outline: none; }
        .msg-input:focus { border-color: #315B45; }
        .msg-send { background: #12372A; color: white; border: 0; border-radius: 25px; padding: 10px 23px; font-weight: 700; cursor: pointer; }
        .msg-send:hover { background: #315B45; }
        .msg-empty { margin: auto; text-align: center; color: #819087; padding: 35px; }
        .msg-empty i { font-size: 42px; margin-bottom: 12px; color: #AAB69A; }
        .msg-notice { display: block; padding: 8px 20px; font-weight: 600; background: white; }
        .msg-readonly { padding: 14px; text-align: center; color: #718075; background: white; border-top: 1px solid #E2E9E3; }
        @media(max-width: 800px) {
            .msg-layout { grid-template-columns: 1fr; }
            .msg-sidebar { border-right: 0; border-bottom: 1px solid #E2E9E3; }
            .msg-list { max-height: 230px; }
            .msg-chat-body { min-height: 350px; }
        }
        @media(max-width: 500px) {
            .msg-page { padding: 0 10px 25px; }
            .msg-bubble { max-width: 88%; }
            .msg-compose { padding: 12px; }
            .msg-send { padding: 10px 15px; }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="msg-page">
        <h1 class="msg-title"><i class="fa-regular fa-comments"></i> Messages</h1>

        <div class="msg-layout">
            <aside class="msg-sidebar">
                <div class="msg-sidebar-head">
                    <h3>My Conversations</h3>
                    <p>Your conversations with other students</p>
                </div>

                <div class="msg-list">
                    <asp:Repeater ID="rptConversations" runat="server">
                        <ItemTemplate>
                            <a class='msg-person <%# If(Convert.ToInt32(Eval("SessionId")) = SelectedSessionId, "active", "") %>'
                               href='<%# "Messages.aspx?sessionId=" & Eval("SessionId") %>'>
                                <div class="msg-person-top">
                                    <span class="msg-person-name"><%#: Eval("OtherName") %></span>
                                    <asp:PlaceHolder runat="server" Visible='<%# Convert.ToInt32(Eval("UnreadCount")) > 0 %>'>
                                        <span class="msg-unread"><%#: Eval("UnreadCount") %></span>
                                    </asp:PlaceHolder>
                                </div>
                                <div class="msg-skill"><%#: Eval("SkillName") %></div>
                                <div class="msg-preview"><%#: Eval("LastMessage") %></div>
                            </a>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </aside>

            <section class="msg-main">
                <asp:Panel ID="pnlNoSelection" runat="server" CssClass="msg-empty">
                    <i class="fa-regular fa-comments"></i>
                    <h3>Select a conversation</h3>
                    <p>Choose a student from the list to view your messages.</p>
                </asp:Panel>

                <asp:Panel ID="pnlConversation" runat="server" Visible="false">
                    <div class="msg-chat-head">
                        <h3><i class="fa-regular fa-user"></i> <asp:Label ID="lblOtherName" runat="server" /></h3>
                        <p><asp:Label ID="lblSkillName" runat="server" /></p>
                    </div>

                    <asp:Label ID="lblMessage" runat="server" CssClass="msg-notice" />

                    <div class="msg-chat-body">
                        <asp:Repeater ID="rptMessages" runat="server">
                            <ItemTemplate>
                                <div class='msg-bubble <%#: Eval("BubbleClass") %>'>
                                    <%#: Eval("MessageText") %>
                                    <span class="msg-time"><%#: Eval("TimeText") %></span>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>

                        <asp:Panel ID="pnlNoMessages" runat="server" CssClass="msg-empty" Visible="false">
                            <i class="fa-regular fa-comment-dots"></i>
                            <p>No messages yet. Start the conversation!</p>
                        </asp:Panel>
                    </div>

                    <asp:Panel ID="pnlCompose" runat="server">
                        <div class="msg-compose">
                            <asp:TextBox ID="txtMessage" runat="server" CssClass="msg-input"
                                placeholder="Write a message..." MaxLength="2000" />
                            <asp:Button ID="btnSend" runat="server" Text="Send"
    CssClass="msg-send"
    OnClick="btnSend_Click"
    UseSubmitBehavior="false"
    OnClientClick="this.disabled=true; this.value='Sending...';" />
                        </div>
                    </asp:Panel>

                    <asp:Panel ID="pnlReadOnly" runat="server" Visible="false" CssClass="msg-readonly">
                        This session has ended. You can view previous messages, but cannot send new ones.
                    </asp:Panel>
                </asp:Panel>
            </section>
        </div>
    </div>
</asp:Content>