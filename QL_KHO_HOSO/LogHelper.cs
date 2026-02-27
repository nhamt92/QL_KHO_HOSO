using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web;

namespace QL_KHO_HOSO
{
    public static class LogHelper
    {
        public static void Write(string action, string description = null)
        {
            try
            {
                string cnn = ConfigurationManager
                    .ConnectionStrings["DefaultConnection"]
                    .ConnectionString;

                using (SqlConnection cn = new SqlConnection(cnn))
                using (SqlCommand cmd = new SqlCommand(@"
INSERT INTO SYSTEM_LOG
(USER_ID, USERNAME, ACTION, DESCRIPTION, IP_ADDRESS)
VALUES (@uid, @uname, @action, @desc, @ip)", cn))
                {
                    cmd.Parameters.AddWithValue("@uid",
                        HttpContext.Current.Session["USER_ID"] ?? (object)DBNull.Value);

                    cmd.Parameters.AddWithValue("@uname",
                        HttpContext.Current.Session["USERNAME"] ?? (object)DBNull.Value);

                    cmd.Parameters.AddWithValue("@action", action);
                    cmd.Parameters.AddWithValue("@desc",
                        description ?? (object)DBNull.Value);

                    cmd.Parameters.AddWithValue("@ip",
                        HttpContext.Current.Request.UserHostAddress ?? "");

                    cn.Open();
                    cmd.ExecuteNonQuery();
                }
            }
            catch
            {
                // Không được làm crash hệ thống vì log lỗi
            }
        }
    }
}
