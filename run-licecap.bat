@echo off
setlocal
rem Compila la Release x64 (incremental: si nada cambio, MSBuild termina en
rem un segundo) y solo entonces abre LICEcap. Si la compilacion falla, NO se
rem arranca el EXE viejo, para no probar por error una version anterior.

set "PROJ=E:\Proyectos\licecap"
if not exist "%PROJ%\licecap\licecap\licecap.vcxproj" set "PROJ=%~dp0.."
if not exist "%PROJ%\licecap\licecap\licecap.vcxproj" set "PROJ=%~dp0"

set "PRJ=%PROJ%\licecap\licecap\licecap.vcxproj"
set "EXE=%PROJ%\licecap\licecap\x64\Release\licecap.exe"

if not exist "%PRJ%" (
  echo [ERROR] No se encontro el proyecto: "%PRJ%"
  pause
  exit /b 1
)

rem 1) MSBuild por vswhere (sirve para cualquier edicion de VS 2017+).
set "MSB="
set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if exist "%VSWHERE%" for /f "usebackq delims=" %%i in (`"%VSWHERE%" -latest -requires Microsoft.Component.MSBuild -find MSBuild\**\Bin\MSBuild.exe`) do if not defined MSB set "MSB=%%i"

rem 2) Rutas conocidas, por si vswhere no esta.
if not defined MSB (
  for %%p in (
    "%ProgramFiles%\Microsoft Visual Studio\2022\Community\MSBuild\Current\Bin\MSBuild.exe"
    "%ProgramFiles%\Microsoft Visual Studio\2022\Professional\MSBuild\Current\Bin\MSBuild.exe"
    "%ProgramFiles%\Microsoft Visual Studio\2022\Enterprise\MSBuild\Current\Bin\MSBuild.exe"
    "%ProgramFiles%\Microsoft Visual Studio\2022\BuildTools\MSBuild\Current\Bin\MSBuild.exe"
    "%ProgramFiles(x86)%\Microsoft Visual Studio\2019\Community\MSBuild\Current\Bin\MSBuild.exe"
    "%ProgramFiles(x86)%\Microsoft Visual Studio\2019\BuildTools\MSBuild\Current\Bin\MSBuild.exe"
  ) do if not defined MSB if exist %%p set "MSB=%%~p"
)

if not defined MSB (
  echo [ERROR] No se encontro MSBuild. Instala Visual Studio con "Desktop development with C++".
  pause
  exit /b 1
)

echo Compilando LICEcap Release x64...
"%MSB%" "%PRJ%" -p:Configuration=Release -p:Platform=x64 -m -v:m -nologo
if errorlevel 1 (
  echo.
  echo [ERROR] La compilacion fallo: no se abre LICEcap.
  pause
  exit /b 1
)

if not exist "%EXE%" (
  echo [ERROR] MSBuild no genero "%EXE%".
  pause
  exit /b 1
)

rem Arranca la version recien compilada; acepta tambien un GIF como argumento.
start "" "%EXE%" %*
endlocal
