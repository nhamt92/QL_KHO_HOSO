using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace QL_KHO_HOSO
{
    public partial class PopupPhanQuyenGroup : BasePage
    {
        protected override string RequiredPermission => PermissionCode.QUAN_TRI;

        private int GroupId
        {
            get
            {
                return Convert.ToInt32(Request.QueryString["groupId"]);
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadKho();
            }
        }

        private void LoadKho()
        {
            using (SqlConnection cn = new SqlConnection(
                ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString))
            {
                SqlDataAdapter da = new SqlDataAdapter("SELECT KHO_ID, TEN_KHO FROM KHO", cn);
                DataTable dt = new DataTable();
                da.Fill(dt);

                rptKho.DataSource = dt;
                rptKho.DataBind();
            }
        }

        protected void rptKho_ItemDataBound(object sender, RepeaterItemEventArgs e)
        {
            if (e.Item.ItemType != ListItemType.Item &&
                e.Item.ItemType != ListItemType.AlternatingItem)
                return;

            int khoId = Convert.ToInt32(DataBinder.Eval(e.Item.DataItem, "KHO_ID"));

            CheckBox chkTraCuu = (CheckBox)e.Item.FindControl("chkTraCuu");
            CheckBox chkThem = (CheckBox)e.Item.FindControl("chkThem");
            CheckBox chkQuanLy = (CheckBox)e.Item.FindControl("chkQuanLy");
            CheckBox chkBaoCao = (CheckBox)e.Item.FindControl("chkBaoCao");
            CheckBox chkQuanTri = (CheckBox)e.Item.FindControl("chkQuanTri");

            using (SqlConnection cn = new SqlConnection(
                ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString))
            {
                SqlCommand cmd = new SqlCommand(@"
SELECT PERMISSION_ID
FROM GROUP_KHO_PERMISSION
WHERE GROUP_ID=@gid AND KHO_ID=@kid", cn);

                cmd.Parameters.AddWithValue("@gid", GroupId);
                cmd.Parameters.AddWithValue("@kid", khoId);

                cn.Open();

                using (var rd = cmd.ExecuteReader())
                {
                    while (rd.Read())
                    {
                        string code = rd["PERMISSION_ID"].ToString();

                        if (code == PermissionCode.TRA_CUU) chkTraCuu.Checked = true;
                        if (code == PermissionCode.THEM_HOSO) chkThem.Checked = true;
                        if (code == PermissionCode.QUAN_LY) chkQuanLy.Checked = true;
                        if (code == PermissionCode.BAO_CAO) chkBaoCao.Checked = true;
                        if (code == PermissionCode.QUAN_TRI) chkQuanTri.Checked = true;
                    }
                }
            }
        }

        protected void BtnSave_Click(object sender, EventArgs e)
        {
            using (SqlConnection cn = new SqlConnection(
                ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString))
            {
                cn.Open();

                // XÓA CŨ
                SqlCommand cmdDelete = new SqlCommand(
                    "DELETE FROM GROUP_KHO_PERMISSION WHERE GROUP_ID=@gid", cn);
                cmdDelete.Parameters.AddWithValue("@gid", GroupId);
                cmdDelete.ExecuteNonQuery();

                // INSERT LẠI
                foreach (RepeaterItem item in rptKho.Items)
                {
                    int khoId = Convert.ToInt32(
                        ((HiddenField)item.FindControl("hfKhoId")).Value);

                    InsertPermission(item, khoId, PermissionCode.TRA_CUU, cn);
                    InsertPermission(item, khoId, PermissionCode.THEM_HOSO, cn);
                    InsertPermission(item, khoId, PermissionCode.QUAN_LY, cn);
                    InsertPermission(item, khoId, PermissionCode.BAO_CAO, cn);
                    InsertPermission(item, khoId, PermissionCode.QUAN_TRI, cn);
                }
            }

            Response.Write("<script>parent.showToast('Đã lưu phân quyền');parent.location.reload();</script>");
        }

        private void InsertPermission(RepeaterItem item, int khoId, string code, SqlConnection cn)
        {
            CheckBox chk = (CheckBox)item.FindControl("chk" + code.Replace("_", ""));

            if (chk != null && chk.Checked)
            {
                SqlCommand cmd = new SqlCommand(@"
INSERT INTO GROUP_KHO_PERMISSION(GROUP_ID,KHO_ID,PERMISSION_ID)
VALUES(@gid,@kid,@pid)", cn);

                cmd.Parameters.AddWithValue("@gid", GroupId);
                cmd.Parameters.AddWithValue("@kid", khoId);
                cmd.Parameters.AddWithValue("@pid", code);

                cmd.ExecuteNonQuery();
            }
        }
    }
}
