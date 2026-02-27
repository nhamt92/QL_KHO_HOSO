<%@ WebHandler Language="C#" Class="QL_KHO_HOSO.QuanTri.GroupManagerHandler" %>

using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web;
using System.Web.Script.Serialization;
using System.Collections.Generic;

namespace QL_KHO_HOSO.QuanTri
{
    public class GroupManagerHandler : IHttpHandler
    {
        private readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        public void ProcessRequest(HttpContext context)
{
    context.Response.ContentType = "application/json";

    string action = context.Request["action"];

    switch (action)
    {
        case "list":
            LoadGroups(context);
            break;

        case "loadPermission":
            LoadPermission(context);
            break;

        case "loadDonVi":
            LoadDonVi(context);
            break;

        case "loadUser":
            LoadUser(context);
            break;

        case "save":      // <<< SỬA CHỖ NÀY
            SaveAll(context);
            break;
        case "create":
            CreateGroup(context);
            break;
        case "delete":
            DeleteGroup(context);
            break;
        default:
            context.Response.Write("[]");
            break;
    }
}

        private void SaveAll(HttpContext context)
{
    int gid = Convert.ToInt32(context.Request["gid"]);
    string permissions = context.Request["permissions"] ?? "";
    string donvis = context.Request["donvis"] ?? "";
    string users = context.Request["users"] ?? "";

    using (SqlConnection cn = new SqlConnection(_cnn))
    {
        cn.Open();
        SqlTransaction tran = cn.BeginTransaction();

        try
        {
            // DELETE OLD
            new SqlCommand("DELETE FROM GROUP_PERMISSION WHERE GROUP_ID=@gid", cn, tran)
            {
                Parameters = { new SqlParameter("@gid", gid) }
            }.ExecuteNonQuery();

            new SqlCommand("DELETE FROM GROUP_DONVI_PERMISSION WHERE GROUP_ID=@gid", cn, tran)
            {
                Parameters = { new SqlParameter("@gid", gid) }
            }.ExecuteNonQuery();

            new SqlCommand("DELETE FROM ROLE_GROUP_USER WHERE GROUP_ID=@gid", cn, tran)
            {
                Parameters = { new SqlParameter("@gid", gid) }
            }.ExecuteNonQuery();

            // INSERT PERMISSION
            foreach (var id in permissions.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries))
            {
                new SqlCommand(
                    "INSERT INTO GROUP_PERMISSION(GROUP_ID, PERMISSION_ID) VALUES(@gid,@pid)",
                    cn, tran)
                {
                    Parameters =
                    {
                        new SqlParameter("@gid", gid),
                        new SqlParameter("@pid", id)
                    }
                }.ExecuteNonQuery();
            }

            // INSERT DONVI
            foreach (var id in donvis.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries))
            {
                new SqlCommand(
                    "INSERT INTO GROUP_DONVI_PERMISSION(GROUP_ID, DONVI_ID) VALUES(@gid,@did)",
                    cn, tran)
                {
                    Parameters =
                    {
                        new SqlParameter("@gid", gid),
                        new SqlParameter("@did", id)
                    }
                }.ExecuteNonQuery();
            }

            // INSERT USER
            foreach (var id in users.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries))
            {
                new SqlCommand(
                    "INSERT INTO ROLE_GROUP_USER(GROUP_ID, USER_ID) VALUES(@gid,@uid)",
                    cn, tran)
                {
                    Parameters =
                    {
                        new SqlParameter("@gid", gid),
                        new SqlParameter("@uid", id)
                    }
                }.ExecuteNonQuery();
            }

            tran.Commit();
            context.Response.ContentType = "application/json";
            context.Response.Write("{\"success\":true}");
        }
        catch
        {
            tran.Rollback();
            context.Response.StatusCode = 500;
            context.Response.Write("{\"success\":false}");
        }
    }
}
        private void DeleteGroup(HttpContext context)
{
    int gid;
    if (!int.TryParse(context.Request["gid"], out gid))
    {
        context.Response.Write("{\"success\":false}");
        return;
    }

    using (SqlConnection cn = new SqlConnection(_cnn))
    {
        cn.Open();
        SqlTransaction tran = cn.BeginTransaction();

        try
        {
            // Không cho xóa group ADMIN hệ thống
            using (SqlCommand chk = new SqlCommand(
                "SELECT IS_ADMIN FROM ROLE_GROUP WHERE GROUP_ID=@gid",
                cn, tran))
            {
                chk.Parameters.AddWithValue("@gid", gid);
                var isAdmin = chk.ExecuteScalar();

                if (isAdmin != null && Convert.ToInt32(isAdmin) == 1)
                {
                    tran.Rollback();
                    context.Response.Write("{\"success\":false}");
                    return;
                }
            }

            new SqlCommand("DELETE FROM GROUP_PERMISSION WHERE GROUP_ID=@gid", cn, tran)
            {
                Parameters = { new SqlParameter("@gid", gid) }
            }.ExecuteNonQuery();

            new SqlCommand("DELETE FROM GROUP_DONVI_PERMISSION WHERE GROUP_ID=@gid", cn, tran)
            {
                Parameters = { new SqlParameter("@gid", gid) }
            }.ExecuteNonQuery();

            new SqlCommand("DELETE FROM ROLE_GROUP_USER WHERE GROUP_ID=@gid", cn, tran)
            {
                Parameters = { new SqlParameter("@gid", gid) }
            }.ExecuteNonQuery();

            new SqlCommand("DELETE FROM ROLE_GROUP WHERE GROUP_ID=@gid", cn, tran)
            {
                Parameters = { new SqlParameter("@gid", gid) }
            }.ExecuteNonQuery();

            tran.Commit();
            context.Response.Write("{\"success\":true}");
        }
        catch
        {
            tran.Rollback();
            context.Response.Write("{\"success\":false}");
        }
    }
}
        private void CreateGroup(HttpContext context)
{
    string code = context.Request["code"];
    string name = context.Request["name"];

    int donviId;
    if (!int.TryParse(context.Request["donviId"], out donviId))
    {
        context.Response.Write("{\"success\":false}");
        return;
    }

    using (SqlConnection cn = new SqlConnection(_cnn))
    using (SqlCommand cmd = new SqlCommand(@"
        INSERT INTO ROLE_GROUP (GROUP_CODE, GROUP_NAME, IS_ADMIN, DONVI_ID)
        VALUES (@code, @name, 0, @donviId)
    ", cn))
    {
        cmd.Parameters.AddWithValue("@code", code);
        cmd.Parameters.AddWithValue("@name", name);
        cmd.Parameters.AddWithValue("@donviId", donviId);

        cn.Open();
        cmd.ExecuteNonQuery();
    }

    context.Response.ContentType = "application/json";
    context.Response.Write("{\"success\":true}");
}
        private void LoadPermission(HttpContext context)
{
    int gid = Convert.ToInt32(context.Request["gid"]);

    List<object> result = new List<object>();

    using (SqlConnection cn = new SqlConnection(_cnn))
    using (SqlCommand cmd = new SqlCommand(@"
        SELECT p.PERMISSION_ID,
               p.PERMISSION_NAME,
               CASE WHEN gp.PERMISSION_ID IS NULL THEN 0 ELSE 1 END AS IS_CHECKED
        FROM PERMISSION p
        LEFT JOIN GROUP_PERMISSION gp
             ON gp.PERMISSION_ID = p.PERMISSION_ID
            AND gp.GROUP_ID = @gid
        ORDER BY p.PERMISSION_ID", cn))
    {
        cmd.Parameters.AddWithValue("@gid", gid);
        cn.Open();

        using (SqlDataReader rd = cmd.ExecuteReader())
        {
            while (rd.Read())
            {
                result.Add(new
                {
                    id = rd["PERMISSION_ID"],
                    name = rd["PERMISSION_NAME"],
                    check = rd["IS_CHECKED"]
                });
            }
        }
    }

    JavaScriptSerializer js = new JavaScriptSerializer();
    context.Response.Write(js.Serialize(result));
}
        private void LoadDonVi(HttpContext context)
{
    int gid = Convert.ToInt32(context.Request["gid"]);

    List<object> result = new List<object>();

    using (SqlConnection cn = new SqlConnection(_cnn))
    using (SqlCommand cmd = new SqlCommand(@"
        SELECT 
            d.DONVI_ID,
            d.TEN_DONVI,
            ISNULL(d.DONVI_CHA_ID, 0) AS PARENT_ID,
            CASE WHEN gd.DONVI_ID IS NULL THEN 0 ELSE 1 END AS IS_CHECKED
        FROM DONVI d
        LEFT JOIN GROUP_DONVI_PERMISSION gd
             ON gd.DONVI_ID = d.DONVI_ID
            AND gd.GROUP_ID = @gid
        WHERE d.TRANGTHAI = 1
        ORDER BY d.DONVI_CHA_ID, d.TEN_DONVI
    ", cn))
    {
        cmd.Parameters.AddWithValue("@gid", gid);
        cn.Open();

        using (SqlDataReader rd = cmd.ExecuteReader())
        {
            while (rd.Read())
            {
                int dId = Convert.ToInt32(rd["DONVI_ID"]);
                int parentId = Convert.ToInt32(rd["PARENT_ID"]);
                string name = rd["TEN_DONVI"].ToString();
                int isChecked = Convert.ToInt32(rd["IS_CHECKED"]);

                result.Add(new
                {
                    id = dId.ToString(),
                    parent = parentId == 0 ? "#" : parentId.ToString(),
                    text = name,
                    state = new { selected = isChecked == 1 }
                });
            }
        }
    }

    JavaScriptSerializer js = new JavaScriptSerializer();
    context.Response.Write(js.Serialize(result));
}
        private void LoadUser(HttpContext context)
{
    int gid = Convert.ToInt32(context.Request["gid"]);
    int donviId = Convert.ToInt32(context.Request["donviId"]);

    List<object> result = new List<object>();

    using (SqlConnection cn = new SqlConnection(_cnn))
    using (SqlCommand cmd = new SqlCommand(@"
        ;WITH DonViTree AS
        (
            SELECT DONVI_ID
            FROM DONVI
            WHERE DONVI_ID = @donviId

            UNION ALL

            SELECT d.DONVI_ID
            FROM DONVI d
            INNER JOIN DonViTree t
                ON d.DONVI_CHA_ID = t.DONVI_ID
        )
        SELECT 
            u.USER_ID,
            u.USERNAME,
            u.FULLNAME,
            CASE WHEN rgu.USER_ID IS NULL THEN 0 ELSE 1 END AS IS_CHECKED
        FROM NGUOIDUNG u
        LEFT JOIN ROLE_GROUP_USER rgu
            ON rgu.USER_ID = u.USER_ID
           AND rgu.GROUP_ID = @gid
        WHERE u.DONVI_ID IN (SELECT DONVI_ID FROM DonViTree)
        ORDER BY u.USERNAME
    ", cn))
    {
        cmd.Parameters.AddWithValue("@gid", gid);
        cmd.Parameters.AddWithValue("@donviId", donviId);
        cn.Open();

        using (SqlDataReader rd = cmd.ExecuteReader())
        {
            while (rd.Read())
            {
                result.Add(new
                {
                    id = rd["USER_ID"],
                    user = rd["USERNAME"],
                    name = rd["FULLNAME"],
                    check = rd["IS_CHECKED"]
                });
            }
        }
    }

    JavaScriptSerializer js = new JavaScriptSerializer();
    context.Response.Write(js.Serialize(result));
}
        private void LoadGroups(HttpContext context)
{
    if (string.IsNullOrEmpty(context.Request["donviId"]))
    {
        context.Response.Write("[]");
        return;
    }

    int donviId;
    if (!int.TryParse(context.Request["donviId"], out donviId))
    {
        context.Response.Write("[]");
        return;
    }

    List<object> result = new List<object>();

    using (SqlConnection cn = new SqlConnection(_cnn))
    using (SqlCommand cmd = new SqlCommand(@"
        SELECT GROUP_ID, GROUP_CODE, GROUP_NAME
        FROM ROLE_GROUP
        WHERE DONVI_ID = @donviId
        ORDER BY GROUP_NAME
    ", cn))
    {
        cmd.Parameters.AddWithValue("@donviId", donviId);
        cn.Open();

        using (SqlDataReader rd = cmd.ExecuteReader())
        {
            while (rd.Read())
            {
                result.Add(new
                {
                    id = rd["GROUP_ID"],
                    code = rd["GROUP_CODE"],
                    name = rd["GROUP_NAME"]
                });
            }
        }
    }

    JavaScriptSerializer js = new JavaScriptSerializer();
    context.Response.Write(js.Serialize(result));
}

        public bool IsReusable => false;
    }
}