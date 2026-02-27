using System;
using System.Configuration;
using System.Data.SqlClient;
using System.IO;
using System.IO.Compression;
using System.Net;
using System.Web;

namespace QL_KHO_HOSO
{
    public partial class DownloadAll : System.Web.UI.Page
    {
        private readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!int.TryParse(Request.QueryString["HOSO_ID"], out int hoSoId))
            {
                Response.StatusCode = 400;
                Response.Write("Thiếu HOSO_ID");
                Response.End();
                return;
            }

            DownloadZip(hoSoId);
        }

        private void DownloadZip(int hoSoId)
        {
            string zipName = $"HOSO_{hoSoId}.zip";

            string tempDir = Server.MapPath("~/App_Data/TempZip");
            if (!Directory.Exists(tempDir))
                Directory.CreateDirectory(tempDir);

            string zipPath = Path.Combine(
                tempDir,
                $"{zipName}_{DateTime.Now:yyyyMMddHHmmss}.zip"
            );

            try
            {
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

                            // 1️⃣ Ưu tiên local IIS
                            string localPath = Server.MapPath(location);
                            if (!string.IsNullOrEmpty(location) && File.Exists(localPath))
                            {
                                zip.CreateEntryFromFile(localPath, fileName);
                                continue;
                            }

                            // 2️⃣ Fallback FTP (bỏ qua file lỗi – KHÔNG TREO)
                            try
                            {
                                AddFileFromFtp(zip, location, fileName);
                            }
                            catch
                            {
                                // bỏ file lỗi
                            }
                        }
                    }
                }

                // ===== STREAM ZIP RA CLIENT (1 LẦN – KHÔNG RESPONSE LẠI) =====
                Response.Clear();
                Response.ContentType = "application/zip";
                Response.AddHeader("Content-Disposition", $"attachment; filename={zipName}");
                Response.TransmitFile(zipPath);
                Response.Flush();
                HttpContext.Current.ApplicationInstance.CompleteRequest();
            }
            finally
            {
                // dọn file zip tạm
                try
                {
                    if (File.Exists(zipPath))
                        File.Delete(zipPath);
                }
                catch { }
            }
        }

        private void AddFileFromFtp(ZipArchive zip, string location, string fileName)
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
            using (Stream entryStream = zip.CreateEntry(fileName).Open())
            {
                byte[] buffer = new byte[81920];
                int read;
                while ((read = ftpStream.Read(buffer, 0, buffer.Length)) > 0)
                {
                    entryStream.Write(buffer, 0, read);
                }
            }
        }
    }
}
