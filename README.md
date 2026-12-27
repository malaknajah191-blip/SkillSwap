# SkillSwap

SkillSwap is a website where university students exchange skills. Each student lists the skills they can teach and the skills they want to learn; the site finds matching students ("perfect swaps"), lets them book sessions inside each other's free times, chat about a session, get notifications and review each other afterwards. An administrator manages users, skills and reports.

Course project for **Information Technology Project Management (1904472)**, Phase 3 (final version).

| Team member | Role |
| --- | --- |
| Ban Waleed Saadeh | Team Leader |
| Aya Yousef Al Eses | Developer |
| Malak Najah | Designer |
| Tala Shareef Al-Rawashdeh | Tester |

## 1. Software needed

| Software | Version |
| --- | --- |
| Visual Studio 2022 | with the **ASP.NET and web development** workload |
| .NET Framework | 4.7.2 |
| SQL Server Express LocalDB | installed with Visual Studio (`(LocalDB)\MSSQLLocalDB`) |
| A web browser | Chrome, Edge or Firefox |

## 2. Set up the database

1. In Visual Studio open **View → SQL Server Object Explorer → (localdb)\MSSQLLocalDB**.
2. Open **`SkillSwap_SampleData.sql`** (in the repository root) and click **Execute**.
   It creates the **SkillSwapDB** database with 9 tables (Users, Skills, UserSkills, Availability, Sessions, Messages, Reviews, Notifications, Reports) and loads sample data.

When the website starts it also checks the database and adds any missing table or column (`App_Start/DatabaseSetup.vb`), so an older SkillSwapDB is upgraded automatically. `FixDatabase.sql` does the same by hand.

The connection string is in `SkillSwap project/Web.config`:

```
Data Source=(LocalDB)\MSSQLLocalDB;Initial Catalog=SkillSwapDB;Integrated Security=True
```

## 3. Run the website

1. Open **`SkillSwap project.sln`** in Visual Studio.
2. **Build → Rebuild Solution**, then press **F5**.
3. The browser opens on the **Login** page.

| Account | Email | Password |
| --- | --- | --- |
| Admin | admin@university.edu | Admin@123 |
| Student | sara.haddad@university.edu | Test@123 |
| Student | omar.khalil@university.edu | Test@123 |

Every student in the sample data uses the password **Test@123**.

## 4. Features

| Area | Pages |
| --- | --- |
| Account | Register, Login, Forgot Password, Reset Password |
| Profile | My Profile (with reviews), Edit Profile, My Skills |
| Finding skills | Explore Skills (search), Matches (perfect swaps first) |
| Sessions | Availability, Request Session (checked against the teacher's free times, no double booking), My Sessions |
| Communication | Messages (chat per session), Notifications with unread count |
| Reviews | Leave a Review after a completed session (1–5 stars, once per session) |
| Admin | Dashboard, Manage Users, Manage Skills, Reports |

## 5. Security

- Passwords are stored as salted **PBKDF2** hashes.
- All queries use ADO.NET **parameters** (protection against SQL injection).
- Student pages require login; admin pages require the **Admin** role.
- Blocked accounts cannot log in.

## 6. Testing

The final test round ran 34 test cases: **34 passed (100%)**, no open defects. Average page load 0.24 s; usability rated 4.4 / 5. See `README_FIXES.txt` for the defects fixed since Phase 2.

## 7. Technologies

ASP.NET Web Forms · VB.NET · SQL Server LocalDB · ADO.NET · Bootstrap · Font Awesome · Visual Studio 2022 · IIS Express · GitHub · ClickUp · Figma
