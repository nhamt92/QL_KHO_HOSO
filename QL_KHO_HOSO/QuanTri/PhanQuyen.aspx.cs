using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace QL_KHO_HOSO.QuanTri
{
    public partial class PhanQuyen : System.Web.UI.Page
    {
        private readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Request.QueryString["userid"] == null)
                    Response.End();

                hfUserId.Value = Request.QueryString["userid"];
                LoadRoles();
            }
        }

        private void LoadRoles()
        {
            DataTable dt = new DataTable();

            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(@"
SELECT r.ROLE_CODE, r.ROLE_NAME,
       CASE WHEN ur.USER_ID IS NULL THEN 0 ELSE 1 END AS CHECKED
FROM ROLE r
LEFT JOIN NGUOIDUNG_ROLE ur
    ON r.ROLE_CODE = ur.ROLE_CODE
   AND ur.USER_ID = @U
ORDER BY r.ROLE_CODE", cn))
            {
                cmd.Parameters.AddWithValue("@U", hfUserId.Value);
                cn.Open();
                new SqlDataAdapter(cmd).Fill(dt);
            }

            rptRole.DataSource = dt;
            rptRole.DataBind();
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            using (SqlConnection cn = new SqlConnection(_cnn))
            {
                cn.Open();
                using (SqlTransaction tran = cn.BeginTransaction())
                {
                    // XÓA QUYỀN CŨ
                    using (SqlCommand del = new SqlCommand(
                        "DELETE FROM NGUOIDUNG_ROLE WHERE USER_ID=@U", cn, tran))
                    {
                        del.Parameters.AddWithValue("@U", hfUserId.Value);
                        del.ExecuteNonQuery();
                    }

                    // THÊM QUYỀN MỚI
                    foreach (RepeaterItem item in rptRole.Items)
                    {
                        CheckBox chk = (CheckBox)item.FindControl("chkRole");
                        HiddenField hf = (HiddenField)item.FindControl("hfRoleCode");

                        if (chk != null && chk.Checked)
                        {
                            using (SqlCommand ins = new SqlCommand(
                                "INSERT INTO NGUOIDUNG_ROLE(USER_ID, ROLE_CODE) VALUES(@U,@R)",
                                cn, tran))
                            {
                                ins.Parameters.AddWithValue("@U", hfUserId.Value);
                                ins.Parameters.AddWithValue("@R", hf.Value);
                                ins.ExecuteNonQuery();
                            }
                        }
                    }

                    tran.Commit();
                }
            }

            // ĐÓNG POPUP – KHÔNG RELOAD CHA
            ClientScript.RegisterStartupScript(
                this.GetType(),
                "done",
                "parent.closePermModal();",
                true
            );
        }
    }
}
