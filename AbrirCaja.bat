@echo off
setlocal

set "SOURCE_FILE=AbrirCaja.cs"
set "EXE_FILE=AbrirCaja.exe"
set "LOG_FILE=debug_compile.txt"

echo --- Iniciando proceso de compilacion --- > "%LOG_FILE%"

if not exist "%SOURCE_FILE%" (
    echo Error: No se encuentra el archivo "%SOURCE_FILE%" en esta carpeta.
    echo Asegurese de haber creado el archivo con el codigo C#.
    echo Error: Falta %SOURCE_FILE% >> "%LOG_FILE%"
    pause
    exit /b 1
)

echo Buscando compilador csc.exe...

set "CSC_PATH="

:: Buscamos en las ubicaciones estandar
if exist "%WINDIR%\Microsoft.NET\Framework\v4.0.30319\csc.exe" (
    set "CSC_PATH=%WINDIR%\Microsoft.NET\Framework\v4.0.30319\csc.exe"
) else if exist "%WINDIR%\Microsoft.NET\Framework\v3.5\csc.exe" (
    set "CSC_PATH=%WINDIR%\Microsoft.NET\Framework\v3.5\csc.exe"
) else if exist "%WINDIR%\Microsoft.NET\Framework\v2.0.50727\csc.exe" (
    set "CSC_PATH=%WINDIR%\Microsoft.NET\Framework\v2.0.50727\csc.exe"
) else if exist "%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe" (
    :: Fallback a 64-bit framework si es lo unico disponible (aunque usaremos flag x86)
    set "CSC_PATH=%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
)

if "%CSC_PATH%"=="" (
    echo Error: No se pudo encontrar csc.exe en las rutas estandar. >> "%LOG_FILE%"
    echo Error: No se encontro el compilador de C# (csc.exe).
    echo Asegurese de tener .NET Framework instalado.
    pause
    exit /b 1
)

echo Compilador encontrado en: %CSC_PATH%
echo Compilador: %CSC_PATH% >> "%LOG_FILE%"

echo Compilando %SOURCE_FILE%...
echo Ejecutando comando de compilacion... >> "%LOG_FILE%"

:: Compilar
"%CSC_PATH%" /target:winexe /platform:x86 /reference:System.Windows.Forms.dll /out:"%EXE_FILE%" "%SOURCE_FILE%" >> "%LOG_FILE%" 2>&1

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo **************************************************
    echo ERROR AL COMPILAR
    echo **************************************************
    echo Detalle del error:
    type "%LOG_FILE%"
    echo.
    echo Revise el archivo %LOG_FILE% para mas detalles.
    pause
    exit /b 1
)

echo.
echo Compilacion exitosa! Se ha creado %EXE_FILE%
echo.

if exist "%EXE_FILE%" (
    echo Ejecutando %EXE_FILE%...
    "%EXE_FILE%"
) else (
    echo Error extraño: El compilador reporto exito pero el archivo .exe no aparece.
    echo Verifique su antivirus.
    pause
)
