using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Text;
using System.Web;

namespace QL_KHO_HOSO.QuanTri
{
    public class RoleGroupList : IHttpHandler
    {
        private readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        public void ProcessRequest(HttpContext context)
        {
            context.Response.ContentType = "text/html";

            StringBuilder html = new StringBuilder();

            html.Append(@"
                <div style='padding:20px'>
                    <h3>QUẢN LÝ NHÓM QUYỀN</h3>
                    <button type=""button"" onclick=""createGroup()"">+ Thêm</button>
                    <br/><br/>
                    <table class='grid-table'>
                        <thead>
                            <tr>
                                <th>Mã Group</th>
                                <th>Tên Group</th>
                                <th>Loại</th>
                                <th>Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
            ");

            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(
                "SELECT GROUP_ID, GROUP_CODE, GROUP_NAME, IS_ADMIN FROM ROLE_GROUP ORDER BY GROUP_CODE", cn))
            {
                cn.Open();
                var rd = cmd.ExecuteReader();
                while (rd.Read())
                {
                    int id = Convert.ToInt32(rd["GROUP_ID"]);
                    bool isAdmin = Convert.ToBoolean(rd["IS_ADMIN"]);

                    html.Append($@"
        <tr>
            <td>{rd["GROUP_CODE"]}</td>
            <td>{rd["GROUP_NAME"]}</td>
            <td>{(isAdmin ? "Quản trị toàn hệ thống" : "Phân quyền theo kho")}</td>
                <td>
                <a href=""#"" class=""btn-edit"" data-id=""{{id}}"">Quản lý</a>
                |
                <a href=""#"" class=""btn-delete"" data-id=""{{id}}"" style=""color:#c00"">Xóa</a>
                </td>
        </tr>
    ");
                }
            }

            html.Append("</tbody></table></div>");

            context.Response.Write(html.ToString());
        }

        public bool IsReusable => false;
    }
}