<%@ Page Language="C#" AutoEventWireup="true"
    MasterPageFile="~/Site.Master"
    CodeBehind="ThongTin.aspx.cs"
    Inherits="QL_KHO_HOSO.TaiKhoan.ThongTin" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

<div class="page-header">
    THÔNG TIN TÀI KHOẢN
</div>

<div class="card-box">

    <!-- I. Thông tin tài khoản -->
    <div class="section-title">I. Thông tin tài khoản</div>

    <div class="form-grid">
        <div class="form-group">
            <label>Tên đăng nhập</label>
            <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" ReadOnly="true" />
        </div>

        <div class="form-group">
            <label>Họ và tên</label>
            <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" />
        </div>

        <div class="form-group">
            <label>Đơn vị</label>
            <asp:TextBox ID="txtDonVi" runat="server" CssClass="form-control" ReadOnly="true" />
        </div>

        <div class="form-group">
            <label>Vai trò</label>
            <asp:TextBox ID="txtRole" runat="server" CssClass="form-control" ReadOnly="true" />
        </div>
    </div>

    <!-- II. Thông tin liên hệ -->
    <div class="section-title">II. Thông tin liên hệ</div>

    <div class="form-grid">
        <div class="form-group">
            <label>Email</label>
            <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" />
        </div>

        <div class="form-group">
            <label>Số điện thoại</label>
            <asp:TextBox ID="txtPhone" runat="server" CssClass="form-control" />
        </div>
    </div>

    <!-- III. Thông tin hệ thống -->
    <div class="section-title">III. Thông tin hệ thống</div>

    <div class="form-grid">
        <div class="form-group">
            <label>Ngày tạo</label>
            <asp:TextBox ID="txtCreatedDate" runat="server" CssClass="form-control" ReadOnly="true" />
        </div>

        <div class="form-group">
            <label>Trạng thái</label>
            <asp:TextBox ID="txtStatus" runat="server" CssClass="form-control" ReadOnly="true" />
        </div>
    </div>

    <!-- ACTION -->
    <div class="form-actions">
        <asp:Button ID="btnSave" runat="server"
            Text="💾 Cập nhật thông tin"
            CssClass="btn btn-primary" />

        <asp:Button ID="btnBack" runat="server"
            Text="↩ Quay lại"
            CssClass="btn btn-secondary"
            PostBackUrl="~/" />
    </div>

</div>

<style>
/* ===== PAGE ===== */
.page-header{
    font-size:20px;
    font-weight:700;
    color:#0b3f7c;
    margin-bottom:16px;
}

/* ===== CARD ===== */
.card-box{
    background:#fff;
    border:1px solid #e3eaf3;
    border-radius:8px;
    padding:20px;
}

/* ===== SECTION ===== */
.section-title{
    font-weight:700;
    color:#0b3f7c;
    margin:18px 0 10px;
}

/* ===== FORM GRID ===== */
.form-grid{
    display:grid;
    grid-template-columns:repeat(2,1fr);
    gap:14px 20px;
}

/* ===== FORM ===== */
.form-group label{
    display:block;
    font-size:13px;
    font-weight:600;
    margin-bottom:4px;
    color:#243447;
}
.form-control{
    width:100%;
    height:34px;
    padding:6px 10px;
    border:1px solid #cfd9e6;
    border-radius:6px;
    font-size:13px;
    box-sizing:border-box;
}
.form-control[readonly]{
    background:#f4f7fb;
}

/* ===== ACTION ===== */
.form-actions{
    margin-top:20px;
    display:flex;
    gap:10px;
}
.btn{
    height:36px;
    padding:0 16px;
    border-radius:6px;
    font-size:13px;
    font-weight:600;
    border:none;
    cursor:pointer;
}
.btn-primary{
    background:#0b5ed7;
    color:#fff;
}
.btn-primary:hover{background:#094db3}
.btn-secondary{
    background:#e5e7eb;
    color:#111827;
}
.btn-secondary:hover{background:#d1d5db}
</style>

</asp:Content>
