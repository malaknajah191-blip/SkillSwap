
<%@ Page Title="My Profile" Language="vb" AutoEventWireup="false" MasterPageFile="~/Student.Master" CodeBehind="MyProfile.aspx.vb" Inherits="SkillSwap_project.MyProfile" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .profile-page {
            width: 100%;
            max-width: 1450px;
            margin: 35px auto;
            padding: 0 35px 45px;
            color: #26352d;
        }

        .profile-layout {
            display: grid;
            grid-template-columns: minmax(0, 2.2fr) minmax(250px, .8fr);
            gap: 25px;
            align-items: start;
        }

        .profile-cover {
            background: linear-gradient(120deg, #12372A, #315B45, #71866A);
            border-radius: 22px;
            padding: 38px 40px;
            color: white;
            position: relative;
            overflow: hidden;
            min-height: 235px;
            display: flex;
            align-items: center;
            gap: 25px;
            box-shadow: 0 12px 30px rgba(18,55,42,.13);
        }

        .profile-cover:before {
            content: "";
            position: absolute;
            width: 260px;
            height: 260px;
            border: 35px solid rgba(255,255,255,.07);
            border-radius: 50%;
            right: -45px;
            top: -110px;
        }

        .profile-cover:after {
            content: "";
            position: absolute;
            width: 150px;
            height: 150px;
            background: rgba(170,182,154,.12);
            border-radius: 50%;
            right: 170px;
            bottom: -100px;
        }

        .profile-avatar {
            width: 112px;
            height: 112px;
            min-width: 112px;
            border-radius: 50%;
            background: #AAB69A;
            color: #12372A;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 45px;
            font-weight: 700;
            border: 5px solid rgba(255,255,255,.75);
            position: relative;
            z-index: 1;
        }

        .profile-heading {
            position: relative;
            z-index: 1;
        }

        .profile-heading h1 {
            font-size: 34px;
            font-weight: 700;
            margin: 0 0 9px;
        }

        .profile-heading p {
            font-size: 18px;
            color: #e3eadf;
            margin: 0;
        }

        .profile-tag {
            display: inline-block;
            margin-top: 15px;
            padding: 7px 15px;
            border-radius: 30px;
            background: rgba(255,255,255,.15);
            color: white;
            font-size: 14px;
        }

        .edit-profile-btn {
            margin-left: auto;
            align-self: flex-start;
            position: relative;
            z-index: 2;
            background: #F4F1E8;
            color: #12372A;
            text-decoration: none;
            padding: 12px 20px;
            border-radius: 12px;
            font-size: 16px;
            font-weight: 600;
            transition: .2s;
            white-space: nowrap;
        }

        .edit-profile-btn:hover {
            background: #AAB69A;
            color: #12372A;
            transform: translateY(-2px);
        }

        .profile-section-title {
            font-size: 25px;
            font-weight: 700;
            color: #12372A;
            margin: 32px 0 17px;
        }

        .profile-about {
            background: #F4F7F5;
            border: 1px solid #e7eee8;
            border-radius: 18px;
            padding: 25px 28px;
        }

        .profile-about p {
            font-size: 18px;
            line-height: 1.8;
            color: #5c6b61;
            margin: 0;
        }

        .info-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 18px;
        }

        .info-card {
            background: white;
            border: 1px solid #e9eee9;
            border-radius: 17px;
            padding: 22px;
            display: flex;
            align-items: center;
            gap: 17px;
            box-shadow: 0 5px 18px rgba(18,55,42,.04);
            transition: .2s;
        }

        .info-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 9px 22px rgba(18,55,42,.08);
        }

        .info-icon {
            width: 52px;
            height: 52px;
            min-width: 52px;
            border-radius: 15px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 21px;
        }

        .icon-green { background: #E7EFE8; color: #315B45; }
        .icon-sage { background: #F0F0E5; color: #777F52; }
        .icon-brown { background: #F3ECE5; color: #8A684B; }
        .icon-blue { background: #E9F0F2; color: #54747B; }

        .info-label {
            color: #829087;
            font-size: 14px;
            margin-bottom: 5px;
        }

        .info-value {
            color: #26352d;
            font-size: 18px;
            font-weight: 600;
            overflow-wrap: anywhere;
        }

        /* Side panel */
        .profile-sidebar {
            display: flex;
            flex-direction: column;
            gap: 20px;
            padding-top: 5px;
        }

        .side-card {
            background: white;
            border: 1px solid #e9eee9;
            border-radius: 19px;
            padding: 25px;
            box-shadow: 0 6px 20px rgba(18,55,42,.05);
        }

        .side-card h3 {
            color: #12372A;
            font-size: 21px;
            font-weight: 700;
            margin-bottom: 13px;
        }

        .side-card p {
            color: #718078;
            font-size: 16px;
            line-height: 1.8;
            margin: 0;
        }

        .side-icon {
            width: 55px;
            height: 55px;
            border-radius: 16px;
            background: #E7EFE8;
            color: #315B45;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 23px;
            margin-bottom: 18px;
        }

        .side-highlight {
            background: #F0F0E5;
            border-radius: 19px;
            padding: 25px;
        }

        .side-highlight h3 {
            color: #526344;
            font-size: 21px;
            font-weight: 700;
            margin-bottom: 12px;
        }

        .side-highlight p {
            color: #74785f;
            font-size: 16px;
            line-height: 1.8;
            margin: 0;
        }

        .side-link {
            display: inline-block;
            margin-top: 17px;
            color: #315B45;
            font-weight: 700;
            text-decoration: none;
            font-size: 16px;
        }

        .side-link:hover {
            color: #12372A;
        }

        .profile-note {
    margin-top: 18px;
    margin-bottom: 0;
    background: #F7F4EC;
    border-radius: 16px;
    padding: 15px 22px;
    color: #71664f;
    font-size: 16px;
}

        .profile-message {
            display: block;
            margin-top: 15px;
            color: #a33d3d;
            font-size: 16px;
        }

        @media(max-width: 950px) {
            .profile-layout {
                grid-template-columns: 1fr;
            }

            .profile-sidebar {
                display: grid;
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media(max-width: 650px) {
           .profile-page {
    width: 100%;
    max-width: 1450px;
    margin: 10px auto 0;
    padding: 0 35px 0;
    color: #26352d;
}

            .profile-cover {
                padding: 27px 20px;
                flex-wrap: wrap;
            }

            .profile-heading h1 {
                font-size: 27px;
            }

            .edit-profile-btn {
                margin-left: 0;
            }

            .info-grid,
            .profile-sidebar {
                grid-template-columns: 1fr;
            }

            .profile-section-title {
                font-size: 22px;
            }
        }
        /* FIX (reviews): reviews and ratings */
        .rating-summary { display: flex; align-items: center; gap: 14px; margin-bottom: 14px; }
        .rating-big { font-size: 34px; font-weight: 700; color: #12372A; }
        .rating-stars { color: #E0A82E; font-size: 18px; letter-spacing: 2px; }
        .review-item { background: #fff; border: 1px solid #E2E9E3; border-radius: 12px; padding: 14px 16px; margin-bottom: 10px; }
        .review-head { display: flex; justify-content: space-between; gap: 10px; font-weight: 600; color: #1D2A25; }
        .review-meta { color: #718078; font-size: 13px; }
        .review-text { margin: 6px 0 0; color: #26352D; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="profile-page">

        <div class="profile-layout">

            <!-- Main Profile Content -->
            <div class="profile-main">

                <div class="profile-cover">

                    <div class="profile-avatar">
                        <asp:Label ID="lblInitial" runat="server" Text="S"></asp:Label>
                    </div>

                    <div class="profile-heading">
                        <h1>
                            <asp:Label ID="lblFullName" runat="server"></asp:Label>
                        </h1>

                        <p>
                            <asp:Label ID="lblMajor" runat="server"></asp:Label>
                        </p>

                        <span class="profile-tag">
                            <i class="fa-solid fa-graduation-cap"></i>
                            SkillSwap Student
                        </span>
                    </div>

                    <asp:HyperLink ID="lnkEditProfile" runat="server"
                        NavigateUrl="~/EditProfile.aspx"
                        CssClass="edit-profile-btn">
                        <i class="fa-solid fa-pen"></i>
                        Edit Profile
                    </asp:HyperLink>

                </div>

                <h2 class="profile-section-title">
                    <i class="fa-regular fa-user"></i>
                    About Me
                </h2>

                <div class="profile-about">
                    <p>
                        <asp:Label ID="lblBio" runat="server"
                            Text="No bio added yet."></asp:Label>
                    </p>
                </div>

                <h2 class="profile-section-title">
                    <i class="fa-regular fa-id-card"></i>
                    Personal Information
                </h2>

                <div class="info-grid">

                    <div class="info-card">
                        <div class="info-icon icon-green">
                            <i class="fa-solid fa-user"></i>
                        </div>
                        <div>
                            <div class="info-label">Full Name</div>
                            <div class="info-value">
                                <asp:Label ID="lblNameInfo" runat="server"></asp:Label>
                            </div>
                        </div>
                    </div>

                    <div class="info-card">
                        <div class="info-icon icon-sage">
                            <i class="fa-solid fa-envelope"></i>
                        </div>
                        <div>
                            <div class="info-label">Email Address</div>
                            <div class="info-value">
                                <asp:Label ID="lblEmail" runat="server"></asp:Label>
                            </div>
                        </div>
                    </div>

                    <div class="info-card">
                        <div class="info-icon icon-brown">
                            <i class="fa-solid fa-book-open"></i>
                        </div>
                        <div>
                            <div class="info-label">University Major</div>
                            <div class="info-value">
                                <asp:Label ID="lblMajorInfo" runat="server"></asp:Label>
                            </div>
                        </div>
                    </div>

                    <div class="info-card">
                        <div class="info-icon icon-blue">
                            <i class="fa-solid fa-user-tag"></i>
                        </div>
                        <div>
                            <div class="info-label">Account Type</div>
                            <div class="info-value">
                                <asp:Label ID="lblRole" runat="server"></asp:Label>
                            </div>
                        </div>
                    </div>

                </div>

                <%-- FIX (reviews): reviews and ratings received from other students --%>
                <h2 class="profile-section-title">
                    <i class="fa-regular fa-star"></i>
                    Reviews
                </h2>

                <div class="profile-about">
                    <div class="rating-summary">
                        <span class="rating-big"><asp:Label ID="lblAvgRating" runat="server" Text="–" /></span>
                        <div>
                            <div class="rating-stars"><asp:Label ID="lblAvgStars" runat="server" /></div>
                            <div class="review-meta"><asp:Label ID="lblReviewCount" runat="server" Text="No reviews yet." /></div>
                        </div>
                    </div>

                    <asp:Repeater ID="rptReviews" runat="server">
                        <ItemTemplate>
                            <div class="review-item">
                                <div class="review-head">
                                    <span><%#: Eval("ReviewerName") %> &middot; <span class="review-meta"><%#: Eval("SkillName") %></span></span>
                                    <span class="rating-stars"><%#: New String("★"c, Convert.ToInt32(Eval("Stars"))) %></span>
                                </div>
                                <div class="review-meta"><%#: Eval("DateText") %></div>
                                <p class="review-text"><%#: Eval("Comment") %></p>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>

                <div class="profile-note">
                    <i class="fa-solid fa-lightbulb"></i>
                    Keep your profile updated so other students can get to know you.
                </div>

                <asp:Label ID="lblMessage" runat="server"
                    CssClass="profile-message"></asp:Label>

            </div>

            <!-- Right Side Content -->
            <aside class="profile-sidebar">

                <div class="side-card">
                    <div class="side-icon">
                        <i class="fa-solid fa-seedling"></i>
                    </div>

                    <h3>Your Learning Journey</h3>

                    <p>
                        Every skill you share is an opportunity to learn something new.
                        Build connections and grow with other students.
                    </p>
                </div>

                <div class="side-highlight">
                    <h3>
                        <i class="fa-solid fa-lightbulb"></i>
                        Profile Tip
                    </h3>

                    <p>
                        Write a short introduction about yourself and your interests.
                        It helps other students discover common interests.
                    </p>

                    <asp:HyperLink ID="lnkEditSide" runat="server"
                        NavigateUrl="~/EditProfile.aspx"
                        CssClass="side-link">
                        Update your profile
                        <i class="fa-solid fa-arrow-right"></i>
                    </asp:HyperLink>
                </div>

                <div class="side-card">
                    <div class="side-icon">
                        <i class="fa-solid fa-people-arrows"></i>
                    </div>

                    <h3>Share & Learn</h3>

                    <p>
                        SkillSwap brings students together to exchange knowledge,
                        support each other and develop new skills.
                    </p>
                </div>

            </aside>

        </div>

    </div>

</asp:Content>
