<%@ WebHandler Language="C#" Class="QL_KHO_HOSO.QuanTri.GetMyPermission" %>

using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web;
using System.Web.SessionState;
using System.Collections.Generic;
using System.Web.Script.Serialization;

namespace QL_KHO_HOSO.QuanTri
{
    public class GetMyPermission : IHttpHandler, IRequiresSessionState
    {
        private readonly string _connectionString =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        public void ProcessRequest(HttpContext context)
        {
            context.Response.ContentType = "application/json";

            // CHECK SESSION
            if (context.Session == null || context.Session["USER_ID"] == null)
            {
                context.Response.Write("[]");
                return;
            }

            int userId = Convert.ToInt32(context.Session["USER_ID"]);

            List<object> result = new List<object>();

            using (SqlConnection connection = new SqlConnection(_connectionString))
            {
                using (SqlCommand command = new SqlCommand(@"
                    SELECT DISTINCT
                        gp.PERMISSION_ID,
                        gdp.DONVI_ID
                    FROM ROLE_GROUP_USER rgu
                    LEFT JOIN GROUP_PERMISSION gp
                        ON rgu.GROUP_ID = gp.GROUP_ID
                    LEFT JOIN GROUP_DONVI_PERMISSION gdp
                        ON rgu.GROUP_ID = gdp.GROUP_ID
                    WHERE rgu.USER_ID = @UserId
                ", connection))
                {
                    command.Parameters.AddWithValue("@UserId", userId);
                    connection.Open();

                    using (SqlDataReader reader = command.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            result.Add(new
                            {
                                permissionId = reader["PERMISSION_ID"] == DBNull.Value
                                    ? 0
                                    : Convert.ToInt32(reader["PERMISSION_ID"]),

                                donviId = reader["DONVI_ID"] == DBNull.Value
                                    ? 0
                                    : Convert.ToInt32(reader["DONVI_ID"])
                            });
                        }
                    }
                }
            }

            JavaScriptSerializer serializer = new JavaScriptSerializer();
            string json = serializer.Serialize(result);

            context.Response.Write(json);
        }

        public bool IsReusable => false;
    }
}