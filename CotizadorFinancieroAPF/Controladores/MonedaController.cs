using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using CotizadorFinancieroAPF.Modelos;

namespace CotizadorFinancieroAPF.Controladores
{
    public class MonedaController
    {
        private string connectionString;
        UsuarioController usuarioCtrl = new UsuarioController();
        public MonedaController()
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

        public List<CatalogoMonedaClass> ListarMonedas(int idUsuario)
        {
            List<CatalogoMonedaClass> monedas = new List<CatalogoMonedaClass>();
            try
            {

                if (!usuarioCtrl.TienePermiso(idUsuario, PermisosClass.LECTURA))
                {
                    throw new UnauthorizedAccessException("El usuario no tiene permisos para listar monedas.");
                }

                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    SqlCommand cmd = new SqlCommand("sp_ListarCtgMonedas", con);
                    cmd.CommandType = CommandType.StoredProcedure;
                    con.Open();
                    SqlDataReader dr = cmd.ExecuteReader();
                    while (dr.Read())
                    {
                        monedas.Add(new CatalogoMonedaClass
                        {
                            IdMoneda= Convert.ToInt32(dr["id_moneda"]),
                            Moneda = dr["moneda"].ToString(),
                            Estado = Convert.ToBoolean(dr["estado"]),
                        });
                    }
                }
            }
            catch (UnauthorizedAccessException) { throw; }
            catch (Exception ex)
            {
                throw new Exception("Error al listar monedas: " + ex.Message, ex);
            }
            return monedas;
        }

        public int InsertarMoneda(CatalogoMonedaClass moneda)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                using (SqlCommand cmd = new SqlCommand("sp_InsertarCtgMoneda", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@moneda", moneda.Moneda);


                    // capturar RETURN
                    SqlParameter retorno = new SqlParameter();
                    retorno.ParameterName = "@ReturnValue";
                    retorno.SqlDbType = SqlDbType.Int;
                    retorno.Direction = ParameterDirection.ReturnValue;

                    cmd.Parameters.Add(retorno);

                    conn.Open();
                    cmd.ExecuteNonQuery();

                    return Convert.ToInt32(retorno.Value);
                }
            }
            catch (SqlException ex)
            {
                throw new Exception("Error de base de datos al insertar moneda: " + ex.Message, ex);
            }
            catch (Exception ex)
            {
                throw new Exception("Error al insertar moneda: " + ex.Message, ex);
            }
        }

        // ACTUALIZAR MONEDA
        public int ActualizarMoneda(CatalogoMonedaClass moneda)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                using (SqlCommand cmd = new SqlCommand("sp_ActualizarCtgMoneda", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@id_moneda", moneda.IdMoneda);
                    cmd.Parameters.AddWithValue("@moneda", moneda.Moneda);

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
                throw new Exception("Error de base de datos al actualizar moneda: " + ex.Message, ex);
            }
            catch (Exception ex)
            {
                throw new Exception("Error al actualizar moneda: " + ex.Message, ex);
            }
        }

        // CAMBIAR ESTADO
        public int CambiarEstadoMoneda(int idMoneda)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                using (SqlCommand cmd = new SqlCommand("sp_EstadoCtgMoneda", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@id_moneda", idMoneda);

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
                throw new Exception("Error de base de datos al cambiar estado de la moneda: " + ex.Message, ex);
            }
            catch (Exception ex)
            {
                throw new Exception("Error al cambiar estado de la moneda: " + ex.Message, ex);
            }
        }

        // OBTENER MONEDA POR ID
        public CatalogoMonedaClass ObtenerMonedaPorId(int id)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    SqlCommand cmd = new SqlCommand("sp_ObtenerCtgMonedaPorId", con);
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@id_moneda", id);
                    con.Open();
                    SqlDataReader dr = cmd.ExecuteReader();
                    if (dr.Read())
                    {
                        return new CatalogoMonedaClass
                        {
                            IdMoneda = Convert.ToInt32(dr["id_moneda"]),
                            Moneda = dr["moneda"].ToString(),
                            FechaCreacion = Convert.ToDateTime(dr["fecha_creacion"]),
                            FechaModificacion = dr["fecha_modificacion"] != DBNull.Value ? (DateTime?)Convert.ToDateTime(dr["fecha_modificacion"]) : null,
                            Estado = Convert.ToBoolean(dr["estado"]),
                        };
                    }
                }
            }
            catch (Exception) { throw; }
            return null;
        }


    }
}