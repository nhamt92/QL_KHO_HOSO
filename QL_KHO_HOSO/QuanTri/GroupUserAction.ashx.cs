using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.SessionState;

namespace QL_KHO_HOSO.QuanTri
{
    public class GroupUserAction : IHttpHandler, IRequiresSessionState
    {
        public void ProcessRequest(HttpContext context)
        {
            if (context.Session["USER_ID"] == null)
            {
                context.Response.StatusCode = 401;
                return;
            }

            if (!int.TryParse(context.Request["groupId"], out int groupId))
            {
                context.Response.StatusCode = 400;
                return;
            }

            string[] userIds = context.Request["users"]?
                .Split(',')
                .Where(x => !string.IsNullOrWhiteSpace(x))
                .Distinct()
                .ToArray();

            string cnn = ConfigurationManager
                .ConnectionStrings["DefaultConnection"]
                .ConnectionString;

            using (SqlConnection conn = new SqlConnection(cnn))
            {
                conn.Open();

                using (SqlTransaction tran = conn.BeginTransaction())
                {
                    try
                    {
                        // 🔥 1. DELETE toàn bộ user cũ trong group
                        using (SqlCommand cmdDelete = new SqlCommand(
                            "DELETE FROM ROLE_GROUP_USER WHERE GROUP_ID=@GID",
                            conn, tran))
                        {
                            cmdDelete.Parameters.AddWithValue("@GID", groupId);
                            cmdDelete.ExecuteNonQuery();
                        }

                        // 🔥 2. INSERT user mới
                        if (userIds != null && userIds.Length > 0)
                        {
                            foreach (string uid in userIds)
                            {
                                if (!int.TryParse(uid, out int userId))
                                    continue;

                                using (SqlCommand cmdInsert = new SqlCommand(@"
INSERT INTO ROLE_GROUP_USER (GROUP_ID, USER_ID)
VALUES (@GID, @UID)", conn, tran))
                                {
                                    cmdInsert.Parameters.AddWithValue("@GID", groupId);
                                    cmdInsert.Parameters.AddWithValue("@UID", userId);
                                    cmdInsert.ExecuteNonQuery();
                                }
                            }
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
        }

        public bool IsReusable => false;
    }
}