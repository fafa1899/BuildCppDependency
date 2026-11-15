@echo off
setlocal
if not defined NMAKE_TASK_BUILD exit /b 2
if not defined NMAKE_TASK_INSTALL exit /b 2
if not defined NMAKE_TASK_VCVARS exit /b 2
if not defined NMAKE_TASK_MAKEFILE exit /b 2
call "%NMAKE_TASK_VCVARS%" x64
if errorlevel 1 exit /b 3
where cl
where link
where nmake
echo VCToolsVersion=%VCToolsVersion%
cd /d "%NMAKE_TASK_BUILD%"
if errorlevel 1 exit /b 4
nmake /nologo /f "%NMAKE_TASK_MAKEFILE%" "INSTDIR=%NMAKE_TASK_INSTALL%" all
if errorlevel 1 exit /b 5
nmake /nologo /f "%NMAKE_TASK_MAKEFILE%" "INSTDIR=%NMAKE_TASK_INSTALL%" install
if errorlevel 1 exit /b 6
exit /b 0
