@echo off
call "%~dp0keys.bat"
flutter build apk --release --dart-define=API_FOOTBALL_KEY=%AF_KEY% --dart-define=FOOTBALL_DATA_KEY=%FD_KEY% --dart-define=SEASON=2024
