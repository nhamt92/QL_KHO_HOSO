using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;

namespace QL_KHO_HOSO
{
    public static class PermissionHelper
    {
        public static List<UserPermission> GetUserPermissions(int userId)
        {
            var list = new List<UserPermission>();

            string cnn = ConfigurationManager
                .ConnectionStrings["DefaultConnection"]
                .ConnectionString;

            using (SqlConnection conn = new SqlConnection(cnn))
            {
                conn.Open();

                string sql = @"
SELECT DISTINCT
    gkp.KHO_ID,
    p.PERMISSION_CODE
FROM ROLE_GROUP_USER rgu
JOIN GROUP_KHO_PERMISSION gkp
    ON rgu.GROUP_ID = gkp.GROUP_ID
JOIN PERMISSION p
    ON gkp.PERMISSION_ID = p.PERMISSION_ID
WHERE rgu.USER_ID = @USER_ID";

                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.AddWithValue("@USER_ID", userId);

                    using (SqlDataReader rd = cmd.ExecuteReader())
                    {
                        while (rd.Read())
                        {
                            list.Add(new UserPermission
                            {
                                KhoId = rd["KHO_ID"] == DBNull.Value
                                        ? (int?)null
                                        : Convert.ToInt32(rd["KHO_ID"]),
                                PermissionCode = rd["PERMISSION_CODE"].ToString()
                            });
                        }
                    }
                }
            }

            return list;
        }
    }
}