<%@ WebHandler Language="C#" Class="QL_KHO_HOSO.QuanTri.UserActionHandler" %>

using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web;
using System.Web.Script.Serialization;
using System.Security.Cryptography;
using System.Web.SessionState;

namespace QL_KHO_HOSO.QuanTri
{
    public class UserActionHandler : IHttpHandler, IRequiresSessionState
    {
        private readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        public void ProcessRequest(HttpContext context)
        {
            context.Response.ContentType = "application/json";

            string action = context.Request["action"];
            string idStr = context.Request["id"];

            if (string.IsNullOrEmpty(action) || string.IsNullOrEmpty(idStr))
            {
                WriteJson(context, false, "Thiếu tham số");
                return;
            }

            if (!int.TryParse(idStr, out int targetUserId))
            {
                WriteJson(context, false, "User không hợp lệ");
                return;
            }

            if (context.Session["USER_ID"] == null)
            {
                WriteJson(context, false, "Chưa đăng nhập");
                return;
            }

            int currentUserId = Convert.ToInt32(context.Session["USER_ID"]);

            using (SqlConnection cn = new SqlConnection(_cnn))
            {
                cn.Open();

                // ===== CHECK USER =====
                using (SqlCommand checkCmd = new SqlCommand(
                    "SELECT USER_ID FROM NGUOIDUNG WHERE USER_ID=@id", cn))
                {
                    checkCmd.Parameters.AddWithValue("@id", targetUserId);

                    if (checkCmd.ExecuteScalar() == null)
                    {
                        WriteJson(context, false, "Không tìm thấy user");
                        return;
                    }
                }

                if (currentUserId == targetUserId)
                {
                    WriteJson(context, false, "Không thể thao tác trên chính mình");
                    return;
                }

                SqlTransaction tran = cn.BeginTransaction();

                try
                {
                    string sql = "";

                    switch (action)
                    {
                        case "reset":

                            string newPassword = context.Request["password"];

                            if (string.IsNullOrEmpty(newPassword))
                                throw new Exception("Chưa nhập mật khẩu mới");

                            using (SqlCommand cmd = new SqlCommand(@"
                                UPDATE NGUOIDUNG
                                SET PASSWORD_HASH = @pwd,
                                    FAILED_LOGIN_COUNT = 0,
                                    LOCKED_UNTIL = NULL,
                                    FORCE_CHANGE_PASSWORD = 0
                                WHERE USER_ID = @id", cn, tran))
                            {
                                cmd.Parameters.AddWithValue("@id", targetUserId);
                                cmd.Parameters.AddWithValue("@pwd", HashPassword(newPassword));
                                cmd.ExecuteNonQuery();
                            }

                            tran.Commit();
                            WriteJson(context, true, "Đã reset mật khẩu");
                            return;

                        case "lock":
                            sql = @"
                                UPDATE NGUOIDUNG
                                SET LOCKED_UNTIL = DATEADD(YEAR, 10, GETDATE())
                                WHERE USER_ID = @id";
                            break;

                        case "unlock":
                            sql = @"
                                UPDATE NGUOIDUNG
                                SET LOCKED_UNTIL = NULL,
                                    FAILED_LOGIN_COUNT = 0
                                WHERE USER_ID = @id";
                            break;

                        case "deactivate":
                            sql = @"
                                UPDATE NGUOIDUNG
                                SET IS_ACTIVE = 0
                                WHERE USER_ID = @id";
                            break;

                        case "activate":
                            sql = @"
                                UPDATE NGUOIDUNG
                                SET IS_ACTIVE = 1
                                WHERE USER_ID = @id";
                            break;

                        case "delete":
                            sql = @"
                                DELETE FROM NGUOIDUNG
                                WHERE USER_ID = @id";
                            break;

                        default:
                            WriteJson(context, false, "Action không hợp lệ");
                            return;
                    }

                    if (action != "reset")
                    {
                        using (SqlCommand cmd = new SqlCommand(sql, cn, tran))
                        {
                            cmd.Parameters.AddWithValue("@id", targetUserId);
                            cmd.ExecuteNonQuery();
                        }
                    }

                    tran.Commit();
                    WriteJson(context, true, "Thành công");
                    return;
                }
                catch (Exception ex)
                {
                    if (tran != null && tran.Connection != null)
                        tran.Rollback();

                    WriteJson(context, false, "Lỗi: " + ex.Message);
                    return;
                }
            }
        }

        private void WriteJson(HttpContext context, bool success, string message)
        {
            JavaScriptSerializer js = new JavaScriptSerializer();
            context.Response.Write(js.Serialize(new
            {
                success = success,
                message = message
            }));
        }

        // ===== PBKDF2 HASH =====
        private string HashPassword(string password)
        {
            using (var rng = new RNGCryptoServiceProvider())
            {
                byte[] salt = new byte[16];
                rng.GetBytes(salt);

                using (var pbkdf2 = new Rfc2898DeriveBytes(password, salt, 10000))
                {
                    byte[] hash = pbkdf2.GetBytes(32);

                    byte[] hashBytes = new byte[48];
                    Array.Copy(salt, 0, hashBytes, 0, 16);
                    Array.Copy(hash, 0, hashBytes, 16, 32);

                    return Convert.ToBase64String(hashBytes);
                }
            }
        }

        public bool IsReusable => false;
    }
}