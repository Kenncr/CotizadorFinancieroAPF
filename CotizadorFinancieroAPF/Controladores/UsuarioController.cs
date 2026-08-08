using System;
using System.Collections;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using CotizadorFinancieroAPF.Modelos;

namespace CotizadorFinancieroAPF.Controladores
{
    public class UsuarioController
    {

        private string connectionString;
      
        public UsuarioController()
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

        public int RegistrarUsuario(UsuarioClass nuevo)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    SqlCommand cmd = new SqlCommand("sp_InsertarUsuario", con);
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@id_rol", 2);
                    cmd.Parameters.AddWithValue("@identificacion", nuevo.Identificacion);
                    cmd.Parameters.AddWithValue("@nombre_usuario", nuevo.Nombre);
                    cmd.Parameters.AddWithValue("@contrasenia", nuevo.Contrasena);
                    cmd.Parameters.AddWithValue("@telefono", nuevo.Telefono);
                    cmd.Parameters.AddWithValue("@correo", nuevo.Correo);

                    // Capturar el RETURN del SP
                    var returnValue = cmd.Parameters.Add("@ReturnVal", SqlDbType.Int);
                    returnValue.Direction = ParameterDirection.ReturnValue;

                    con.Open();
                    cmd.ExecuteNonQuery();

                    int resultado = (int)(returnValue.Value ?? 0);
                    return resultado;

                }
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Error: {ex.Message}");
                Console.WriteLine($"Detalle: {ex.StackTrace}");
                return -1; 
            }
        }

        // Valida el login comparando la contraseña ingresada con la almacenada en la base de datos y devuelve el usuario si es correcto
        public UsuarioClass ValidarLogin(string correo, string pass)
        {
            UsuarioClass usuario = null;
            try
            {
                using (SqlConnection con = new SqlConnection(connectionString))
                {

                    SqlCommand cmd = new SqlCommand("sp_ObtenerUsuarioPorCorreo", con);
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@correo", correo);

                    con.Open();
                    SqlDataReader dr = cmd.ExecuteReader();

                    if (dr.Read())
                    {
                        //Obtenemos la contra encriptada de la DB
                        byte[] passBD = (byte[])dr["contrasenia"];

                        // Pasamos la contraseña ingresada por el mismo proceso de encriptación para compararla con la almacenada en la DB
                        if (VerificarHash(pass, passBD))
                        {
                            usuario = new UsuarioClass
                            {
                                IdUsuario = Convert.ToInt32(dr["id_usuario"]), // Nombre exacto del SQL
                                IdRol = Convert.ToInt32(dr["id_rol"]),
                                Nombre = dr["nombre_usuario"].ToString(),
                                Rol = dr["nombre_rol"].ToString(),
                                Correo = dr["correo"].ToString()
                            };
                        }

                    }
                }
            }
            catch (Exception) { throw; }
            
            return usuario;
        }

        public List<UsuarioClass> ListarUsuarios(int idUsuario)
        {
            List<UsuarioClass> usuarios = new List<UsuarioClass>();
            try
            {
                if (!TienePermiso(idUsuario, PermisosClass.LECTURA))
                {
                    throw new UnauthorizedAccessException("El usuario no tiene permisos para listar usuarios.");
                }

                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    SqlCommand cmd = new SqlCommand("sp_ListarUsuarios", con);
                    cmd.CommandType = CommandType.StoredProcedure;
                    con.Open();
                    SqlDataReader dr = cmd.ExecuteReader();
                    while (dr.Read())
                    {
                        usuarios.Add(new UsuarioClass
                        {
                            IdUsuario = Convert.ToInt32(dr["id_usuario"]),
                            Nombre = dr["nombre_usuario"].ToString(),
                            Identificacion = dr["identificacion"].ToString(),
                            Telefono = dr["telefono"].ToString(),
                            Correo = dr["correo"].ToString(),
                            FechaCreacion = Convert.ToDateTime(dr["fecha_creacion"]),
                            FechaModificacion = dr["fecha_modificacion"] != DBNull.Value ? (DateTime?)Convert.ToDateTime(dr["fecha_modificacion"]) : null,
                            Rol = dr["rol"].ToString(),
                            Estado = Convert.ToBoolean(dr["estado"])
                        });
                    }
                }
            }
            catch (UnauthorizedAccessException) { throw; }
            catch (Exception ex)
            {
                throw new Exception("Error al listar usuarios: " + ex.Message, ex);
            }
            return usuarios;
        }

        public int ActualizarUsuario(UsuarioClass usuario)
        {
            using (SqlConnection con = new SqlConnection(connectionString))
            {
                SqlCommand cmd = new SqlCommand("sp_ActualizarUsuario", con);
                cmd.CommandType = CommandType.StoredProcedure;

                cmd.Parameters.AddWithValue("@id_usuario", usuario.IdUsuario);
                cmd.Parameters.AddWithValue("@id_rol", usuario.IdRol);
                cmd.Parameters.AddWithValue("@nombre_usuario", usuario.Nombre);

                if (!string.IsNullOrEmpty(usuario.Contrasena))
                    cmd.Parameters.AddWithValue("@contrasenia", usuario.Contrasena);
                else
                    cmd.Parameters.AddWithValue("@contrasenia", DBNull.Value);

                var returnValue = cmd.Parameters.Add("@ReturnVal", SqlDbType.Int);
                returnValue.Direction = ParameterDirection.ReturnValue;

                con.Open();
                cmd.ExecuteNonQuery();

                return (int)returnValue.Value;
            }
        }


        public UsuarioClass ObtenerUsuarioPorCorreo(string correo)
        {
            UsuarioClass usuario = null;
            try
            {
                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    SqlCommand cmd = new SqlCommand("sp_ObtenerUsuarioPorCorreo", con);
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@correo", correo);

                    SqlParameter returnValue = new SqlParameter();
                    returnValue.ParameterName = "@ReturnValue";
                    returnValue.SqlDbType = SqlDbType.Int;
                    returnValue.Direction = ParameterDirection.ReturnValue;
                    cmd.Parameters.Add(returnValue);

                    con.Open();
                    SqlDataReader dr = cmd.ExecuteReader();

                    if (dr.Read())
                    {
                        usuario = new UsuarioClass
                        {
                            IdUsuario = Convert.ToInt32(dr["id_usuario"]),
                            IdRol = Convert.ToInt32(dr["id_rol"]),
                            Nombre = dr["nombre_usuario"].ToString(),
                            Identificacion = dr["identificacion"].ToString(),
                            Telefono = dr["telefono"].ToString(),
                            Correo = dr["correo"].ToString(),
                            Estado = Convert.ToBoolean(dr["estado"]),
                            FechaCreacion = Convert.ToDateTime(dr["fecha_creacion"]),
                            FechaModificacion = dr["fecha_modificacion"] != DBNull.Value
                                ? (DateTime?)Convert.ToDateTime(dr["fecha_modificacion"]) 
                                : null
                        };
                    }
                }
            }
            catch (Exception) { throw; }
            return usuario;
        }

        // CAMBIAR ESTADO
        public int CambiarEstadoUsuario(int idUsuario)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                using (SqlCommand cmd = new SqlCommand("sp_EstadoUsuario", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@id_usuario", idUsuario);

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
                throw new Exception("Error de base de datos al cambiar estado del usuario: " + ex.Message, ex);
            }
            catch (Exception ex)
            {
                throw new Exception("Error al cambiar estado del usuario: " + ex.Message, ex);
            }
        }

        public bool TienePermiso(int idUsuario, string permiso)
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            using (SqlCommand cmd = new SqlCommand("sp_UsuarioTienePermiso", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;

                cmd.Parameters.AddWithValue("@id_usuario", idUsuario);
                cmd.Parameters.AddWithValue("@permiso", permiso);

                SqlParameter returnValue = new SqlParameter
                {
                    Direction = ParameterDirection.ReturnValue
                };

                cmd.Parameters.Add(returnValue);

                conn.Open();
                cmd.ExecuteNonQuery();

                return Convert.ToInt32(returnValue.Value) == 1;
            }
        }

        private bool VerificarHash(string passIngresada, byte[] hashBD)
        {
            using (var sha256 = System.Security.Cryptography.SHA256.Create())
            {
                // La contrasenia ingresada se encripta y vemos si coincide con la encriptada obtenida en la DB
                // Usar Unicode para que coincida con el proceso de encriptación al registrar el usuario
                byte[] hashIngresado = sha256.ComputeHash(System.Text.Encoding.UTF8.GetBytes(passIngresada));
                return StructuralComparisons.StructuralEqualityComparer.Equals(hashIngresado, hashBD);
            }
        }

    }
}
