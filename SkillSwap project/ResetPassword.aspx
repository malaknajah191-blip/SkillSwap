
<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="ResetPassword.aspx.vb" Inherits="SkillSwap_project.ResetPassword" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <title>Reset Password - SkillSwap</title>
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

        .reset-card {
            background: white;
            max-width: 1050px;
            width: 100%;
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
            align-items: center;
            justify-content: center;
            text-align: center;
        }

        .brand-logo {
            width: 100%;
            max-width: 370px;
            height: 150px;
            object-fit: contain;
            margin-bottom: 30px;
        }

        .welcome-section h3 {
            font-size: 29px;
            font-weight: 700;
            line-height: 1.5;
            margin-bottom: 12px;
        }

        .welcome-section p {
            color: #D5E2DA;
            font-size: 18px;
            line-height: 1.8;
            max-width: 340px;
        }

        .form-section {
            padding: 55px 50px;
        }

        .form-section h2 {
            color: var(--green);
            font-size: 36px;
            font-weight: 700;
            margin-bottom: 12px;
        }

        .form-description {
            color: #718078;
            font-size: 18px;
            line-height: 1.6;
            margin-bottom: 30px;
        }

        .form-label {
            color: var(--text);
            font-size: 18px;
            font-weight: 600;
            margin-bottom: 9px;
        }

        .form-control {
            min-height: 55px;
            padding: 14px 16px;
            border: 1px solid #DCE5DF;
            border-radius: 10px;
            font-size: 17px;
        }

        .form-control:focus {
            border-color: #527D67;
            box-shadow: 0 0 0 .2rem rgba(82,125,103,.12);
        }

        .password-hint {
            font-size: 15px;
            line-height: 1.6;
            color: #718078;
        }

        .btn-reset {
            background: var(--green);
            color: white;
            min-height: 55px;
            padding: 13px;
            border-radius: 10px;
            font-size: 19px;
            font-weight: 600;
            border: none;
            transition: .2s;
        }

        .btn-reset:hover {
            background: #1B4D3B;
            color: white;
        }

        .back-link {
            color: var(--green);
            font-size: 17px;
            font-weight: 600;
            text-decoration: none;
        }

        .back-link:hover {
            color: #527D67;
            text-decoration: underline;
        }

        @media (max-width: 767px) {
            body {
                padding: 15px;
            }

            .welcome-section {
                padding: 30px 20px;
            }

            .brand-logo {
                height: 110px;
                max-width: 300px;
                margin-bottom: 18px;
            }

            .welcome-section h3 {
                font-size: 25px;
            }

            .welcome-section p {
                font-size: 16px;
                margin-bottom: 0;
            }

            .form-section {
                padding: 35px 25px;
            }

            .form-section h2 {
                font-size: 30px;
            }

            .form-description {
                font-size: 16px;
            }

            .form-label {
                font-size: 16px;
            }

            .form-control {
                font-size: 16px;
            }
        }
    </style>
</head>

<body>
    <form id="form1" runat="server">

        <div class="reset-card">
            <div class="row g-0">

                <!-- Welcome Section -->
                <div class="col-md-5 welcome-section">

                    <img src="Images/SkillSwapLogo.png"
                         alt="SkillSwap Logo"
                         class="brand-logo" />

                    <h3>Almost There!</h3>

                    <p>
                        Create a new password and get back to sharing skills and learning together.
                    </p>

                </div>

                <!-- Reset Password Form -->
                <div class="col-md-7 form-section">

                    <h2>Reset Password</h2>

                    <p class="form-description">
                        Enter your new password below.
                    </p>

                    <asp:Label ID="lblMessage" runat="server"
                        CssClass="d-block text-center mb-3" />

                    <div class="mb-4">

                        <label class="form-label">New Password</label>

                        <asp:TextBox ID="txtNewPassword" runat="server"
                            CssClass="form-control"
                            TextMode="Password"
                            placeholder="Enter new password">
                        </asp:TextBox>

                        <small class="password-hint d-block mt-2">
                            At least 8 characters, including uppercase, lowercase, number, and symbol.
                        </small>

                    </div>

                    <div class="mb-4">

                        <label class="form-label">Confirm New Password</label>

                        <asp:TextBox ID="txtConfirmPassword" runat="server"
                            CssClass="form-control"
                            TextMode="Password"
                            placeholder="Confirm new password">
                        </asp:TextBox>

                    </div>

                    <asp:Button ID="btnReset" runat="server"
                        Text="Reset Password"
                        CssClass="btn btn-reset w-100" />

                    <p class="text-center mt-4 mb-0">
                        <a href="Login.aspx" class="back-link">
                            Back to Login
                        </a>
                    </p>

                </div>
            </div>
        </div>

    </form>
</body>
</html>
