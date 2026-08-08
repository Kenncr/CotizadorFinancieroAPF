using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using CotizadorFinancieroAPF.Modelos;

namespace CotizadorFinancieroAPF.Controladores
{
    public class ImpuestoController
    {
        private string connectionString;
        UsuarioController usuarioCtrl = new UsuarioController();
        public ImpuestoController()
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

        // INSERTAR IMPUESTO
        public int InsertarImpuesto(CatalogoImpuestoClass impuesto)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                using (SqlCommand cmd = new SqlCommand("sp_InsertarCtgImpuesto", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@impuesto", impuesto.Impuesto);


                    // capturar RETURN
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
                throw new Exception("Error de base de datos al insertar impuesto: " + ex.Message, ex);
            }
            catch (Exception ex)
            {
                throw new Exception("Error al insertar impuesto: " + ex.Message, ex);
            }
        }

        // ACTUALIZAR IMPUESTO
        public int ActualizarImpuesto(CatalogoImpuestoClass impuesto)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                using (SqlCommand cmd = new SqlCommand("sp_ActualizarCtgImpuesto", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@id_impuesto", impuesto.IdImpuesto);
                    cmd.Parameters.AddWithValue("@impuesto", impuesto.Impuesto);
             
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
                throw new Exception("Error de base de datos al actualizar impuesto: " + ex.Message, ex);
            }
            catch (Exception ex)
            {
                throw new Exception("Error al actualizar impuesto: " + ex.Message, ex);
            }
        }

        // CAMBIAR ESTADO
        public int CambiarEstadoImpuesto(int idImpuesto)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                using (SqlCommand cmd = new SqlCommand("sp_EstadoCtgImpuesto", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@id_impuesto", idImpuesto);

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
                throw new Exception("Error de base de datos al cambiar estado del impuesto: " + ex.Message, ex);
            }
            catch (Exception ex)
            {
                throw new Exception("Error al cambiar estado del impuesto: " + ex.Message, ex);
            }
        }

        // LISTAR IMPUESTOS
        // Para uso público
        public List<CatalogoImpuestoClass> ListarImpuestos()
        {
            return ObtenerImpuestosDeDB();
        }

        // Para uso administrativo
        public List<CatalogoImpuestoClass> ListarImpuestos(int idUsuario)
        {
            if (!usuarioCtrl.TienePermiso(idUsuario, PermisosClass.LECTURA))
                throw new UnauthorizedAccessException("El usuario no tiene permisos para listar impuestos.");

            return ObtenerImpuestosDeDB();
        }

        private List<CatalogoImpuestoClass> ObtenerImpuestosDeDB()
        {
            List<CatalogoImpuestoClass> impuestos = new List<CatalogoImpuestoClass>();
            try
            {
                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    SqlCommand cmd = new SqlCommand("sp_ListarCtgImpuestos", con);
                    cmd.CommandType = CommandType.StoredProcedure;
                    con.Open();
                    SqlDataReader dr = cmd.ExecuteReader();
                    while (dr.Read())
                    {
                        impuestos.Add(new CatalogoImpuestoClass
                        {
                            IdImpuesto = Convert.ToInt32(dr["id_impuesto"]),
                            Impuesto = Convert.ToDecimal(dr["impuesto"]),
                            FechaCreacion = Convert.ToDateTime(dr["fecha_creacion"]),
                            FechaModificacion = dr["fecha_modificacion"] != DBNull.Value
                                ? (DateTime?)Convert.ToDateTime(dr["fecha_modificacion"]) : null,
                            Estado = Convert.ToBoolean(dr["estado"]),
                        });
                    }
                }
            }
            catch (Exception ex)
            {
                throw new Exception("Error al listar impuestos: " + ex.Message, ex);
            }
            return impuestos;
        }

        // OBTENER IMPUESTO POR ID
        public CatalogoImpuestoClass ObtenerImpuestoPorId(int id)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    SqlCommand cmd = new SqlCommand("sp_ObtenerCtgImpuestoPorId", con);
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@id_impuesto", id);
                    con.Open();
                    SqlDataReader dr = cmd.ExecuteReader();
                    if (dr.Read())
                    {
                        return new CatalogoImpuestoClass
                        {
                            IdImpuesto = Convert.ToInt32(dr["id_impuesto"]),
                            Impuesto = Convert.ToDecimal(dr["impuesto"]),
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