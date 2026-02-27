<%@ WebHandler Language="C#" Class="GroupDonViTree" %>

using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Text;
using System.Web;

public class GroupDonViTree : IHttpHandler
{
    public void ProcessRequest(HttpContext context)
    {
        context.Response.ContentType = "text/html";

        if (!int.TryParse(context.Request["groupId"], out int groupId))
            return;

        string cnnStr = ConfigurationManager
            .ConnectionStrings["DefaultConnection"]
            .ConnectionString;

        using (SqlConnection cnn = new SqlConnection(cnnStr))
        {
            cnn.Open();

            // 1. Lấy toàn bộ đơn vị
            DataTable dtDonVi = new DataTable();
            using (SqlDataAdapter da = new SqlDataAdapter(@"
                SELECT DONVI_ID, TEN_DONVI, DONVI_CHA_ID
                FROM DONVI
                WHERE TRANGTHAI = 1
                ORDER BY TEN_DONVI", cnn))
            {
                da.Fill(dtDonVi);
            }

            // 2. Lấy quyền đã cấp
            DataTable dtPermission = new DataTable();
            using (SqlDataAdapter da = new SqlDataAdapter(@"
                SELECT DONVI_ID
                FROM GROUP_DONVI_PERMISSION
                WHERE GROUP_ID = @GID", cnn))
            {
                da.SelectCommand.Parameters.AddWithValue("@GID", groupId);
                da.Fill(dtPermission);
            }

            var html = BuildTree(dtDonVi, dtPermission, null);

            context.Response.Write(html);
        }
    }

    private string BuildTree(DataTable all, DataTable selected, int? parentId)
    {
        StringBuilder sb = new StringBuilder();

        foreach (DataRow row in all.Select(
            parentId == null
                ? "DONVI_CHA_ID IS NULL"
                : $"DONVI_CHA_ID = {parentId}"))
        {
            int id = Convert.ToInt32(row["DONVI_ID"]);
            string name = row["TEN_DONVI"].ToString();

            bool isChecked =
                selected.Select($"DONVI_ID = {id}").Length > 0;

            sb.Append("<div class='dv-node'>");

            sb.AppendFormat(
                "<label><input type='checkbox' class='chk-donvi' value='{0}' {2}/> {1}</label>",
                id,
                name,
                isChecked ? "checked" : ""
            );

            string childHtml = BuildTree(all, selected, id);
            if (!string.IsNullOrEmpty(childHtml))
            {
                sb.Append("<div class='dv-children'>");
                sb.Append(childHtml);
                sb.Append("</div>");
            }

            sb.Append("</div>");
        }

        return sb.ToString();
    }

    public bool IsReusable => false;
}