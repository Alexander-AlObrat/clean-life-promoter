@echo off
echo ===================================================
echo  Clean Life Promoter - run on connected Android device
echo ===================================================
cd /d "%~dp0app"
flutter devices
flutter run
pause
