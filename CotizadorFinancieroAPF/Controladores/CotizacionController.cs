using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using CotizadorFinancieroAPF.Modelos;

namespace CotizadorFinancieroAPF.Controladores
{
	public class CotizacionController
	{

        private string connectionString;
        UsuarioController usuarioCtrl = new UsuarioController();
        public CotizacionController()
        {
            try
            {
                connectionString = ConfigurationManager
                    .ConnectionStrings["Conexion"].ConnectionString;
            }
            catch (Exception ex)
            {
                throw new Exception("Error al obtener la cadena de conexión: " + ex.Message, ex);
            }
        }

        public int InsertarCotizacion(CotizacionClass cotizacion)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    SqlCommand cmd = new SqlCommand("sp_InsertarCotizacion", conn);
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@id_tasa", cotizacion.IdTasa);
                    cmd.Parameters.AddWithValue("@id_impuesto", cotizacion.IdImpuesto);
                    cmd.Parameters.AddWithValue("@monto", cotizacion.Monto);
                    cmd.Parameters.AddWithValue("@interes_bruto_total", cotizacion.InteresBruto);
                    cmd.Parameters.AddWithValue("@impuesto_total", cotizacion.ImpuestoTotal);
                    cmd.Parameters.AddWithValue("@neto_total", cotizacion.NetoTotal);
                    cmd.Parameters.AddWithValue("@id_usuario", cotizacion.IdUsuario);

                    SqlParameter returnValue = new SqlParameter();
                    returnValue.Direction = ParameterDirection.ReturnValue;
                    cmd.Parameters.Add(returnValue);

                    conn.Open();
                    cmd.ExecuteNonQuery();

                    return Convert.ToInt32(returnValue.Value);
                }
            }
            catch (Exception ex)
            {
                throw new Exception("Error en CotizacionController: " + ex.Message);
            }
        }

        public List<CotizacionClass> ListarCotizaciones(int idUsuario)
        {
            List<CotizacionClass> cotizaciones = new List<CotizacionClass>();
            try
            {

                if (!usuarioCtrl.TienePermiso(idUsuario, PermisosClass.LECTURA))
                {
                    throw new UnauthorizedAccessException("El usuario no tiene permisos para listar cotizaciones.");
                }

                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    SqlCommand cmd = new SqlCommand("sp_ListarCotizaciones", con);
                    cmd.CommandType = CommandType.StoredProcedure;
                    con.Open();
                    SqlDataReader dr = cmd.ExecuteReader();
                    while (dr.Read())
                    {
                        cotizaciones.Add(new CotizacionClass
                        {
                            IdCotizacion = Convert.ToInt32(dr["id_cotizacion"]),
                            NombreUsuario = dr["nombre_usuario"].ToString(),
                            Monto = Convert.ToDecimal(dr["monto"]),
                            InteresBruto = Convert.ToDecimal(dr["interes_bruto_total"]),
                            ImpuestoTotal = Convert.ToDecimal(dr["impuesto_total"]),
                            NombreProducto = dr["nombre_producto"].ToString(),
                            Plazo = Convert.ToInt32(dr["plazo"]),
                            NetoTotal = Convert.ToDecimal(dr["neto_total"]),
                            FechaCreacion = Convert.ToDateTime(dr["fecha_creacion"]),
                            FechaModificacion = dr["fecha_modificacion"] != DBNull.Value
                                                ? (DateTime?)Convert.ToDateTime(dr["fecha_modificacion"])
                                                : null,
                            Estado = Convert.ToBoolean(dr["estado"]),
                        });
                    }
                }
            }
            catch (UnauthorizedAccessException) { throw; }
            catch (Exception ex)
            {
                throw new Exception("Error al listar cotizaciones: " + ex.Message, ex);
            }
            return cotizaciones;
        }

        // ACTUALIZAR COTIZACION
        public int ActualizarCotizacion(CotizacionClass cotizacion)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                using (SqlCommand cmd = new SqlCommand("sp_ActualizarCotizacion", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@id_cotizacion", cotizacion.IdCotizacion);
                    cmd.Parameters.AddWithValue("@id_usuario", cotizacion.IdUsuario);
                    cmd.Parameters.AddWithValue("@id_tasa", cotizacion.IdTasa);
                    cmd.Parameters.AddWithValue("@id_impuesto", cotizacion.IdImpuesto);
                    cmd.Parameters.AddWithValue("@monto", cotizacion.Monto);
                    cmd.Parameters.AddWithValue("@interes_bruto_total", cotizacion.InteresBruto);
                    cmd.Parameters.AddWithValue("@impuesto_total", cotizacion.ImpuestoTotal);
                    cmd.Parameters.AddWithValue("@neto_total", cotizacion.NetoTotal);

                    SqlParameter returnValue = new SqlParameter();
                    returnValue.ParameterName = "@ReturnValue";
                    returnValue.SqlDbType = SqlDbType.Int;
                    returnValue.Direction = ParameterDirection.ReturnValue;

                    cmd.Parameters.Add(returnValue);

                    conn.Open();
                    cmd.ExecuteNonQuery();

                    return Convert.ToInt32(returnValue.Value);
                }
            }
            catch (SqlException ex)
            {
                throw new Exception("Error de base de datos al actualizar cotización: " + ex.Message, ex);
            }
            catch (Exception ex)
            {
                throw new Exception("Error al actualizar cotización: " + ex.Message, ex);
            }
        }

        // CAMBIAR ESTADO
        public int CambiarEstadoCotizacion(int idCotizacion)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                using (SqlCommand cmd = new SqlCommand("sp_EstadoCotizacion", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@id_cotizacion", idCotizacion);

                    SqlParameter returnValue = new SqlParameter();
                    returnValue.ParameterName = "@ReturnValue";
                    returnValue.SqlDbType = SqlDbType.Int;
                    returnValue.Direction = ParameterDirection.ReturnValue;

                    cmd.Parameters.Add(returnValue);

                    conn.Open();
                    cmd.ExecuteNonQuery();

                    return Convert.ToInt32(returnValue.Value);
                }
            }
            catch (SqlException ex)
            {
                throw new Exception("Error de base de datos al cambiar estado de la cotización: " + ex.Message, ex);
            }
            catch (Exception ex)
            {
                throw new Exception("Error al cambiar estado de la cotización: " + ex.Message, ex);
            }
        }
    }
}
