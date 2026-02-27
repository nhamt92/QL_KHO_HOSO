<%@ WebHandler Language="C#" Class="NguoiDungAction" %>

using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web;

public class NguoiDungAction : IHttpHandler
{
    private readonly string _cnn =
        ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

    public void ProcessRequest(HttpContext context)
    {
        context.Response.ContentType = "application/json";

        string action = context.Request["action"] ?? "";
        int userId;
        int.TryParse(context.Request["id"], out userId);

        if (userId <= 0)
        {
            WriteError(context, "User không hợp lệ");
            return;
        }

        try
        {
            using (SqlConnection cn = new SqlConnection(_cnn))
            {
                cn.Open();

                switch (action)
                {
                    case "reset":
                        HandleResetPassword(context, cn, userId);
                        break;

                    case "lock":
                        SetActive(cn, userId, false);
                        break;

                    case "unlock":
                        SetActive(cn, userId, true);
                        break;

                    case "delete":
                        DeleteUser(cn, userId);
                        break;

                    default:
                        WriteError(context, "Action không hợp lệ");
                        return;
                }
            }

            context.Response.Write("{\"ok\":true}");
        }
        catch (Exception ex)
        {
            WriteError(context, ex.Message);
        }
    }

    /* ================= RESET PASSWORD (NHẬP TAY) ================= */
    private void HandleResetPassword(HttpContext context, SqlConnection cn, int userId)
    {
        string newPass = context.Request["password"];

        if (string.IsNullOrWhiteSpace(newPass))
            throw new Exception("Mật khẩu không được để trống");

        using (SqlCommand cmd = new SqlCommand(@"
UPDATE NGUOIDUNG
SET PASSWORD_HASH = HASHBYTES('SHA2_256', @P)
WHERE USER_ID = @U", cn))
        {
            cmd.Parameters.AddWithValue("@P", newPass);
            cmd.Parameters.AddWithValue("@U", userId);
            cmd.ExecuteNonQuery();
        }
    }

    /* ================= LOCK / UNLOCK ================= */
    private void SetActive(SqlConnection cn, int userId, bool active)
    {
        using (SqlCommand cmd = new SqlCommand(@"
UPDATE NGUOIDUNG
SET IS_ACTIVE = @A
WHERE USER_ID = @U", cn))
        {
            cmd.Parameters.AddWithValue("@A", active ? 1 : 0);
            cmd.Parameters.AddWithValue("@U", userId);
            cmd.ExecuteNonQuery();
        }
    }

    /* ================= DELETE USER ================= */
    private void DeleteUser(SqlConnection cn, int userId)
    {
        using (SqlTransaction tran = cn.BeginTransaction())
        {
            try
            {
                using (SqlCommand cmd1 = new SqlCommand(
                    "DELETE FROM NGUOIDUNG_DONVI WHERE USER_ID=@U", cn, tran))
                {
                    cmd1.Parameters.AddWithValue("@U", userId);
                    cmd1.ExecuteNonQuery();
                }

                using (SqlCommand cmd2 = new SqlCommand(
                    "DELETE FROM NGUOIDUNG WHERE USER_ID=@U", cn, tran))
                {
                    cmd2.Parameters.AddWithValue("@U", userId);
                    cmd2.ExecuteNonQuery();
                }

                tran.Commit();
            }
            catch
            {
                tran.Rollback();
                throw;
            }
        }
    }

    /* ================= JSON ERROR ================= */
    private void WriteError(HttpContext context, string message)
    {
        context.Response.Write("{\"ok\":false,\"message\":\"" +
            HttpUtility.JavaScriptStringEncode(message) + "\"}");
    }

    public bool IsReusable => false;
}
