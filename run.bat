@echo off
call "%~dp0keys.bat"
flutter run -d emulator-5554 --dart-define=API_FOOTBALL_KEY=%AF_KEY% --dart-define=FOOTBALL_DATA_KEY=%FD_KEY% --dart-define=SEASON=2024
