using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Net;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace QL_KHO_HOSO
{
    public partial class NhapChiTietHoSo : Page
    {
        private readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        private long HoSoId =>
            long.TryParse(Request.QueryString["HOSO_ID"], out long id) ? id : 0;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindGrid();
            }
        }

        protected void BtnAdd_Click(object sender, EventArgs e)
        {
            ValidateNgay();

            if (fuPdf.HasFile && Path.GetExtension(fuPdf.FileName).ToLower() != ".pdf")
            {
                ShowError("Chỉ cho phép file PDF.");
                return;
            }

            int donViId = Convert.ToInt32(Session["DONVI_ID"]);
            long chiTietId;

            // =========================
            // PHÂN BIỆT THÊM / SỬA
            // =========================
            if (ViewState["EDIT_ID"] != null)
            {
                // 👉 ĐANG SỬA
                chiTietId = Convert.ToInt64(ViewState["EDIT_ID"]);
                UpdateChiTiet((int)chiTietId);
            }
            else
            {
                // 👉 THÊM MỚI
                chiTietId = InsertChiTiet(donViId);
            }

            // =========================
            // FILE: DÙ THÊM HAY SỬA ĐỀU OK
            // =========================
            if (fuPdf.HasFile)
            {
                SaveOrUpdateFile(chiTietId, donViId);
            }

            ViewState["EDIT_ID"] = null;
            ClearForm();
            BindGrid();

            ShowSuccess("✔ Đã lưu hồ sơ chi tiết");
        }


        protected void GvFile_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int id = Convert.ToInt32(e.CommandArgument);

            if (e.CommandName == "CmdEdit")
            {
                ViewState["EDIT_ID"] = id;
                LoadChiTiet(id);
                btnAdd.Text = "💾 Lưu sửa";
            }
            else if (e.CommandName == "CmdDelete")
            {
                SoftDelete(id);
                BindGrid();
            }
            else if (e.CommandName == "CmdDeleteFile")
            {
                SoftDeleteFile(id);
                BindGrid();
                ShowSuccess("✔ Đã xóa file đính kèm");
            }
        }
        private void SoftDeleteFile(int chiTietId)
        {
            using (SqlConnection cnn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(
                "UPDATE HOSOFILE SET IS_DELETE = 1 WHERE HOSOCHITIET_ID = @ID", cnn))
            {
                cmd.Parameters.AddWithValue("@ID", chiTietId);
                cnn.Open();
                cmd.ExecuteNonQuery();
            }
        }


        protected void BtnDeleteSelected_Click(object sender, EventArgs e)
        {
            string[] selectedIds = Request.Form.GetValues("chkSelect");

            if (selectedIds == null || selectedIds.Length == 0)
            {
                ShowError("Chưa chọn hồ sơ nào để xóa.");
                return;
            }

            using (SqlConnection cnn = new SqlConnection(_cnn))
            {
                cnn.Open();

                foreach (string idStr in selectedIds)
                {
                    if (!int.TryParse(idStr, out int id)) continue;

                    using (SqlCommand cmdFile = new SqlCommand(
                        "UPDATE HOSOFILE SET IS_DELETE = 1 WHERE HOSOCHITIET_ID = @ID", cnn))
                    {
                        cmdFile.Parameters.AddWithValue("@ID", id);
                        cmdFile.ExecuteNonQuery();
                    }

                    using (SqlCommand cmd = new SqlCommand(
                        "UPDATE HOSOCHITIET SET ISDELETE = 1 WHERE HOSOCHITIET_ID = @ID", cnn))
                    {
                        cmd.Parameters.AddWithValue("@ID", id);
                        cmd.ExecuteNonQuery();
                    }
                }
            }

            BindGrid();
            ShowSuccess("✔ Đã xóa các hồ sơ đã chọn");
        }

        private long InsertChiTiet(int donViId)
        {
            using (SqlConnection cnn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(@"
INSERT INTO HOSOCHITIET
(
    HOSO_ID, SOHOSO, SOKYHIEUVB, TOSO, TACGIAVB,
    NGAYTHANG, GHICHU, TRICHYEUND, MADONVI, NGAYTAO, ISDELETE
)
OUTPUT INSERTED.HOSOCHITIET_ID
VALUES
(
    @HOSO_ID,
    (SELECT ISNULL(MAX(SOHOSO),0)+1 FROM HOSOCHITIET WHERE HOSO_ID=@HOSO_ID),
    @SOKYHIEUVB, @TOSO, @TACGIAVB,
    @NGAYTHANG, @GHICHU, @TRICHYEUND,
    @MADONVI, GETDATE(), 0
)", cnn))
            {
                cmd.Parameters.AddWithValue("@HOSO_ID", HoSoId);
                cmd.Parameters.AddWithValue("@SOKYHIEUVB", txtSoKyHieuVB.Text.Trim());
                cmd.Parameters.AddWithValue("@TOSO", txtToSo.Text.Trim());
                cmd.Parameters.AddWithValue("@TACGIAVB", txtTacGiaVB.Text.Trim());
                cmd.Parameters.AddWithValue("@GHICHU", txtGhiChu.Text.Trim());
                cmd.Parameters.AddWithValue("@TRICHYEUND", txtTrichYeu.Text.Trim());
                cmd.Parameters.AddWithValue("@MADONVI", donViId);
                cmd.Parameters.AddWithValue("@NGAYTHANG",
                    string.IsNullOrWhiteSpace(txtNgayVanBan.Text)
                        ? (object)DBNull.Value
                        : DateTime.Parse(txtNgayVanBan.Text));

                cnn.Open();
                return Convert.ToInt64(cmd.ExecuteScalar());
            }
        }
        private void UpdateChiTiet(int id)
        {
            using (SqlConnection cnn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(@"
UPDATE HOSOCHITIET SET
    SOKYHIEUVB = @SOKYHIEUVB,
    TOSO       = @TOSO,
    TACGIAVB   = @TACGIAVB,
    NGAYTHANG  = @NGAYTHANG,
    GHICHU     = @GHICHU,
    TRICHYEUND= @TRICHYEUND
WHERE HOSOCHITIET_ID = @ID", cnn))
            {
                cmd.Parameters.AddWithValue("@ID", id);
                cmd.Parameters.AddWithValue("@SOKYHIEUVB", txtSoKyHieuVB.Text.Trim());
                cmd.Parameters.AddWithValue("@TOSO", txtToSo.Text.Trim());
                cmd.Parameters.AddWithValue("@TACGIAVB", txtTacGiaVB.Text.Trim());
                cmd.Parameters.AddWithValue("@GHICHU", txtGhiChu.Text.Trim());
                cmd.Parameters.AddWithValue("@TRICHYEUND", txtTrichYeu.Text.Trim());
                cmd.Parameters.AddWithValue("@NGAYTHANG",
                    string.IsNullOrWhiteSpace(txtNgayVanBan.Text)
                        ? (object)DBNull.Value
                        : DateTime.Parse(txtNgayVanBan.Text));

                cnn.Open();
                cmd.ExecuteNonQuery();
            }
        }

        private void SaveOrUpdateFile(long chiTietId, int donViId)
        {
            string maHoSo;

            using (SqlConnection cnn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(@"
SELECT H.MA_HOSO
FROM HOSOCHITIET C
JOIN HOSOKHO H ON C.HOSO_ID = H.HOSO_ID
WHERE C.HOSOCHITIET_ID = @ID", cnn))
            {
                cmd.Parameters.AddWithValue("@ID", chiTietId);
                cnn.Open();
                maHoSo = Convert.ToString(cmd.ExecuteScalar());
            }

            string fileName = $"{maHoSo}.{chiTietId}.pdf";

            string ftpRoot = ConfigurationManager.AppSettings["ftpServer"];
            string ftpDir = $"{ftpRoot}/FILESCAN/{donViId}/{maHoSo}";
            string ftpFile = $"{ftpDir}/{fileName}";

            EnsureFtpDirectory($"{ftpRoot}/FILESCAN");
            EnsureFtpDirectory($"{ftpRoot}/FILESCAN/{donViId}");
            EnsureFtpDirectory(ftpDir);

            UploadFileToFtp(ftpFile, fuPdf.PostedFile);

            using (SqlConnection cnn = new SqlConnection(_cnn))
            {
                cnn.Open();

                using (SqlCommand chk = new SqlCommand(
                    "SELECT COUNT(1) FROM HOSOFILE WHERE HOSOCHITIET_ID=@ID AND IS_DELETE=0", cnn))
                {
                    chk.Parameters.AddWithValue("@ID", chiTietId);
                    int exists = Convert.ToInt32(chk.ExecuteScalar());

                    if (exists == 0)
                    {
                        using (SqlCommand ins = new SqlCommand(@"
INSERT INTO HOSOFILE
(HOSOCHITIET_ID, MA_HOSO, TEN_FILE, FORMAT, LOCATION, MADONVI, NGAYTAO, IS_DELETE)
VALUES
(@ID, @MA, @TEN, 'pdf', @LOC, @DV, GETDATE(), 0)", cnn))
                        {
                            ins.Parameters.AddWithValue("@ID", chiTietId);
                            ins.Parameters.AddWithValue("@MA", maHoSo);
                            ins.Parameters.AddWithValue("@TEN", fileName);
                            ins.Parameters.AddWithValue("@LOC", $"/FILESCAN/{donViId}/{maHoSo}/{fileName}");
                            ins.Parameters.AddWithValue("@DV", donViId);
                            ins.ExecuteNonQuery();
                        }
                    }
                }
            }
        }

        private void LoadChiTiet(int id)
        {
            using (SqlConnection cnn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(
                "SELECT * FROM HOSOCHITIET WHERE HOSOCHITIET_ID=@ID", cnn))
            {
                cmd.Parameters.AddWithValue("@ID", id);
                cnn.Open();

                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (r.Read())
                    {
                        txtSoKyHieuVB.Text = r["SOKYHIEUVB"].ToString();
                        txtToSo.Text = r["TOSO"].ToString();
                        txtTacGiaVB.Text = r["TACGIAVB"].ToString();
                        txtTrichYeu.Text = r["TRICHYEUND"].ToString();
                        txtGhiChu.Text = r["GHICHU"].ToString();
                        txtNgayVanBan.Text =
                            r["NGAYTHANG"] == DBNull.Value ? "" :
                            Convert.ToDateTime(r["NGAYTHANG"]).ToString("yyyy-MM-dd");
                    }
                }
            }
        }

        private void SoftDelete(int id)
        {
            using (SqlConnection cnn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(
                "UPDATE HOSOCHITIET SET ISDELETE=1 WHERE HOSOCHITIET_ID=@ID", cnn))
            {
                cmd.Parameters.AddWithValue("@ID", id);
                cnn.Open();
                cmd.ExecuteNonQuery();
            }
        }

        private void BindGrid()
        {
            using (SqlDataAdapter da = new SqlDataAdapter(@"
SELECT
    CT.HOSOCHITIET_ID,
    CT.SOKYHIEUVB,
    CT.TACGIAVB,
    CT.NGAYTHANG,
    CT.TOSO,
    CT.GHICHU,
    CT.TRICHYEUND,
    CASE
        WHEN F.FILE_ID IS NULL THEN NULL
        ELSE CONCAT('/ViewFile.aspx?id=', F.FILE_ID)
    END AS DUONGDANFILE
FROM HOSOCHITIET CT
LEFT JOIN HOSOFILE F
    ON CT.HOSOCHITIET_ID = F.HOSOCHITIET_ID
    AND F.IS_DELETE = 0
WHERE CT.HOSO_ID = @ID
  AND CT.ISDELETE = 0
ORDER BY CT.SOHOSO", _cnn))
            {
                da.SelectCommand.Parameters.AddWithValue("@ID", HoSoId);
                DataTable dt = new DataTable();
                da.Fill(dt);
                gvFile.DataSource = dt;
                gvFile.DataBind();
            }
        }

        private void UploadFileToFtp(string path, HttpPostedFile file)
        {
            FtpWebRequest req = (FtpWebRequest)WebRequest.Create(path);
            req.Method = WebRequestMethods.Ftp.UploadFile;
            req.Credentials = new NetworkCredential(
                ConfigurationManager.AppSettings["ftpUsername"],
                ConfigurationManager.AppSettings["ftpPassword"]);
            req.UseBinary = true;

            using (Stream s = req.GetRequestStream())
                file.InputStream.CopyTo(s);
        }

        private void EnsureFtpDirectory(string dir)
        {
            try
            {
                FtpWebRequest req = (FtpWebRequest)WebRequest.Create(dir);
                req.Method = WebRequestMethods.Ftp.MakeDirectory;
                req.Credentials = new NetworkCredential(
                    ConfigurationManager.AppSettings["ftpUsername"],
                    ConfigurationManager.AppSettings["ftpPassword"]);
                using (req.GetResponse()) { }
            }
            catch { }
        }

        private void ValidateNgay()
        {
            if (!string.IsNullOrWhiteSpace(txtNgayVanBan.Text))
            {
                DateTime d = DateTime.Parse(txtNgayVanBan.Text);
                if (d.Date > DateTime.Today)
                    throw new Exception("Ngày văn bản không hợp lệ.");
            }
        }
        protected void BtnClear_Click(object sender, EventArgs e)
        {
            ClearForm();
            ViewState["EDIT_ID"] = null;
            btnAdd.Text = "➕ Thêm / Lưu";
            ShowSuccess("✔ Đã làm mới dữ liệu nhập");
        }

        private void ClearForm()
        {
            txtSoKyHieuVB.Text = "";
            txtToSo.Text = "";
            txtTacGiaVB.Text = "";
            txtNgayVanBan.Text = "";
            txtTrichYeu.Text = "";
            txtGhiChu.Text = "";
        }

        private void ShowError(string msg)
        {
            lblMsg.Text = "❌ " + msg;
            lblMsg.CssClass = "alert alert-danger";
            lblMsg.Visible = true;
        }

        private void ShowSuccess(string msg)
        {
            lblMsg.Text = msg;
            lblMsg.CssClass = "alert alert-success";
            lblMsg.Visible = true;
        }
        protected void BtnPrintHoSoChiTiet_Click(object sender, EventArgs e)
        {
            Response.Redirect("InMucLucHoSo.aspx?HOSO_ID=" + HoSoId);
        }

    }
}
