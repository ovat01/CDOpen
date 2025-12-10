@echo off
setlocal

:: Nombre del archivo temporal
set "VBS_FILE=%TEMP%\AbrirCaja_Temp_%RANDOM%.vbs"

:: Crear el script VBScript en el archivo temporal
(
echo ' ------------------------------------------------------------------
echo ' --- VBScript para Abrir Caja Registradora (Cash Drawer)      ---
echo ' --- a traves de OPOS/RSDirect                                 ---
echo ' --- Creado para el dispositivo logico: RSDirect.CD1            ---
echo ' ------------------------------------------------------------------
echo.
echo On Error Resume Next
echo.
echo ' --- Nombre del dispositivo OPOS ---
echo ' Este es el nombre que el sistema usa para comunicarse con el hardware.
echo Const DEVICE_NAME = "RSDirect.CD1"
echo.
echo ' --- Crear el objeto de control de la caja registradora ---
echo Dim cashDrawer
echo Set cashDrawer = CreateObject("OPOS.CashDrawer"^)
echo.
echo If Err.Number ^<^> 0 Then
echo     MsgBox "Error: No se pudieron encontrar los controles OPOS." ^& vbCrLf ^& "Asegurese de que los drivers del TPV (NCR) esten instalados correctamente.", vbCritical, "Error de OPOS"
echo     WScript.Quit
echo End If
echo.
echo ' --- Abrir, reclamar y habilitar el dispositivo ---
echo cashDrawer.Open(DEVICE_NAME^)
echo If Err.Number ^<^> 0 Then
echo     MsgBox "Error al abrir el dispositivo: '" ^& DEVICE_NAME ^& "'." ^& vbCrLf ^& "Verifique que el nombre sea correcto y que el dispositivo este conectado.", vbCritical, "Error de Apertura"
echo     Set cashDrawer = Nothing
echo     WScript.Quit
echo End If
echo.
echo cashDrawer.ClaimDevice(1000^) ' Esperar 1 segundo
echo If Err.Number ^<^> 0 Then
echo     MsgBox "Error al reclamar el dispositivo. ?Esta siendo usado por otro programa?", vbCritical, "Error de Reclamacion"
echo     cashDrawer.Close
echo     Set cashDrawer = Nothing
echo     WScript.Quit
echo End If
echo.
echo cashDrawer.DeviceEnabled = True
echo.
echo ' --- Enviar el comando para abrir la caja ---
echo cashDrawer.OpenDrawer(^)
echo.
echo ' --- Liberar y cerrar el dispositivo ---
echo cashDrawer.DeviceEnabled = False
echo cashDrawer.ReleaseDevice
echo cashDrawer.Close
echo.
echo Set cashDrawer = Nothing
echo WScript.Quit
) > "%VBS_FILE%"

:: Determinar el ejecutable (32-bit vs 64-bit)
:: Muchos drivers OPOS son de 32 bits.
if exist "%SystemRoot%\SysWOW64\wscript.exe" (
    set "WSCRIPT_EXE=%SystemRoot%\SysWOW64\wscript.exe"
) else (
    set "WSCRIPT_EXE=wscript.exe"
)

:: Ejecutar el script
"%WSCRIPT_EXE%" "%VBS_FILE%"

:: Limpiar
del "%VBS_FILE%"
exit
