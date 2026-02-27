<%@ WebHandler Language="C#" Class="QL_KHO_HOSO.QuanTri.GroupForm" %>

using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web;
using System.Web.SessionState;

namespace QL_KHO_HOSO.QuanTri
{
    public class GroupForm : IHttpHandler, IRequiresSessionState
    {
        private readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        public void ProcessRequest(HttpContext context)
        {
            context.Response.ContentType = "application/json";

            string action = context.Request["action"];
            string groupName = context.Request["groupName"];

            if (string.IsNullOrWhiteSpace(action))
            {
                context.Response.Write("{\"success\":false}");
                return;
            }

            using (SqlConnection cn = new SqlConnection(_cnn))
            {
                cn.Open();

                if (action == "add")
                {
                    if (string.IsNullOrWhiteSpace(groupName))
                    {
                        context.Response.Write("{\"success\":false}");
                        return;
                    }

                    using (SqlCommand cmd = new SqlCommand(@"
                        INSERT INTO ROLE_GROUP (GROUP_NAME)
                        VALUES (@name)
                    ", cn))
                    {
                        cmd.Parameters.AddWithValue("@name", groupName.Trim());
                        cmd.ExecuteNonQuery();
                    }

                    context.Response.Write("{\"success\":true}");
                }
                else if (action == "edit")
                {
                    if (!int.TryParse(context.Request["groupId"], out int groupId))
                    {
                        context.Response.Write("{\"success\":false}");
                        return;
                    }

                    using (SqlCommand cmd = new SqlCommand(@"
                        UPDATE ROLE_GROUP
                        SET GROUP_NAME = @name
                        WHERE GROUP_ID = @id
                    ", cn))
                    {
                        cmd.Parameters.AddWithValue("@name", groupName.Trim());
                        cmd.Parameters.AddWithValue("@id", groupId);
                        cmd.ExecuteNonQuery();
                    }

                    context.Response.Write("{\"success\":true}");
                }
                else
                {
                    context.Response.Write("{\"success\":false}");
                }
            }
        }

        public bool IsReusable => false;
    }
}