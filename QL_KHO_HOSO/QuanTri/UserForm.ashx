<%@ WebHandler Language="C#" Class="QL_KHO_HOSO.QuanTri.UserFormHandler" %>

using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Text;
using System.Web;

namespace QL_KHO_HOSO.QuanTri
{
    public class UserFormHandler : IHttpHandler
    {
        private readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        public void ProcessRequest(HttpContext context)
        {
            context.Response.ContentType = "text/html; charset=utf-8";

            string id = context.Request["id"] ?? "0";
            string donviId = context.Request["donviId"];

            string username = "";
            string fullname = "";
            string email = "";
            string phone = "";
            int isActive = 1;

            if (id != "0")
            {
                using (SqlConnection cn = new SqlConnection(_cnn))
                {
                    cn.Open();

                    SqlCommand cmd = new SqlCommand(@"
SELECT USERNAME, FULLNAME, EMAIL, PHONE, IS_ACTIVE
FROM NGUOIDUNG
WHERE USER_ID = @id", cn);

                    cmd.Parameters.AddWithValue("@id", id);

                    using (SqlDataReader rd = cmd.ExecuteReader())
                    {
                        if (rd.Read())
                        {
                            username = rd["USERNAME"].ToString();
                            fullname = rd["FULLNAME"]?.ToString() ?? "";
                            email = rd["EMAIL"]?.ToString() ?? "";
                            phone = rd["PHONE"]?.ToString() ?? "";
                            isActive = Convert.ToInt32(rd["IS_ACTIVE"]);
                        }
                    }
                }
            }

            StringBuilder sb = new StringBuilder();

            sb.Append($@"

<style>
.user-form {{
    display:grid;
    grid-template-columns: 1fr 1fr;
    gap:16px;
}}
.user-form .full {{ grid-column:1/3; }}
.user-form label {{ font-weight:600; margin-bottom:4px; display:block; }}
.user-form input {{
    width:100%;
    padding:8px 10px;
    border:1px solid #ccd5e0;
    border-radius:6px;
}}
.actions {{
    text-align:right;
    margin-top:15px;
}}
.btn-save {{
    background:#0b3f7c;
    color:#fff;
    padding:8px 18px;
    border:none;
    border-radius:6px;
    cursor:pointer;
}}
</style>

<div class='user-form'>
    <div class='full'>
        <label>Tài khoản</label>
        <input id='txtUsername' value='{username}' {(id!="0"?"readonly":"")} />
    </div>

    <div class='full'>
        <label>Họ tên</label>
        <input id='txtFullname' value='{fullname}' />
    </div>

    <div>
        <label>Email</label>
        <input id='txtEmail' value='{email}' />
    </div>

    <div>
        <label>Điện thoại</label>
        <input id='txtPhone' value='{phone}' />
    </div>

    <div>
        <label>Mật khẩu</label>
        <input type='password' id='txtPassword'/>
    </div>

    <div>
        <label>Xác nhận mật khẩu</label>
        <input type='password' id='txtConfirm'/>
    </div>

    <div class='full'>
        <label>
            <input type='checkbox' id='chkActive' {(isActive==1?"checked":"")} /> Hoạt động
        </label>
    </div>
</div>

<div class='actions'>
    <button class='btn-save' onclick='saveUser()'>Lưu</button>
</div>

<script>
function saveUser() {{

    let password = $('#txtPassword').val();
    let confirm = $('#txtConfirm').val();

    if (password !== confirm) {{
        alert('Mật khẩu xác nhận không khớp');
        return;
    }}

    $.post('/QuanTri/UserSave.ashx', {{
        id: '{id}',
        username: $('#txtUsername').val(),
        fullname: $('#txtFullname').val(),
        email: $('#txtEmail').val(),
        phone: $('#txtPhone').val(),
        password: password,
        active: $('#chkActive').is(':checked') ? 1 : 0,
        donviId: '{donviId}'
    }}, function (res) {{

        if (res.success) {{
            closeAppModal();
            loadGrid(currentTreeType, currentTreeId);
        }} else {{
            alert(res.message);
        }}

    }}, 'json');
}}
</script>
");

            context.Response.Write(sb.ToString());
        }

        public bool IsReusable => false;
    }
}