<%@ WebHandler Language="C#" Class="RoleGroupSave" %>

using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web;

public class RoleGroupSave : IHttpHandler
{
    public void ProcessRequest(HttpContext context)
    {
        string cnn = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        int id = 0;
        int.TryParse(context.Request["id"], out id);

        string code = context.Request["code"];
        string name = context.Request["name"];

        using (SqlConnection cn = new SqlConnection(cnn))
        using (SqlCommand cmd = new SqlCommand())
        {
            cmd.Connection = cn;

            if (id == 0)
            {
                cmd.CommandText = "INSERT INTO ROLE_GROUP(GROUP_CODE,GROUP_NAME) VALUES(@c,@n)";
            }
            else
            {
                cmd.CommandText = "UPDATE ROLE_GROUP SET GROUP_CODE=@c,GROUP_NAME=@n WHERE GROUP_ID=@id";
                cmd.Parameters.AddWithValue("@id", id);
            }

            cmd.Parameters.AddWithValue("@c", code);
            cmd.Parameters.AddWithValue("@n", name);

            cn.Open();
            cmd.ExecuteNonQuery();
        }

        context.Response.Write("ok");
    }

    public bool IsReusable => false;
}
