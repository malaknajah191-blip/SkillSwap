<%@ Page Title="" Language="vb" AutoEventWireup="false" MasterPageFile="~/Student.Master" CodeBehind="EditProfile.aspx.vb" Inherits="SkillSwap_project.EditProfile" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">

    <style>

        .edit-container {
            max-width: 1200px;
            margin: 20px auto 35px;
            padding: 0 25px;
        }

        /* Page Header */

        .edit-header {
            margin-bottom: 30px;
            padding: 10px 5px;
        }

        .edit-header h2 {
            color: #12372A;
            font-size: 34px;
            font-weight: 750;
            margin-bottom: 10px;
        }

        .edit-header p {
            color: #718078;
            font-size: 19px;
            margin: 0;
        }

        /* Main Card */

        .edit-card {
            background: white;
            border-radius: 22px;
            padding: 45px;
            border: 1px solid #E2E9E3;
            box-shadow: 0 8px 28px rgba(18,55,42,.07);
        }

        /* Section Heading */

        .section-heading {
            display: flex;
            align-items: center;
            gap: 14px;
            margin-bottom: 28px;
            color: #12372A;
            font-size: 23px;
            font-weight: 750;
        }

        .section-heading i {
            background: #EAF0E9;
            color: #12372A;
            width: 48px;
            height: 48px;
            border-radius: 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 19px;
        }

        /* Form Fields */

        .form-label {
            color: #26352D;
            font-weight: 650;
            font-size: 17px;
            margin-bottom: 11px;
        }

        .form-control {
            border: 1px solid #DCE4DE;
            border-radius: 11px;
            padding: 15px 17px;
            font-size: 17px;
            color: #26352D;
            background: #FFFFFF;
        }

        .form-control:focus {
            border-color: #78917E;
            box-shadow: 0 0 0 4px rgba(170,182,154,.2);
        }

        textarea.form-control {
            min-height: 145px;
            resize: vertical;
        }

        .form-hint {
            color: #87928B;
            font-size: 15px;
            margin-top: 8px;
        }

        /* Password Section */

        .password-section {
            background: #F3F7F3;
            border: 1px solid #E2EAE2;
            border-radius: 17px;
            padding: 30px;
            margin-top: 35px;
        }

        .password-section .section-heading i {
            background: #DFE9DF;
        }

        .password-section .form-control {
            background: white;
        }

        /* Message */

        .message {
            display: block;
            margin-bottom: 22px;
            font-size: 16px;
            font-weight: 600;
        }

        /* Buttons */

        .form-actions {
            display: flex;
            justify-content: flex-end;
            align-items: center;
            gap: 15px;
            flex-wrap: wrap;
            margin-top: 30px;
        }

        .btn-save {
            background: #12372A;
            color: white;
            border: none;
            border-radius: 11px;
            padding: 14px 30px;
            font-size: 17px;
            font-weight: 650;
            transition: .2s;
        }

        .btn-save:hover {
            background: #1D4B39;
            color: white;
            transform: translateY(-2px);
        }

        .btn-cancel {
            background: #F0F3F0;
            color: #443627;
            border-radius: 11px;
            padding: 14px 28px;
            font-size: 17px;
            font-weight: 600;
            text-decoration: none;
            display: inline-block;
            transition: .2s;
        }

        .btn-cancel:hover {
            background: #E5EAE5;
            color: #443627;
        }

        /* Responsive */

        @media(max-width: 768px) {

            .edit-container {
                padding: 0 12px;
            }

            .edit-card {
                padding: 28px 22px;
            }

            .edit-header h2 {
                font-size: 29px;
            }

            .edit-header p {
                font-size: 16px;
            }

            .password-section {
                padding: 22px 17px;
            }

            .section-heading {
                font-size: 20px;
            }

        }

        @media(max-width: 480px) {

            .edit-card {
                padding: 22px 16px;
            }

            .form-actions {
                flex-direction: column-reverse;
                align-items: stretch;
            }

            .btn-save,
            .btn-cancel {
                width: 100%;
                text-align: center;
            }

        }

    </style>

</asp:Content>


<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="edit-container">

        <!-- Header -->

        <div class="edit-header">
            <h2>Edit Your Profile</h2>
            <p>Update your personal information and account details.</p>
        </div>


        <!-- Main Form Card -->

        <div class="edit-card">

            <asp:Label ID="lblMessage" runat="server" CssClass="message" />


            <!-- Personal Information -->

            <div class="section-heading">
                <i class="fa-regular fa-user"></i>
                Personal Information
            </div>


            <div class="mb-4">

                <label class="form-label">Full Name</label>

                <asp:TextBox ID="txtFullName" runat="server"
                    CssClass="form-control"
                    MaxLength="100"
                    placeholder="Enter your full name" />

            </div>


            <div class="mb-4">

                <label class="form-label">Email Address</label>

                <asp:TextBox ID="txtEmail" runat="server"
                    CssClass="form-control"
                    TextMode="Email"
                    MaxLength="100"
                    placeholder="Enter your email address" />

            </div>


            <div class="mb-4">

                <label class="form-label">University Major</label>

                <asp:TextBox ID="txtMajor" runat="server"
                    CssClass="form-control"
                    MaxLength="100"
                    placeholder="Enter your major" />

            </div>


            <div class="mb-4">

                <label class="form-label">About Me</label>

                <asp:TextBox ID="txtBio" runat="server"
                    CssClass="form-control"
                    TextMode="MultiLine"
                    MaxLength="255"
                    placeholder="Write a short introduction about yourself..." />

                <div class="form-hint">
                    Tell other students about your interests and skills.
                </div>

            </div>


            <!-- Change Password -->

            <div class="password-section">

                <div class="section-heading">
                    <i class="fa-solid fa-lock"></i>
                    Change Password
                </div>

                <p class="form-hint mb-4">
                    Leave these fields empty if you don't want to change your password.
                </p>


                <div class="mb-4">

                    <label class="form-label">Current Password</label>

                    <asp:TextBox ID="txtCurrentPassword" runat="server"
                        CssClass="form-control"
                        TextMode="Password"
                        placeholder="Enter your current password" />

                </div>


                <div class="mb-4">

                    <label class="form-label">New Password</label>

                    <asp:TextBox ID="txtNewPassword" runat="server"
                        CssClass="form-control"
                        TextMode="Password"
                        placeholder="Enter your new password" />

                    <div class="form-hint">
                        At least 8 characters, including uppercase, lowercase, number, and symbol.
                    </div>

                </div>


                <div class="mb-2">

                    <label class="form-label">Confirm New Password</label>

                    <asp:TextBox ID="txtConfirmPassword" runat="server"
                        CssClass="form-control"
                        TextMode="Password"
                        placeholder="Confirm your new password" />

                </div>

            </div>


            <!-- Form Actions -->

            <div class="form-actions">

                <a href="MyProfile.aspx" class="btn-cancel">
                    Cancel
                </a>

                <asp:Button ID="btnSave" runat="server"
                    Text="Save Changes"
                    CssClass="btn-save"
                    OnClick="btnSave_Click" />

            </div>

        </div>

    </div>

</asp:Content>