<%@ WebHandler Language="C#" Class="RoleGroupAction" %>

using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;

public class RoleGroupAction : IHttpHandler
{
    private readonly string _cnn =
        ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

    public void ProcessRequest(HttpContext context)
    {
        context.Response.ContentType = "application/json";

        string action = context.Request["action"];

        switch (action)
        {
            case "create":
                CreateGroup(context);
                break;

            case "save":
                SaveGroup(context);
                break;

            case "delete":
                DeleteGroup(context);
                break;

            case "save_permission":
                SavePermission(context);
                break;

            case "save_user":
                SaveUser(context);
                break;
        }

        context.Response.Write("{\"ok\":true}");
    }

    // ================= CREATE GROUP =================
    private void CreateGroup(HttpContext context)
    {
        string code = context.Request["code"] ?? "";
        string name = context.Request["name"] ?? "";

        using (SqlConnection cn = new SqlConnection(_cnn))
        using (SqlCommand cmd = new SqlCommand(
            "INSERT INTO ROLE_GROUP(GROUP_CODE, GROUP_NAME) VALUES(@c,@n)", cn))
        {
            cmd.Parameters.AddWithValue("@c", code.Trim());
            cmd.Parameters.AddWithValue("@n", name.Trim());

            cn.Open();
            cmd.ExecuteNonQuery();
        }
    }

    // ================= SAVE GROUP (INSERT / UPDATE) =================
    private void SaveGroup(HttpContext context)
    {
        int id = 0;
        int.TryParse(context.Request["id"], out id);

        string code = context.Request["code"] ?? "";
        string name = context.Request["name"] ?? "";

        using (SqlConnection cn = new SqlConnection(_cnn))
        using (SqlCommand cmd = new SqlCommand())
        {
            cmd.Connection = cn;

            if (id == 0)
            {
                cmd.CommandText =
                    "INSERT INTO ROLE_GROUP(GROUP_CODE, GROUP_NAME) VALUES(@c,@n)";
            }
            else
            {
                cmd.CommandText =
                    "UPDATE ROLE_GROUP SET GROUP_CODE=@c, GROUP_NAME=@n WHERE GROUP_ID=@id";
                cmd.Parameters.AddWithValue("@id", id);
            }

            cmd.Parameters.AddWithValue("@c", code.Trim());
            cmd.Parameters.AddWithValue("@n", name.Trim());

            cn.Open();
            cmd.ExecuteNonQuery();
        }
    }

    // ================= DELETE GROUP =================
    private void DeleteGroup(HttpContext context)
    {
        int gid;
        if (!int.TryParse(context.Request["id"], out gid))
            return;

        using (SqlConnection cn = new SqlConnection(_cnn))
        {
            cn.Open();

            using (SqlTransaction tran = cn.BeginTransaction())
            {
                                        new SqlCommand(
                        "DELETE FROM GROUP_KHO_PERMISSION WHERE GROUP_ID=@g",
                        cn, tran)
                        {
                            Parameters = { new SqlParameter("@g", gid) }
                        }.ExecuteNonQuery();

                new SqlCommand("DELETE FROM ROLE_GROUP_USER WHERE GROUP_ID=@g", cn, tran)
                {
                    Parameters = { new SqlParameter("@g", gid) }
                }.ExecuteNonQuery();

                new SqlCommand("DELETE FROM ROLE_GROUP WHERE GROUP_ID=@g", cn, tran)
                {
                    Parameters = { new SqlParameter("@g", gid) }
                }.ExecuteNonQuery();

                tran.Commit();
            }
        }
    }

    // ================= SAVE PERMISSION =================
    private void SavePermission(HttpContext context)
    {
        int gid;
        if (!int.TryParse(context.Request["gid"], out gid))
            return;

        string rolesRaw = context.Request["roles"] ?? "";

        using (SqlConnection cn = new SqlConnection(_cnn))
        {
            cn.Open();

            using (SqlTransaction tran = cn.BeginTransaction())
            {
                // XÓA CŨ
                new SqlCommand("DELETE FROM ROLE_GROUP_PERMISSION WHERE GROUP_ID=@g", cn, tran)
                {
                    Parameters = { new SqlParameter("@g", gid) }
                }.ExecuteNonQuery();

                // LỌC TRÙNG
                var roles = rolesRaw
                    .Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries)
                    .Select(r => r.Trim())
                    .Distinct();

                foreach (string role in roles)
                {
                    new SqlCommand(
                        "INSERT INTO ROLE_GROUP_PERMISSION(GROUP_ID, ROLE_CODE) VALUES(@g,@r)",
                        cn, tran)
                    {
                        Parameters =
                        {
                            new SqlParameter("@g", gid),
                            new SqlParameter("@r", role)
                        }
                    }.ExecuteNonQuery();
                }

                tran.Commit();
            }
        }
    }

    // ================= SAVE USER =================
    private void SaveUser(HttpContext context)
    {
        int gid;
        if (!int.TryParse(context.Request["gid"], out gid))
            return;

        string usersRaw = context.Request["users"] ?? "";

        using (SqlConnection cn = new SqlConnection(_cnn))
        {
            cn.Open();

            using (SqlTransaction tran = cn.BeginTransaction())
            {
                // XÓA CŨ
                new SqlCommand("DELETE FROM ROLE_GROUP_USER WHERE GROUP_ID=@g", cn, tran)
                {
                    Parameters = { new SqlParameter("@g", gid) }
                }.ExecuteNonQuery();

                // LỌC TRÙNG
                var users = usersRaw
                    .Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries)
                    .Distinct();

                foreach (string id in users)
                {
                    int uid;
                    if (!int.TryParse(id, out uid))
                        continue;

                    new SqlCommand(
                        "INSERT INTO ROLE_GROUP_USER(GROUP_ID, USER_ID) VALUES(@g,@u)",
                        cn, tran)
                    {
                        Parameters =
                        {
                            new SqlParameter("@g", gid),
                            new SqlParameter("@u", uid)
                        }
                    }.ExecuteNonQuery();
                }

                tran.Commit();
            }
        }
    }

    public bool IsReusable { get { return false; } }
}
