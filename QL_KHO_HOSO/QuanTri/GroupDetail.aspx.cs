using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace QL_KHO_HOSO.QuanTri
{
    public partial class GroupDetail : System.Web.UI.Page
    {
        private readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        private int _groupId;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!int.TryParse(Request.QueryString["gid"], out _groupId))
                return;

            if (!IsPostBack)
            {
                litGroupId.Text = _groupId.ToString();
                LoadPermissions();
                LoadDonVi();
                LoadUsers();
            }
        }

        private void LoadPermissions()
        {
            DataTable dt = new DataTable();

            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(@"
                SELECT  p.PERMISSION_ID,
                        p.PERMISSION_NAME,
                        CASE 
                            WHEN EXISTS (
                                SELECT 1 
                                FROM GROUP_PERMISSION g
                                WHERE g.GROUP_ID = @gid
                                AND g.PERMISSION_ID = p.PERMISSION_ID
                            )
                            THEN 1 ELSE 0
                        END AS IS_CHECKED
                FROM PERMISSION p
                ORDER BY p.PERMISSION_ID", cn))
            {
                cmd.Parameters.AddWithValue("@gid", _groupId);
                cn.Open();
                dt.Load(cmd.ExecuteReader());
            }

            rptPermission.DataSource = dt;
            rptPermission.DataBind();
        }

        private void LoadDonVi()
        {
            DataTable dt = new DataTable();

            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(@"
                SELECT  d.DONVI_ID,
                        d.TEN_DONVI,
                        CASE 
                            WHEN EXISTS (
                                SELECT 1 
                                FROM GROUP_DONVI_PERMISSION g
                                WHERE g.GROUP_ID = @gid
                                AND g.DONVI_ID = d.DONVI_ID
                            )
                            THEN 1 ELSE 0
                        END AS IS_CHECKED
                FROM DONVI d
                WHERE d.TRANGTHAI = 1
                ORDER BY d.TEN_DONVI", cn))
            {
                cmd.Parameters.AddWithValue("@gid", _groupId);
                cn.Open();
                dt.Load(cmd.ExecuteReader());
            }

            rptDonVi.DataSource = dt;
            rptDonVi.DataBind();
        }

        private void LoadUsers()
        {
            DataTable dt = new DataTable();

            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(@"
                SELECT  u.USER_ID,
                        u.USERNAME,
                        u.FULLNAME,
                        CASE 
                            WHEN gu.USER_ID IS NULL THEN 0
                            ELSE 1
                        END AS IS_CHECKED
                FROM NGUOIDUNG u
                LEFT JOIN ROLE_GROUP_USER gu
                    ON u.USER_ID = gu.USER_ID
                   AND gu.GROUP_ID = @gid
                ORDER BY u.USERNAME", cn))
            {
                cmd.Parameters.AddWithValue("@gid", _groupId);
                cn.Open();
                dt.Load(cmd.ExecuteReader());
            }

            rptUser.DataSource = dt;
            rptUser.DataBind();
        }
    }
}