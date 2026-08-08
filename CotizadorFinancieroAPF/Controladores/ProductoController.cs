using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using CotizadorFinancieroAPF.Modelos;

namespace CotizadorFinancieroAPF.Controladores
{
    public class ProductoController
    {
        private string connectionString;
        UsuarioController usuarioCtrl = new UsuarioController();
        public ProductoController()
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

        // INSERTAR PRODUCTO
        public int InsertarProducto(ProductoClass producto)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                using (SqlCommand cmd = new SqlCommand("sp_InsertarProducto", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@id_moneda", producto.IdMoneda);
                    cmd.Parameters.AddWithValue("@nombre_producto", producto.Nombre);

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
                throw new Exception("Error de base de datos al insertar producto: " + ex.Message, ex);
            }
            catch (Exception ex)
            {
                throw new Exception("Error al insertar producto: " + ex.Message, ex);
            }
        }

        // ACTUALIZAR PRODUCTO
        public int ActualizarProducto(ProductoClass producto)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                using (SqlCommand cmd = new SqlCommand("sp_ActualizarProducto", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@id_producto", producto.IdProducto);
                    cmd.Parameters.AddWithValue("@nombre_producto", producto.Nombre);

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
                throw new Exception("Error de base de datos al actualizar producto: " + ex.Message, ex);
            }
            catch (Exception ex)
            {
                throw new Exception("Error al actualizar producto: " + ex.Message, ex);
            }
        }

        // CAMBIAR ESTADO PRODUCTO
        public int CambiarEstadoProducto(int idProducto)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                using (SqlCommand cmd = new SqlCommand("sp_EstadoProducto", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@id_producto", idProducto);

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
                throw new Exception("Error de base de datos al cambiar estado del producto: " + ex.Message, ex);
            }
            catch (Exception ex)
            {
                throw new Exception("Error al cambiar estado del producto: " + ex.Message, ex);
            }
        }

        // LISTAR PRODUCTOS

        //Para uso publico

        public List<ProductoClass> ListarProductos()
        {
            return ObtenerProductosDeDB();
        }

        // Para uso administrativo
        public List<ProductoClass> ListarProductos(int idUsuario)
        {
            if (!usuarioCtrl.TienePermiso(idUsuario, PermisosClass.LECTURA))
            {
                throw new UnauthorizedAccessException("El usuario no tiene permisos para listar productos.");
            }
            return ObtenerProductosDeDB();
        }

        public List<ProductoClass> ObtenerProductosDeDB()
        {
            List<ProductoClass> productos = new List<ProductoClass>();
            try
            {
               
                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    SqlCommand cmd = new SqlCommand("sp_ListarProductos", con);
                    cmd.CommandType = CommandType.StoredProcedure;
                    con.Open();
                    SqlDataReader dr = cmd.ExecuteReader();
                    while (dr.Read())
                    {
                        productos.Add(new ProductoClass
                        {
                            IdProducto = Convert.ToInt32(dr["id_producto"]),
                            Nombre = dr["nombre_producto"].ToString(),
                            Moneda = dr["moneda"].ToString(),
                            Estado = Convert.ToBoolean(dr["estado"]),
                        });
                    }
                }
            }
            catch (UnauthorizedAccessException) { throw; }
            catch (Exception ex)
            {
                throw new Exception("Error al listar productos: " + ex.Message, ex);
            }
            return productos;
        }

        // OBTENER PRODUCTO POR ID
        public ProductoClass ObtenerProductoPorId(int id)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    SqlCommand cmd = new SqlCommand("sp_ObtenerProductoPorId", con);
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@id_producto", id);
                    con.Open();
                    SqlDataReader dr = cmd.ExecuteReader();
                    if (dr.Read())
                    {
                        return new ProductoClass
                        {
                            IdProducto = Convert.ToInt32(dr["id_producto"]),
                            IdMoneda = Convert.ToInt32(dr["id_moneda"]),
                            Nombre = dr["nombre_producto"].ToString(),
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