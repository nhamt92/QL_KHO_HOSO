<%@ WebHandler Language="C#" Class="QL_KHO_HOSO.QuanTri.UserSaveHandler" %>

using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web;
using System.Web.Script.Serialization;
using System.Security.Cryptography;
using System.Text;

namespace QL_KHO_HOSO.QuanTri
{
    public class UserSaveHandler : IHttpHandler
    {
        private readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        public void ProcessRequest(HttpContext context)
        {
            context.Response.ContentType = "application/json";

            try
            {
                string idStr = context.Request["id"];   // null = create
                string username = context.Request["username"];
                string fullname = context.Request["fullname"];
                string email = context.Request["email"];
                string phone = context.Request["phone"];
                string password = context.Request["password"];
                string activeStr = context.Request["active"];
                string donviStr = context.Request["donviId"];

                if (string.IsNullOrWhiteSpace(username))
                {
                    WriteJson(context, false, "Chưa nhập tài khoản");
                    return;
                }

                if (string.IsNullOrEmpty(donviStr))
                {
                    WriteJson(context, false, "Thiếu đơn vị");
                    return;
                }

                int donviId = Convert.ToInt32(donviStr);
                int isActive = activeStr == "1" ? 1 : 0;

                using (SqlConnection cn = new SqlConnection(_cnn))
                {
                    cn.Open();
                    SqlTransaction tran = cn.BeginTransaction();

                    try
                    {
                        bool isEdit = !string.IsNullOrEmpty(idStr) && idStr != "0";

                        if (!isEdit)
                        {
                            // ===== CHECK TRÙNG USERNAME =====
                            using (SqlCommand checkCmd = new SqlCommand(
                                "SELECT COUNT(*) FROM NGUOIDUNG WHERE USERNAME=@u", cn, tran))
                            {
                                checkCmd.Parameters.AddWithValue("@u", username);
                                int exists = Convert.ToInt32(checkCmd.ExecuteScalar());
                                if (exists > 0)
                                {
                                    WriteJson(context, false, "Tài khoản đã tồn tại");
                                    tran.Rollback();
                                    return;
                                }
                            }

                            if (string.IsNullOrEmpty(password))
                            {
                                WriteJson(context, false, "Chưa nhập mật khẩu");
                                tran.Rollback();
                                return;
                            }

                            string insertSql = @"
                                INSERT INTO NGUOIDUNG
                                (
                                    USERNAME,
                                    PASSWORD_HASH,
                                    FULLNAME,
                                    EMAIL,
                                    PHONE,
                                    IS_ACTIVE,
                                    NGAYTAO,
                                    FAILED_LOGIN_COUNT,
                                    DONVI_ID
                                )
                                VALUES
                                (
                                    @username,
                                    @pwd,
                                    @fullname,
                                    @email,
                                    @phone,
                                    @active,
                                    GETDATE(),
                                    0,
                                    @donvi
                                )";

                            using (SqlCommand cmd = new SqlCommand(insertSql, cn, tran))
                            {
                                cmd.Parameters.AddWithValue("@username", username);
                                cmd.Parameters.AddWithValue("@pwd", HashPassword(password));
                                cmd.Parameters.AddWithValue("@fullname", (object)fullname ?? DBNull.Value);
                                cmd.Parameters.AddWithValue("@email", (object)email ?? DBNull.Value);
                                cmd.Parameters.AddWithValue("@phone", (object)phone ?? DBNull.Value);
                                cmd.Parameters.AddWithValue("@active", isActive);
                                cmd.Parameters.AddWithValue("@donvi", donviId);

                                cmd.ExecuteNonQuery();
                            }
                        }
                        else
                        {
                            int id = Convert.ToInt32(idStr);

                            string updateSql = @"
                                UPDATE NGUOIDUNG
                                SET FULLNAME = @fullname,
                                    EMAIL = @email,
                                    PHONE = @phone,
                                    IS_ACTIVE = @active
                                WHERE USER_ID = @id";

                            using (SqlCommand cmd = new SqlCommand(updateSql, cn, tran))
                            {
                                cmd.Parameters.AddWithValue("@fullname", (object)fullname ?? DBNull.Value);
                                cmd.Parameters.AddWithValue("@email", (object)email ?? DBNull.Value);
                                cmd.Parameters.AddWithValue("@phone", (object)phone ?? DBNull.Value);
                                cmd.Parameters.AddWithValue("@active", isActive);
                                cmd.Parameters.AddWithValue("@id", id);
                                cmd.ExecuteNonQuery();
                            }

                            // nếu có nhập password thì update luôn
                            if (!string.IsNullOrEmpty(password))
                            {
                                using (SqlCommand cmd = new SqlCommand(
                                    "UPDATE NGUOIDUNG SET PASSWORD_HASH=@pwd WHERE USER_ID=@id",
                                    cn, tran))
                                {
                                    cmd.Parameters.AddWithValue("@pwd", HashPassword(password));
                                    cmd.Parameters.AddWithValue("@id", id);
                                    cmd.ExecuteNonQuery();
                                }
                            }
                        }

                        tran.Commit();
                        WriteJson(context, true, "Lưu thành công");
                    }
                    catch (Exception ex)
                    {
                        tran.Rollback();
                        WriteJson(context, false, "Lỗi: " + ex.Message);
                    }
                }
            }
            catch (Exception ex)
            {
                WriteJson(context, false, "Lỗi hệ thống: " + ex.Message);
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