using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Web;
using System.Web.UI;

namespace QL_KHO_HOSO
{
    public partial class SiteMaster : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            string page = VirtualPathUtility
                .GetFileName(Request.Path)
                .ToLower();

            if (page == "login.aspx")
                return;

            if (Session["USER_ID"] == null)
            {
                Response.Redirect("~/Login.aspx", true);
                return;
            }

            if (!IsPostBack)
                LoadKho();
        }

        // ===== CHECK PERMISSION =====
        public bool HasPermission(string permissionCode)
        {
            if (Session["IS_ADMIN"] != null &&
                (bool)Session["IS_ADMIN"])
                return true;

            var set = Session["USER_PERMISSION"]
                as HashSet<string>;

            if (set == null) return false;

            return set.Contains(permissionCode);
        }

        // ===== LOAD DANH SÁCH KHO =====
        private void LoadKho()
        {
            bool isAdmin = Session["IS_ADMIN"] != null &&
                           (bool)Session["IS_ADMIN"];

            var khoSet = Session["USER_KHO"]
                         as HashSet<int>;

            string cnn = ConfigurationManager
                .ConnectionStrings["DefaultConnection"]
                .ConnectionString;

            var list = new List<object>();

            using (SqlConnection conn =
                new SqlConnection(cnn))
            {
                conn.Open();

                // ===== ADMIN: THÊM TOÀN HỆ THỐNG =====
                if (isAdmin)
                {
                    list.Add(new
                    {
                        KhoId = 0,
                        TenKho = "Toàn hệ thống"
                    });
                }

                // ===== USER: NẾU CÓ >1 KHO → THÊM TẤT CẢ KHO =====
                if (!isAdmin && khoSet != null && khoSet.Count > 1)
                {
                    list.Add(new
                    {
                        KhoId = -1,
                        TenKho = "Tất cả kho"
                    });
                }

                string sql;

                if (isAdmin)
                {
                    sql = "SELECT KHO_ID, TEN_KHO FROM DM_KHO WHERE TRANG_THAI=1";
                }
                else
                {
                    if (khoSet == null || khoSet.Count == 0)
                        return;

                    string ids = string.Join(",", khoSet);

                    sql = $@"
SELECT KHO_ID, TEN_KHO
FROM DM_KHO
WHERE TRANG_THAI=1
AND KHO_ID IN ({ids})";
                }

                using (SqlCommand cmd = new SqlCommand(sql, conn))
                using (var rd = cmd.ExecuteReader())
                {
                    while (rd.Read())
                    {
                        list.Add(new
                        {
                            KhoId = Convert.ToInt32(rd["KHO_ID"]),
                            TenKho = rd["TEN_KHO"].ToString()
                        });
                    }
                }
            }

            rptKho.DataSource = list;
            rptKho.DataBind();

            // ===== SET MẶC ĐỊNH =====
            if (Session["CURRENT_KHO_ID"] == null)
            {
                if (list.Count > 0)
                {
                    dynamic first = list[0];

                    Session["CURRENT_KHO_ID"] = first.KhoId;
                    Session["KHO_NAME"] = first.TenKho;
                }
            }
        }
    }
}