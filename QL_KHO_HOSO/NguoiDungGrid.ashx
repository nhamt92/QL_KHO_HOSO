<%@ WebHandler Language="C#" Class="NguoiDungGrid" %>

using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Text;
using System.Web;

public class NguoiDungGrid : IHttpHandler
{
    private readonly string _cnn =
        ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

    public void ProcessRequest(HttpContext context)
    {
        context.Response.ContentType = "text/html";
        context.Response.ContentEncoding = Encoding.UTF8;

        string type = context.Request["type"];
        string id = context.Request["id"];
        string search = context.Request["search"];

        var sb = new StringBuilder();

        sb.Append(@"
<style>
.grid-table{
    width:100%;
    border-collapse:collapse;
    font-size:13px;
}
.grid-table th{
    background:#0b3f7c;
    color:#fff;
    padding:8px;
    text-align:left;
}
.grid-table td{
    border:1px solid #e1e6ef;
    padding:8px;
}
.user-row:hover{
    background:#f2f7ff;
    cursor:pointer;
}
.badge{
    padding:3px 8px;
    border-radius:12px;
    font-size:12px;
}
.badge-active{ background:#d4edda; color:#155724; }
.badge-lock{ background:#f8d7da; color:#721c24; }
.badge-admin{ background:#ffeeba; color:#856404; }
.badge-fail{ background:#f5c6cb; color:#721c24; }
</style>

<table class='grid-table'>
<thead>
<tr>
<th style='width:130px'>Tài khoản</th>
<th>Họ tên</th>
<th>Email</th>
<th style='width:120px'>Trạng thái</th>
<th style='width:80px'>Sai</th>
<th style='width:160px'>Khóa đến</th>
<th style='width:90px'>Admin</th>
</tr>
</thead>
<tbody>
");

        using (SqlConnection cn = new SqlConnection(_cnn))
        {
            cn.Open();
            SqlCommand cmd = null;

            if (!string.IsNullOrWhiteSpace(search))
            {
                cmd = new SqlCommand(@"
SELECT u.*, 
       CASE WHEN rg.IS_ADMIN = 1 THEN 1 ELSE 0 END AS IS_ADMIN
FROM NGUOIDUNG u
LEFT JOIN ROLE_GROUP_USER rgu ON u.USER_ID = rgu.USER_ID
LEFT JOIN ROLE_GROUP rg ON rgu.GROUP_ID = rg.GROUP_ID
WHERE u.USERNAME LIKE @KW OR u.FULLNAME LIKE @KW
ORDER BY u.USERNAME", cn);

                cmd.Parameters.AddWithValue("@KW", "%" + search.Trim() + "%");
            }
            else if (type == "donvi" && !string.IsNullOrEmpty(id))
            {
                cmd = new SqlCommand(@"
SELECT u.*, 
       CASE WHEN rg.IS_ADMIN = 1 THEN 1 ELSE 0 END AS IS_ADMIN
FROM NGUOIDUNG u
LEFT JOIN ROLE_GROUP_USER rgu ON u.USER_ID = rgu.USER_ID
LEFT JOIN ROLE_GROUP rg ON rgu.GROUP_ID = rg.GROUP_ID
WHERE u.DONVI_ID = @ID
ORDER BY u.USERNAME", cn);

                cmd.Parameters.AddWithValue("@ID", id);
            }
            else
            {
                sb.Append("<tr><td colspan='7' style='text-align:center'>Không có dữ liệu</td></tr>");
                sb.Append("</tbody></table>");
                context.Response.Write(sb.ToString());
                return;
            }

            using (SqlDataReader dr = cmd.ExecuteReader())
            {
                bool hasRow = false;

                while (dr.Read())
                {
                    hasRow = true;

                    int userId = Convert.ToInt32(dr["USER_ID"]);
                    string username = HttpUtility.HtmlEncode(dr["USERNAME"].ToString());
                    string fullname = HttpUtility.HtmlEncode(dr["FULLNAME"]?.ToString() ?? "");
                    string email = HttpUtility.HtmlEncode(dr["EMAIL"]?.ToString() ?? "");

                    int isActive = Convert.ToInt32(dr["IS_ACTIVE"]);

                    int fail = dr["FAILED_LOGIN_COUNT"] == DBNull.Value
                        ? 0
                        : Convert.ToInt32(dr["FAILED_LOGIN_COUNT"]);

                    string lockedUntilStr = "";
                    bool isLocked = false;

                    if (dr["LOCKED_UNTIL"] != DBNull.Value)
                    {
                        DateTime lockTime = Convert.ToDateTime(dr["LOCKED_UNTIL"]);
                        lockedUntilStr = lockTime.ToString("dd/MM/yyyy HH:mm");

                        if (lockTime > DateTime.Now)
                            isLocked = true;
                    }

                    int isAdmin = dr["IS_ADMIN"] == DBNull.Value
                        ? 0
                        : Convert.ToInt32(dr["IS_ADMIN"]);

                    string statusBadge = isActive == 1
                        ? "<span class='badge badge-active'>Hoạt động</span>"
                        : "<span class='badge badge-lock'>Ngưng</span>";

                    string failBadge = fail > 0
                        ? $"<span class='badge badge-fail'>{fail}</span>"
                        : "0";

                    string adminBadge = isAdmin == 1
                        ? "<span class='badge badge-admin'>Admin</span>"
                        : "";

                    sb.AppendFormat(@"
<tr class='user-row'
    data-userid='{0}'
    data-username='{1}'
    data-active='{2}'
    data-locked='{3}'
    data-admin='{4}'>
<td>{1}</td>
<td>{5}</td>
<td>{6}</td>
<td>{7}</td>
<td>{8}</td>
<td>{9}</td>
<td>{10}</td>
</tr>",
                        userId,
                        username,
                        isActive,
                        isLocked ? 1 : 0,
                        isAdmin,
                        fullname,
                        email,
                        statusBadge,
                        failBadge,
                        lockedUntilStr,
                        adminBadge
                    );
                }

                if (!hasRow)
                {
                    sb.Append("<tr><td colspan='7' style='text-align:center'>Không có tài khoản</td></tr>");
                }
            }
        }

        sb.Append("</tbody></table>");
        context.Response.Write(sb.ToString());
    }

    public bool IsReusable => false;
}