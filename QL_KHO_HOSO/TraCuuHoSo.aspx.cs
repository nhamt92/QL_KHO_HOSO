using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace QL_KHO_HOSO
{
    public partial class TraCuuHoSo : BasePage
    {
        protected override string RequiredPermission => PermissionCode.TRA_CUU;

        private readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        private bool IsAdmin =>
            Session["IS_ADMIN"] != null && Convert.ToBoolean(Session["IS_ADMIN"]);

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadNamHoSo();
                LoadXa(false);
                LoadLoaiHoSo();
                LoadNhomHoSo();

                hfSearchMode.Value = "basic";
                hfThuadatOpen.Value = "0";

                BindBasic();
            }

            ScriptManager.RegisterStartupScript(
                this, GetType(), "restoreMode",
                "switchSearchMode('" + hfSearchMode.Value + "');", true);
        }

        #region EVENT HANDLERS

        protected void BtnSearchBasic_Click(object sender, EventArgs e)
        {
            hfSearchMode.Value = "basic";
            BindBasic();
        }

        protected void BtnClearBasic_Click(object sender, EventArgs e)
        {
            txtBasicKeyword.Text = "";
            hfSearchMode.Value = "basic";
            BindBasic();
        }

        protected void BtnSearchAdvanced_Click(object sender, EventArgs e)
        {
            hfSearchMode.Value = "advanced";
            BindAdvanced();
        }

        protected void BtnClearAdvanced_Click(object sender, EventArgs e)
        {
            // Dropdown
            ddlLoaiHoSo.SelectedIndex = 0;
            ddlNhomHoSo.SelectedIndex = 0;
            ddlKVHC.SelectedIndex = 0;
            ddlNamHoSo.SelectedIndex = 0;

            // Text
            txtSoHop.Text = "";
            txtSoHoSo.Text = "";
            txtMaHsTTHC.Text = "";
            txtTenHoSo.Text = "";
            txtNgayBatDau.Text = "";
            txtNgayKetThuc.Text = "";

            // Chủ
            txtTenChu.Text = "";
            txtSoGiayTo.Text = "";
            txtNamSinh.Text = "";
            txtDiaChi.Text = "";

            // Thửa đất
            txtSoThua.Text = "";
            txtSoToBanDo.Text = "";

            chkXaCu.Checked = false;
            LoadXa(false);              // bind lại chỉ xã đang dùng
            ddlKVHC.ClearSelection();   // clear selection
            ddlKVHC.SelectedIndex = 0;  // chọn "-- Tất cả --"

            hfSearchMode.Value = "advanced";
            BindAdvanced();
        }

        protected void BtnSearchDoc_Click(object sender, EventArgs e)
        {
            hfSearchMode.Value = "doc";
            BindDocument();
        }

        protected void BtnClearDoc_Click(object sender, EventArgs e)
        {
            txtSoKyHieuVB.Text = "";
            txtTacGia.Text = "";
            txtTrichYeu.Text = "";

            hfSearchMode.Value = "doc";
            BindDocument();
        }
        private void LoadLoaiHoSo()
        {
            using (SqlDataAdapter da = new SqlDataAdapter(
                "SELECT ID_LOAIHOSO, TEN_LOAIHOSO FROM DM_LOAIHOSO WHERE TRANG_THAI = 1",
                _cnn))
            {
                DataTable dt = new DataTable();
                da.Fill(dt);

                ddlLoaiHoSo.DataSource = dt;
                ddlLoaiHoSo.DataTextField = "TEN_LOAIHOSO";
                ddlLoaiHoSo.DataValueField = "ID_LOAIHOSO";
                ddlLoaiHoSo.DataBind();
                ddlLoaiHoSo.Items.Insert(0, new ListItem("-- Tất cả --", ""));
            }
        }
        protected void ChkXaCu_CheckedChanged(object sender, EventArgs e)
        {
            LoadXa(chkXaCu.Checked);
        }

        protected void GvHoSo_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvHoSo.PageIndex = e.NewPageIndex;

            if (hfSearchMode.Value == "doc")
                BindDocument();
            else if (hfSearchMode.Value == "advanced")
                BindAdvanced();
            else
                BindBasic();
        }

        #endregion

        #region LOAD

        private void LoadNamHoSo()
        {
            ddlNamHoSo.Items.Clear();
            ddlNamHoSo.Items.Add(new ListItem("-- Tất cả --", ""));
            for (int y = DateTime.Now.Year; y >= 1990; y--)
                ddlNamHoSo.Items.Add(new ListItem(y.ToString(), y.ToString()));
        }

        private void LoadXa(bool hienXaCu)
        {
            string sql;

            if (hienXaCu)
            {
                // Load tất cả xã (cả cũ và mới)
                sql = @"
        SELECT MA_KVHC,
               CASE 
                   WHEN TRANG_THAI = 1 THEN TEN_KVHC
                   ELSE ISNULL(TEN_KVHC_TRACUU, TEN_KVHC)
               END AS TEN_HIENTHI
        FROM DM_KVHC
        WHERE CAP_KVHC = 1
        ORDER BY TEN_HIENTHI";
            }
            else
            {
                // Chỉ xã đang sử dụng
                sql = @"
        SELECT MA_KVHC,
               TEN_KVHC AS TEN_HIENTHI
        FROM DM_KVHC
        WHERE CAP_KVHC = 1
        AND TRANG_THAI = 1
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
                ddlKVHC.Items.Insert(0, new ListItem("-- Tất cả xã / phường --", ""));
            }
        }

        private void LoadNhomHoSo()
        {
            using (SqlDataAdapter da = new SqlDataAdapter(
                "SELECT ID_NHOMHOSO, TEN_NHOMHOSO FROM DM_NHOMHOSO WHERE TRANG_THAI=1", _cnn))
            {
                DataTable dt = new DataTable();
                da.Fill(dt);

                ddlNhomHoSo.DataSource = dt;
                ddlNhomHoSo.DataTextField = "TEN_NHOMHOSO";
                ddlNhomHoSo.DataValueField = "ID_NHOMHOSO";
                ddlNhomHoSo.DataBind();
                ddlNhomHoSo.Items.Insert(0, new ListItem("-- Tất cả --", ""));
            }
        }

        #endregion

        #region SEARCH

        /*private void ApplyKhoScope(SqlCommand cmd)
        {
            int currentKho =
                Session["CURRENT_KHO_ID"] == null
                ? 0
                : Convert.ToInt32(Session["CURRENT_KHO_ID"]);

            bool isAdmin =
                Session["IS_ADMIN"] != null &&
                Convert.ToBoolean(Session["IS_ADMIN"]);

            // Admin + chọn "Toàn hệ thống"
            if (isAdmin && currentKho == 0)
                return;

            // User chọn "Tất cả kho"
            if (currentKho == -1)
            {
                var khoSet = Session["USER_KHO"] as HashSet<int>;
                if (khoSet == null || khoSet.Count == 0)
                    return;

                int i = 0;
                List<string> paramNames = new List<string>();

                foreach (var id in khoSet)
                {
                    string param = "@k" + i++;
                    paramNames.Add(param);
                    cmd.Parameters.AddWithValue(param, id);
                }

                cmd.CommandText += $" AND K.KHO_ID IN ({string.Join(",", paramNames)})";
                return;
            }

            // Chọn 1 kho cụ thể
            if (currentKho > 0)
            {
                cmd.CommandText += " AND K.KHO_ID = @KHO_ID";
                cmd.Parameters.AddWithValue("@KHO_ID", currentKho);
            }
        }*/
        private void ApplyDonViScope(SqlCommand cmd)
        {
            bool isAdmin =
                Session["IS_ADMIN"] != null &&
                Convert.ToBoolean(Session["IS_ADMIN"]);

            if (isAdmin)
                return;

            var donviSet = Session["USER_DONVI"] as HashSet<int>;

            if (donviSet == null || donviSet.Count == 0)
            {
                // Không có quyền đơn vị nào -> không trả dữ liệu
                cmd.CommandText += " AND 1=0";
                return;
            }

            int i = 0;
            List<string> paramNames = new List<string>();

            foreach (var id in donviSet)
            {
                string param = "@dv" + i++;
                paramNames.Add(param);
                cmd.Parameters.AddWithValue(param, id);
            }

            cmd.CommandText += $" AND H.DONVI_ID IN ({string.Join(",", paramNames)})";
        }

        private void BindBasic()
        {
            SqlCommand cmd = new SqlCommand(@"
SELECT H.HOSO_ID,
       HP.SO_HOP,
       H.MA_HOSO,
       H.TEN_HOSO,
       H.NAM_HOSO,
       D.TEN_DONVI
FROM HOSOKHO H
JOIN HOP HP ON HP.HOP_ID = H.HOP_ID
JOIN NGAN N ON N.NGAN_ID = HP.NGAN_ID
JOIN KE K ON K.KE_ID = N.KE_ID
LEFT JOIN DONVI D ON D.DONVI_ID = H.DONVI_ID
WHERE H.IS_DELETE = 0
AND HP.IS_DELETE = 0
", new SqlConnection(_cnn));

            if (!string.IsNullOrWhiteSpace(txtBasicKeyword.Text))
            {
                cmd.CommandText += @"
AND (
    H.TEN_HOSO LIKE @KW
    OR H.MA_HOSO LIKE @KW
    OR HP.SO_HOP LIKE @KW
)";
                cmd.Parameters.AddWithValue("@KW", "%" + txtBasicKeyword.Text.Trim() + "%");
            }

            ApplyDonViScope(cmd);

            cmd.CommandText += " ORDER BY H.HOSO_ID DESC";

            FillGrid(cmd);
        }

        private void BindAdvanced()
        {
            SqlCommand cmd = new SqlCommand(@"
SELECT H.HOSO_ID,
       HP.SO_HOP,
       H.MA_HOSO,
       H.TEN_HOSO,
       H.NAM_HOSO,
       D.TEN_DONVI
FROM HOSOKHO H
JOIN HOP HP ON HP.HOP_ID = H.HOP_ID
JOIN NGAN N ON N.NGAN_ID = HP.NGAN_ID
JOIN KE K ON K.KE_ID = N.KE_ID
LEFT JOIN DONVI D ON D.DONVI_ID = H.DONVI_ID
WHERE H.IS_DELETE = 0
AND HP.IS_DELETE = 0
", new SqlConnection(_cnn));

            // ===== SỐ HỘP =====
            if (!string.IsNullOrWhiteSpace(txtSoHop.Text))
            {
                cmd.CommandText += " AND HP.SO_HOP LIKE @SOHOP";
                cmd.Parameters.AddWithValue("@SOHOP",
                    "%" + txtSoHop.Text.Trim() + "%");
            }

            // ===== SỐ HỒ SƠ =====
            if (!string.IsNullOrWhiteSpace(txtSoHoSo.Text))
            {
                cmd.CommandText += " AND H.MA_HOSO LIKE @SOHOSO";
                cmd.Parameters.AddWithValue("@SOHOSO",
                    "%" + txtSoHoSo.Text.Trim() + "%");
            }

            // ===== NỘI DUNG HỒ SƠ =====
            if (!string.IsNullOrWhiteSpace(txtTenHoSo.Text))
            {
                cmd.CommandText += " AND H.TEN_HOSO LIKE @TEN";
                cmd.Parameters.AddWithValue("@TEN",
                    "%" + txtTenHoSo.Text.Trim() + "%");
            }

            // ===== MÃ HS TTHC =====
            if (!string.IsNullOrWhiteSpace(txtMaHsTTHC.Text))
            {
                cmd.CommandText += " AND H.MAHS_TTHC LIKE @MAHSTTHC";
                cmd.Parameters.AddWithValue("@MAHSTTHC",
                    "%" + txtMaHsTTHC.Text.Trim() + "%");
            }

            // ===== NĂM =====
            if (!string.IsNullOrWhiteSpace(ddlNamHoSo.SelectedValue))
            {
                cmd.CommandText += " AND H.NAM_HOSO = @NAM";
                cmd.Parameters.AddWithValue("@NAM",
                    ddlNamHoSo.SelectedValue);
            }

            // ===== LOẠI HỒ SƠ =====
            if (!string.IsNullOrWhiteSpace(ddlLoaiHoSo.SelectedValue))
            {
                cmd.CommandText += " AND H.ID_LOAIHOSO = @LOAI";
                cmd.Parameters.AddWithValue("@LOAI",
                    ddlLoaiHoSo.SelectedValue);
            }

            // ===== NHÓM HỒ SƠ =====
            if (!string.IsNullOrWhiteSpace(ddlNhomHoSo.SelectedValue))
            {
                cmd.CommandText += " AND H.ID_NHOMHOSO = @NHOM";
                cmd.Parameters.AddWithValue("@NHOM",
                    ddlNhomHoSo.SelectedValue);
            }

            // ===== XÃ / PHƯỜNG =====
            if (!string.IsNullOrWhiteSpace(ddlKVHC.SelectedValue))
            {
                cmd.CommandText += " AND H.MA_KVHC = @KVHC";
                cmd.Parameters.AddWithValue("@KVHC",
                    ddlKVHC.SelectedValue);
            }

            // ===== TỪ NGÀY =====
            if (!string.IsNullOrWhiteSpace(txtNgayBatDau.Text))
            {
                cmd.CommandText += " AND H.NGAY_TAO >= @TUNGAY";
                cmd.Parameters.AddWithValue("@TUNGAY",
                    Convert.ToDateTime(txtNgayBatDau.Text));
            }

            // ===== ĐẾN NGÀY =====
            if (!string.IsNullOrWhiteSpace(txtNgayKetThuc.Text))
            {
                cmd.CommandText += " AND H.NGAY_TAO <= @DENNGAY";
                cmd.Parameters.AddWithValue("@DENNGAY",
                    Convert.ToDateTime(txtNgayKetThuc.Text));
            }

            // ===== SCOPE KHO =====
            ApplyDonViScope(cmd);

            cmd.CommandText += " ORDER BY H.HOSO_ID DESC";

            FillGrid(cmd);
        }

        private void BindDocument()
        {
            SqlCommand cmd = new SqlCommand(@"
SELECT H.HOSO_ID,
       HP.SO_HOP,
       H.MA_HOSO,
       H.TEN_HOSO,
       H.NAM_HOSO,
       D.TEN_DONVI,
       CT.TRICHYEUND,
       CT.SOKYHIEUVB,
       CT.TACGIAVB
FROM HOSOCHITIET CT
JOIN HOSOKHO H ON CT.HOSO_ID = H.HOSO_ID
JOIN HOP HP ON HP.HOP_ID = H.HOP_ID
JOIN NGAN N ON N.NGAN_ID = HP.NGAN_ID
JOIN KE K ON K.KE_ID = N.KE_ID
LEFT JOIN DONVI D ON D.DONVI_ID = H.DONVI_ID
WHERE CT.ISDELETE = 0
AND H.IS_DELETE = 0
AND HP.IS_DELETE = 0
", new SqlConnection(_cnn));

            if (!string.IsNullOrWhiteSpace(txtSoKyHieuVB.Text))
            {
                cmd.CommandText += " AND CT.SOKYHIEUVB LIKE @SOKYHIEU";
                cmd.Parameters.AddWithValue("@SOKYHIEU",
                    "%" + txtSoKyHieuVB.Text.Trim() + "%");
            }

            if (!string.IsNullOrWhiteSpace(txtTacGia.Text))
            {
                cmd.CommandText += " AND CT.TACGIAVB LIKE @TACGIA";
                cmd.Parameters.AddWithValue("@TACGIA",
                    "%" + txtTacGia.Text.Trim() + "%");
            }

            if (!string.IsNullOrWhiteSpace(txtTrichYeu.Text))
            {
                cmd.CommandText += " AND CT.TRICHYEUND LIKE @TRICHYEU";
                cmd.Parameters.AddWithValue("@TRICHYEU",
                    "%" + txtTrichYeu.Text.Trim() + "%");
            }

            ApplyDonViScope(cmd);

            cmd.CommandText += " ORDER BY H.HOSO_ID DESC";

            FillGrid(cmd);
        }

        #endregion

        #region GRID

        private void FillGrid(SqlCommand cmd)
        {
            using (SqlDataAdapter da = new SqlDataAdapter(cmd))
            {
                DataTable dt = new DataTable();
                da.Fill(dt);

                dt.Columns.Add("STT", typeof(int));
                dt.Columns.Add("DISPLAY_HTML", typeof(string));

                for (int i = 0; i < dt.Rows.Count; i++)
                {
                    dt.Rows[i]["STT"] = i + 1;

                    string ten = dt.Rows[i]["TEN_HOSO"].ToString();
                    int id = Convert.ToInt32(dt.Rows[i]["HOSO_ID"]);

                    string html;

                    if (dt.Columns.Contains("TRICHYEUND") &&
                        dt.Rows[i]["TRICHYEUND"] != DBNull.Value)
                    {
                        string trich = dt.Rows[i]["TRICHYEUND"].ToString();

                        html = $@"
<div class='doc-title'>
    Văn bản: {HttpUtility.HtmlEncode(trich)}
</div>
<div>
    Thuộc hồ sơ:
    <a class='hoso-link'
       href='ChiTietHoSo.aspx?HOSO_ID={id}'>
       {HttpUtility.HtmlEncode(ten)}
    </a>
</div>";
                    }
                    else
                    {
                        html =
                            $"<a class='hoso-link' href='ChiTietHoSo.aspx?HOSO_ID={id}'>{HttpUtility.HtmlEncode(ten)}</a>";
                    }

                    dt.Rows[i]["DISPLAY_HTML"] = html;
                }

                gvHoSo.DataSource = dt;
                gvHoSo.DataBind();

                // ===== PHẦN FIX RANGE PHÂN TRANG =====
                int totalRecords = dt.Rows.Count;
                int pageSize = gvHoSo.PageSize;
                int pageIndex = gvHoSo.PageIndex;

                int start = totalRecords == 0 ? 0 : pageIndex * pageSize + 1;
                int end = Math.Min((pageIndex + 1) * pageSize, totalRecords);

                lblFound.Text = totalRecords == 0
                    ? "Tìm thấy 0 bản ghi"
                    : $"Hiển thị {start} - {end} trong tổng số {totalRecords} bản ghi";
            }
        }

        #endregion
    }
}