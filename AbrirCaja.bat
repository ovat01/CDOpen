@echo off
setlocal

:: Nombre del archivo temporal
set "VBS_FILE=%TEMP%\AbrirCaja_Temp_%RANDOM%.vbs"
set "LOG_FILE=%USERPROFILE%\Desktop\debug_log.txt"

:: Crear el script VBScript en el archivo temporal
(
echo ' --- Configuracion Inicial ---
echo Dim cashDrawer, DEVICE_NAME, objFSO, objLog
echo DEVICE_NAME = "Caja Registradora"
echo Set objFSO = CreateObject("Scripting.FileSystemObject"^)
echo Set objLog = objFSO.CreateTextFile("%LOG_FILE%", True^)
echo.
echo Sub Log(msg^)
echo     objLog.WriteLine Now ^& " - " ^& msg
echo End Sub
echo.
echo Log "Iniciando script..."
echo.
echo ' --- Inicializacion del Objeto ---
echo On Error Resume Next
echo Log "Intentando crear objeto RSDirect.CD1..."
echo Set cashDrawer = CreateObject("RSDirect.CD1"^)
echo.
echo If Err.Number ^<^> 0 Then
echo     Log "Error al crear RSDirect.CD1: " ^& Err.Description
echo     ' Intentar con CD2 si falla CD1
echo     Err.Clear
echo     Log "Intentando crear objeto RSDirect.CD2..."
echo     Set cashDrawer = CreateObject("RSDirect.CD2"^)
echo End If
echo.
echo If Err.Number ^<^> 0 Then
echo     Log "Error al crear RSDirect.CD2: " ^& Err.Description
echo     MsgBox "No se pudo conectar con la caja (CD1 ni CD2). Verifique el archivo de registro en el escritorio.", vbCritical, "Error"
echo     objLog.Close
echo     WScript.Quit
echo End If
echo On Error Goto 0
echo Log "Objeto creado exitosamente."
echo.
echo ' --- Enviar el comando para abrir la caja ---
echo Log "Enviando comando OpenDrawer..."
echo On Error Resume Next
echo cashDrawer.OpenDrawer^(^)
echo.
echo If Err.Number ^<^> 0 Then
echo     Log "Error al ejecutar OpenDrawer: " ^& Err.Description
echo     MsgBox "Error al enviar el comando de apertura.", vbCritical, "Error de Comando"
echo Else
echo     Log "Comando enviado correctamente."
echo     MsgBox "Comando de apertura enviado a " ^& DEVICE_NAME ^& ".", vbInformation, "Comando Enviado"
echo End If
echo.
echo ' --- Liberar y cerrar el dispositivo ---
echo cashDrawer.DeviceEnabled = False
echo cashDrawer.ReleaseDevice
echo cashDrawer.Close
echo Set cashDrawer = Nothing
echo Log "Finalizado."
echo objLog.Close
) > "%VBS_FILE%"

:: Determinar el ejecutable (32-bit vs 64-bit)
:: Muchos drivers de punto de venta son de 32 bits.
:: Si estamos en un sistema de 64 bits, intentamos usar la versión de 32 bits de wscript.
if exist "%SystemRoot%\SysWOW64\wscript.exe" (
    set "WSCRIPT_EXE=%SystemRoot%\SysWOW64\wscript.exe"
    echo Ejecutando en modo 32-bits (SysWOW64)...
) else (
    set "WSCRIPT_EXE=wscript.exe"
    echo Ejecutando en modo estandar...
)

:: Ejecutar el script
"%WSCRIPT_EXE%" "%VBS_FILE%"

:: Limpiar
del "%VBS_FILE%"
exit
