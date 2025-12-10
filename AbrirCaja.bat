@echo off
setlocal

:: Nombre de los archivos
set "SOURCE_FILE=AbrirCaja.cs"
set "EXE_FILE=AbrirCaja.exe"

:: Si el ejecutable ya existe y es mas reciente que el codigo fuente, ejecutarlo directamente.
:: (Para simplificar, aqui siempre intentamos compilar si no existe, o si se desea forzar recompilacion se puede borrar el exe)

if exist "%EXE_FILE%" (
    echo Ejecutando %EXE_FILE%...
    "%EXE_FILE%"
    goto :EOF
)

echo El archivo ejecutable no existe. Intentando compilar...

:: Buscar el compilador de C# (csc.exe)
:: Buscamos en las ubicaciones estandar del .NET Framework (preferimos v4.0 o superior)
set "CSC_PATH="

if exist "%WINDIR%\Microsoft.NET\Framework\v4.0.30319\csc.exe" (
    set "CSC_PATH=%WINDIR%\Microsoft.NET\Framework\v4.0.30319\csc.exe"
) else if exist "%WINDIR%\Microsoft.NET\Framework\v3.5\csc.exe" (
    set "CSC_PATH=%WINDIR%\Microsoft.NET\Framework\v3.5\csc.exe"
) else if exist "%WINDIR%\Microsoft.NET\Framework\v2.0.50727\csc.exe" (
    set "CSC_PATH=%WINDIR%\Microsoft.NET\Framework\v2.0.50727\csc.exe"
)

if "%CSC_PATH%"=="" (
    echo Error: No se encontro el compilador de C# (csc.exe).
    echo Asegurese de tener instalado .NET Framework.
    pause
    exit /b 1
)

echo Usando compilador: %CSC_PATH%

:: Compilar
:: /target:winexe -> Crea una aplicacion de Windows (sin consola)
:: /platform:x86 -> Fuerza 32-bits (necesario para muchos drivers OPOS/COM)
:: /reference:System.Windows.Forms.dll -> Necesario para MessageBox
"%CSC_PATH%" /target:winexe /platform:x86 /reference:System.Windows.Forms.dll /out:"%EXE_FILE%" "%SOURCE_FILE%"

if %ERRORLEVEL% NEQ 0 (
    echo Error durante la compilacion.
    pause
    exit /b %ERRORLEVEL%
)

echo Compilacion exitosa.
echo Ejecutando %EXE_FILE%...

"%EXE_FILE%"

goto :EOF
