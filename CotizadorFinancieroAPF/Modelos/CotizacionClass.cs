using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace CotizadorFinancieroAPF.Modelos
{
    public class CotizacionClass
    {
        public int IdCotizacion { get; set; }
        public int IdTasa { get; set; }
        public int IdImpuesto { get; set; }
        public decimal Monto { get; set; }
        public decimal InteresBruto { get; set; }
        public decimal ImpuestoTotal { get; set; }
        public decimal NetoTotal { get; set; }
        public int IdUsuario { get; set; }
        public string NombreUsuario { get; set; }
        public string NombreProducto { get; set; }
        public int Plazo { get; set; }
        public bool Estado { get; set; }
        public DateTime FechaCreacion { get; set; }
        public DateTime? FechaModificacion { get; set; }
    }
}