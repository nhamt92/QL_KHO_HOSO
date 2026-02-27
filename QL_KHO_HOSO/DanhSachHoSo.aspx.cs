using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

namespace QL_KHO_HOSO
{
    public partial class DanhSachHoSo : BasePage
    {
        protected override string RequiredPermission => PermissionCode.QUAN_LY;
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["USER_ID"] == null)
            {
                Response.Redirect("Login.aspx");
                return;
            }

            if (Session["MA_KVHC"] == null || Session["CAP_KVHC"] == null)
            {
                Response.Write("Session MA_KVHC / CAP_KVHC chưa có");
                Response.End();
                return;
            }

            if (!IsPostBack)
            {
                LoadHoSo();
            }
        }

        void LoadHoSo()
        {
            int cap = Convert.ToInt32(Session["CAP_KVHC"]);
            string ma = Session["MA_KVHC"].ToString();

            using (SqlConnection conn = new SqlConnection(
                ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString))
            {
                conn.Open();

                string sql = @"
SELECT
    h.HOSO_ID,
    h.SO_HOSO,
    h.TEN_HOSO,
    CASE 
        WHEN x.CAP_KVHC = 1 THEN x.TEN_KVHC
        WHEN x.CAP_KVHC = 2 THEN
            (SELECT TEN_KVHC FROM DM_KVHC WHERE MA_KVHC = x.MA_KVHC_CHA)
            + N' / ' + x.TEN_KVHC
        WHEN x.CAP_KVHC = 3 THEN
            (SELECT TEN_KVHC FROM DM_KVHC WHERE MA_KVHC = x.MA_KVHC)
    END AS DIA_BAN
FROM HOSOKHO h
JOIN DM_KVHC x ON h.MA_XA_HH = x.MA_KVHC
WHERE
(
    @CAP = 3
 OR (@CAP = 2 AND x.MA_KVHC_CHA = @MA)
 OR (@CAP = 1 AND x.MA_KVHC = @MA)
)
ORDER BY h.HOSO_ID DESC;
";

                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.AddWithValue("@CAP", cap);
                cmd.Parameters.AddWithValue("@MA", ma);

                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);

                gvHoSo.DataSource = dt;
                gvHoSo.DataBind();
            }
        }


    }
}
