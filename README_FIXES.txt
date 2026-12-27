SkillSwap - bug fixes on Aya's latest version
=============================================
Only the bugs from testing were fixed. Aya's design and pages are unchanged.
Every change in the code starts with a comment  ' FIX  (search with Ctrl+Shift+F).
Not compiled outside Visual Studio: please Build (Ctrl+Shift+B) and test.

HOW TO USE
1. Copy these files over the project (or replace the whole folder after a backup / GitHub commit).
2. Database: NEW - the website now updates the database by itself when it starts
   (App_Start/DatabaseSetup.vb, called from Global.asax.vb): password column, Messages table,
   Notifications.SessionId, table name. Just Build and run.
   If something still says a table or column is missing, run FixDatabase.sql once in SSMS,
   or SkillSwap_SampleData.sql to start fresh with the sample data.
3. Open SkillSwap project.sln -> Build -> F5.
   Test logins: admin@university.edu / Admin@123, any student e-mail / Test@123.

WHAT WAS FIXED
T01, T03  Registration failed
          Cause: PasswordHash was VARCHAR(64); new accounts save a 76-character PBKDF2 hash.
          Files: SkillSwap_SampleData.sql (VARCHAR(255)), FixDatabase.sql,
                 Register.aspx.vb (redirect no longer shows a false error).

T16, T23  Search error / session request refused (and My Skills, Matches)
          Cause: Search, RequestSession, MySkills and Matches used the table name User_Skills,
                 but the database table is UserSkills.
          Fix:   table name corrected to UserSkills in those 4 pages (16 places).
                 Search and RequestSession now also show the real error in brackets if
                 something fails, so testing can see the cause.
          Files: Search.aspx.vb, RequestSession.aspx.vb, MySkills.aspx.vb, Matches.aspx.vb
                 FixDatabase.sql renames the table if a database has it as User_Skills.

Availability  Booking was saved outside the teacher's free times
          (e.g. Leen Abbadi, Canva, Thursday 11 Feb 2027 10:00, 90 min - she is free Monday 14:00-16:00)
          Fix:   RequestSession.aspx.vb checks, before saving, that the whole session
                 (start + duration) fits inside one of the teacher's free times on that day.
                 Also refused: a teacher with no free times, a session ending after midnight.

Messages  The Messages page uses a Messages table that was not in the SQL script
          (it would fail on any database built from the script).
          It also saves a SessionId in Notifications, a column the script did not have.
          Fix:   Messages table and Notifications.SessionId added to SkillSwap_SampleData.sql
                 and FixDatabase.sql.

Messages  (Tala: "Messages has a bug")
          1. My Sessions -> "Open Chat" button was broken: the <a ...> tag had no closing ">"
             so the link and its icon did not work. Fixed in MySessions.aspx.
          2. The Messages page listed only sessions that already had a message, so a new
             chat could never be started there. Active (Pending / Accepted) sessions are now
             listed too. Fixed in Messages.aspx.vb.
          3. The conversation list had no Try, so a database problem crashed the page;
             errors now show the real cause in brackets.

Reviews   (Tala: "the reviews don't exist")
          The Leave a Review page existed but nothing linked to it, and the profile showed no reviews.
          MySessions.aspx/.vb  -> "Leave a review" button on completed sessions not reviewed yet,
                                  and "Thank you! Your review was saved." after submitting.
          MyProfile.aspx/.vb/.designer.vb -> new Reviews section: average rating, stars,
                                  number of reviews and the latest 10 reviews.

Notifications  ("Unable to load notifications.")
          Cause: the page reads Notifications.SessionId, a column the database did not have.
          Fix:   the column is now added automatically at startup (and in both SQL files).
          Also:  new notifications were never highlighted (the code marked every row as read
                 before showing it) - fixed; and the Open conversation link was written over
                 several lines, which can fail to compile - now on one line.

All pages  Every "Unable to ..." / "Something went wrong" message now shows the real error in
          brackets, e.g. "Unable to load notifications. (Invalid column name 'SessionId'.)",
          so any remaining problem can be fixed at once from a screenshot.

Already fixed by Aya (checked, no change): T30 notification badge (real unread count),
blocked accounts cannot log in, Session("Role") saved at login.

RETEST CHECKLIST (Tala)
[ ] T01  Register a new student -> goes to Home, no error
[ ] T03  Log out and log in with the new account
[ ] T16  Search "Python", "Design", empty search -> results
[ ] T23  Request a session from Search / Matches -> saved as Pending
[ ] My Skills: add and remove a skill
[ ] Matches page shows matches
[ ] Leen Abbadi / Canva, a Thursday 10:00, 90 min -> refused "not available"
[ ] Leen Abbadi, a Monday 14:00, 60 min -> accepted
[ ] Leen Abbadi, a Monday 15:30, 60 min -> refused (ends 16:30)
[ ] Admin > Skills shows Teachers / Learners counts
[ ] My Sessions -> Open Chat opens the conversation; send a message; the other student sees it
[ ] Messages page lists active sessions, even with no messages yet ("Start a conversation")
[ ] Mark a session completed -> "Leave a review" appears -> submit 4 stars -> "review saved"
[ ] The button disappears after reviewing; the other student's My Profile shows the review
[ ] Notifications page loads; new ones have a green left border; Open conversation works
[ ] Open LeaveReview.aspx?session=<same id> again -> "already reviewed"
