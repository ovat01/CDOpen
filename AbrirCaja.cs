using System;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Windows.Forms;

// Este archivo se compila automáticamente mediante AbrirCaja.bat

namespace OpenCashDrawer
{
    class Program
    {
        // Nombre del dispositivo OPOS
        const string DEVICE_NAME = "RSDirect.CD1";

        static void Main(string[] args)
        {
            object cashDrawer = null;
            Type oposType = null;

            try
            {
                // Crear el objeto de control de la caja registradora
                // Equivalente a: Set cashDrawer = CreateObject("OPOS.CashDrawer")
                oposType = Type.GetTypeFromProgID("OPOS.CashDrawer");

                if (oposType == null)
                {
                    MessageBox.Show("Error: No se pudieron encontrar los controles OPOS.\nAsegurese de que los drivers del TPV (NCR) esten instalados correctamente.",
                                    "Error de OPOS", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    return;
                }

                cashDrawer = Activator.CreateInstance(oposType);

                // --- Abrir, reclamar y habilitar el dispositivo ---

                // cashDrawer.Open(DEVICE_NAME)
                try
                {
                    oposType.InvokeMember("Open", BindingFlags.InvokeMethod, null, cashDrawer, new object[] { DEVICE_NAME });
                    // Nota: Verificamos excepciones COM para errores, similar a Err.Number <> 0
                }
                catch (Exception)
                {
                    MessageBox.Show("Error al abrir el dispositivo: '" + DEVICE_NAME + "'.\nVerifique que el nombre sea correcto y que el dispositivo este conectado.",
                                    "Error de Apertura", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    SafeCleanup(oposType, cashDrawer);
                    return;
                }

                // cashDrawer.ClaimDevice(1000)
                try
                {
                    oposType.InvokeMember("ClaimDevice", BindingFlags.InvokeMethod, null, cashDrawer, new object[] { 1000 });
                }
                catch (Exception)
                {
                    MessageBox.Show("Error al reclamar el dispositivo. ¿Esta siendo usado por otro programa?",
                                    "Error de Reclamacion", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    // Intento de cerrar si se abrió
                    try { oposType.InvokeMember("Close", BindingFlags.InvokeMethod, null, cashDrawer, null); } catch { }
                    SafeCleanup(oposType, cashDrawer);
                    return;
                }

                // cashDrawer.DeviceEnabled = True
                oposType.InvokeMember("DeviceEnabled", BindingFlags.SetProperty, null, cashDrawer, new object[] { true });

                // --- Enviar el comando para abrir la caja ---
                // cashDrawer.OpenDrawer()
                oposType.InvokeMember("OpenDrawer", BindingFlags.InvokeMethod, null, cashDrawer, null);

                // --- Liberar y cerrar el dispositivo ---
                // cashDrawer.DeviceEnabled = False
                oposType.InvokeMember("DeviceEnabled", BindingFlags.SetProperty, null, cashDrawer, new object[] { false });

                // cashDrawer.ReleaseDevice
                oposType.InvokeMember("ReleaseDevice", BindingFlags.InvokeMethod, null, cashDrawer, null);

                // cashDrawer.Close
                oposType.InvokeMember("Close", BindingFlags.InvokeMethod, null, cashDrawer, null);
            }
            catch (Exception ex)
            {
                MessageBox.Show("Ocurrio un error inesperado:\n" + ex.Message, "Excepcion", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
            finally
            {
                SafeCleanup(oposType, cashDrawer);
            }
        }

        static void SafeCleanup(Type type, object obj)
        {
            if (obj != null)
            {
                Marshal.ReleaseComObject(obj);
            }
        }
    }
}
