<%@ Page Title="Home" Language="vb" AutoEventWireup="false" MasterPageFile="~/Student.Master" CodeBehind="Home.aspx.vb" Inherits="SkillSwap_project.Home" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .home-container {
            max-width: 1250px;
            margin: 0 auto;
            padding: 25px 15px 45px;
        }

        .welcome-section {
            background: linear-gradient(120deg, #12372A, #315B46);
            color: white;
            padding: 55px 50px;
            border-radius: 18px;
            margin-bottom: 40px;
            position: relative;
            overflow: hidden;
        }

        .welcome-section::after {
            content: "";
            position: absolute;
            width: 250px;
            height: 250px;
            border: 35px solid rgba(255,255,255,.06);
            border-radius: 50%;
            right: -65px;
            top: -85px;
        }

        .welcome-section h1 {
            font-size: 42px;
            font-weight: 700;
            margin-bottom: 16px;
        }

        .welcome-section p {
            font-size: 20px;
            line-height: 1.8;
            color: #E1E9E2;
            margin-bottom: 28px;
            max-width: 700px;
        }

        .explore-btn {
            background: #AAB69A;
            color: #12372A;
            padding: 14px 27px;
            border-radius: 9px;
            font-size: 17px;
            font-weight: 700;
            text-decoration: none;
            display: inline-block;
            transition: .2s;
        }

        .explore-btn:hover {
            background: white;
            color: #12372A;
            transform: translateY(-2px);
        }

        .section-title {
            font-size: 29px;
            font-weight: 700;
            color: #12372A;
            margin-bottom: 22px;
        }

        .section-description {
            color: #718077;
            font-size: 16px;
            margin-top: -13px;
            margin-bottom: 24px;
        }

        .search-box {
            background: white;
            border: 1px solid #E2E9E3;
            padding: 25px;
            border-radius: 14px;
            margin-bottom: 42px;
            box-shadow: 0 4px 15px rgba(18,55,42,.03);
        }

        .search-box input {
            min-height: 55px;
            font-size: 17px;
            padding: 12px 16px;
            border-radius: 8px;
        }

        .search-box input:focus {
            border-color: #78927F;
            box-shadow: 0 0 0 .2rem rgba(18,55,42,.10);
        }

        .search-btn {
            background: #12372A;
            color: white;
            border: none;
            border-radius: 8px;
            padding: 13px 25px;
            font-size: 17px;
            font-weight: 600;
            min-height: 55px;
            transition: .2s;
        }

        .search-btn:hover {
            background: #315B46;
            color: white;
        }

        .feature-card {
            background: white;
            border: 1px solid #E8EDE9;
            border-radius: 15px;
            padding: 27px;
            min-height: 205px;
            height: 100%;
            text-decoration: none;
            color: #26352D;
            display: block;
            transition: .2s ease;
        }

        .feature-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 8px 22px rgba(18,55,42,.09);
            color: #12372A;
            border-color: #C8D5CA;
        }

        .feature-icon {
            width: 56px;
            height: 56px;
            background: #EDF2EB;
            color: #12372A;
            border-radius: 13px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
            margin-bottom: 18px;
        }

        .feature-card h5 {
            font-size: 21px;
            font-weight: 700;
            margin-bottom: 10px;
        }

        .feature-card p {
            color: #65736A;
            font-size: 16px;
            margin-bottom: 0;
            line-height: 1.7;
        }

        .about-section {
            background: #E9EFE9;
            padding: 32px;
            border-radius: 15px;
            margin-top: 42px;
        }

        .about-section h3 {
            color: #12372A;
            font-size: 27px;
            font-weight: 700;
            margin-bottom: 14px;
        }

        .about-section p {
            color: #526258;
            font-size: 17px;
            line-height: 1.9;
            margin-bottom: 0;
        }

        @media(max-width: 600px) {
            .home-container {
                padding: 15px 10px 30px;
            }

            .welcome-section {
                padding: 32px 23px;
            }

            .welcome-section h1 {
                font-size: 30px;
            }

            .welcome-section p {
                font-size: 17px;
            }

            .section-title {
                font-size: 24px;
            }

            .feature-card {
                min-height: auto;
            }

            .about-section {
                padding: 24px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="home-container">

        <!-- Welcome Section -->
        <section class="welcome-section">
            <h1>Welcome to SkillSwap!</h1>

            <p>
                Share what you know, learn something new, and connect with other students.
                Every skill is an opportunity to learn and grow together.
            </p>

            <a href="Search.aspx" class="explore-btn">
                Explore Skills
                <i class="fa-solid fa-arrow-right ms-2"></i>
            </a>
        </section>

        <!-- Search Section -->
        <h2 class="section-title">Find a Skill</h2>

        <p class="section-description">
            What would you like to learn today?
        </p>

        <div class="search-box">
            <div class="row g-3 align-items-center">

                <div class="col-md-9">
                    <asp:TextBox ID="txtSearch" runat="server"
                        CssClass="form-control"
                        placeholder="Search for a skill, e.g. Python, Design, English..." />
                </div>

                <div class="col-md-3">
                    <asp:Button ID="btnSearch" runat="server"
                        Text="Search Skills"
                        CssClass="search-btn w-100"
                        OnClick="btnSearch_Click" />
                </div>

            </div>
        </div>

        <!-- Main Features -->
        <h2 class="section-title">Explore SkillSwap</h2>

        <p class="section-description">
            Everything you need to exchange skills and connect with students.
        </p>

        <div class="row g-4">

            <div class="col-md-4 col-sm-6">
                <a href="Search.aspx" class="feature-card">
                    <div class="feature-icon">
                        <i class="fa-solid fa-magnifying-glass"></i>
                    </div>
                    <h5>Find Skills</h5>
                    <p>Discover skills offered by other students.</p>
                </a>
            </div>

            <div class="col-md-4 col-sm-6">
                <a href="MySkills.aspx" class="feature-card">
                    <div class="feature-icon">
                        <i class="fa-solid fa-lightbulb"></i>
                    </div>
                    <h5>My Skills</h5>
                    <p>Add the skills you can teach and the skills you want to learn.</p>
                </a>
            </div>

            <div class="col-md-4 col-sm-6">
                <a href="Matches.aspx" class="feature-card">
                    <div class="feature-icon">
                        <i class="fa-solid fa-users"></i>
                    </div>
                    <h5>My Matches</h5>
                    <p>Find students who share your learning interests.</p>
                </a>
            </div>

            <div class="col-md-4 col-sm-6">
                <a href="MySessions.aspx" class="feature-card">
                    <div class="feature-icon">
                        <i class="fa-regular fa-calendar-check"></i>
                    </div>
                    <h5>My Sessions</h5>
                    <p>View and manage your learning session requests.</p>
                </a>
            </div>

            <div class="col-md-4 col-sm-6">
                <a href="Availability.aspx" class="feature-card">
                    <div class="feature-icon">
                        <i class="fa-regular fa-clock"></i>
                    </div>
                    <h5>My Availability</h5>
                    <p>Set your available days and times for learning sessions.</p>
                </a>
            </div>

            <div class="col-md-4 col-sm-6">
                <a href="MyProfile.aspx" class="feature-card">
                    <div class="feature-icon">
                        <i class="fa-regular fa-user"></i>
                    </div>
                    <h5>My Profile</h5>
                    <p>View your personal information and shared skills.</p>
                </a>
            </div>

        </div>

        <!-- About Section -->
        <section class="about-section">
            <h3>About SkillSwap</h3>

            <p>
                SkillSwap is a student skill-exchange platform where students can
                share their knowledge, learn new skills, and help each other grow.
                Through collaboration and sharing, students can develop their
                abilities and learn from one another.
            </p>
        </section>

    </div>

</asp:Content>
