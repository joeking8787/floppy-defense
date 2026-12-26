@echo off
rem Starts Claude Code in this folder with the owner's Chrome connected, for painting in Gemini.
rem Needs Claude Code (https://code.claude.com/docs/en/quickstart), and Chrome open with the Claude extension.
cd /d "%~dp0.."
where claude >nul 2>nul || (echo Claude Code is not installed on this computer yet. See https://code.claude.com/docs/en/quickstart & pause & exit /b 1)
claude --chrome %*
if errorlevel 1 pause
