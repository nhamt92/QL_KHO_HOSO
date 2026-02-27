using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace QL_KHO_HOSO
{
    public partial class ThemHoSo : BasePage
    {
        protected override string RequiredPermission
            => EditHoSoId > 0
               ? PermissionCode.SUA_HOSO
               : PermissionCode.THEM_HOSO;

        private readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        private bool IsAdmin =>
            Session["IS_ADMIN"] != null &&
            Convert.ToBoolean(Session["IS_ADMIN"]);

        private HashSet<int> UserDonVi =>
            Session["USER_DONVI"] as HashSet<int>;

        private long EditHoSoId =>
            Request.QueryString["edit"] == null
            ? 0
            : Convert.ToInt64(Request.QueryString["edit"]);

        #region PAGE LOAD

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadLoaiHoSo();
                LoadNhomHoSo();
                LoadNamHoSo();
                LoadHop();
                LoadDonVi();
                LoadXa(false);
                InitThuadat();
                BindGrid();

                if (EditHoSoId > 0)
                {
                    if (!IsHoSoInScope(EditHoSoId))
                        Response.Redirect("AccessDenied.aspx");

                    LoadHoSoForEdit(EditHoSoId);
                    LoadThuadatForEdit(EditHoSoId);
                }
                else
                {
                    LoadNextMaHoSo();
                }
            }
        }

        #endregion
        protected void BtnSave_Click(object sender, EventArgs e)
        {
            int donviId = Convert.ToInt32(ddlDonVi.SelectedValue);

            if (!IsAdmin && (UserDonVi == null || !UserDonVi.Contains(donviId)))
            {
                Response.Redirect("AccessDenied.aspx");
                return;
            }

            using (SqlConnection cn = new SqlConnection(_cnn))
            {
                cn.Open();
                SqlTransaction tran = cn.BeginTransaction();

                try
                {
                    long hoSoId;

                    if (EditHoSoId == 0)
                    {
                        SqlCommand insert = new SqlCommand(@"
INSERT INTO HOSOKHO
(MA_HOSO,NAM_HOSO,TEN_HOSO,NOI_DUNG_HOSO,SO_TO,
 DONVI_ID,HOP_ID,NGAY_BAT_DAU,NGAY_KET_THUC,
 TRANG_THAI,IS_DELETE,NGAY_TAO,
 ID_LOAIHOSO,ID_NHOMHOSO,
 SO_GIAYTO,NAMSINH,DIACHI,GHI_CHU,MAHS_TTHC,MA_KVHC)
VALUES
(@MA,@NAM,@TEN,@ND,@SO_TO,
 @DV,@HOP,@BD,@KT,
 1,0,GETDATE(),
 @LOAI,@NHOM,
 @SGT,@NS,@DC,@GC,@MAHS,@KVHC);
SELECT SCOPE_IDENTITY();", cn, tran);

                        FillHoSoParam(insert, donviId);
                        hoSoId = Convert.ToInt64(insert.ExecuteScalar());
                    }
                    else
                    {
                        hoSoId = EditHoSoId;

                        SqlCommand update = new SqlCommand(@"
UPDATE HOSOKHO SET
MA_HOSO=@MA,
NAM_HOSO=@NAM,
TEN_HOSO=@TEN,
NOI_DUNG_HOSO=@ND,
SO_TO=@SO_TO,
DONVI_ID=@DV,
HOP_ID=@HOP,
NGAY_BAT_DAU=@BD,
NGAY_KET_THUC=@KT,
NGAY_CAP_NHAT=GETDATE(),
ID_LOAIHOSO=@LOAI,
ID_NHOMHOSO=@NHOM,
SO_GIAYTO=@SGT,
NAMSINH=@NS,
DIACHI=@DC,
GHI_CHU=@GC,
MAHS_TTHC=@MAHS,
MA_KVHC=@KVHC
WHERE HOSO_ID=@ID", cn, tran);

                        FillHoSoParam(update, donviId);
                        update.Parameters.AddWithValue("@ID", hoSoId);
                        update.ExecuteNonQuery();

                        SqlCommand delTD =
                            new SqlCommand("DELETE FROM HOSO_THUADAT WHERE HOSO_ID=@ID", cn, tran);
                        delTD.Parameters.AddWithValue("@ID", hoSoId);
                        delTD.ExecuteNonQuery();
                    }

                    SaveThuadat(hoSoId, cn, tran);

                    tran.Commit();
                    Response.Redirect("ThemHoSo.aspx");
                }
                catch
                {
                    tran.Rollback();
                    throw;
                }
            }
        }
        protected void Filter_Changed(object sender, EventArgs e)
        {
            gvHoSo.PageIndex = 0;
            BindGrid();
        }

        private void FillHoSoParam(SqlCommand cmd, int donviId)
        {
            cmd.Parameters.AddWithValue("@MA", txtMaHoSo.Text);
            cmd.Parameters.AddWithValue("@NAM", ddlNamHoSo.SelectedValue);
            cmd.Parameters.AddWithValue("@TEN", txtTenChu.Text);
            cmd.Parameters.AddWithValue("@ND", txtTenHoSo.Text);
            cmd.Parameters.AddWithValue("@SO_TO", txtSoToHoSo.Text);
            cmd.Parameters.AddWithValue("@DV", donviId);
            cmd.Parameters.AddWithValue("@HOP",
                string.IsNullOrEmpty(ddlHop.SelectedValue)
                ? (object)DBNull.Value
                : ddlHop.SelectedValue);
            cmd.Parameters.AddWithValue("@BD", txtNgayBatDau.Text);
            cmd.Parameters.AddWithValue("@KT", txtNgayKetThuc.Text);
            cmd.Parameters.AddWithValue("@LOAI", ddlLoaiHoSo.SelectedValue);
            cmd.Parameters.AddWithValue("@NHOM", ddlNhomHoSo.SelectedValue);
            cmd.Parameters.AddWithValue("@SGT", txtSoGiayTo.Text);
            cmd.Parameters.AddWithValue("@NS", txtNamSinh.Text);
            cmd.Parameters.AddWithValue("@DC", txtDiaChi.Text);
            cmd.Parameters.AddWithValue("@GC", txtGhiChu.Text);
            cmd.Parameters.AddWithValue("@MAHS", txtMaHsTTHC.Text);
            cmd.Parameters.AddWithValue("@KVHC", ddlKVHC.SelectedValue);
        }
        protected void BtnClear_Click(object sender, EventArgs e)
        {
            Response.Redirect("ThemHoSo.aspx");
        }
        private void SaveThuadat(long hoSoId, SqlConnection cn, SqlTransaction tran)
        {
            if (ViewState["TD"] == null) return;

            DataTable dt = (DataTable)ViewState["TD"];

            foreach (DataRow r in dt.Rows)
            {
                SqlCommand cmd = new SqlCommand(@"
INSERT INTO HOSO_THUADAT
(HOSO_ID,SO_TO_BANDO,SO_THUA,DIEN_TICH,GHI_CHU,NGAY_TAO,MA_KVHC)
VALUES
(@HOSO,@TO,@THUA,@DT,@GC,GETDATE(),@KVHC)", cn, tran);

                cmd.Parameters.AddWithValue("@HOSO", hoSoId);
                cmd.Parameters.AddWithValue("@TO", r["SO_TO"]);
                cmd.Parameters.AddWithValue("@THUA", r["SO_THUA"]);
                cmd.Parameters.AddWithValue("@DT", r["DIEN_TICH"]);
                cmd.Parameters.AddWithValue("@GC", r["GHI_CHU"]);
                cmd.Parameters.AddWithValue("@KVHC", r["MA_KVHC"]);
                cmd.ExecuteNonQuery();
            }
        }
        private void LoadHoSoForEdit(long id)
        {
            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(
                "SELECT * FROM HOSOKHO WHERE HOSO_ID=@ID AND IS_DELETE=0", cn))
            {
                cmd.Parameters.AddWithValue("@ID", id);
                cn.Open();

                using (SqlDataReader dr = cmd.ExecuteReader())
                {
                    if (!dr.Read()) return;

                    txtMaHoSo.Text = dr["MA_HOSO"].ToString();
                    ddlNamHoSo.SelectedValue = dr["NAM_HOSO"].ToString();
                    txtTenChu.Text = dr["TEN_HOSO"].ToString();
                    txtTenHoSo.Text = dr["NOI_DUNG_HOSO"].ToString();
                    txtSoToHoSo.Text = dr["SO_TO"].ToString();
                    txtSoGiayTo.Text = dr["SO_GIAYTO"].ToString();
                    txtNamSinh.Text = dr["NAMSINH"].ToString();
                    txtDiaChi.Text = dr["DIACHI"].ToString();
                    txtGhiChu.Text = dr["GHI_CHU"].ToString();
                    txtMaHsTTHC.Text = dr["MAHS_TTHC"].ToString();

                    if (dr["DONVI_ID"] != DBNull.Value)
                        ddlDonVi.SelectedValue = dr["DONVI_ID"].ToString();

                    if (dr["ID_LOAIHOSO"] != DBNull.Value)
                        ddlLoaiHoSo.SelectedValue = dr["ID_LOAIHOSO"].ToString();

                    if (dr["ID_NHOMHOSO"] != DBNull.Value)
                        ddlNhomHoSo.SelectedValue = dr["ID_NHOMHOSO"].ToString();

                    if (dr["HOP_ID"] != DBNull.Value)
                        ddlHop.SelectedValue = dr["HOP_ID"].ToString();

                    if (dr["MA_KVHC"] != DBNull.Value)
                        ddlKVHC.SelectedValue = dr["MA_KVHC"].ToString();

                    if (dr["NGAY_BAT_DAU"] != DBNull.Value)
                        txtNgayBatDau.Text =
                            Convert.ToDateTime(dr["NGAY_BAT_DAU"]).ToString("yyyy-MM-dd");

                    if (dr["NGAY_KET_THUC"] != DBNull.Value)
                        txtNgayKetThuc.Text =
                            Convert.ToDateTime(dr["NGAY_KET_THUC"]).ToString("yyyy-MM-dd");
                }
            }
        }
        private void LoadNextMaHoSo()
        {
            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(
                @"SELECT ISNULL(MAX(CAST(MA_HOSO AS INT)),0)+1 
          FROM HOSOKHO 
          WHERE ISNUMERIC(MA_HOSO)=1", cn))
            {
                cn.Open();
                object val = cmd.ExecuteScalar();
                txtMaHoSo.Text = val == null ? "1" : val.ToString();
            }
        }
        #region LOAD DANH MỤC

        private void LoadDonVi()
        {
            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand())
            {
                cmd.Connection = cn;

                if (IsAdmin)
                {
                    cmd.CommandText =
                        "SELECT DONVI_ID,TEN_DONVI FROM DONVI WHERE TRANG_THAI=1";
                }
                else
                {
                    if (UserDonVi == null || UserDonVi.Count == 0)
                        Response.Redirect("AccessDenied.aspx");

                    string inClause = string.Join(",", UserDonVi);
                    cmd.CommandText =
                        $"SELECT DONVI_ID,TEN_DONVI FROM DONVI WHERE DONVI_ID IN ({inClause})";
                }

                cn.Open();
                ddlDonVi.DataSource = cmd.ExecuteReader();
                ddlDonVi.DataTextField = "TEN_DONVI";
                ddlDonVi.DataValueField = "DONVI_ID";
                ddlDonVi.DataBind();

                if (!IsAdmin)
                    ddlDonVi.Enabled = false;
            }
        }

        private void LoadLoaiHoSo()
        {
            using (SqlDataAdapter da =
                new SqlDataAdapter("SELECT ID_LOAIHOSO,TEN_LOAIHOSO FROM DM_LOAIHOSO WHERE TRANG_THAI=1", _cnn))
            {
                DataTable dt = new DataTable();
                da.Fill(dt);
                ddlLoaiHoSo.DataSource = dt;
                ddlLoaiHoSo.DataTextField = "TEN_LOAIHOSO";
                ddlLoaiHoSo.DataValueField = "ID_LOAIHOSO";
                ddlLoaiHoSo.DataBind();
            }
        }

        private void LoadNhomHoSo()
        {
            using (SqlDataAdapter da =
                new SqlDataAdapter("SELECT ID_NHOMHOSO,TEN_NHOMHOSO FROM DM_NHOMHOSO WHERE TRANG_THAI=1", _cnn))
            {
                DataTable dt = new DataTable();
                da.Fill(dt);
                ddlNhomHoSo.DataSource = dt;
                ddlNhomHoSo.DataTextField = "TEN_NHOMHOSO";
                ddlNhomHoSo.DataValueField = "ID_NHOMHOSO";
                ddlNhomHoSo.DataBind();
            }
        }

        private void LoadNamHoSo()
        {
            for (int y = DateTime.Now.Year; y >= 1990; y--)
                ddlNamHoSo.Items.Add(y.ToString());
        }

        private void LoadHop()
        {
            using (SqlDataAdapter da =
                new SqlDataAdapter("SELECT HOP_ID,SO_HOP FROM HOP WHERE IS_DELETE=0", _cnn))
            {
                DataTable dt = new DataTable();
                da.Fill(dt);
                ddlHop.DataSource = dt;
                ddlHop.DataTextField = "SO_HOP";
                ddlHop.DataValueField = "HOP_ID";
                ddlHop.DataBind();
                ddlHop.Items.Insert(0, new ListItem("-- Không chọn --", ""));
            }
        }

        protected void chkXaSapNhap_CheckedChanged(object sender, EventArgs e)
            => LoadXa(chkXaSapNhap.Checked);

        protected void ChkXaCu_CheckedChanged(object sender, EventArgs e)
            => LoadXa(chkXaCu.Checked);

        private void LoadXa(bool hienXaCu)
        {
            string sql;

            if (hienXaCu)
            {
                sql = @"
SELECT MA_KVHC,
CASE WHEN TRANG_THAI=1 THEN TEN_KVHC
ELSE ISNULL(TEN_KVHC_TRACUU,TEN_KVHC)
END TEN_HIENTHI
FROM DM_KVHC
WHERE CAP_KVHC=1
ORDER BY TEN_HIENTHI";
            }
            else
            {
                sql = @"
SELECT MA_KVHC,TEN_KVHC TEN_HIENTHI
FROM DM_KVHC
WHERE CAP_KVHC=1 AND TRANG_THAI=1
ORDER BY TEN_KVHC";
            }

            using (SqlDataAdapter da = new SqlDataAdapter(sql, _cnn))
            {
                DataTable dt = new DataTable();
                da.Fill(dt);

                ddlKVHC.DataSource = dt;
                ddlKVHC.DataTextField = "TEN_HIENTHI";
                ddlKVHC.DataValueField = "MA_KVHC";
                ddlKVHC.DataBind();
                ddlKVHC.Items.Insert(0, new ListItem("-- Chọn xã --", ""));

                ddlXa.DataSource = dt;
                ddlXa.DataTextField = "TEN_HIENTHI";
                ddlXa.DataValueField = "MA_KVHC";
                ddlXa.DataBind();
                ddlXa.Items.Insert(0, new ListItem("-- Chọn xã --", ""));
            }
        }

        #endregion
        private string GetFilterValue(string id)
        {
            if (gvHoSo.HeaderRow == null) return null;

            TextBox txt = gvHoSo.HeaderRow.FindControl(id) as TextBox;
            return txt?.Text.Trim();
        }
        #region GRID

        private void BindGrid()
        {
            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand())
            {
                cmd.Connection = cn;

                cmd.CommandText = @"
SELECT H.HOSO_ID,
       H.MA_HOSO,
       H.TEN_HOSO,
       H.NAM_HOSO,
       HP.SO_HOP
FROM HOSOKHO H
LEFT JOIN HOP HP ON H.HOP_ID = HP.HOP_ID
WHERE H.IS_DELETE = 0";

                if (!IsAdmin && UserDonVi != null && UserDonVi.Count > 0)
                {
                    string inClause = string.Join(",", UserDonVi);
                    cmd.CommandText += $" AND H.DONVI_ID IN ({inClause})";
                }

                // ===== FILTER =====
                string hop = GetFilterValue("txtF_Hop");
                string ma = GetFilterValue("txtF_MaHoSo");
                string nd = GetFilterValue("txtF_NoiDung");
                string nam = GetFilterValue("txtF_Nam");

                if (!string.IsNullOrEmpty(hop))
                {
                    cmd.CommandText += " AND HP.SO_HOP LIKE @HOP";
                    cmd.Parameters.AddWithValue("@HOP", "%" + hop + "%");
                }

                if (!string.IsNullOrEmpty(ma))
                {
                    cmd.CommandText += " AND H.MA_HOSO LIKE @MA";
                    cmd.Parameters.AddWithValue("@MA", "%" + ma + "%");
                }

                if (!string.IsNullOrEmpty(nd))
                {
                    cmd.CommandText += " AND H.TEN_HOSO LIKE @ND";
                    cmd.Parameters.AddWithValue("@ND", "%" + nd + "%");
                }

                if (!string.IsNullOrEmpty(nam))
                {
                    cmd.CommandText += " AND H.NAM_HOSO LIKE @NAM";
                    cmd.Parameters.AddWithValue("@NAM", "%" + nam + "%");
                }

                cmd.CommandText += " ORDER BY H.HOSO_ID DESC";

                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    gvHoSo.DataSource = dt;
                    gvHoSo.DataBind();
                }
            }
        }

        protected void GvHoSo_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvHoSo.PageIndex = e.NewPageIndex;
            BindGrid();
        }

        protected void BtnDelete_Command(object sender, CommandEventArgs e)
        {
            long id = Convert.ToInt64(e.CommandArgument);

            if (!IsHoSoInScope(id))
                Response.Redirect("AccessDenied.aspx");

            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd =
                new SqlCommand("UPDATE HOSOKHO SET IS_DELETE=1 WHERE HOSO_ID=@ID", cn))
            {
                cmd.Parameters.AddWithValue("@ID", id);
                cn.Open();
                cmd.ExecuteNonQuery();
            }

            BindGrid();
        }

        #endregion

        #region SCOPE

        private bool IsHoSoInScope(long id)
        {
            if (IsAdmin) return true;

            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd =
                new SqlCommand("SELECT DONVI_ID FROM HOSOKHO WHERE HOSO_ID=@ID", cn))
            {
                cmd.Parameters.AddWithValue("@ID", id);
                cn.Open();
                object dv = cmd.ExecuteScalar();

                if (dv == null) return false;

                return UserDonVi.Contains(Convert.ToInt32(dv));
            }
        }

        #endregion

        #region THỬA ĐẤT

        private void InitThuadat()
        {
            DataTable dt = new DataTable();
            dt.Columns.Add("SO_TO");
            dt.Columns.Add("SO_THUA");
            dt.Columns.Add("DIEN_TICH");
            dt.Columns.Add("GHI_CHU");
            dt.Columns.Add("MA_KVHC");
            ViewState["TD"] = dt;
        }

        protected void BtnAddThuadat_Click(object sender, EventArgs e)
        {
            DataTable dt = (DataTable)ViewState["TD"];

            dt.Rows.Add(
                txtSoTo.Text,
                txtSoThua.Text,
                txtDienTich.Text,
                txtGhiChuTD.Text,
                ddlXa.SelectedValue
            );

            ViewState["TD"] = dt;
            gvThuadat.DataSource = dt;
            gvThuadat.DataBind();
        }

        protected void GvThuadat_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "DeleteTd")
            {
                int index = Convert.ToInt32(e.CommandArgument);
                DataTable dt = (DataTable)ViewState["TD"];
                dt.Rows.RemoveAt(index);
                ViewState["TD"] = dt;
                gvThuadat.DataSource = dt;
                gvThuadat.DataBind();
            }
        }

        private void LoadThuadatForEdit(long id)
        {
            using (SqlDataAdapter da =
                new SqlDataAdapter("SELECT SO_TO_BANDO SO_TO,SO_THUA,DIEN_TICH,GHI_CHU,MA_KVHC FROM HOSO_THUADAT WHERE HOSO_ID=@ID", _cnn))
            {
                da.SelectCommand.Parameters.AddWithValue("@ID", id);
                DataTable dt = new DataTable();
                da.Fill(dt);
                ViewState["TD"] = dt;
                gvThuadat.DataSource = dt;
                gvThuadat.DataBind();
            }
        }

        #endregion
    }
}