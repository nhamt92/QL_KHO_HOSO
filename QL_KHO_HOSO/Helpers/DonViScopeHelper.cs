using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;

namespace QL_KHO_HOSO.Helpers
{
    public static class DonViScopeHelper
    {
        private static readonly string cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        public static List<int> GetAllowedDonViIds(int userId)
        {
            var result = new List<int>();

            using (SqlConnection cn = new SqlConnection(cnn))
            {
                cn.Open();

                // ===== 0. ADMIN BYPASS =====
                if (IsAdmin(userId, cn))
                {
                    using (SqlCommand cmd = new SqlCommand(
                        "SELECT DONVI_ID FROM DONVI WHERE TRANGTHAI = 1", cn))
                    using (SqlDataReader rd = cmd.ExecuteReader())
                    {
                        while (rd.Read())
                            result.Add(Convert.ToInt32(rd[0]));
                    }

                    return result;
                }

                // ===== 1. Lấy đơn vị chính =====
                int donViId = 0;
                int capDonVi = 0;

                using (SqlCommand cmd = new SqlCommand(@"
SELECT d.DONVI_ID, d.CAP_DONVI
FROM NGUOIDUNG u
JOIN DONVI d ON u.DONVI_ID = d.DONVI_ID
WHERE u.USER_ID = @uid", cn))
                {
                    cmd.Parameters.AddWithValue("@uid", userId);

                    using (SqlDataReader rd = cmd.ExecuteReader())
                    {
                        if (rd.Read())
                        {
                            donViId = Convert.ToInt32(rd["DONVI_ID"]);
                            capDonVi = Convert.ToInt32(rd["CAP_DONVI"]);
                        }
                    }
                }

                if (donViId == 0)
                    return result;

                // ===== 2. CAP = 1 =====
                if (capDonVi == 1)
                {
                    using (SqlCommand cmd = new SqlCommand(
                        "SELECT DONVI_ID FROM DONVI WHERE TRANGTHAI = 1", cn))
                    using (SqlDataReader rd = cmd.ExecuteReader())
                    {
                        while (rd.Read())
                            result.Add(Convert.ToInt32(rd[0]));
                    }

                    return result;
                }

                // ===== 3. CAP = 2 =====
                if (capDonVi == 2)
                {
                    result.Add(donViId);

                    using (SqlCommand cmd = new SqlCommand(
                        "SELECT DONVI_ID FROM DONVI WHERE DONVI_CHA_ID = @id AND TRANGTHAI = 1", cn))
                    {
                        cmd.Parameters.AddWithValue("@id", donViId);

                        using (SqlDataReader rd = cmd.ExecuteReader())
                        {
                            while (rd.Read())
                                result.Add(Convert.ToInt32(rd[0]));
                        }
                    }

                    return result;
                }

                // ===== 4. CAP = 3 =====
                result.Add(donViId);

                return result;
            }
        }

        private static bool IsAdmin(int userId, SqlConnection cn)
        {
            using (SqlCommand cmd = new SqlCommand(@"
SELECT COUNT(1)
FROM ROLE_GROUP_USER rgu
JOIN ROLE_GROUP rg ON rgu.GROUP_ID = rg.GROUP_ID
WHERE rgu.USER_ID = @uid
  AND rg.GROUP_CODE = 'ADMIN'", cn))
            {
                cmd.Parameters.AddWithValue("@uid", userId);
                return Convert.ToInt32(cmd.ExecuteScalar()) > 0;
            }
        }
    }
}