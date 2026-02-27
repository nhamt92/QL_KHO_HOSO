using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Security.Cryptography;
using System.Web;
using System.Collections.Generic;
using System.Linq;

namespace QL_KHO_HOSO
{
    public partial class Login : System.Web.UI.Page
    {
        protected void BtnLogin_Click(object sender, EventArgs e)
        {
            string user = txtUser.Text.Trim();
            string pass = txtPass.Text;

            if (string.IsNullOrEmpty(user) || string.IsNullOrEmpty(pass))
            {
                lblMsg.Text = "Nhập đầy đủ tên đăng nhập và mật khẩu";
                return;
            }

            string cnn = ConfigurationManager
                .ConnectionStrings["DefaultConnection"]
                .ConnectionString;

            using (SqlConnection conn = new SqlConnection(cnn))
            {
                conn.Open();

                SqlCommand cmdUser = new SqlCommand(@"
SELECT USER_ID, FULLNAME, PASSWORD_HASH,
       FAILED_LOGIN_COUNT, LOCKED_UNTIL
FROM NGUOIDUNG
WHERE USERNAME=@U AND IS_ACTIVE=1", conn);

                cmdUser.Parameters.AddWithValue("@U", user);

                int userId;
                string fullName;
                string storedHash;
                int failCount;
                DateTime? lockedUntil = null;

                using (SqlDataReader rd = cmdUser.ExecuteReader())
                {
                    if (!rd.Read())
                    {
                        lblMsg.Text = "Tên đăng nhập hoặc mật khẩu không đúng";
                        return;
                    }

                    userId = Convert.ToInt32(rd["USER_ID"]);
                    fullName = rd["FULLNAME"].ToString();
                    storedHash = rd["PASSWORD_HASH"].ToString();
                    failCount = Convert.ToInt32(rd["FAILED_LOGIN_COUNT"]);

                    if (rd["LOCKED_UNTIL"] != DBNull.Value)
                        lockedUntil = Convert.ToDateTime(rd["LOCKED_UNTIL"]);
                }

                // ===== CHECK LOCK =====
                if (lockedUntil.HasValue && lockedUntil.Value > DateTime.Now)
                {
                    lblMsg.Text = "Tài khoản đang bị khóa tạm thời";
                    return;
                }

                // ===== VERIFY PASSWORD =====
                if (!VerifyPassword(pass, storedHash))
                {
                    failCount++;

                    if (failCount >= 5)
                    {
                        using (SqlCommand cmdLock = new SqlCommand(@"
UPDATE NGUOIDUNG
SET FAILED_LOGIN_COUNT = @FailCount,
    LOCKED_UNTIL = DATEADD(MINUTE, 15, GETDATE())
WHERE USER_ID=@ID", conn))
                        {
                            cmdLock.Parameters.AddWithValue("@FailCount", failCount);
                            cmdLock.Parameters.AddWithValue("@ID", userId);
                            cmdLock.ExecuteNonQuery();
                        }

                        lblMsg.Text = "Sai 5 lần. Tài khoản bị khóa 15 phút.";
                    }
                    else
                    {
                        using (SqlCommand cmdFail = new SqlCommand(@"
UPDATE NGUOIDUNG
SET FAILED_LOGIN_COUNT = @FailCount
WHERE USER_ID=@ID", conn))
                        {
                            cmdFail.Parameters.AddWithValue("@FailCount", failCount);
                            cmdFail.Parameters.AddWithValue("@ID", userId);
                            cmdFail.ExecuteNonQuery();
                        }

                        lblMsg.Text = "Tên đăng nhập hoặc mật khẩu không đúng";
                    }

                    return;
                }

                // ===== LOGIN SUCCESS → RESET FAIL COUNT =====
                using (SqlCommand cmdReset = new SqlCommand(@"
UPDATE NGUOIDUNG
SET FAILED_LOGIN_COUNT = 0,
    LOCKED_UNTIL = NULL
WHERE USER_ID=@ID", conn))
                {
                    cmdReset.Parameters.AddWithValue("@ID", userId);
                    cmdReset.ExecuteNonQuery();
                }

                // ===== SET SESSION =====
                Session.Clear();

                Session["USER_ID"] = userId;
                Session["USERNAME"] = user;
                Session["FULLNAME"] = fullName;

                PermissionService.Load(userId);

                bool isAdmin = false;

                using (SqlCommand cmd = new SqlCommand(@"
SELECT 1
FROM GROUP_USER gu
JOIN ROLE_GROUP rg ON gu.GROUP_ID = rg.GROUP_ID
WHERE gu.USER_ID = @UserId
  AND rg.IS_ADMIN = 1", conn))
                {
                    cmd.Parameters.AddWithValue("@UserId", userId);
                    var result = cmd.ExecuteScalar();
                    isAdmin = result != null;
                }

                Session["IS_ADMIN"] = isAdmin;
                // ===== LOAD DONVI SCOPE =====
                if (isAdmin)
                {
                    Session["USER_DONVI"] = null;
                    Session["USER_KHO"] = null; // admin không bị giới hạn
                }
                else
                {
                    LoadUserDonViScope(userId, conn);
                    LoadUserKhoScope(conn);
                }
                var khoSet = Session["USER_KHO"] as HashSet<int>;

                if (isAdmin)
                {
                    Session["CURRENT_KHO_ID"] = 0;
                    Session["KHO_NAME"] = "Toàn hệ thống";
                }
                else
                {
                    if (khoSet != null && khoSet.Count == 1)
                    {
                        Session["CURRENT_KHO_ID"] = khoSet.First();
                    }
                    else
                    {
                        Session["CURRENT_KHO_ID"] = 0;
                    }
                }

                Response.Redirect("~/TraCuuHoSo.aspx", false);
            }
        }

        private bool VerifyPassword(string password, string storedHash)
        {
            try
            {
                byte[] fullHash = Convert.FromBase64String(storedHash);

                byte[] salt = new byte[16];
                byte[] hash = new byte[32];

                Array.Copy(fullHash, 0, salt, 0, 16);
                Array.Copy(fullHash, 16, hash, 0, 32);

                using (var pbkdf2 =
                    new Rfc2898DeriveBytes(password, salt, 10000))
                {
                    byte[] hashInput = pbkdf2.GetBytes(32);

                    for (int i = 0; i < 32; i++)
                        if (hash[i] != hashInput[i]) return false;

                    return true;
                }
            }
            catch
            {
                return false;
            }
        }
        private void LoadUserDonViScope(int userId, SqlConnection conn)
        {
            HashSet<int> donviSet = new HashSet<int>();

            using (SqlCommand cmd = new SqlCommand(@"
        SELECT DISTINCT gdp.DONVI_ID
        FROM ROLE_GROUP_USER rgu
        JOIN GROUP_DONVI_PERMISSION gdp
            ON rgu.GROUP_ID = gdp.GROUP_ID
        WHERE rgu.USER_ID = @UserId
          AND gdp.DONVI_ID IS NOT NULL
    ", conn))
            {
                cmd.Parameters.AddWithValue("@UserId", userId);

                using (SqlDataReader rd = cmd.ExecuteReader())
                {
                    while (rd.Read())
                    {
                        donviSet.Add(Convert.ToInt32(rd["DONVI_ID"]));
                    }
                }
            }

            Session["USER_DONVI"] = donviSet;
        }
        private void LoadUserKhoScope(SqlConnection conn)
        {
            var donviSet = Session["USER_DONVI"] as HashSet<int>;

            if (donviSet == null || donviSet.Count == 0)
            {
                Session["USER_KHO"] = null;
                return;
            }

            HashSet<int> khoSet = new HashSet<int>();

            string inClause = string.Join(",", donviSet);

            using (SqlCommand cmd = new SqlCommand($@"
        SELECT DISTINCT KHO_ID
        FROM DM_KHO
        WHERE DONVI_ID IN ({inClause})
          AND TRANG_THAI = 1
    ", conn))
            {
                using (SqlDataReader rd = cmd.ExecuteReader())
                {
                    while (rd.Read())
                    {
                        khoSet.Add(Convert.ToInt32(rd["KHO_ID"]));
                    }
                }
            }

            Session["USER_KHO"] = khoSet;
        }
    }
}