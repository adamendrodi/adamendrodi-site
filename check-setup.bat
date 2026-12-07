@echo off
setlocal EnableExtensions EnableDelayedExpansion
title adamendrodi.com - setup check
cd /d "%~dp0"

echo.
echo  ==============================================
echo    adamendrodi.com  -  setup check
echo  ==============================================
echo.

set "NEED_NODE="
set "NEED_GIT="

rem ---------- Node.js (needs 22.23.4 or newer) ----------
where node >nul 2>nul
if errorlevel 1 goto node_missing
for /f "delims=" %%v in ('node -v') do set "NODEV=%%v"
node -e "const v=process.versions.node.split('.').map(Number);process.exit(v[0]>22||(v[0]===22&&(v[1]>23||(v[1]===23&&v[2]>=4)))?0:1)"
if errorlevel 1 goto node_old
echo  [OK]       Node.js %NODEV%
goto check_npm
:node_missing
echo  [MISSING]  Node.js
set "NEED_NODE=1"
goto check_git
:node_old
echo  [TOO OLD]  Node.js %NODEV%  - version 22.23.4 or newer is needed
set "NEED_NODE=1"
goto check_git

rem ---------- npm (comes with Node.js) ----------
:check_npm
where npm >nul 2>nul
if errorlevel 1 (
  echo  [MISSING]  npm - reinstall Node.js to get it
  set "NEED_NODE=1"
  goto check_git
)
for /f "delims=" %%v in ('npm -v') do set "NPMV=%%v"
echo  [OK]       npm %NPMV%

rem ---------- Git ----------
:check_git
where git >nul 2>nul
if errorlevel 1 goto git_missing
for /f "tokens=3" %%v in ('git --version') do set "GITV=%%v"
echo  [OK]       Git %GITV%
goto check_desktop
:git_missing
echo  [MISSING]  Git
set "NEED_GIT=1"

rem ---------- GitHub Desktop (optional) ----------
:check_desktop
if exist "%LOCALAPPDATA%\GitHubDesktop\GitHubDesktop.exe" (
  echo  [OK]       GitHub Desktop
) else (
  echo  [OPTIONAL] GitHub Desktop is not installed - the easiest way to upload the site to GitHub
)
echo.

if not defined NEED_NODE if not defined NEED_GIT goto tools_ok

rem ---------- install what is missing ----------
where winget >nul 2>nul
if errorlevel 1 goto manual_install
echo  Some tools are missing. They can be installed now with winget.
choice /c YN /m "  Install the missing tools now"
if errorlevel 2 goto manual_install
if defined NEED_NODE winget install -e --id OpenJS.NodeJS.LTS --accept-package-agreements --accept-source-agreements
if defined NEED_GIT winget install -e --id Git.Git --accept-package-agreements --accept-source-agreements
if not exist "%LOCALAPPDATA%\GitHubDesktop\GitHubDesktop.exe" (
  choice /c YN /m "  Also install GitHub Desktop"
  if not errorlevel 2 winget install -e --id GitHub.GitHubDesktop --accept-package-agreements --accept-source-agreements
)
echo.
echo  Done. Close this window and run check-setup.bat again,
echo  so Windows picks up the newly installed tools.
goto end

:manual_install
echo  Install these, then run check-setup.bat again:
if defined NEED_NODE echo    Node.js LTS : https://nodejs.org
if defined NEED_GIT  echo    Git         : https://git-scm.com/download/win
goto end

rem ---------- tools are ready: install the site's packages and build it ----------
:tools_ok
echo  All tools found.
echo.
if exist "node_modules\astro" goto build
echo  Installing the website's packages (first time only, about a minute)...
call npm install --no-audit --no-fund
if errorlevel 1 (
  echo  [FAILED]  npm install did not finish. Check your internet connection and try again.
  goto end
)

:build
echo.
echo  Building the website...
call npm run build
if errorlevel 1 (
  echo.
  echo  [FAILED]  The build stopped with an error. The message above says which file to fix.
  goto end
)
echo.
echo  [OK]       The website builds. The finished files are in the "dist" folder.
echo.

rem ---------- blog editor: GitHub user name ----------
findstr /c:"YOUR-GITHUB-NAME" "public\admin\config.yml" >nul 2>nul
if errorlevel 1 goto check_post
echo  The blog editor needs your GitHub user name.
set "GHUSER="
set /p "GHUSER=  Type your GitHub user name (or press Enter to skip): "
if not defined GHUSER goto check_post
powershell -NoProfile -Command "$p=(Resolve-Path 'public\admin\config.yml').Path; $t=[IO.File]::ReadAllText($p) -replace 'YOUR-GITHUB-NAME','%GHUSER%'; [IO.File]::WriteAllText($p,$t)"
echo  [OK]       Blog editor set to github.com/%GHUSER%/adamendrodi-site
echo.

:check_post
findstr /b /c:"draft: true" "src\content\blog\cycpod.md" >nul 2>nul
if not errorlevel 1 (
  echo  [TO DO]    The Cycpod post is still hidden. Paste its text into
  echo             src\content\blog\cycpod.md and change "draft: true" to "draft: false".
  echo.
)

choice /c YN /m "  Open a preview of the website in your browser now"
if errorlevel 2 goto end
echo.
echo  The preview runs at http://localhost:4321  - close this window to stop it.
start "" "http://localhost:4321"
call npm run dev

:end
echo.
pause
