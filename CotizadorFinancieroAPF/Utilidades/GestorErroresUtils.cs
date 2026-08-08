using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace CotizadorFinancieroAPF.Utilidades
{
    public class GestorErroresUtils
    {
        public const int OK = 1;
        public const int ERROR_SISTEMA = 0;
        public const int DUPLICADO = 2;
        public const int NO_ENCONTRADO = 3;
        public const int EN_USO = 4;

        public static void Ejecutar(Action accion, Action<string, bool> mostrarMensaje)
        {
            try
            {
                accion();
            }
            catch (FormatException)
            {
                mostrarMensaje("El valor ingresado no tiene un formato válido.", true);
            }
            catch (Exception ex)
            {
                // Log interno (puedes cambiarlo por archivo, DB, etc.)
                System.Diagnostics.Debug.WriteLine("Error inesperado: " + ex.ToString());
                mostrarMensaje("Ocurrió un error inesperado.", true);
            }
        }

        public static void ManejarResultadoSP(
            int resultado,
            Action<string, bool> mostrarMensaje,
            Action onSuccess = null,
            string mensajeExito = "Operación realizada correctamente.",
            string mensajeDuplicado = "El registro ya existe.",
            string mensajeError = "Ocurrió un error al procesar la operación.")
        {
            switch (resultado)
            {
                case OK:
                    mostrarMensaje(mensajeExito, false);
                    onSuccess?.Invoke();
                    break;

                case DUPLICADO:
                    mostrarMensaje(mensajeDuplicado, true);
                    break;

                case NO_ENCONTRADO:
                    mostrarMensaje("El registro no fue encontrado.", true);
                    break;

                case EN_USO:
                    mostrarMensaje("No se puede cambiar el estado del registro porque tiene referencias activas.", true);
                    break;

                case ERROR_SISTEMA:
                default:
                    mostrarMensaje(mensajeError, true);
                    break;
            }
        }
    }
}