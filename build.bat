@echo off
rem Builds the .jar.  Usage: build.bat [project folder]  (default: current folder)
setlocal
if not "%~1"=="" cd /d "%~1" || goto end
for /f "tokens=1,* delims==" %%a in (gradle.properties) do if "%%a"=="version" set "CUR=%%b"
set "V=%CUR%"
set /p "V=Version [%CUR%]: "
powershell -NoProfile -Command "(Get-Content gradle.properties) -replace '^version=.*', 'version=%V%' | Set-Content gradle.properties"
call gradlew.bat build || goto end
for %%f in (build\libs\*-%V%.jar) do echo Built: %%~ff

:end
pause
