@echo off
call "%~dp0keys.bat"
echo --- football-data.org (لازم يرجع اسم الدوري PL لو %FD_KEY% صح)
curl.exe -s -H "X-Auth-Token: %FD_KEY%" https://api.football-data.org/v4/competitions/PL
echo.
echo --- API-Football (لازم يرجع account لو %AF_KEY% صح)
curl.exe -s -H "x-apisports-key: %AF_KEY%" https://v3.football.api-sports.io/status
echo.
pause
