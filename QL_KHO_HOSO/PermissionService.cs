using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web;

namespace QL_KHO_HOSO
{
    public static class PermissionService
    {
        private static readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        public static void Load(int userId, bool isAdmin = false)
        {
            var permissions = new HashSet<string>(StringComparer.OrdinalIgnoreCase);

            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(@"
                SELECT DISTINCT p.PERMISSION_CODE
                FROM ROLE_GROUP_USER rgu
                INNER JOIN GROUP_PERMISSION gp 
                    ON gp.GROUP_ID = rgu.GROUP_ID
                INNER JOIN PERMISSION p 
                    ON p.PERMISSION_ID = gp.PERMISSION_ID
                WHERE rgu.USER_ID = @uid
            ", cn))
            {
                cmd.Parameters.Add("@uid", SqlDbType.Int).Value = userId;
                cn.Open();

                using (var rd = cmd.ExecuteReader())
                {
                    while (rd.Read())
                    {
                        permissions.Add(rd["PERMISSION_CODE"].ToString());
                    }
                }
            }

            HttpContext.Current.Session["USER_PERMISSION"] = permissions;
            HttpContext.Current.Session["IS_ADMIN"] = isAdmin;
        }

        public static bool Has(string code)
        {
            if (HttpContext.Current?.Session == null)
                return false;

            if (HttpContext.Current.Session["IS_ADMIN"] != null &&
                Convert.ToBoolean(HttpContext.Current.Session["IS_ADMIN"]))
            {
                return true;
            }

            var set = HttpContext.Current.Session["USER_PERMISSION"] as HashSet<string>;

            return set != null && set.Contains(code);
        }

        public static void Clear()
        {
            HttpContext.Current.Session.Remove("USER_PERMISSION");
            HttpContext.Current.Session.Remove("IS_ADMIN");
        }
    }
}