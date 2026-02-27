using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web;
using System.Web.Script.Serialization;

namespace QL_KHO_HOSO.QuanTri
{
    public class GroupSave : IHttpHandler
    {
        private readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        public void ProcessRequest(HttpContext context)
        {
            try
            {
                int id = int.Parse(context.Request["id"]);
                string code = context.Request["code"];
                string name = context.Request["name"];
                bool isAdmin = context.Request["isAdmin"] == "true";

                string permissionJson = context.Request["permissionMatrix"];

                var serializer = new JavaScriptSerializer();
                var permissions = serializer.Deserialize<PermissionItem[]>(permissionJson);

                using (SqlConnection cn = new SqlConnection(_cnn))
                {
                    cn.Open();
                    var tran = cn.BeginTransaction();

                    try
                    {
                        // ===== INSERT / UPDATE ROLE_GROUP =====

                        if (id == 0)
                        {
                            SqlCommand insert = new SqlCommand(@"
                                INSERT INTO ROLE_GROUP(GROUP_CODE, GROUP_NAME, IS_ADMIN)
                                VALUES(@code, @name, @isAdmin);
                                SELECT SCOPE_IDENTITY();
                            ", cn, tran);

                            insert.Parameters.AddWithValue("@code", code);
                            insert.Parameters.AddWithValue("@name", name);
                            insert.Parameters.AddWithValue("@isAdmin", isAdmin);

                            id = Convert.ToInt32(insert.ExecuteScalar());
                        }
                        else
                        {
                            SqlCommand update = new SqlCommand(@"
                                UPDATE ROLE_GROUP
                                SET GROUP_CODE=@code,
                                    GROUP_NAME=@name,
                                    IS_ADMIN=@isAdmin
                                WHERE GROUP_ID=@id
                            ", cn, tran);

                            update.Parameters.AddWithValue("@id", id);
                            update.Parameters.AddWithValue("@code", code);
                            update.Parameters.AddWithValue("@name", name);
                            update.Parameters.AddWithValue("@isAdmin", isAdmin);
                            update.ExecuteNonQuery();
                        }

                        // ===== DELETE OLD PERMISSIONS =====

                        SqlCommand del = new SqlCommand(
                            "DELETE FROM GROUP_PERMISSION WHERE GROUP_ID=@id",
                            cn, tran);
                        del.Parameters.AddWithValue("@id", id);
                        del.ExecuteNonQuery();

                        // ===== INSERT NEW MATRIX =====

                        foreach (var p in permissions)
                        {
                            SqlCommand ins = new SqlCommand(@"
                                INSERT INTO GROUP_PERMISSION
                                (GROUP_ID, MODULE_CODE, CAN_VIEW, CAN_CREATE, CAN_EDIT, CAN_DELETE)
                                VALUES(@gid, @module, @view, @create, @edit, @delete)
                            ", cn, tran);

                            ins.Parameters.AddWithValue("@gid", id);
                            ins.Parameters.AddWithValue("@module", p.module);
                            ins.Parameters.AddWithValue("@view", p.view);
                            ins.Parameters.AddWithValue("@create", p.create);
                            ins.Parameters.AddWithValue("@edit", p.edit);
                            ins.Parameters.AddWithValue("@delete", p.delete);

                            ins.ExecuteNonQuery();
                        }

                        tran.Commit();
                        context.Response.StatusCode = 200;
                    }
                    catch
                    {
                        tran.Rollback();
                        context.Response.StatusCode = 500;
                    }
                }
            }
            catch
            {
                context.Response.StatusCode = 500;
            }
        }

        public bool IsReusable => false;
    }

    public class PermissionItem
    {
        public string module { get; set; }
        public int view { get; set; }
        public int create { get; set; }
        public int edit { get; set; }
        public int delete { get; set; }
    }
}