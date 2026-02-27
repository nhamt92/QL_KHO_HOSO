<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="Login.aspx.cs"
    Inherits="QL_KHO_HOSO.Login" %>

<!DOCTYPE html>
<html lang="vi">
<head runat="server">
<meta charset="utf-8" />
<title>Đăng nhập hệ thống</title>

<style>
body{
    margin:0;
    height:100vh;
    font-family:"Segoe UI",Arial,sans-serif;
    background:linear-gradient(135deg,#e6f0fa,#f4f8fd);
    display:flex;
    align-items:center;
    justify-content:center;
}

/* CARD */
.login-box{
    width:460px;
    background:#fff;
    border-radius:12px;
    box-shadow:0 20px 50px rgba(0,0,0,.18);
    overflow:hidden;
}

/* HEADER */
.login-header{
    background:linear-gradient(180deg,#1f5fa5,#0b3f7c);
    padding:20px 20px 18px 20px;
    display:flex;
    align-items:center;
}

.login-header img{
    height:60px;
    margin-right:14px;
}

.header-text{
    flex:1;
    text-align:center;
    margin-right:40px; /* bù logo để chữ thật sự giữa */
}

.header-text .line1{
    font-size:26px;
    font-weight:900;
    color:#f2d27a;
    letter-spacing:.5px;
    text-shadow:0 2px 6px rgba(0,0,0,.35);
}

.header-text .line2{
    font-size:13px;
    font-weight:600;
    color:#ffffff;
    margin-top:4px;
    text-shadow:0 1px 4px rgba(0,0,0,.35);
}

/* BODY */
.login-body{
    padding:30px 50px 34px 50px;
}

.form-group{
    margin-bottom:18px;
}

.form-group label{
    display:block;
    margin-bottom:6px;
    font-weight:600;
    font-size:14px;
    color:#1f2937;
}

/* TEXTBOX */
.form-group input{
    width:100%;
    height:42px;
    padding:0 12px;
    border:1px solid #cfd8e3;
    border-radius:8px;
    font-size:14px;
    transition:.2s;
    box-sizing:border-box;
}

.form-group input:focus{
    outline:none;
    border-color:#1f5fa5;
    box-shadow:0 0 0 2px rgba(31,95,165,.15);
}

/* BUTTON */
.btn-login{
    width:100%;
    height:44px;
    background:linear-gradient(180deg,#2c6fbe,#1f5fa5);
    color:#fff;
    border:none;
    border-radius:8px;
    font-weight:600;
    font-size:14px;
    letter-spacing:.4px;
    cursor:pointer;
    transition:.2s;
}

.btn-login:hover{
    background:linear-gradient(180deg,#1f5fa5,#0b3f7c);
}

/* ERROR */
.msg-error{
    display:block;
    margin-top:12px;
    font-size:13px;
    color:#c62828;
}

/* FOOTER */
.login-footer{
    text-align:center;
    padding:16px 20px 20px 20px;
    font-size:12px;
    color:#6b7280;
    background:#f8fbff;
    border-top:1px solid #e3edf7;
}

.login-footer strong{
    color:#1f5fa5;
}
</style>
</head>

<body>
<form id="form1" runat="server">

<div class="login-box">

    <!-- HEADER -->
    <div class="login-header">
        <img src="<%= ResolveUrl("~/Content/logo-khohoso.png") %>" />
        <div class="header-text">
            <div class="line1">
                QUẢN LÝ KHO HSĐC
            </div>
            <div class="line2">
                VĂN PHÒNG ĐĂNG KÝ ĐẤT ĐAI THÀNH PHỐ
            </div>
        </div>
    </div>

    <!-- BODY -->
    <div class="login-body">

        <div class="form-group">
            <label>Tên đăng nhập</label>
            <asp:TextBox ID="txtUser" runat="server" />
        </div>

        <div class="form-group">
            <label>Mật khẩu</label>
            <asp:TextBox ID="txtPass" runat="server" TextMode="Password" />
        </div>

        <asp:Button ID="btnLogin"
            runat="server"
            Text="ĐĂNG NHẬP"
            CssClass="btn-login"
            OnClick="BtnLogin_Click" />

        <asp:Label ID="lblMsg"
            runat="server"
            CssClass="msg-error" />

    </div>

    <!-- FOOTER -->
    <div class="login-footer">
        <strong>@2026 Văn phòng Đăng ký đất đai Thành phố Hồ Chí Minh</strong><br/>
        Phát triển: Phòng Kỹ thuật Địa chính và Lưu trữ
    </div>

</div>

</form>
</body>
</html>