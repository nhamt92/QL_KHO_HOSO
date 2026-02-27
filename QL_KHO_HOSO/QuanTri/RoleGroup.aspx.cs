using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace QL_KHO_HOSO.QuanTri
{
    public partial class RoleGroup : System.Web.UI.Page
    {
        private readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadData();
            }
        }

        private void LoadData()
        {
            DataTable dt = new DataTable();

            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(@"
                SELECT 
                    GROUP_ID, 
                    GROUP_CODE, 
                    GROUP_NAME,
                    IS_ADMIN
                FROM ROLE_GROUP
                ORDER BY GROUP_CODE", cn))
            {
                cn.Open();
                dt.Load(cmd.ExecuteReader());
            }

            rptGroup.DataSource = dt;
            rptGroup.DataBind();
        }
    }
}