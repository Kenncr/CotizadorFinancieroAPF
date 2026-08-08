using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using CotizadorFinancieroAPF.Modelos;

namespace CotizadorFinancieroAPF.Controladores
{
    public class PlazoController
    {

        private string connectionString;
        UsuarioController usuarioCtrl = new UsuarioController();

        public PlazoController()
        {
            // Obtener la cadena de conexión desde Web.config
         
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

        // Para uso público
        public List<CatalogoPlazoClass> ListarPlazos()
        {
            return ObtenerPlazosDeDB();
        }

        // Para uso administrativo
        public List<CatalogoPlazoClass> ListarPlazos(int idUsuario)
        {
            if (!usuarioCtrl.TienePermiso(idUsuario, PermisosClass.LECTURA))
            {
                throw new UnauthorizedAccessException("El usuario no tiene permisos para listar plazos.");
            }
            return ObtenerPlazosDeDB();
        }

        public List<CatalogoPlazoClass> ObtenerPlazosDeDB()
        {
            List<CatalogoPlazoClass> lista = new List<CatalogoPlazoClass>();

            try
            {

                using (SqlConnection conn = new SqlConnection(connectionString))
                using (SqlCommand cmd = new SqlCommand("sp_ListarCtgPlazos", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    conn.Open();

                    using (SqlDataReader dr = cmd.ExecuteReader())
                    {
                        while (dr.Read())
                        {
                            lista.Add(new CatalogoPlazoClass
                            {
                                IdPlazo = Convert.ToInt32(dr["id_plazo"]),
                                Plazo = Convert.ToInt32(dr["plazo"]),
                                UnidadPlazo = Convert.ToChar(dr["unidad"]),
                                Estado = Convert.ToBoolean(dr["estado"]),
                            });
                        }
                    }
                }
            }
            catch (UnauthorizedAccessException) { throw; }
            catch (Exception ex)
            {
                throw new Exception("Error al listar plazos: " + ex.Message, ex);
            }

            return lista;
        }



        public CatalogoPlazoClass ObtenerPlazoPorId(int id)
        {
            CatalogoPlazoClass plazo = null;

            using (SqlConnection conn = new SqlConnection(connectionString))
            using (SqlCommand cmd = new SqlCommand("sp_ObtenerCtgPlazoPorId", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@id_plazo", id);

                // Capturar RETURN del SP
                SqlParameter returnValue = new SqlParameter();
                returnValue.ParameterName = "@ReturnValue";
                returnValue.SqlDbType = SqlDbType.Int;
                returnValue.Direction = ParameterDirection.ReturnValue;
                cmd.Parameters.Add(returnValue);

                conn.Open();

                using (SqlDataReader dr = cmd.ExecuteReader())
                {
                    if (dr.Read())
                    {
                        plazo = new CatalogoPlazoClass
                        {
                            IdPlazo = Convert.ToInt32(dr["id_plazo"]),
                            Plazo = Convert.ToInt32(dr["plazo"]),
                            UnidadPlazo = Convert.ToChar(dr["unidad"])
                        };
                    }
                    // reader closed by using
                }

                int codigoRetorno = returnValue.Value != DBNull.Value ? Convert.ToInt32(returnValue.Value) : 0;
                if (codigoRetorno == 3)
                    return null;
            }

            return plazo;
        }

        public int InsertarPlazo(CatalogoPlazoClass plazo)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                using (SqlCommand cmd = new SqlCommand("sp_InsertarCtgPlazo", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@plazo", plazo.Plazo);
                    cmd.Parameters.AddWithValue("@unidad", plazo.UnidadPlazo);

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
                throw new Exception("Error de base de datos al insertar plazo: " + ex.Message, ex);
            }
            catch (Exception ex)
            {
                throw new Exception("Error al insertar plazo: " + ex.Message, ex);
            }
        }

        // ACTUALIZAR PLAZO
        public int ActualizarPlazo(CatalogoPlazoClass plazo)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                using (SqlCommand cmd = new SqlCommand("sp_ActualizarCtgPlazo", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@id_plazo", plazo.IdPlazo);
                    cmd.Parameters.AddWithValue("@plazo", plazo.Plazo);
                    cmd.Parameters.AddWithValue("@unidad", plazo.UnidadPlazo);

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
                throw new Exception("Error de base de datos al actualizar plazo: " + ex.Message, ex);
            }
            catch (Exception ex)
            {
                throw new Exception("Error al actualizar plazo: " + ex.Message, ex);
            }
        }

        // CAMBIAR ESTADO
        public int CambiarEstadoPlazo(int idPlazo)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                using (SqlCommand cmd = new SqlCommand("sp_EstadoCtgPlazo", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@id_plazo", idPlazo);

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
                throw new Exception("Error de base de datos al cambiar estado del plazo: " + ex.Message, ex);
            }
            catch (Exception ex)
            {
                throw new Exception("Error al cambiar estado del plazo: " + ex.Message, ex);
            }
        }
    }
}
