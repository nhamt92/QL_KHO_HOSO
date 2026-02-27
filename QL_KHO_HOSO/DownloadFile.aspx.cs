using System;
using System.Configuration;
using System.Data.SqlClient;
using System.IO;
using System.Net;
using System.Web;

namespace QL_KHO_HOSO
{
    public partial class DownloadFile : System.Web.UI.Page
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

            Download(fileId);
        }

        private void Download(int fileId)
        {
            string location = null;
            string fileName = null;
            string contentType = null;

            // ===== LẤY THÔNG TIN FILE =====
            using (SqlConnection cnn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(@"
                SELECT TEN_FILE, FORMAT, LOCATION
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
                    contentType = rd["FORMAT"].ToString();
                    location = rd["LOCATION"].ToString();
                }
            }

            // ===== CASE 1: FILE LOCAL (IIS / FILESERVER MAP) =====
            string physicalPath = Server.MapPath(location);

            if (File.Exists(physicalPath))
            {
                StreamLocalFile(physicalPath, fileName, contentType);
                return;
            }

            // ===== CASE 2: FILE FTP =====
            StreamFromFtp(location, fileName, contentType);
        }

        private void StreamLocalFile(string path, string fileName, string contentType)
        {
            Response.Clear();
            Response.ContentType = contentType;
            Response.AddHeader(
                "Content-Disposition",
                $"attachment; filename=\"{fileName}\""
            );
            Response.TransmitFile(path);
            Response.Flush();
            Response.End();
        }

        private void StreamFromFtp(string location, string fileName, string contentType)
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
                Response.Clear();
                Response.ContentType = contentType;
                Response.AddHeader(
                    "Content-Disposition",
                    $"attachment; filename=\"{fileName}\""
                );

                ftpStream.CopyTo(Response.OutputStream);
                Response.Flush();
                Response.End();
            }
        }
    }
}
