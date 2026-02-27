using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web;

namespace QL_KHO_HOSO.QuanTri
{
    public class GroupDelete : IHttpHandler
    {
        private readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        public void ProcessRequest(HttpContext context)
        {
            int id = Convert.ToInt32(context.Request["id"]);

            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(
                "DELETE FROM ROLE_GROUP WHERE GROUP_ID=@id", cn))
            {
                cmd.Parameters.AddWithValue("@id", id);
                cn.Open();
                cmd.ExecuteNonQuery();
            }

            context.Response.Write("OK");
        }

        public bool IsReusable => false;
    }
}