
<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="Login.aspx.vb" Inherits="SkillSwap_project.Login" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <title>Login - SkillSwap</title>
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
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 25px;
        }

        .login-card {
            background: white;
            border-radius: 20px;
            overflow: hidden;
            max-width: 1050px;
            width: 100%;
            box-shadow: 0 12px 40px rgba(18,55,42,.10);
        }

        /* Welcome Section */

        .welcome-side {
            background: var(--green);
            color: white;
            padding: 55px 35px;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            text-align: center;
        }

        .brand-logo {
            width: 100%;
            max-width: 390px;
            height: 155px;
            object-fit: contain;
            margin-bottom: 30px;
        }

        .welcome-side h3 {
            font-size: 29px;
            font-weight: 700;
            line-height: 1.5;
            margin-bottom: 12px;
        }

        .welcome-side p {
            color: #D5E2DA;
            font-size: 18px;
            line-height: 1.8;
            max-width: 340px;
            margin-bottom: 0;
        }

        /* Login Form */

        .form-side {
            padding: 65px 55px;
        }

        .form-side h2 {
            color: var(--green);
            font-size: 39px;
            font-weight: 700;
            margin-bottom: 12px;
        }

        .form-description {
            color: #718078;
            font-size: 19px;
            margin-bottom: 35px;
        }

        .form-label {
            font-weight: 600;
            color: var(--text);
            font-size: 19px;
            margin-bottom: 10px;
        }

        .form-control {
            padding: 16px;
            min-height: 56px;
            border-radius: 10px;
            border: 1px solid #DCE5DF;
            font-size: 18px;
        }

        .form-control::placeholder {
            color: #9AA59E;
            font-size: 16px;
        }

        .form-control:focus {
            border-color: #527D67;
            box-shadow: 0 0 0 .2rem rgba(82,125,103,.12);
        }

        .forgot-link {
            color: var(--green);
            font-size: 17px;
            text-decoration: none;
            font-weight: 600;
        }

        .forgot-link:hover {
            color: #527D67;
            text-decoration: underline;
        }

        .btn-login {
            background: var(--green);
            color: white;
            padding: 15px;
            min-height: 55px;
            border-radius: 10px;
            font-size: 20px;
            font-weight: 600;
            border: none;
            transition: .2s;
        }

        .btn-login:hover {
            background: #1B4D3B;
            color: white;
        }

        .register-link {
            font-size: 18px;
            color: #718078;
        }

        .register-link a {
            color: var(--green);
            font-weight: 700;
            text-decoration: none;
        }

        .register-link a:hover {
            text-decoration: underline;
        }

        /* Responsive */

        @media (max-width: 767px) {
            body {
                padding: 15px;
            }

            .welcome-side {
                padding: 35px 22px;
            }

            .brand-logo {
                height: 110px;
                max-width: 300px;
                margin-bottom: 20px;
            }

            .welcome-side h3 {
                font-size: 25px;
            }

            .welcome-side p {
                font-size: 16px;
            }

            .form-side {
                padding: 40px 25px;
            }

            .form-side h2 {
                font-size: 33px;
            }

            .form-description {
                font-size: 17px;
            }

            .form-label {
                font-size: 17px;
            }

            .form-control {
                font-size: 16px;
                min-height: 52px;
            }
        }
    </style>
</head>

<body>
    <form id="form1" runat="server">

        <div class="login-card">
            <div class="row g-0">

                <!-- Welcome Section -->
                <div class="col-md-5 welcome-side">

                    <img src="Images/SkillSwapLogo.png"
                         alt="SkillSwap Logo"
                         class="brand-logo" />

                    <h3>Share Knowledge.<br />Build Connections.</h3>

                    <p>
                        Every skill has value. Every student has something to teach.
                    </p>

                </div>

                <!-- Login Form -->
                <div class="col-md-7 form-side">

                    <h2>Login</h2>

                    <p class="form-description">
                        Enter your account details to continue.
                    </p>

                    <asp:Label ID="lblMessage" runat="server"
                        CssClass="d-block text-center mb-3" />

                    <div class="mb-4">

                        <label class="form-label">Email Address</label>

                        <asp:TextBox ID="txtEmail" runat="server"
                            CssClass="form-control"
                            TextMode="Email"
                            placeholder="Enter your email">
                        </asp:TextBox>

                    </div>

                    <div class="mb-2">

                        <label class="form-label">Password</label>

                        <asp:TextBox ID="txtPassword" runat="server"
                            CssClass="form-control"
                            TextMode="Password"
                            placeholder="Enter your password">
                        </asp:TextBox>

                    </div>

                    <div class="text-end mb-4">
                        <a href="ForgotPassword.aspx" class="forgot-link">
                            Forgot Password?
                        </a>
                    </div>

                    <asp:Button ID="btnLogin" runat="server"
                        Text="Login"
                        CssClass="btn btn-login w-100" />

                    <p class="text-center mt-4 mb-0 register-link">
                        Don't have an account?
                        <a href="Register.aspx">Create Account</a>
                    </p>

                </div>
            </div>
        </div>

    </form>
</body>
</html>
