using System;
using System.Configuration;
using System.Data.SqlClient;

namespace QL_KHO_HOSO.QuanTri
{
    public partial class PopupRoleGroup : System.Web.UI.Page
    {
        private readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                int id;

                if (int.TryParse(Request.QueryString["id"], out id) && id > 0)
                {
                    litTitle.Text = "Sửa Group";
                    hfId.Value = id.ToString();
                    LoadData(id);
                }
                else
                {
                    litTitle.Text = "Thêm Group";
                }
            }
        }

        private void LoadData(int id)
        {
            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(
                "SELECT GROUP_CODE, GROUP_NAME FROM ROLE_GROUP WHERE GROUP_ID=@id", cn))
            {
                cmd.Parameters.AddWithValue("@id", id);
                cn.Open();

                using (SqlDataReader rd = cmd.ExecuteReader())
                {
                    if (rd.Read())
                    {
                        txtCode.Text = rd["GROUP_CODE"].ToString();
                        txtName.Text = rd["GROUP_NAME"].ToString();
                    }
                }
            }
        }
    }
}
