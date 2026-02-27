using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace QL_KHO_HOSO.QuanTri
{
    public partial class GroupUser : System.Web.UI.Page
    {
        private int _groupId;
        private readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!int.TryParse(Request.QueryString["gid"], out _groupId))
            {
                Response.End();
                return;
            }

            if (!IsPostBack)
            {
                litGroupId.Text = _groupId.ToString();
                LoadData();
            }
        }

        private void LoadData()
        {
            DataTable dt = new DataTable();

            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(@"
                SELECT  u.USER_ID,
                        u.USERNAME,
                        u.FULLNAME,
                        CASE WHEN gu.USER_ID IS NULL THEN 0 ELSE 1 END AS IS_CHECKED
                FROM NGUOIDUNG u
                LEFT JOIN ROLE_GROUP_USER gu
                       ON u.USER_ID = gu.USER_ID
                      AND gu.GROUP_ID = @gid
                ORDER BY u.USERNAME", cn))
            {
                cmd.Parameters.Add("@gid", SqlDbType.Int).Value = _groupId;
                cn.Open();
                dt.Load(cmd.ExecuteReader());
            }

            rptUser.DataSource = dt;
            rptUser.DataBind();
        }
    }
}