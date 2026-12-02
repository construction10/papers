# PAPERS.LK — ආරම්භක Source Code

මෙය HTML + CSS + JavaScript frontend එකක් සහ Supabase database/auth/storage integration එකක් සහිත starter project එකකි.

## Project එකේ අඩංගු දේ
- `index.html` — Student homepage, O/L/A/L browse, filters, resource cards
- `admin.html` — Admin login, dashboard, PDF upload, edit/delete, publish/unpublish
- `assets/style.css` — Responsive glass-inspired midnight blue design
- `assets/app.js` — Student-side Supabase data loading and search/filter
- `assets/admin.js` — Admin authentication and resource management
- `assets/config.js` — Supabase project configuration placeholders
- `supabase/schema.sql` — Database tables, RLS policies, storage bucket and download counter

## Windows පරිගණකයෙන් පටන් ගන්න
1. ZIP file එක Extract කරන්න.
2. Visual Studio Code install කරලා `PAPERS-LK-Starter` folder එක Open කරන්න.
3. VS Code Extensions වලින් **Live Server** install කරන්න.
4. Supabase වෙබ් අඩවියේ අලුත් project එකක් හදන්න.
5. Supabase → SQL Editor → New query වෙත ගොස් `supabase/schema.sql` file එකේ සම්පූර්ණ SQL code එක paste කර Run කරන්න.
6. Supabase → Project Settings → API වෙත ගොස් Project URL සහ publishable/anon key එක ගන්න.
7. `assets/config.js` file එකේ values දෙක ඔබේ project values වලින් replace කරන්න. `service_role` / secret key කිසිවිටෙක browser code එකට දාන්න එපා.
8. Supabase → Authentication → Users වෙත ගොස් admin email/password user එකක් ඔබම create කරන්න. Public sign-ups අවශ්‍ය නැතිනම් Auth settings වලින් disable කරන්න.
9. අලුතින් සෑදූ Auth user එකේ UUID එක copy කර SQL Editor එකේ පහත query එක ඔබේ UUID එක සමඟ run කරන්න:
   `insert into public.admin_users(user_id) values ('YOUR-AUTH-USER-UUID');`
10. Live Server මගින් `index.html` open කරන්න. Admin login සඳහා `admin.html` වෙත යන්න.

## Admin භාවිතය
- Admin login වූ පසු resource title, level, grade, category, subject, medium, year සහ description ඇතුළත් කරන්න.
- PDF එක තෝරන්න. උපරිම file size 25 MB.
- Publish immediately tick කර තිබුණොත් student site එකේ පෙන්වයි.
- Draft එකක් ලෙස තැබුවොත් student site එකේ පෙන්වන්නේ නැහැ.
- Manage resources කොටසෙන් edit/delete කළ හැකිය.

## දැනට ඇති සීමා / ඊළඟ සංවර්ධන අදියර
මෙය ක්‍රියාකාරී starter implementation එකකි; සම්පූර්ණ production launch එකකට පෙර පහත දේවල් එක් කරන්න:
- Admin CRUD for Grades, Subjects, Categories (දැනට grade/category list එක form එකේ සකසා ඇත)
- PDF replacement කරන විට පැරණි storage object cleanup
- Server-side upload validation / malware scanning සහ upload rate limits
- Audit log, backup/restore plan, admin MFA, session policy
- Pagination, sitemap.xml, robots.txt, canonical URLs, structured data
- Download counter abuse mitigation / rate limiting (Edge Function හෝ server-side endpoint)
- Sinhala/Tamil UI translations
- Accessibility review, real-device testing, performance testing
- Legal permission/copyright review for every PDF before publishing

## ආරක්ෂාව පිළිබඳ වැදගත් කරුණු
- කිසිම website එකක් 100% hack-proof කියලා සහතික කරන්න බැහැ.
- Supabase RLS policies මගින් public usersට published resources කියවීමට පමණක් ඉඩ දීලා admin write operations අවහිර කරයි.
- Admin access තීරණය වෙන්නේ Supabase Auth user එක `admin_users` table එකේ තිබේද යන්න මතයි.
- `config.js` තුළ public anon/publishable key පමණක් භාවිත කරන්න. Service role key එක කිසිවිටෙක frontend එකට නොදමන්න.
- Public PDF bucket එකේ PDF files public read වෙනවා. ඒවායේ private/personal documents upload නොකරන්න.
- මේ starter එක deploy කිරීමට පෙර security review සහ testing කරන්න.

## Grade structure
- O/L: Grade 10, Grade 11
- A/L: Grade 12, Grade 13

Studentsලාට account එකක් හදන්න අවශ්‍ය නැහැ. Admin accounts පමණක් login වේ.
