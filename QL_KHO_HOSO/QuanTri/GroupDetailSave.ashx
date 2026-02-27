<%@ WebHandler Language="C#" Class="QL_KHO_HOSO.QuanTri.GroupDetailSave" %>

using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web;
using System.Web.SessionState;

namespace QL_KHO_HOSO.QuanTri
{
    public class GroupDetailSave : IHttpHandler, IRequiresSessionState
    {
        private readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        public void ProcessRequest(HttpContext context)
        {
            context.Response.ContentType = "application/json";

            if (!int.TryParse(context.Request["groupId"], out int groupId))
            {
                context.Response.Write("{\"success\":false}");
                return;
            }

            string permissions = context.Request["permissions"];
            string donvis = context.Request["donvis"];
            string users = context.Request["users"];

            using (SqlConnection cn = new SqlConnection(_cnn))
            {
                cn.Open();
                SqlTransaction tran = cn.BeginTransaction();

                try
                {
                    // ===============================
                    // 1️⃣ DELETE ALL OLD DATA
                    // ===============================

                    ExecuteNonQuery(cn, tran,
                        "DELETE FROM GROUP_PERMISSION WHERE GROUP_ID=@gid", groupId);

                    ExecuteNonQuery(cn, tran,
                        "DELETE FROM GROUP_DONVI_PERMISSION WHERE GROUP_ID=@gid", groupId);

                    ExecuteNonQuery(cn, tran,
                        "DELETE FROM ROLE_GROUP_USER WHERE GROUP_ID=@gid", groupId);

                    // ===============================
                    // 2️⃣ INSERT PERMISSION
                    // ===============================
                    if (!string.IsNullOrWhiteSpace(permissions))
                    {
                        foreach (var p in permissions.Split(','))
                        {
                            if (!int.TryParse(p, out int pid)) continue;

                            using (SqlCommand cmd = new SqlCommand(@"
                                INSERT INTO GROUP_PERMISSION (GROUP_ID, PERMISSION_ID)
                                VALUES (@gid,@pid)", cn, tran))
                            {
                                cmd.Parameters.AddWithValue("@gid", groupId);
                                cmd.Parameters.AddWithValue("@pid", pid);
                                cmd.ExecuteNonQuery();
                            }
                        }
                    }

                    // ===============================
                    // 3️⃣ INSERT DONVI
                    // ===============================
                    if (!string.IsNullOrWhiteSpace(donvis))
                    {
                        foreach (var d in donvis.Split(','))
                        {
                            if (!int.TryParse(d, out int did)) continue;

                            using (SqlCommand cmd = new SqlCommand(@"
                                INSERT INTO GROUP_DONVI_PERMISSION (GROUP_ID, DONVI_ID)
                                VALUES (@gid,@did)", cn, tran))
                            {
                                cmd.Parameters.AddWithValue("@gid", groupId);
                                cmd.Parameters.AddWithValue("@did", did);
                                cmd.ExecuteNonQuery();
                            }
                        }
                    }

                    // ===============================
                    // 4️⃣ INSERT USER
                    // ===============================
                    if (!string.IsNullOrWhiteSpace(users))
                    {
                        foreach (var u in users.Split(','))
                        {
                            if (!int.TryParse(u, out int uid)) continue;

                            using (SqlCommand cmd = new SqlCommand(@"
                                INSERT INTO ROLE_GROUP_USER (GROUP_ID, USER_ID)
                                VALUES (@gid,@uid)", cn, tran))
                            {
                                cmd.Parameters.AddWithValue("@gid", groupId);
                                cmd.Parameters.AddWithValue("@uid", uid);
                                cmd.ExecuteNonQuery();
                            }
                        }
                    }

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

        private void ExecuteNonQuery(SqlConnection cn, SqlTransaction tran, string sql, int gid)
        {
            using (SqlCommand cmd = new SqlCommand(sql, cn, tran))
            {
                cmd.Parameters.AddWithValue("@gid", gid);
                cmd.ExecuteNonQuery();
            }
        }

        public bool IsReusable => false;
    }
}