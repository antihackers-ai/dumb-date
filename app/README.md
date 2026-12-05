# DumbDate app

Flutter client for DumbDate (web, iOS, Android). See the repo README for how to run it and what's planted.

```bash
flutter pub get
flutter build web --release --base-href /app/   # served by ../server/web.js at /app/
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8083
```
