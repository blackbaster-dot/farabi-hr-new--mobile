# Farabi HR · Cream

The Farabi HR mobile app redesigned in the Cream design system. Flutter, one codebase for Android and iOS, English and Arabic (right to left).

## Screens
- **Home**: live shift timer with hold-to-clock-in/out, quick actions, leave balance, approvals carousel, announcements
- **Requests**: My requests, Team, Approvals (swipe right to accept, left to decline), filters, new-request flow
- **Request details**: dates, balance, attachments, approver timeline, comments, cancel
- **Attendance**: swipeable week strip, monthly stats, records and expandable punch logs, fix a missing punch
- **People**: search, who's off today, grouped directory, employee sheet
- **Profile**: HR information pages, language switch, notifications, password, log out

## Get the APK
Every push to `main` builds the app on GitHub Actions. Open **Releases** (or the latest run under **Actions**) and download `farabi-hr.apk`.

## Run locally
```bash
flutter create --platforms=android,ios --org com.farabi --project-name farabi_hr .
flutter run
```
The `android/` and `ios/` folders are generated, so they are not kept in the repository.
