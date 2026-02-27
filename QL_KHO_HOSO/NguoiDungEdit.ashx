<%@ WebHandler Language="C#" Class="NguoiDungEdit" %>

using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Text;
using System.Web;

public class NguoiDungEdit : IHttpHandler
{
    private readonly string _cnn =
        ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

    public void ProcessRequest(HttpContext context)
    {
        context.Response.ContentType = "text/html";
        context.Response.ContentEncoding = Encoding.UTF8;

        string mode = context.Request["mode"];
        int userId;
        int.TryParse(context.Request["id"], out userId);

        if (mode == "load")
        {
            RenderForm(context, userId);
            return;
        }

        if (mode == "save")
        {
            SaveUser(context, userId);
            return;
        }
    }

    private void RenderForm(HttpContext context, int userId)
    {
        string username = "", email = "", fullname = "";
        bool isActive = true;

        using (SqlConnection cn = new SqlConnection(_cnn))
        using (SqlCommand cmd = new SqlCommand(@"
            SELECT USERNAME, EMAIL, FULLNAME, IS_ACTIVE
            FROM NGUOIDUNG
            WHERE USER_ID = @ID", cn))
        {
            cmd.Parameters.AddWithValue("@ID", userId);
            cn.Open();

            using (SqlDataReader dr = cmd.ExecuteReader())
            {
                if (dr.Read())
                {
                    username = dr["USERNAME"].ToString();
                    email = dr["EMAIL"].ToString();
                    fullname = dr["FULLNAME"].ToString();
                    isActive = Convert.ToBoolean(dr["IS_ACTIVE"]);
                }
            }
        }

        var sb = new StringBuilder();

        sb.Append(@"
<div class='modal-overlay'>
  <div class='modal-box'>
    <div class='modal-header'>Sửa tài khoản</div>

    <div class='modal-body'>
      <input type='hidden' id='editUserId' value='" + userId + @"' />

      <div class='form-group'>
        <label>Tài khoản</label>
        <input type='text' class='form-control' value='" + username + @"' disabled />
      </div>

      <div class='form-group'>
        <label>Email</label>
        <input type='text' id='editEmail' class='form-control' value='" + email + @"' />
      </div>

      <div class='form-group'>
        <label>Họ tên</label>
        <input type='text' id='editFullname' class='form-control' value='" + fullname + @"' />
      </div>

      <div class='form-group'>
        <label>
          <input type='checkbox' id='editActive' " + (isActive ? "checked" : "") + @" />
          Đang hoạt động
        </label>
      </div>
    </div>

    <div class='modal-footer'>
      <button type='button' id='btnSaveUser'>Lưu</button>
      <button type='button' onclick='closeUserModal()'>Đóng</button>
    </div>
  </div>
</div>

<script>
   $('#btnSaveUser').off('click').on('click', function () {

    $.post('/NguoiDungEdit.ashx', {
        mode: 'save',
        id: $('#editUserId').val(),
        email: $('#editEmail').val(),
        fullname: $('#editFullname').val(),
        active: $('#editActive').is(':checked') ? 1 : 0
    }, function (res) {

        if (res === 'OK') {
            closeUserModal();

            if (currentTreeType && currentTreeId) {
                loadGrid(currentTreeType, currentTreeId);
            }
        }
    });
});

</script>
");

        context.Response.Write(sb.ToString());
    }

    private void SaveUser(HttpContext context, int userId)
    {
        string email = context.Request["email"];
        string fullname = context.Request["fullname"];
        bool isActive = context.Request["active"] == "1";

        using (SqlConnection cn = new SqlConnection(_cnn))
        using (SqlCommand cmd = new SqlCommand(@"
            UPDATE NGUOIDUNG
            SET EMAIL=@E,
                FULLNAME=@F,
                IS_ACTIVE=@A
            WHERE USER_ID=@ID", cn))
        {
            cmd.Parameters.AddWithValue("@E", email);
            cmd.Parameters.AddWithValue("@F", fullname);
            cmd.Parameters.AddWithValue("@A", isActive);
            cmd.Parameters.AddWithValue("@ID", userId);

            cn.Open();
            cmd.ExecuteNonQuery();
        }

        context.Response.Write("OK");
    }

    public bool IsReusable => false;
}
