@echo off
setlocal

:: Nombre del archivo temporal
set "VBS_FILE=%TEMP%\AbrirCaja_Temp_%RANDOM%.vbs"

:: Crear el script VBScript en el archivo temporal
(
echo ' --- Configuracion Inicial ---
echo Dim cashDrawer, DEVICE_NAME
echo DEVICE_NAME = "Caja Registradora"
echo.
echo ' --- Inicializacion del Objeto (Basado en tus instrucciones) ---
echo On Error Resume Next
echo Set cashDrawer = CreateObject("RSDirect.CD1")
echo If Err.Number ^<^> 0 Then
echo     MsgBox "No se pudo crear el objeto 'RSDirect.CD1'. Verifique que el controlador este instalado.", vbCritical, "Error de Controlador"
echo     WScript.Quit
echo End If
echo On Error Goto 0
echo.
echo ' --- Codigo Original ---
echo ' --- Enviar el comando para abrir la caja ---
echo cashDrawer.OpenDrawer^(^)
echo.
echo If Err.Number ^<^> 0 Then
echo     MsgBox "Error al enviar el comando de apertura.", vbCritical, "Error de Comando"
echo Else
echo     MsgBox "Comando de apertura enviado a " ^& DEVICE_NAME ^& ".", vbInformation, "Comando Enviado"
echo End If
echo.
echo ' --- Liberar y cerrar el dispositivo ---
echo cashDrawer.DeviceEnabled = False
echo cashDrawer.ReleaseDevice
echo cashDrawer.Close
echo.
echo Set cashDrawer = Nothing
echo WScript.Quit
) > "%VBS_FILE%"

:: Ejecutar el script
echo Ejecutando script para abrir caja...
cscript //nologo "%VBS_FILE%"

:: Limpiar
del "%VBS_FILE%"
pause
