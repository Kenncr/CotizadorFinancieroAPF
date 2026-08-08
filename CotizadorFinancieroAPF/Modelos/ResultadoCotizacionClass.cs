using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using CotizadorFinancieroAPF.Utilidades;

namespace CotizadorFinancieroAPF.Modelos
{
  public class ResultadoCotizacionClass
{
    public decimal InteresBrutoTotal { get; set; }
    public decimal ImpuestoTotal { get; set; }
    public decimal InteresNetoTotal { get; set; }

    public List<DetallePeriodoClass> DetallePeriodos { get; set; }

    public ResultadoCotizacionClass(
        decimal interesBrutoTotal,
        decimal impuestoTotal,
        decimal interesNetoTotal,
        List<DetallePeriodoClass> detallePeriodos)
    {
        InteresBrutoTotal = Math.Round(interesBrutoTotal,2);
        ImpuestoTotal = Math.Round(impuestoTotal,2);
        InteresNetoTotal = Math.Round(interesNetoTotal,2);

        DetallePeriodos = detallePeriodos;
    }
}


}