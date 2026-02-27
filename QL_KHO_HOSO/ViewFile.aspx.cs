using System;
using System.Configuration;
using System.Data.SqlClient;
using System.IO;
using System.Net;
using System.Web;

namespace QL_KHO_HOSO
{
    public partial class ViewFile : System.Web.UI.Page
    {
        private readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!int.TryParse(Request.QueryString["id"], out int fileId))
            {
                Response.StatusCode = 400;
                Response.Write("Thiếu id file");
                Response.End();
                return;
            }

            StreamPdfFile(fileId);
        }

        private void StreamPdfFile(int fileId)
        {
            string fileName;
            string location;

            // ===== LẤY THÔNG TIN FILE =====
            using (SqlConnection cnn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(@"
SELECT TEN_FILE, LOCATION
FROM HOSOFILE
WHERE FILE_ID = @ID
  AND IS_DELETE = 0", cnn))
            {
                cmd.Parameters.AddWithValue("@ID", fileId);
                cnn.Open();

                using (SqlDataReader rd = cmd.ExecuteReader())
                {
                    if (!rd.Read())
                    {
                        Response.StatusCode = 404;
                        Response.Write("Không tìm thấy file");
                        Response.End();
                        return;
                    }

                    fileName = rd["TEN_FILE"].ToString();
                    location = rd["LOCATION"].ToString();
                }
            }

            // ===== ÉP VIEW PDF (KHÔNG DOWNLOAD) =====
            Response.Clear();
            Response.Buffer = false;
            Response.ContentType = "application/pdf";
            Response.AddHeader(
                "Content-Disposition",
                $"inline; filename=\"{fileName}\""
            );

            // ===============================
            // CASE 1: FILE NẰM TRÊN IIS (LOCAL)
            // ===============================
            string physicalPath = Server.MapPath(location);

            if (!string.IsNullOrEmpty(physicalPath) && File.Exists(physicalPath))
            {
                Response.TransmitFile(physicalPath);
                Response.Flush();
                HttpContext.Current.ApplicationInstance.CompleteRequest();
                return;
            }

            // ===============================
            // CASE 2: FILE NẰM TRÊN FTP
            // ===============================
            StreamFileFromFtp(location);
        }

        private void StreamFileFromFtp(string location)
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

            try
            {
                using (FtpWebResponse resp = (FtpWebResponse)req.GetResponse())
                using (Stream ftpStream = resp.GetResponseStream())
                {
                    ftpStream.CopyTo(Response.OutputStream);
                    Response.Flush();
                    HttpContext.Current.ApplicationInstance.CompleteRequest();
                }
            }
            catch
            {
                Response.Clear();
                Response.StatusCode = 500;
                Response.Write("Không tải được tài liệu PDF.");
                Response.End();
            }
        }
    }
}
