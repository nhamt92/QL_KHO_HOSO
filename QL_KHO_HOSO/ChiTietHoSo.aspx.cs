using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.IO.Compression;
using System.Net;
using System.Web;
using System.Web.UI;

namespace QL_KHO_HOSO
{
    public partial class ChiTietHoSo : BasePage
    {
        protected override string RequiredPermission
    => PermissionCode.XEM_HOSO;
        private readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        protected int HoSoId =>
    int.TryParse(Request.QueryString["HOSO_ID"], out int id) ? id : 0;


        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (HoSoId <= 0) return;

                LoadHoSo();
                LoadTaiLieu();
                LoadThuadat();
            }
        }

        #region LOAD HỒ SƠ

        private void LoadHoSo()
        {
            using (SqlConnection cnn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(@"
        SELECT 
            HP.SO_HOP,
            H.MA_HOSO,
            H.NOI_DUNG_HOSO,      -- TÊN HỒ SƠ
            H.TEN_HOSO,           -- TÊN CHỦ
            H.NAM_HOSO,
            H.SO_TO,
            H.NGAY_BAT_DAU,
            H.NGAY_KET_THUC,
            H.SO_GIAYTO,
            H.NAMSINH,
            H.DIACHI,
            D.TEN_DONVI,
            L.TEN_LOAIHOSO,
            N.TEN_NHOMHOSO,
            H.MAHS_TTHC,
            X.TEN_KVHC
        FROM HOSOKHO H
        LEFT JOIN HOP HP ON HP.HOP_ID = H.HOP_ID
        LEFT JOIN DONVI D ON D.DONVI_ID = H.DONVI_ID
        LEFT JOIN DM_LOAIHOSO L ON H.ID_LOAIHOSO = L.ID_LOAIHOSO
        LEFT JOIN DM_NHOMHOSO N ON H.ID_NHOMHOSO = N.ID_NHOMHOSO
        LEFT JOIN DM_KVHC X ON X.MA_KVHC = H.MA_KVHC
        WHERE H.HOSO_ID = @ID", cnn))


            {
                cmd.Parameters.AddWithValue("@ID", HoSoId);
                ApplyDonViScope(cmd);
                cnn.Open();

                using (SqlDataReader dr = cmd.ExecuteReader())
                {
                    if (!dr.Read()) return;

                    lblSoHop.Text = dr["SO_HOP"]?.ToString();
                    lblSoHoSo.Text = dr["MA_HOSO"]?.ToString();
                    lblMaHsTTHC.Text = dr["MAHS_TTHC"]?.ToString();
                    lblXaPhuong.Text = dr["TEN_KVHC"]?.ToString();
                    lblTenHoSo.Text = dr["NOI_DUNG_HOSO"]?.ToString();

                    lblLoaiHoSo.Text = dr["TEN_LOAIHOSO"]?.ToString();
                    lblNhomHoSo.Text = dr["TEN_NHOMHOSO"]?.ToString();
                    lblDonVi.Text = dr["TEN_DONVI"]?.ToString();
                    lblSoTo.Text = dr["SO_TO"]?.ToString();
                    lblNamHoSo.Text = dr["NAM_HOSO"]?.ToString();

                    lblNgayBatDau.Text = dr["NGAY_BAT_DAU"] == DBNull.Value ? "" :
                                          Convert.ToDateTime(dr["NGAY_BAT_DAU"]).ToString("dd/MM/yyyy");
                    lblNgayKetThuc.Text = dr["NGAY_KET_THUC"] == DBNull.Value ? "" :
                                          Convert.ToDateTime(dr["NGAY_KET_THUC"]).ToString("dd/MM/yyyy");

                    // KHỐI CHỦ
                    lblTenChu.Text = dr["TEN_HOSO"]?.ToString();
                    lblSoGiayTo.Text = dr["SO_GIAYTO"]?.ToString();
                    lblNamSinh.Text = dr["NAMSINH"]?.ToString();
                    lblDiaChi.Text = dr["DIACHI"]?.ToString();
                }
            }
        }


        #endregion
        #region LOAD THỬA ĐẤT (1–N)

        private void LoadThuadat()
        {
            using (SqlDataAdapter da = new SqlDataAdapter(@"
        SELECT
            TD.SO_THUA,
            TD.SO_TO_BANDO,
            TD.DIEN_TICH,
            KV.TEN_KVHC
        FROM HOSO_THUADAT TD
        LEFT JOIN DM_KVHC KV ON TD.MA_KVHC = KV.MA_KVHC
        WHERE TD.HOSO_ID = @ID
        ORDER BY TD.SO_TO_BANDO, TD.SO_THUA
    ", _cnn))
            {
                da.SelectCommand.Parameters.AddWithValue("@ID", HoSoId);
                DataTable dt = new DataTable();
                da.Fill(dt);

                if (dt.Rows.Count == 0)
                {
                    pnlThuadat.Visible = false;
                    return;
                }

                pnlThuadat.Visible = true;
                rpThuadat.DataSource = dt;
                rpThuadat.DataBind();
            }
        }


        #endregion

        #region LOAD TÀI LIỆU

        private void LoadTaiLieu()
        {
            using (SqlDataAdapter da = new SqlDataAdapter(@"
    SELECT
        CT.SOKYHIEUVB,
        CT.TACGIAVB,
        CT.TRICHYEUND,
        CT.TOSO,
        CT.GHICHU,
        CT.NGAYTHANG,
        F.FILE_ID,
        F.TEN_FILE,
        F.LOCATION
    FROM HOSOCHITIET CT
    LEFT JOIN HOSOFILE F
        ON CT.HOSOCHITIET_ID = F.HOSOCHITIET_ID
       AND F.IS_DELETE = 0
    WHERE CT.HOSO_ID = @ID
      AND CT.ISDELETE = 0
    ORDER BY
        TRY_CONVERT(int,
            LEFT(CT.TOSO, CHARINDEX('-', CT.TOSO + '-') - 1)
        ),
        CT.TOSO
", _cnn))
            {
                da.SelectCommand.Parameters.AddWithValue("@ID", HoSoId);
                DataTable dt = new DataTable();
                da.Fill(dt);

                dt.Columns.Add("STT", typeof(int));
                for (int i = 0; i < dt.Rows.Count; i++)
                    dt.Rows[i]["STT"] = i + 1;

                gvTaiLieu.DataSource = dt;
                gvTaiLieu.DataBind();
            }

        }


        #endregion

        #region TẢI TẤT CẢ FILE (ZIP – KHÔNG TREO)

        protected void BtnDownloadAll_Click(object sender, EventArgs e)
        {
            if (!int.TryParse(Request.QueryString["HOSO_ID"], out int hoSoId))
                return;

            string zipName = $"HOSO_{hoSoId}.zip";

            // TẠO ZIP TẠM TRONG App_Data (AN TOÀN IIS)
            string tempDir = Server.MapPath("~/App_Data/TempZip");
            if (!Directory.Exists(tempDir))
                Directory.CreateDirectory(tempDir);

            string zipPath = Path.Combine(
                tempDir,
                $"{zipName}_{DateTime.Now:yyyyMMddHHmmss}.zip"
            );

            // ===== 1. TẠO ZIP FILE =====
            using (ZipArchive zip = ZipFile.Open(zipPath, ZipArchiveMode.Create))
            using (SqlConnection cnn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(@"
        SELECT 
            F.TEN_FILE,
            F.LOCATION
        FROM HOSOFILE F
        JOIN HOSOCHITIET CT ON F.HOSOCHITIET_ID = CT.HOSOCHITIET_ID
        WHERE CT.HOSO_ID = @HOSO_ID
          AND F.IS_DELETE = 0
        ORDER BY F.FILE_ID
    ", cnn))
            {
                cmd.Parameters.AddWithValue("@HOSO_ID", hoSoId);
                cnn.Open();

                using (SqlDataReader rd = cmd.ExecuteReader())
                {
                    while (rd.Read())
                    {
                        string fileName = rd["TEN_FILE"].ToString();
                        string location = rd["LOCATION"].ToString();

                        // 1️⃣ THỬ LOCAL IIS TRƯỚC
                        string localPath = Server.MapPath(location);
                        if (!string.IsNullOrEmpty(localPath) && File.Exists(localPath))
                        {
                            zip.CreateEntryFromFile(localPath, fileName);
                            continue;
                        }

                        // 2️⃣ KHÔNG CÓ LOCAL → FTP (GIỐNG ViewFile)
                        try
                        {
                            AddFileFromFtpToZip(zip, location, fileName);
                        }
                        catch
                        {
                            // BỎ FILE LỖI – TUYỆT ĐỐI KHÔNG TREO ZIP
                        }
                    }
                }
            }

            // ===== 2. STREAM ZIP RA CLIENT (BẮT LỖI CHUẨN IIS) =====
            try
            {
                Response.Clear();
                Response.BufferOutput = false;
                Response.ContentType = "application/zip";
                Response.AddHeader(
                    "Content-Disposition",
                    $"attachment; filename={zipName}"
                );
                Response.AddHeader(
                    "Content-Length",
                    new FileInfo(zipPath).Length.ToString()
                );

                Response.TransmitFile(zipPath);
                HttpContext.Current.ApplicationInstance.CompleteRequest();
            }
            catch (System.Web.HttpException)
            {
                // ✔️ BÌNH THƯỜNG – CLIENT ĐÓNG KẾT NỐI
                // ✔️ KHÔNG THROW – KHÔNG LOG
            }
            finally
            {
                // ===== 3. XÓA ZIP SAU 5 GIÂY (TRÁNH CLIENT CHƯA ĐỌC XONG) =====
                System.Threading.Tasks.Task.Run(() =>
                {
                    System.Threading.Thread.Sleep(5000);
                    try { File.Delete(zipPath); } catch { }
                });
            }
        }

        private void AddFileFromFtpToZip(ZipArchive zip, string location, string fileName)
        {
            string ftpServer = ConfigurationManager.AppSettings["ftpServer"];
            string ftpUser = ConfigurationManager.AppSettings["ftpUsername"];
            string ftpPass = ConfigurationManager.AppSettings["ftpPassword"];

            string ftpUrl = ftpServer.TrimEnd('/') + location;

            FtpWebRequest req = (FtpWebRequest)WebRequest.Create(ftpUrl);
            req.Method = WebRequestMethods.Ftp.DownloadFile;
            req.Credentials = new NetworkCredential(ftpUser, ftpPass);
            req.UseBinary = true;
            req.UsePassive = true;
            req.KeepAlive = false;

            using (FtpWebResponse resp = (FtpWebResponse)req.GetResponse())
            using (Stream ftpStream = resp.GetResponseStream())
            {
                ZipArchiveEntry entry = zip.CreateEntry(fileName, CompressionLevel.Fastest);

                using (Stream entryStream = entry.Open())
                {
                    byte[] buffer = new byte[81920];
                    int bytesRead;

                    while ((bytesRead = ftpStream.Read(buffer, 0, buffer.Length)) > 0)
                    {
                        entryStream.Write(buffer, 0, bytesRead);
                    }
                }
            }
        }
        #endregion
        private void ApplyDonViScope(SqlCommand cmd)
        {
            bool isAdmin =
                Session["IS_ADMIN"] != null &&
                Convert.ToBoolean(Session["IS_ADMIN"]);

            if (isAdmin) return;

            var donviSet = Session["USER_DONVI"] as HashSet<int>;

            if (donviSet == null || donviSet.Count == 0)
            {
                cmd.CommandText += " AND 1=0 ";
                return;
            }

            int i = 0;
            var paramNames = new List<string>();

            foreach (var id in donviSet)
            {
                string p = "@dv" + i++;
                paramNames.Add(p);
                cmd.Parameters.AddWithValue(p, id);
            }

            cmd.CommandText += " AND H.DONVI_ID IN (" +
                               string.Join(",", paramNames) +
                               ") ";
        }
    }
}
