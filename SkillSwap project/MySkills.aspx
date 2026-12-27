
<%@ Page Title="My Skills" Language="vb" AutoEventWireup="false" MasterPageFile="~/Student.Master" CodeBehind="MySkills.aspx.vb" Inherits="SkillSwap_project.MySkills" %>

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

        .ss-add-card {
            background: linear-gradient(145deg, #FFFFFF, #F7FAF7);
            border: 1px solid #DCE7DE;
            border-radius: 16px;
            padding: 26px;
            margin-bottom: 22px;
            box-shadow: 0 5px 18px rgba(18,55,42,.04);
        }

        .ss-add-title {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 22px;
        }

        .ss-add-icon {
            width: 44px;
            height: 44px;
            border-radius: 12px;
            background: #E7F0E8;
            color: #12372A;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 19px;
            flex-shrink: 0;
        }

        .ss-add-title h2 {
            font-size: 20px;
            font-weight: 700;
            color: #12372A;
            margin: 0;
        }

        .ss-add-title p {
            margin: 4px 0 0;
            color: #7A867D;
            font-size: 13px;
        }

        .ss-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 18px;
        }

        .ss-card {
            background: #fff;
            border: 1px solid #E2E9E3;
            border-radius: 14px;
            padding: 22px 24px;
            margin-bottom: 18px;
        }

        .ss-card h2 {
            font-size: 19px;
            font-weight: 700;
            color: #12372A;
            margin: 0 0 14px;
        }

        .ss-row {
            display: flex;
            flex-wrap: wrap;
            gap: 14px;
            align-items: flex-end;
        }

        .ss-field {
            display: flex;
            flex-direction: column;
            gap: 7px;
            flex: 1 1 190px;
            min-width: 0;
        }

        .ss-field label {
            font-weight: 600;
            font-size: 14px;
            color: #35463B;
        }

        .ss-input {
            min-height: 44px;
            border: 1px solid #D9DEDB;
            border-radius: 8px;
            padding: 8px 12px;
            font-size: 14px;
            width: 100%;
            background: #fff;
            color: #26352d;
            transition: .2s ease;
        }

        .ss-input:focus {
            border-color: #6B8D72;
            outline: none;
            box-shadow: 0 0 0 3px rgba(107,141,114,.12);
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
            transition: .2s ease;
        }

        .ss-btn:hover {
            background: #24594A;
        }

        .ss-add-btn {
            min-width: 145px;
        }

        .ss-btn-danger {
            background: #FBEAEA;
            color: #A23B32 !important;
            border: none;
            border-radius: 8px;
            padding: 8px 14px;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            cursor: pointer;
            font-size: 13px;
        }

        .ss-btn-danger:hover {
            background: #F5DADA;
        }

        .ss-tag {
            display: inline-block;
            background: #E6EDE6;
            color: #2E5C45;
            border-radius: 12px;
            padding: 4px 10px;
            font-size: 12px;
            font-weight: 600;
        }

        .ss-tag-gold {
            background: #F1F0E4;
            color: #6B5E3C;
        }

        .ss-skill-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
            padding: 13px 0;
            border-bottom: 1px solid #EEF1EF;
        }

        .ss-skill-row:last-child {
            border-bottom: none;
        }

        .ss-skill-name {
            font-size: 15px;
            font-weight: 700;
            color: #26352d;
        }

        .ss-skill-info {
            display: flex;
            align-items: center;
            gap: 8px;
            flex-wrap: wrap;
        }

        .ss-empty {
            text-align: center;
            color: #7A867D;
            padding: 25px 10px;
            font-size: 14px;
        }

        .ss-empty i {
            display: block;
            font-size: 25px;
            color: #AAB69A;
            margin-bottom: 10px;
        }

        .ss-msg {
            display: block;
            margin-bottom: 16px;
            font-weight: 600;
            font-size: 14px;
        }

        @media (max-width: 800px) {
            .ss-grid {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 700px) {
            .ss-page {
                padding: 0 16px 30px;
            }

            .ss-header {
                padding: 25px 20px;
            }

            .ss-add-card {
                padding: 18px;
            }

            .ss-add-btn {
                width: 100%;
            }
        }
    </style>

</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="ss-page">

        <div class="ss-header">
            <h1><i class="fa-solid fa-lightbulb"></i> My Skills</h1>
            <p>Add the skills you can teach and the skills you want to learn. They help students find their perfect match.</p>
        </div>

        <asp:Label ID="lblMessage" runat="server" CssClass="ss-msg" />

        <!-- Add New Skill -->
        <div class="ss-add-card">

            <div class="ss-add-title">
                <div class="ss-add-icon">
                    <i class="fa-solid fa-plus"></i>
                </div>

                <div>
                    <h2>Add a New Skill</h2>
                    <p>Enter any skill you are interested in teaching or learning.</p>
                </div>
            </div>

            <div class="ss-row">

                <div class="ss-field">
                    <label for="<%= txtSkillName.ClientID %>">Skill Name</label>
                    <asp:TextBox ID="txtSkillName" runat="server"
                        CssClass="ss-input"
                        MaxLength="100"
                        placeholder="e.g. UI/UX Design" />
                </div>

                <div class="ss-field">
                    <label for="<%= ddlCategory.ClientID %>">Category</label>
                    <asp:DropDownList ID="ddlCategory" runat="server"
                        CssClass="ss-input">
                        <asp:ListItem Value="Programming">Programming</asp:ListItem>
                        <asp:ListItem Value="Design">Design</asp:ListItem>
                        <asp:ListItem Value="Languages">Languages</asp:ListItem>
                        <asp:ListItem Value="Photography">Photography</asp:ListItem>
                        <asp:ListItem Value="Other">Other</asp:ListItem>
                    </asp:DropDownList>
                </div>

                <div class="ss-field">
                    <label for="<%= ddlType.ClientID %>">I want to</label>
                    <asp:DropDownList ID="ddlType" runat="server"
                        CssClass="ss-input">
                        <asp:ListItem Value="Teach">Teach this skill</asp:ListItem>
                        <asp:ListItem Value="Learn">Learn this skill</asp:ListItem>
                    </asp:DropDownList>
                </div>

                <div class="ss-field">
                    <label for="<%= ddlLevel.ClientID %>">My Level</label>
                    <asp:DropDownList ID="ddlLevel" runat="server"
                        CssClass="ss-input">
                        <asp:ListItem Value="Beginner">Beginner</asp:ListItem>
                        <asp:ListItem Value="Intermediate">Intermediate</asp:ListItem>
                        <asp:ListItem Value="Advanced">Advanced</asp:ListItem>
                    </asp:DropDownList>
                </div>

                <asp:Button ID="btnAdd" runat="server"
                    Text="Add Skill"
                    CssClass="ss-btn ss-add-btn" />

            </div>
        </div>

        <!-- My Skills -->
        <div class="ss-grid">

            <!-- Skills I Teach -->
            <div class="ss-card">

                <h2>
                    <i class="fa-solid fa-chalkboard-user"></i>
                    Skills I Teach
                </h2>

                <asp:Repeater ID="rptTeach" runat="server">
                    <ItemTemplate>

                        <div class="ss-skill-row">

                            <div class="ss-skill-info">
                                <span class="ss-skill-name">
                                    <%#: Eval("Name") %>
                                </span>

                                <span class="ss-tag">
                                    <%#: Eval("Level") %>
                                </span>
                            </div>

                            <asp:LinkButton runat="server"
                                CssClass="ss-btn-danger"
                                CommandName="Remove"
                                CommandArgument='<%# Eval("SkillId") & "|Teach" %>'
                                OnClientClick="return confirm('Are you sure you want to remove this skill?');">

                                <i class="fa-regular fa-trash-can"></i>
                                Remove

                            </asp:LinkButton>

                        </div>

                    </ItemTemplate>
                </asp:Repeater>

                <asp:Label ID="lblNoTeach" runat="server"
                    CssClass="ss-empty"
                    Text="You have not added any teaching skills yet." />

            </div>

            <!-- Skills I Learn -->
            <div class="ss-card">

                <h2>
                    <i class="fa-solid fa-book-open-reader"></i>
                    Skills I Want to Learn
                </h2>

                <asp:Repeater ID="rptLearn" runat="server">
                    <ItemTemplate>

                        <div class="ss-skill-row">

                            <div class="ss-skill-info">
                                <span class="ss-skill-name">
                                    <%#: Eval("Name") %>
                                </span>

                                <span class="ss-tag ss-tag-gold">
                                    <%#: Eval("Level") %>
                                </span>
                            </div>

                            <asp:LinkButton runat="server"
                                CssClass="ss-btn-danger"
                                CommandName="Remove"
                                CommandArgument='<%# Eval("SkillId") & "|Learn" %>'
                                OnClientClick="return confirm('Are you sure you want to remove this skill?');">

                                <i class="fa-regular fa-trash-can"></i>
                                Remove

                            </asp:LinkButton>

                        </div>

                    </ItemTemplate>
                </asp:Repeater>

                <asp:Label ID="lblNoLearn" runat="server"
                    CssClass="ss-empty"
                    Text="You have not added any learning skills yet." />

            </div>

        </div>

    </div>

</asp:Content>
