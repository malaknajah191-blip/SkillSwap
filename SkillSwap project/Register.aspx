
<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="Register.aspx.vb" Inherits="SkillSwap_project.Register" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <title>Register - SkillSwap</title>
    <meta name="viewport" content="width=device-width, initial-scale=1" />

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet" />

    <style>
        :root {
            --green: #12372A;
            --sage: #AAB69A;
            --light: #F4F7F5;
            --text: #26352D;
        }

        * {
            box-sizing: border-box;
        }

        body {
            background: var(--light);
            font-family: 'Segoe UI', sans-serif;
        }

        .register-container {
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 30px 15px;
        }

        .register-card {
            width: 100%;
            max-width: 1000px;
            background: white;
            border-radius: 20px;
            overflow: hidden;
            box-shadow: 0 12px 40px rgba(18,55,42,.10);
        }

        .welcome-section {
            background: var(--green);
            color: white;
            padding: 50px 35px;
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            text-align: center;
        }

        .brand-logo {
            width: 100%;
            max-width: 350px;
            height: 125px;
            object-fit: contain;
            margin-bottom: 35px;
        }

        .welcome-section h1 {
            font-size: 29px;
            font-weight: 700;
            line-height: 1.5;
        }

        .welcome-section p {
            color: #D5E2DA;
            font-size: 17px;
            line-height: 1.8;
        }

        .form-section {
            padding: 40px 50px;
        }

        .form-section h2 {
            color: var(--green);
            font-size: 30px;
            font-weight: 700;
        }

        .form-description {
            color: #718078;
            font-size: 16px;
        }

        .form-label {
            font-weight: 600;
            color: var(--text);
            margin-bottom: 7px;
        }

        .form-control {
            padding: 12px 14px;
            border-radius: 9px;
            border: 1px solid #DCE5DF;
            font-size: 15px;
        }

        .form-control:focus {
            border-color: #527D67;
            box-shadow: 0 0 0 .2rem rgba(82,125,103,.12);
        }

        .password-hint {
            color: #718078;
            font-size: 12px;
            display: block;
            margin-top: 6px;
        }

        .btn-register {
            background: var(--green);
            color: white;
            padding: 13px;
            border-radius: 9px;
            font-size: 17px;
            font-weight: 600;
            border: none;
            transition: .2s;
        }

        .btn-register:hover {
            background: #1B4D3B;
            color: white;
        }

        .login-link a {
            color: var(--green);
            font-weight: 700;
            text-decoration: none;
        }

        .login-link a:hover {
            text-decoration: underline;
        }

        @media(max-width: 767px) {
            .welcome-section {
                padding: 35px 20px;
            }

            .brand-logo {
                height: 95px;
                max-width: 290px;
                margin-bottom: 20px;
            }

            .welcome-section h1 {
                font-size: 24px;
            }

            .form-section {
                padding: 35px 25px;
            }
        }
    </style>
</head>

<body>
    <form id="form1" runat="server">

        <div class="register-container">
            <div class="register-card">

                <div class="row g-0">

                    <!-- Welcome Section -->
                    <div class="col-md-5 welcome-section">

                        <img src="Images/SkillSwapLogo.png"
                             alt="SkillSwap Logo"
                             class="brand-logo" />

                        <h1>
                            Share Your Skills.<br />
                            Learn Something New.
                        </h1>

                        <p class="mt-3">
                            Join our student community and exchange
                            skills, knowledge, and experiences.
                        </p>

                    </div>

                    <!-- Register Form -->
                    <div class="col-md-7 form-section">

                        <h2>Create Account</h2>

                        <p class="form-description mb-4">
                            Create your account to get started.
                        </p>

                        <div class="mb-3">
                            <label class="form-label">Full Name</label>

                            <asp:TextBox ID="txtFullName" runat="server"
                                CssClass="form-control"
                                placeholder="Enter your full name" />
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Email Address</label>

                            <asp:TextBox ID="txtEmail" runat="server"
                                TextMode="Email"
                                CssClass="form-control"
                                placeholder="Enter your email" />
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Major</label>

                            <asp:TextBox ID="txtMajor" runat="server"
                                CssClass="form-control"
                                placeholder="Enter your university major" />
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Password</label>

                            <asp:TextBox ID="txtPassword" runat="server"
                                TextMode="Password"
                                CssClass="form-control"
                                placeholder="Create a password" />

                            <small class="password-hint">
                                At least 8 characters, including uppercase,
                                lowercase, number, and symbol.
                            </small>
                        </div>

                        <div class="mb-4">
                            <label class="form-label">Confirm Password</label>

                            <asp:TextBox ID="txtConfirmPassword" runat="server"
                                TextMode="Password"
                                CssClass="form-control"
                                placeholder="Confirm your password" />
                        </div>

                        <asp:Label ID="lblMessage" runat="server"
                            CssClass="d-block text-center mb-3" />

                        <asp:Button ID="btnRegister" runat="server"
                            Text="Create Account"
                            CssClass="btn btn-register w-100" />

                        <div class="text-center mt-4 login-link">
                            <span class="text-secondary">
                                Already have an account?
                            </span>
                            <a href="Login.aspx">Login</a>
                        </div>

                    </div>
                </div>
            </div>
        </div>

    </form>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
