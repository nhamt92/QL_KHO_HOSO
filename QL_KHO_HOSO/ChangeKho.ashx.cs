using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web;
using System.Web.SessionState;

namespace QL_KHO_HOSO
{
    public class ChangeKho : IHttpHandler, IRequiresSessionState
    {
        public void ProcessRequest(HttpContext context)
        {
            if (context.Session == null)
                return;

            if (!int.TryParse(context.Request["khoId"], out int khoId))
                return;

            context.Session["CURRENT_KHO_ID"] = khoId;

            string cnn = ConfigurationManager
                .ConnectionStrings["DefaultConnection"]
                .ConnectionString;

            // ===== TOÀN HỆ THỐNG =====
            if (khoId == 0)
            {
                context.Session["KHO_NAME"] = "Toàn hệ thống";
                context.Response.StatusCode = 200;
                return;
            }

            // ===== TẤT CẢ KHO USER =====
            if (khoId == -1)
            {
                context.Session["KHO_NAME"] = "Tất cả kho";
                context.Response.StatusCode = 200;
                return;
            }

            // ===== KHO CỤ THỂ =====
            using (SqlConnection cn = new SqlConnection(cnn))
            {
                cn.Open();

                using (SqlCommand cmd = new SqlCommand(
                    "SELECT TEN_KHO FROM DM_KHO WHERE KHO_ID=@ID", cn))
                {
                    cmd.Parameters.AddWithValue("@ID", khoId);

                    var name = cmd.ExecuteScalar();

                    if (name != null)
                        context.Session["KHO_NAME"] = name.ToString();
                }
            }

            context.Response.StatusCode = 200;
        }

        public bool IsReusable => false;
    }
}