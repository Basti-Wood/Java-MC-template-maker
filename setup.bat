@echo off
rem Creates a Minecraft mod/plugin project.  Usage: setup.bat [folder]  (default: current folder)
setlocal
set "ERR="
set "T=%~dp0templates"
set "DIR=%~1"
if "%DIR%"=="" set "DIR=."
if exist "%DIR%\build.gradle" echo %DIR% already contains a project& goto end

echo 1 = Fabric mod, 2 = NeoForge mod, 3 = Paper/Spigot plugin
set "TYPE=1"
set /p "TYPE=Type [1]: "
set "MC=26.3"
set /p "MC=Minecraft version [26.3]: "
set "NAME=My Mod"
set /p "NAME=Name [My Mod]: "
set "ID=mymod"
set /p "ID=ID (lowercase, no spaces) [mymod]: "
set "PACKAGE=com.example.%ID%"
set /p "PACKAGE=Package [com.example.%ID%]: "

set "JAVA=25"
if "%MC:~0,2%"=="1." set "JAVA=21"
if "%TYPE%"=="1" goto fabric
if "%TYPE%"=="2" goto neoforge
if "%TYPE%"=="3" goto paper
echo Unknown type& goto end

:fabric
set "P=fabric"
set "M=https://maven.fabricmc.net/net/fabricmc"
call :get "%M%/fabric-loader/maven-metadata.xml" "<version>([0-9]+\.[0-9]+\.[0-9]+)</version>" LOADER
call :get "%M%/fabric-api/fabric-api/maven-metadata.xml" "<version>([0-9.]+\+%MC%)</version>" FAPI
set "LOOM=net.fabricmc.fabric-loom"
set "IMPL=implementation"
set "MAPPINGS="
if not "%JAVA%"=="21" goto copy
set "LOOM=net.fabricmc.fabric-loom-remap"
set "IMPL=modImplementation"
set "MAPPINGS=mappings loom.officialMojangMappings()"
goto copy

:neoforge
set "P=neoforge"
rem 1.21 -> 21.0, 1.21.1 -> 21.1, 26.3 -> 26.3.0, 26.1.2 -> 26.1.2
set "V=%MC%"
set "Z="
for /f "tokens=3 delims=." %%a in ("%MC%") do set "Z=%%a"
if not defined Z set "V=%MC%.0"
if "%V:~0,2%"=="1." set "V=%V:~2%"
call :get "https://maven.neoforged.net/releases/net/neoforged/neoforge/maven-metadata.xml" "<version>(%V%\.[0-9]+(-beta)?)</version>" NEOFORGE
goto copy

:paper
set "P=paper"
set "PAPER=%MC%-R0.1-SNAPSHOT"
if "%JAVA%"=="21" goto copy
call :get "https://repo.papermc.io/repository/maven-public/io/papermc/paper/paper-api/maven-metadata.xml" "<version>(%MC%\.build\.[0-9]+-[a-z]+)</version>" PAPER

:copy
if defined ERR goto end
xcopy /e /i /q /y "%T%\common" "%DIR%" >nul
xcopy /e /i /q /y "%T%\%P%" "%DIR%" >nul
set "PKGDIR=%DIR%\src\main\java\%PACKAGE:.=\%"
mkdir "%PKGDIR%"
move "%DIR%\src\main\java\Main.java" "%PKGDIR%\" >nul
powershell -NoProfile -Command "$s = Join-Path $env:DIR 'src'; @(Get-ChildItem -Recurse -File $s) + @(Get-ChildItem (Join-Path $env:DIR '*.gradle')) | ForEach-Object { $t = [IO.File]::ReadAllText($_.FullName); foreach ($k in 'NAME','ID','PACKAGE','MC','JAVA','LOADER','FAPI','LOOM','IMPL','MAPPINGS','NEOFORGE','PAPER') { $t = $t.Replace('@' + $k + '@', [string][Environment]::GetEnvironmentVariable($k)) }; [IO.File]::WriteAllText($_.FullName, $t) }"
echo Created %P% project for Minecraft %MC% in %DIR% (needs JDK %JAVA%). Build it with: build.bat %DIR%
goto end

rem :get URL REGEX VAR -> sets VAR to the first capture group of the last match
:get
set "URL=%~1"
set "RE=%~2"
set "%~3="
for /f "delims=" %%v in ('powershell -NoProfile -Command "$ProgressPreference = 'SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol = 'Tls12'; $m = [regex]::Matches((Invoke-WebRequest -UseBasicParsing $env:URL).Content, $env:RE); if ($m.Count) { $m[$m.Count - 1].Groups[1].Value }"') do set "%~3=%%v"
if not defined %~3 echo No version found for Minecraft %MC% at %~1& set "ERR=1"
exit /b

:end
pause
