using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace CotizadorFinancieroAPF.Modelos
{
    public class CatalogoRolClass
    {
        public int IdRol { get; set; }

        public string Rol { get; set; }

        public bool Estado { get; set; }

        public List<string> Permisos { get; set; } = new List<string>();

        public DateTime FechaCreacion { get; set; }

        public DateTime? FechaModificacion { get; set; }
    }
}