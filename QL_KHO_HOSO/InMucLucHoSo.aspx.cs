using iTextSharp.text;
using iTextSharp.text.pdf;
using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Web.UI.WebControls;

namespace QL_KHO_HOSO
{
    public partial class InMucLucHoSo : System.Web.UI.Page
    {
        string _cnn = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;
        long HoSoId;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (!long.TryParse(Request.QueryString["HOSO_ID"], out HoSoId)) return;
                LoadData();
            }
        }

        void LoadData()
        {
            using (SqlDataAdapter da = new SqlDataAdapter(@"
                SELECT
    ROW_NUMBER() OVER (
        ORDER BY 
        TRY_CAST(
            LEFT(CT.TOSO, 
                CASE 
                    WHEN CHARINDEX('-', CT.TOSO) > 0 
                    THEN CHARINDEX('-', CT.TOSO) - 1 
                    ELSE LEN(CT.TOSO)
                END
            ) AS INT
        )
    ) AS STT,

    HP.SO_HOP        AS HOPSO,
    H.MA_HOSO        AS SOHOSO,
    CT.SOKYHIEUVB,
    CT.NGAYTHANG,
    CT.TACGIAVB,
    CT.TRICHYEUND,
    CT.TOSO,
    CT.GHICHU

FROM HOSOCHITIET CT
JOIN HOSOKHO H   ON CT.HOSO_ID = H.HOSO_ID
LEFT JOIN HOP HP ON H.HOP_ID = HP.HOP_ID
WHERE CT.HOSO_ID = @ID
  AND CT.ISDELETE = 0

ORDER BY 
    TRY_CAST(
        LEFT(CT.TOSO, 
            CASE 
                WHEN CHARINDEX('-', CT.TOSO) > 0 
                THEN CHARINDEX('-', CT.TOSO) - 1 
                ELSE LEN(CT.TOSO)
            END
        ) AS INT
    )

            ", _cnn))
            {
                da.SelectCommand.Parameters.AddWithValue("@ID", HoSoId);
                DataTable dt = new DataTable();
                da.Fill(dt);

                gvPrint.DataSource = dt;
                gvPrint.DataBind();
                gvPrint.UseAccessibleHeader = true;
                if (dt.Rows.Count > 0 && gvPrint.HeaderRow != null)
                {
                    gvPrint.HeaderRow.TableSection = TableRowSection.TableHeader;
                }
                ViewState["DATA"] = dt;
            }
        }

        protected void BtnExportPdf_Click(object sender, EventArgs e)
        {
            DataTable dt = ViewState["DATA"] as DataTable;
            if (dt == null || dt.Rows.Count == 0) return;

            Document doc = new Document(PageSize.A4.Rotate(),
                CmToPt(3), CmToPt(2), CmToPt(2), CmToPt(2));

            MemoryStream ms = new MemoryStream();
            PdfWriter writer = PdfWriter.GetInstance(doc, ms);
            writer.PageEvent = new PdfPageEventHelperExt();

            doc.Open();

            BaseFont bf = BaseFont.CreateFont(
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Fonts), "tahoma.ttf"),
                BaseFont.IDENTITY_H,
                BaseFont.EMBEDDED);

            Font fTitle = new Font(bf, 14, Font.BOLD);
            Font fHeader = new Font(bf, 9, Font.BOLD);
            Font fCell = new Font(bf, 9);

            Paragraph title = new Paragraph("MỤC LỤC VĂN BẢN, TÀI LIỆU", fTitle);
            title.Alignment = Element.ALIGN_CENTER;
            title.SpacingAfter = 10;
            doc.Add(title);

            PdfPTable tbl = new PdfPTable(9);
            tbl.WidthPercentage = 100;
            tbl.SetWidths(new float[] { 4, 6, 8, 14, 12, 18, 28, 6, 8 });
            tbl.HeaderRows = 1;

            string[] headers = {
                "STT","Hộp số","Số hồ sơ","Số, ký hiệu VB",
                "Ngày văn bản","Tác giả văn bản",
                "Tên loại và Trích yếu nội dung","Tờ số","Ghi chú"
            };

            foreach (string h in headers)
            {
                PdfPCell c = new PdfPCell(new Phrase(h, fHeader));
                c.BackgroundColor = new BaseColor(235, 235, 235);
                c.HorizontalAlignment = Element.ALIGN_CENTER;
                c.VerticalAlignment = Element.ALIGN_MIDDLE;
                tbl.AddCell(c);
            }

            foreach (DataRow r in dt.Rows)
            {
                tbl.AddCell(new Phrase(r["STT"].ToString(), fCell));
                tbl.AddCell(new Phrase(r["HOPSO"].ToString(), fCell));
                tbl.AddCell(new Phrase(r["SOHOSO"].ToString(), fCell));
                tbl.AddCell(new Phrase(r["SOKYHIEUVB"].ToString(), fCell));
                tbl.AddCell(new Phrase(
                    r["NGAYTHANG"] == DBNull.Value ? "" :
                    Convert.ToDateTime(r["NGAYTHANG"]).ToString("dd/MM/yyyy"), fCell));
                tbl.AddCell(new Phrase(r["TACGIAVB"].ToString(), fCell));
                tbl.AddCell(new Phrase(r["TRICHYEUND"].ToString(), fCell));
                tbl.AddCell(new Phrase(r["TOSO"].ToString(), fCell));
                tbl.AddCell(new Phrase(r["GHICHU"].ToString(), fCell));
            }

            doc.Add(tbl);
            doc.Close();

            Response.Clear();
            Response.ContentType = "application/pdf";
            Response.AddHeader("content-disposition", "attachment;filename=MucLucHoSo.pdf");
            Response.BinaryWrite(ms.ToArray());
            Response.End();
        }

        float CmToPt(float cm) => cm * 28.346f;
    }

    class PdfPageEventHelperExt : PdfPageEventHelper
    {
        BaseFont bf;
        Font f;

        public override void OnOpenDocument(PdfWriter writer, Document document)
        {
            bf = BaseFont.CreateFont(
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Fonts), "tahoma.ttf"),
                BaseFont.IDENTITY_H,
                BaseFont.EMBEDDED);
            f = new Font(bf, 9);
        }

        public override void OnEndPage(PdfWriter writer, Document document)
        {
            if (writer.PageNumber <= 1) return;

            ColumnText.ShowTextAligned(
                writer.DirectContent,
                Element.ALIGN_CENTER,
                new Phrase("Trang " + writer.PageNumber, f),
                (document.Left + document.Right) / 2,
                document.Bottom - 15,
                0
            );
        }
    }
}
