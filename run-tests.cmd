@echo off
:start
call mvnw.cmd test
pause
goto start
