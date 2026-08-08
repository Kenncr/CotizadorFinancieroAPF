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
	
	public class TasaController
	{
		private string connectionString;
        UsuarioController usuarioCtrl = new UsuarioController();

        public TasaController()
		{
			try
			{
				// Busca la cadena llamada "Conexion" en el archivo de configuración
				connectionString = ConfigurationManager.ConnectionStrings["Conexion"].ConnectionString;
			}
			catch (Exception ex)
			{
				throw new Exception("Error al obtener la cadena de conexión: " + ex.Message, ex);
			}
		}

		public TasaClass ObtenerTasa(int idProducto, int idPlazo)
		{
			TasaClass tasa = null;

			try
			{
				// El uso de 'using' asegura que la conexión se cierre automáticamente
				using (SqlConnection conn = new SqlConnection(connectionString))
				using (SqlCommand cmd = new SqlCommand("sp_ObtenerTasaPorProductoYPlazo", conn))
				{
					cmd.CommandType = CommandType.StoredProcedure;

					// Parámetros que espera el SP en SQL Server
					cmd.Parameters.AddWithValue("@id_producto", idProducto);
					cmd.Parameters.AddWithValue("@id_plazo", idPlazo);

                    // Capturar RETURN del SP
                    SqlParameter returnValue = new SqlParameter();
                    returnValue.ParameterName = "@ReturnValue";
                    returnValue.SqlDbType = SqlDbType.Int;
                    returnValue.Direction = ParameterDirection.ReturnValue;
                    cmd.Parameters.Add(returnValue);

                    conn.Open();

                    using (SqlDataReader dr = cmd.ExecuteReader())
                    {
                        // Si el procedimiento devuelve una fila, mapeamos los datos
                        if (dr.Read())
                        {
                            tasa = new TasaClass();

                            // Conversión de tipos de datos de BD a C#
                            tasa.IdTasa = Convert.ToInt32(dr["id_tasa"]);
                            tasa.TasaValor = Convert.ToDecimal(dr["tasa"]);
                        }
                    }
				}
			}
			catch (SqlException ex)
			{
				// Captura errores específicos de SQL (conexión, permisos, etc.)
				throw new Exception("Error de base de datos al obtener tasa: " + ex.Message, ex);
			}
			catch (Exception ex)
			{
				// Captura errores generales de lógica
				throw new Exception("Error al obtener tasa: " + ex.Message, ex);
			}

			return tasa;
		}

        public List<TasaClass> ListarTasas(int idUsuario)
        {
            List<TasaClass> tasas = new List<TasaClass>();

            if (!usuarioCtrl.TienePermiso(idUsuario, PermisosClass.LECTURA))
            {
                throw new UnauthorizedAccessException("El usuario no tiene permisos para listar tasas.");
            }
            try
            {
                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    SqlCommand cmd = new SqlCommand("sp_ListarTasas", con);
                    cmd.CommandType = CommandType.StoredProcedure;
                    con.Open();
                    SqlDataReader dr = cmd.ExecuteReader();
                    while (dr.Read())
                    {
                        tasas.Add(new TasaClass
                        {
                            IdTasa = Convert.ToInt32(dr["id_tasa"]),
                            IdProducto = Convert.ToInt32(dr["id_producto"]),
                            NombreProducto = dr["nombre_producto"].ToString(),
                            IdPlazo = Convert.ToInt32(dr["id_plazo"]),
                            NombrePlazo = dr["plazo"].ToString(),
                            TasaValor = Convert.ToDecimal(dr["tasa"]),
                            Estado = Convert.ToBoolean(dr["estado"])
                        });
                    }
                }
            }
            catch (UnauthorizedAccessException) { throw; }
            catch (Exception ex)
            {
                throw new Exception("Error al listar tasas: " + ex.Message, ex);
            }
            return tasas;
        }

        // OBTENER TASA POR ID
        public TasaClass ObtenerTasaPorId(int id)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    SqlCommand cmd = new SqlCommand("sp_ObtenerTasaPorId", con);
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@id_tasa", id);
                    con.Open();
                    SqlDataReader dr = cmd.ExecuteReader();
                    if (dr.Read())
                    {
                        return new TasaClass
                        {
                            IdTasa = Convert.ToInt32(dr["id_tasa"]),
                            IdProducto = Convert.ToInt32(dr["id_producto"]),
                            NombreProducto = dr["nombre_producto"].ToString(),
                            IdPlazo = Convert.ToInt32(dr["id_plazo"]),
                            NombrePlazo = dr["plazo"].ToString(),
                            TasaValor = Convert.ToDecimal(dr["tasa"]),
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

        public int InsertarTasa(TasaClass tasa)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                using (SqlCommand cmd = new SqlCommand("sp_InsertarTasa", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@id_producto", tasa.IdProducto);
                    cmd.Parameters.AddWithValue("@id_plazo", tasa.IdPlazo);
                    cmd.Parameters.AddWithValue("@tasa", tasa.TasaValor);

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
                throw new Exception("Error de base de datos al insertar tasa: " + ex.Message, ex);
            }
            catch (Exception ex)
            {
                throw new Exception("Error al insertar tasa: " + ex.Message, ex);
            }
        }

        // ACTUALIZAR TASA
        public int ActualizarTasa(TasaClass tasa)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                using (SqlCommand cmd = new SqlCommand("sp_ActualizarTasa", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@id_tasa", tasa.IdTasa);
                    cmd.Parameters.AddWithValue("@id_producto", tasa.IdProducto);
                    cmd.Parameters.AddWithValue("@id_plazo", tasa.IdPlazo);
                    cmd.Parameters.AddWithValue("@tasa", tasa.TasaValor);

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
                throw new Exception("Error de base de datos al actualizar tasa: " + ex.Message, ex);
            }
            catch (Exception ex)
            {
                throw new Exception("Error al actualizar tasa: " + ex.Message, ex);
            }
        }

        // CAMBIAR ESTADO
        public int CambiarEstadoTasa(int idTasa)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                using (SqlCommand cmd = new SqlCommand("sp_EstadoTasa", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@id_tasa", idTasa);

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
                throw new Exception("Error de base de datos al cambiar estado de la tasa: " + ex.Message, ex);
            }
            catch (Exception ex)
            {
                throw new Exception("Error al cambiar estado de la tasa: " + ex.Message, ex);
            }
        }


    }
} 
