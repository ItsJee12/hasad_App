# Hasad (حصاد) — Quran Halaqa Daily Tracker

> **Offline-First Flutter & Dart application** designed for Quran memorization circle (Halaqa) teachers to track daily attendance, memorized pages (including half-pages), session notes, and period statistics.

*(النسخة العربية بالأسفل | Arabic version below)*

---
## 📱 App Screenshots

### Splash Screen
![Splash](screenshots/Screenshot_20261206-110942.jpg)

### onbording Screen
![onbording](screenshots/Screenshot_20261206-110949.jpg)

### onbording Screen
![onbording](screenshots/Screenshot_20261206-111007.jpg)

### Halaqat Management
![Halaqat](screenshots/Screenshot_20261206-111045.jpg)

### Attendance Tracking
![Attendance](screenshots/attendance.png)

### Reports
![Reports](screenshots/reports.png)

### Noor AI Assistant
![Noor AI](screenshots/Screenshot_20261206-111123.jpg)

## Key Features (MVP)
- **Offline-First Architecture:** 100% local storage using **Drift (SQLite)** — works seamlessly without internet.
- **First Halaqa Setup & Management:** Create and switch between Halaqat, and add/edit/remove students.
- **Daily Attendance & Memorization (Auto-Save):**
  - Students default to **Present** (Emerald Green) and toggle to **Absent** (Red) with one tap.
  - Page counter supports half-pages (`0.5` increments, defaulting to `1.0` page for present students).
  - Instant auto-save to local database + optional daily session notes.
- **Calendar & Statistics:** Filter by Week, Month, Term, or Custom Date Range to calculate total memorized pages and absence days per student.
- **Smart Summary (UI Ready):** Clean UI prepared for future AI integration.
- **Responsive RTL Design:** Adapts cleanly across mobile (`NavigationBar`) and tablet portrait/landscape (`NavigationRail` + responsive grid) without overflow.

## Tech Stack & Architecture
- **Framework:** Flutter & Dart
- **Architecture:** Feature-First Clean Architecture (`core/`, `features/`)
- **State Management:** Riverpod (`flutter_riverpod`)
- **Local Database:** Drift + SQLite (`drift`, `sqlite3_flutter_libs`)
- **Localization:** Full Arabic RTL (`flutter_localizations`, `intl`)

## Project Structure
```text
lib/
├── core/
│   ├── database/       # Drift tables & AppDatabase
│   ├── theme/          # Brand colors & AppTheme (RTL)
│   ├── utils/          # ResponsiveHelper & DateFormatter
│   └── widgets/        # Adaptive MainShell (NavigationBar / NavigationRail)
├── features/
│   ├── halaqa/         # First setup, Halaqa selection & student management
│   ├── attendance/     # Daily attendance, 0.5-page counter & session notes
│   ├── statistics/     # Period filters & student statistics
│   └── smart_summary/  # Smart summary UI
└── main.dart
```

---

<div dir="rtl">

## نبذة عن تطبيق حصاد (نسخة MVP)
تطبيق جوال وتابلت (**Flutter + Dart**) يعمل **بدون إنترنت (Offline-First)** لمساعدة معلمات حلقات تحفيظ القرآن الكريم على تسجيل الحضور والغياب وصفحات الحفظ يومياً، وحساب إحصائيات الفترات تلقائياً.

### المميزات الرئيسية
- **يعمل بدون إنترنت:** تخزين محلي كامل عبر **Drift + SQLite**.
- **إدارة الحلقات والطالبات:** إعداد الحلقة الأولى، التبديل بين الحلقات، وإضافة/تعديل/حذف الطالبات.
- **التحضير والحفظ اليومي (حفظ تلقائي فوري):**
  - الطالبة حاضرة افتراضياً، وتتحول لغائبة بضغطة واحدة.
  - عداد صفحات يدعم أنصاف الصفحات (`0.5`) بقيمة افتراضية `1.0` للحاضرة.
  - حفظ فوري في قاعدة البيانات المحلية مع إمكانية تسجيل ملاحظة للجلسة.
- **التقويم والإحصائيات:** استعراض إجمالي الصفحات وأيام الغياب لكل طالبة حسب الأسبوع، الشهر، الفصل، أو مدى مخصص.
- **متجاوب بالكامل (RTL):** يدعم الجوال والتابلت عمودياً وأفقياً دون أي `Overflow`.

</div>

---

## License
All Rights Reserved — see [LICENSE](LICENSE) for details.
