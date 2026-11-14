@echo off
setlocal
set "LC_ALL=C"
set "LANG=C"
if not defined OPENSSL_TASK_SOURCE exit /b 2
if not defined OPENSSL_TASK_BUILD exit /b 2
if not defined OPENSSL_TASK_INSTALL exit /b 2
if not defined OPENSSL_TASK_VCVARS exit /b 2
call "%OPENSSL_TASK_VCVARS%" x64
if errorlevel 1 exit /b 3
where cl
where link
where nmake
where perl
where nasm
perl -v
nasm -v
cd /d "%OPENSSL_TASK_BUILD%"
if errorlevel 1 exit /b 4
perl "%OPENSSL_TASK_SOURCE%\Configure" VC-WIN64A shared --release --prefix="%OPENSSL_TASK_INSTALL%" --openssldir="%OPENSSL_TASK_INSTALL%\ssl" --libdir=lib
if errorlevel 1 exit /b 5
nmake
if errorlevel 1 exit /b 6
nmake test
if errorlevel 1 exit /b 7
nmake install_sw
if errorlevel 1 exit /b 8
nmake install_ssldirs
if errorlevel 1 exit /b 9
echo OpenSSL build, tests and installation successful.
exit /b 0
