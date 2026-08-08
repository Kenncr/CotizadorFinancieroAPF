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
    public class PermisosController
    {
        private string connectionString;
        UsuarioController usuarioCtrl = new UsuarioController();
        public PermisosController()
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

        public List<CatalogoPermisosClass> ListarPermisos(int idUsuario)
        {
            List<CatalogoPermisosClass> permisos = new List<CatalogoPermisosClass>();
            try
            {

                if (!usuarioCtrl.TienePermiso(idUsuario, PermisosClass.LECTURA))
                {
                    throw new UnauthorizedAccessException("El usuario no tiene permisos para listar permisos.");
                }

                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    SqlCommand cmd = new SqlCommand("sp_ListarCtgPermisos", con);
                    cmd.CommandType = CommandType.StoredProcedure;
                    con.Open();
                    SqlDataReader dr = cmd.ExecuteReader();
                    while (dr.Read())
                    {
                        permisos.Add(new CatalogoPermisosClass
                        {
                            IdPermiso = Convert.ToInt32(dr["id_permiso"]),
                            Permiso = dr["permiso"].ToString(),
                            FechaCreacion = Convert.ToDateTime(dr["fecha_creacion"]),
                            FechaModificacion = dr["fecha_modificacion"] != DBNull.Value ? (DateTime?)Convert.ToDateTime(dr["fecha_modificacion"]) : null,
                            Estado = Convert.ToBoolean(dr["estado"]),
                        });
                    }
                }
            }
            catch (UnauthorizedAccessException) { throw; }
            catch (Exception ex)
            {
                throw new Exception("Error al listar permisos: " + ex.Message, ex);
            }
            return permisos;
        }
    }
}
