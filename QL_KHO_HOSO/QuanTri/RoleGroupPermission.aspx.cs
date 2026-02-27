using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace QL_KHO_HOSO.QuanTri
{
    public partial class RoleGroupPermission : System.Web.UI.Page
    {
        string cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        int groupId = 0;

        DataTable dtPermission;
        DataTable dtAssigned;

        protected void Page_Load(object sender, EventArgs e)
        {
            int.TryParse(Request.QueryString["gid"], out groupId);
            lblGroupId.Text = groupId.ToString();

            if (!IsPostBack)
            {
                LoadStaticData();
                BindKho();
            }
        }

        void LoadStaticData()
        {
            using (SqlConnection cn = new SqlConnection(cnn))
            {
                cn.Open();

                using (SqlDataAdapter da = new SqlDataAdapter(
                    "SELECT PERMISSION_ID, PERMISSION_NAME, PERMISSION_CODE FROM PERMISSION ORDER BY PERMISSION_ID", cn))
                {
                    dtPermission = new DataTable();
                    da.Fill(dtPermission);
                }

                using (SqlDataAdapter da = new SqlDataAdapter(@"
                    SELECT KHO_ID, PERMISSION_ID
                    FROM GROUP_KHO_PERMISSION
                    WHERE GROUP_ID=@g", cn))
                {
                    da.SelectCommand.Parameters.AddWithValue("@g", groupId);
                    dtAssigned = new DataTable();
                    da.Fill(dtAssigned);
                }
            }

            ViewState["dtPermission"] = dtPermission;
            ViewState["dtAssigned"] = dtAssigned;
        }

        void BindKho()
        {
            using (SqlConnection cn = new SqlConnection(cnn))
            using (SqlDataAdapter da = new SqlDataAdapter(
                "SELECT KHO_ID, TEN_KHO FROM DM_KHO ORDER BY TEN_KHO", cn))
            {
                DataTable dt = new DataTable();
                da.Fill(dt);

                gvKho.DataSource = dt;
                gvKho.DataBind();
            }
        }

        protected void gvKho_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType != DataControlRowType.DataRow) return;

            CheckBoxList chk =
                (CheckBoxList)e.Row.FindControl("chkPermission");

            int khoId =
                Convert.ToInt32(DataBinder.Eval(e.Row.DataItem, "KHO_ID"));

            BindPermissionForKho(chk, khoId);
        }

        void BindPermissionForKho(CheckBoxList chk, int khoId)
        {
            dtPermission =
                ViewState["dtPermission"] as DataTable;

            dtAssigned =
                ViewState["dtAssigned"] as DataTable;

            chk.DataSource = dtPermission;
            chk.DataValueField = "PERMISSION_ID";
            chk.DataTextField = "PERMISSION_NAME";
            chk.DataBind();

            var assigned =
                dtAssigned.AsEnumerable()
                .Where(x => Convert.ToInt32(x["KHO_ID"]) == khoId)
                .Select(x => x["PERMISSION_ID"].ToString())
                .ToList();

            foreach (ListItem item in chk.Items)
            {
                if (assigned.Contains(item.Value))
                    item.Selected = true;

                // Gắn data-admin nếu là quyền ADMIN
                DataRow row =
                    dtPermission.AsEnumerable()
                    .FirstOrDefault(x =>
                        x["PERMISSION_ID"].ToString() == item.Value);

                if (row != null &&
                    row["PERMISSION_CODE"].ToString() == "ADMIN")
                {
                    item.Attributes["data-admin"] = "1";
                }
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            using (SqlConnection cn = new SqlConnection(cnn))
            {
                cn.Open();
                SqlTransaction tran = cn.BeginTransaction();

                try
                {
                    foreach (GridViewRow row in gvKho.Rows)
                    {
                        if (row.RowType != DataControlRowType.DataRow) continue;

                        int khoId = Convert.ToInt32(
                            gvKho.DataKeys[row.RowIndex].Value);

                        CheckBoxList chk =
                            (CheckBoxList)row.FindControl("chkPermission");

                        using (SqlCommand cmd = new SqlCommand(@"
DELETE FROM GROUP_KHO_PERMISSION
WHERE GROUP_ID=@g AND KHO_ID=@k", cn, tran))
                        {
                            cmd.Parameters.AddWithValue("@g", groupId);
                            cmd.Parameters.AddWithValue("@k", khoId);
                            cmd.ExecuteNonQuery();
                        }

                        foreach (ListItem item in chk.Items)
                        {
                            if (!item.Selected) continue;

                            using (SqlCommand cmd = new SqlCommand(@"
INSERT INTO GROUP_KHO_PERMISSION
(GROUP_ID,KHO_ID,PERMISSION_ID)
VALUES(@g,@k,@p)", cn, tran))
                            {
                                cmd.Parameters.AddWithValue("@g", groupId);
                                cmd.Parameters.AddWithValue("@k", khoId);
                                cmd.Parameters.AddWithValue("@p", item.Value);
                                cmd.ExecuteNonQuery();
                            }
                        }
                    }

                    tran.Commit();

                    Response.Write("<script>parent.showToast('Đã lưu phân quyền');parent.closeModal();</script>");
                }
                catch
                {
                    tran.Rollback();
                    Response.Write("<script>alert('Lỗi khi lưu');</script>");
                }
            }
        }
    }
}