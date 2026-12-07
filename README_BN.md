# DIGITAL BANGLA SEVA PORTAL — সেটআপ গাইড

এটি React + Vite + TypeScript + Supabase দিয়ে তৈরি একটি responsive bilingual portal starter। Supabase credentials ছাড়া ডেটাবেস, লগইন ও PDF upload চালু হবে না।

## ১. বিনামূল্যে চালানোর জন্য যা লাগবে
- Supabase Free project: https://supabase.com/
- Static hosting: Cloudflare Pages / Netlify / Vercel-এর free tier (তাদের বর্তমান সীমা ও শর্ত দেখে নেবেন)
- Node.js LTS ইনস্টল করা কম্পিউটার

মোবাইল থেকে শুধু কোড paste করে সম্পূর্ণ backend নিরাপদে চালু করা কঠিন। প্রথম setup-এর জন্য কম্পিউটার ব্যবহার করা সহজ। Supabase ও hosting-এর free tier-এর সীমা/নীতি পরিবর্তিত হতে পারে।

## ২. Supabase তৈরি
1. Supabase-এ নতুন project তৈরি করুন।
2. Project → SQL Editor → New query খুলুন।
3. `supabase/schema.sql` ফাইলের সম্পূর্ণ SQL paste করে Run করুন।
4. Project Settings → API থেকে Project URL এবং anon/publishable key নিন। `service_role` বা secret key কখনও frontend-এ দেবেন না.

## ৩. একমাত্র Owner Admin তৈরি
1. Supabase Dashboard → Authentication → Users → Add user ব্যবহার করে নিজের ইমেল ও শক্তিশালী password দিয়ে একটি user তৈরি করুন। Public signup চালু করবেন না।
2. তৈরি হওয়া user-এর UUID কপি করুন।
3. SQL Editor-এ নিচের query-তে UUID বসিয়ে Run করুন:

```sql
insert into public.admin_roles(user_id, role)
values ('YOUR_AUTH_USER_UUID', 'owner');
```

এই পোর্টালে admin registration নেই। `admin_roles.singleton` unique constraint-এর কারণে database-এ একটির বেশি owner-admin row রাখা যাবে না। অন্য কাউকে admin করতে SQL দিয়ে role দেবেন না। Supabase Auth-এর password reset flow/Dashboard দিয়ে মালিকের password পরিবর্তন করুন।

## ৪. লোকাল কম্পিউটারে চালানো
ZIP extract করে project folder-এ terminal খুলুন:

```bash
npm install
cp .env.example .env
```

`.env` ফাইলে বসান:
```env
VITE_SUPABASE_URL=https://YOUR_PROJECT.supabase.co
VITE_SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_OR_PUBLISHABLE_KEY
```

তারপর:
```bash
npm run dev
```
টার্মিনালে দেখানো local URL browser-এ খুলুন। Deploy করার সময় hosting provider-এর Environment Variables-এ একই দুইটি variable সেট করবেন।

## ৫. Deploy
1. Project GitHub repository-তে push করুন।
2. Cloudflare Pages / Netlify / Vercel-এ repository import করুন।
3. Build command: `npm run build`
4. Output directory: `dist`
5. Environment variables: `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`
6. Deploy করুন।

## ৬. গুরুত্বপূর্ণ নিরাপত্তা
- Supabase anon/publishable key browser-এ ব্যবহারের জন্য; নিরাপত্তা RLS policy দিয়ে নিশ্চিত হয়।
- `service_role` key কখনও `.env`-এর `VITE_` variable বা frontend code-এ রাখবেন না।
- প্রথম owner user-কে Dashboard থেকে তৈরি করে `admin_roles`-এ UUID insert করুন। UI-তে signup নেই।
- `admin_roles`-এ public insert/update/delete policy নেই।
- PDF upload কেবল owner-admin করতে পারবেন; PDF type ও 10 MB limit client এবং bucket-এ নির্ধারিত। Production-এ server-side file signature validation/virus scanning যোগ করা উচিত।
- Admin permissions database policy/function দ্বারা যাচাই হয়; UI-তে admin button লুকানোই একমাত্র নিরাপত্তা নয়।
- Public registration, user profile, favourites এই starter-এ সক্রিয় করা হয়নি; প্রয়োজন হলে পৃথক নিরাপদ auth flow ও privacy notice যোগ করতে হবে।
- Demo scheme-গুলিকে DEMO হিসেবে চিহ্নিত রাখা হয়েছে। সরকারি উৎস থেকে যাচাই না করে publish করবেন না।
- সরকারি লোগো/অনুমোদনের ভান করবেন না। অফিসিয়াল লিঙ্ক নিজে যাচাই করে যোগ করুন।
- Footer-এ independent portal disclaimer রাখা হয়েছে।

## ৭. বর্তমান starter-এ থাকা
- বাংলা default / English language toggle (browser localStorage-এ পছন্দ সংরক্ষিত)
- Home, schemes, scheme detail, services, PDF, About, Contact, Admin login/dashboard
- Scheme CRUD, PDF upload/delete, notice publish/delete, application links add/delete এবং admin statistics
- Supabase Auth (owner admin + public user sign up/sign in/password reset), owner role check, RLS policies, public PDF storage
- Responsive layout এবং demo content

## ৮. এখনো production-এ যোগ/পরীক্ষা করা দরকার
- User registration/login (Supabase Auth), favourite schemes ও recently viewed schemes (browser local storage)
- Admin PDF delete UI এবং published notice delete UI
- সম্পূর্ণ FAQ, Privacy Policy, Terms ও Disclaimer-এর আইনগতভাবে যাচাইকৃত লেখা
- Search-এর advanced Bengali tokenization, application links management UI
- Server-side PDF magic-byte validation, malware scanning, rate limiting, audit log
- সরকারি প্রকল্পের eligibility/benefit/date তথ্য হাতে যাচাই এবং নিয়মিত আপডেট

এই starter-কে production-ready সরকারি পরিষেবা ব্যবস্থা বলে প্রচার করবেন না; এটি স্বাধীন informational portal।

## ৯. ব্যবহারকারী অ্যাকাউন্ট
- Account পেজে সাধারণ ব্যবহারকারী Email/Password দিয়ে sign up ও sign in করতে পারবেন (Supabase email confirmation settings অনুযায়ী verification লাগতে পারে)।
- Public signup কখনও Admin role তৈরি করে না। Admin role কেবল project owner SQL Editor থেকে নির্দিষ্ট UUID-তে দিতে পারেন।
- Favourite এবং recently viewed তালিকা এই সংস্করণে একই browser-এর local storage-এ থাকে; device বদলালে sync হবে না।
- Password reset-এর জন্য Supabase Auth-এর password recovery email flow কনফিগার করতে হবে; production release-এর আগে এটি চালু ও পরীক্ষা করুন।

## ১০. Auth URL configuration
Supabase Dashboard → Authentication → URL Configuration-এ Site URL এবং Redirect URLs-এ আপনার deployed domain যোগ করুন। Email confirmation ও password recovery email template/SMTP সেটিং পরীক্ষা করুন। Password reset link কাজ করতে redirect domain allowlist-এ থাকতে হবে।

## ১১. বাস্তব ডেটা প্রকাশ
এই project-এ কিছু demo scheme দেখানো হয়, কারণ যাচাই না করা সরকারি eligibility/benefit/deadline বানিয়ে দেওয়া নিরাপদ নয়। Supabase-এ আপনার যাচাই করা তথ্য যোগ করুন। Demo content বদলে না দেওয়া পর্যন্ত সেটিকে বাস্তব সরকারি তথ্য হিসেবে প্রচার করবেন না।
