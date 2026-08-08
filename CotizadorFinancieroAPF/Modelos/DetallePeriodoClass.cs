using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace CotizadorFinancieroAPF.Modelos
{
    public class DetallePeriodoClass
    {
        public int NumeroPeriodo { get; set; }

        public decimal InteresBruto { get; set; }

        public decimal Impuesto { get; set; }

        public decimal InteresNeto { get; set; }

        public DetallePeriodoClass(int numeroPeriodo,
                                   decimal interesBruto,
                                   decimal impuesto,
                                   decimal interesNeto)
        {
            NumeroPeriodo = numeroPeriodo;

            InteresBruto = Math.Round(interesBruto, 2);
            Impuesto = Math.Round(impuesto, 2);
            InteresNeto = Math.Round(interesNeto, 2);
        }
    }
}