# DentaWise TestFlight — READ ME FIRST / راهنمای فارسی

**Decision, 2026-12-28:** Product lead selected TestFlight beta only, fictional data, not public App Store release and no real-user financial/health records or insurer connection. Support/feedback email is not yet confirmed. No new app code or product features introduced in this documentation milestone. No paid enrollment or credentials authorized.

## وضعیت فعلی
- آخرین بیلد iOS موفق: [CI run 52404630905](https://github.com/appdeveloperyas-web/DentaWise-Mobile/actions/runs/52404630905) — ۲۵ تست، تحلیل، Launch شبیه‌ساز، ساخت unsigned و چهار manifest حریم خصوصی موفق. **فایل بدون امضا روی آیفون واقعی یا TestFlight قابل نصب و آپلود نیست.**
- [نسخه تعاملی آزمایشی](https://appdeveloperyas-web.github.io/DentaWise-Mobile/)، [Privacy Policy](https://appdeveloperyas-web.github.io/DentaWise-Mobile/privacy.html)، [Support](https://appdeveloperyas-web.github.io/DentaWise-Mobile/support.html) منتشر شدند و صفحات حریم خصوصی/پشتیبانی در مرورگر بررسی شدند. [CI انتشار وب](https://github.com/appdeveloperyas-web/DentaWise-Mobile/actions/runs/52414701718) موفق.
- تصاویر نامزد واقعی iPhone و iPad در [Screenshot CI](https://github.com/appdeveloperyas-web/DentaWise-Mobile/actions/runs/52414701827) در صف اجرا هستند. تصاویر برای نسخه عمومی آینده مفیدند؛ برای TestFlight نسخه آزمایشی، بر روی بیلد و اطلاعات تست تمرکز می‌کنیم. تا تأیید CI تصاویر قطعی نیستند.
- نه ثبت‌نام Apple، نه پرداخت، نه IPA امضاشده، نه TestFlight submission، نه دعوت کاربر انجام شده است.

## قدم بعدی یاسمن
1. با Apple Account متعلق به خودت عضویت Apple Developer Program را بررسی کن: https://developer.apple.com/programs/enroll/. اپل ۹۹ دلار USD/سال یا معادل محلی اعلام می‌کند؛ مبلغ کانادا را هنگام پرداخت بررسی کن. پرداخت فقط با تصمیم خودت. احراز هویت و 2FA لازم است. نوع عضویت (فردی یا سازمانی) را مطابق کاربرد نهایی و قوانین اپل تعیین کن؛ انتشار به‌عنوان فرد نام قانونی تو را به‌عنوان seller نمایش می‌دهد. سرویس واقعی حوزه سلامت آینده ممکن است نیازمند شخصیت حقوقی باشد، پس این انتخاب را قبل از پرداخت بررسی کن. فعلاً تنها بتای داده ساختگی را دنبال می‌کنیم.
2. یک ایمیل جداگانه و قابل بررسی برای Feedback Email و تماس review داشته باش. ایمیل تاکنون مشخص نشده و نباید هیچ ایمیل شخصی را بدون اجازه منتشر کنیم.
3. پس از فعال شدن عضویت، در https://appstoreconnect.apple.com/ وارد Apps شو، با Bundle ID ثبت‌شده (فعلی توسعه: `ca.dentawise.demo.dentawise`، قبل از آپلود منحصر‌به‌فرد بودن و انتخاب ID را تأیید کن)، نام DentaWise در صورت دسترس، iOS، زبان انگلیسی و SKU پیشنهادی DENTAWISE-IOS-001، رکورد بساز. نباید این رکورد را برای ارسال عمومی submit کنیم.
4. برای build باید نسخه signed برای Apple distribution تهیه شود. روی macOS/Xcode یا GitHub Actions با یک فرایند امضا و آپلود مجاز و تأییدشده. لپ‌تاپ ویندوز Xcode ندارد؛ نیاز نیست شبیه‌ساز Android نصب کنی. تا زمان عضویت و مجوز امضا، IPA تهیه نمی‌شود. هیچ رمز، کد 2FA، API secret یا certificate password در چت یا GitHub عمومی وارد نکن.
5. در App Store Connect → TestFlight → Test Information، متن‌های آماده زیر را وارد کن، Feedback Email و Contact Information را خودت تکمیل کن. Build پردازش‌شده را انتخاب کن و ابتدا internal group، سپس external group به نام DentaWise Beta ایجاد کن. اولین build خارجی نیازمند Beta App Review است؛ پس از تأیید می‌شود Public Link را با محدودیت تعداد تستر به اشتراک گذاشت. بدون ثبت‌نام عمومی App Store.
6. ابتدا ۵ تست کاربر با داده ساختگی، سپس ۱۰ تا ۲۰ تستر داوطلب iPhone و هدف کششی ۱۰۰ تستر داوطلب بعد از برطرف شدن ایرادهای اصلی. نتیجه‌ها باید واقعی و بدون اطلاعات حساس باشند. اپ را برای استفاده از بیمه واقعی تبلیغ نکن. با لینک وب می‌توانیم قبل از عضویت رایگان همین الان علاقه و بازخورد بگیریم. برای جذب تستر، لینک عمومی TestFlight فقط پس از تأیید اپل ساخته می‌شود. هیچ پیام ارسال نشده و هیچ تستری هنوز جمع‌آوری نشده.

## App Store Connect — copy/paste (beta, English)

**Beta App Description**
DentaWise is a research-led dental-benefit planning prototype for Canada. Explore fictional household benefit balances, estimate out-of-pocket costs using sample assumptions, log sample expenses, and compare hypothetical quotes. No account, insurer connection, real medical information, paid features, or appointment booking. Please use invented values only. This is a usability beta, not a consumer-ready healthcare or insurance service.

**What to Test**
1. Open the sample workspace or start a blank fictional workspace. 2. Find household coverage and a member's remaining balance. 3. Estimate a fictional $1,000 quote with $800 eligible, 80% coverage and a $50 deductible. 4. Record a fictional $100 invoice and $80 payment; confirm expenses and balances update. 5. Check quote comparison, appointments, privacy policy and clearing sample data. Tell us what felt unclear and which features were useful. Use only invented information; never submit policy identifiers, real bills, medical records or personal details with feedback. Report device/OS version and reproduction steps if you encounter a bug.

**Beta App Review notes**
No sign-in required. Choose Explore sample workspace. All records are fictional and stored locally; no DentaWise server or data collection SDK. DentaWise does not connect to insurers or determine actual eligibility. Cost calculations show estimates and limitations; privacy and local deletion are accessible in More. Demo is distributed only for beta feedback, not represented as a production service. No real clinic bookings, claims, subscriptions, IAPs, tracking or ads. Privacy: https://appdeveloperyas-web.github.io/DentaWise-Mobile/privacy.html. Support: https://appdeveloperyas-web.github.io/DentaWise-Mobile/support.html. Contact the account holder using the App Store Connect review contact fields (not provided yet).

**Feedback Email and Review Contact:** WAITING FOR PRODUCT LEAD — provide a monitored email and required private review contact in App Store Connect. No invented address; avoid personal or health details in tester feedback. Do not set external distribution live until details are provided and first build is approved.

## Package contents and what to upload
- **Signed IPA:** only missing binary to prepare after enrollment. Upload through Xcode/Transporter or authorized CI; not the unsigned ZIP, simulator ZIP, APK, or this handoff ZIP.
- This handoff ZIP = guidance and metadata, not a runnable app. Icon 1024x1024 is embedded in native project. Public-store images and store description/keywords remain optional/future drafts, not a condition to create the TestFlight beta invite.
- Link to privacy and support above; no PDF, source ZIP or screenshots of fictitious people needed as app binary; screenshot candidates must show actual app and fictional data.

## First testers — zero paid acquisition actions
- Start with 5 real voluntary testers: friends/classmates and product/design communities. Share beta only with permission, invite to try a 10-minute scripted task. One anonymized P1–P5 row per participant.
- After Apple approval, TestFlight public link: invite 10–20 first iPhone testers via LinkedIn, your portfolio and approved community channels; do not ask for fake reviews or pay/incentivize beta distribution. Clearly label prototype. Track invited → accepted → installed using TestFlight available metrics + actual anonymous task/feedback. Distinguish targets from observed results.
- When feedback produces a fix, increment build number and publish a new reviewed beta build as needed. Retest. Stretch goal: 100 voluntary testers; no user-count promise. [Detailed zero-paid acquisition plan](10-launch-and-growth.md).

**Suggested message (not sent):** Hi! I'm building DentaWise, an early dental cost planning prototype. I'm looking for iPhone users to try a few fictional scenarios and share honest feedback. It takes about 10 minutes and doesn't require any private health or insurance information. If you're interested, let me know! [TestFlight link only after it's approved].

Official Apple sources: [Apple Developer Program](https://developer.apple.com/programs/), [Enrollment](https://developer.apple.com/help/account/membership/program-enrollment/), [TestFlight](https://developer.apple.com/testflight/), [Test Information](https://developer.apple.com/help/app-store-connect/test-a-beta-version/provide-test-information), [External testers](https://developer.apple.com/help/app-store-connect/test-a-beta-version/invite-external-testers), [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/).
