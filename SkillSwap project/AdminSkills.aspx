<%@ Page Title="Manage Skills" Language="vb" AutoEventWireup="false" MasterPageFile="~/Admin.Master" CodeBehind="AdminSkills.aspx.vb" Inherits="SkillSwap_project.AdminSkills" %>
<%-- PHASE 3: new admin page --%>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="ss-page">
        <div class="ss-header">
            <h1><i class="fa-solid fa-layer-group"></i> Manage Skills</h1>
            <p>Add, edit and delete the skills and categories students can choose from.</p>
        </div>

        <asp:Label ID="lblMessage" runat="server" CssClass="ss-msg" />

        <asp:Panel runat="server" CssClass="ss-card" DefaultButton="btnSave">
            <h2><asp:Label ID="lblFormTitle" runat="server" Text="Add a skill" /></h2>
            <asp:HiddenField ID="hfSkillId" runat="server" Value="0" />
            <div class="ss-row">
                <div class="ss-field">
                    <label for="<%= txtName.ClientID %>">Skill name</label>
                    <asp:TextBox ID="txtName" runat="server" CssClass="ss-input" MaxLength="100" placeholder="e.g. Public Speaking" />
                </div>
                <div class="ss-field">
                    <label for="<%= txtCategory.ClientID %>">Category</label>
                    <asp:TextBox ID="txtCategory" runat="server" CssClass="ss-input" MaxLength="50" placeholder="e.g. Communication" list="categoryList" />
                    <datalist id="categoryList">
                        <asp:Repeater ID="rptCategories" runat="server">
                            <ItemTemplate><option value='<%#: Eval("Category") %>'></option></ItemTemplate>
                        </asp:Repeater>
                    </datalist>
                </div>
                <asp:Button ID="btnSave" runat="server" Text="Add skill" CssClass="ss-btn" />
                <asp:Button ID="btnCancel" runat="server" Text="Cancel" CssClass="ss-btn-light" Visible="false" CausesValidation="false" />
            </div>
        </asp:Panel>

        <div class="ss-card">
            <table class="ss-table">
                <tr><th>Skill</th><th>Category</th><th>Teachers</th><th>Learners</th><th>Sessions</th><th></th></tr>
                <asp:Repeater ID="rptSkills" runat="server">
                    <ItemTemplate>
                        <tr>
                            <td><strong><%#: Eval("Name") %></strong></td>
                            <td><span class="ss-tag"><%#: Eval("Category") %></span></td>
                            <td><%#: Eval("Teachers") %></td>
                            <td><%#: Eval("Learners") %></td>
                            <td><%#: Eval("SessionCount") %></td>
                            <td>
                                <asp:LinkButton runat="server" CssClass="ss-btn-light" CommandName="EditSkill" CommandArgument='<%# Eval("SkillId") %>'><i class="fa-solid fa-pen"></i> Edit</asp:LinkButton>
                                <asp:LinkButton runat="server" CssClass="ss-btn-danger" CommandName="DeleteSkill" CommandArgument='<%# Eval("SkillId") %>'
                                    OnClientClick="return confirm('Delete this skill?');"><i class="fa-solid fa-trash"></i> Delete</asp:LinkButton>
                            </td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </table>
        </div>
    </div>

</asp:Content>
