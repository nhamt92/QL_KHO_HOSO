<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="PhongBan.aspx.cs"
    Inherits="QL_KHO_HOSO.QuanTri.PhongBan"
    MasterPageFile="~/Site.Master" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

<style>
.pb-layout{
    display:grid;
    grid-template-columns:420px 1fr;
    gap:20px;
}

.pb-card{
    background:#fff;
    border-radius:8px;
    border:1px solid #d6e0eb;
    padding:16px;
}

.pb-card h4{
    margin:0 0 12px 0;
    font-size:15px;
    font-weight:700;
    color:#0b3f7c;
}

.pb-tree{
    height:calc(100vh - 200px);
    min-height:520px;
    overflow:auto;
    border:1px solid #d6e0eb;
    padding:10px;
    border-radius:6px;
    background:#fafcff;
}

.pb-tree a,
.pb-tree span{
    white-space:normal;
    word-break:break-word;
    display:inline-block;
    padding:3px 6px;
    border-radius:4px;
}

.pb-tree a:hover{
    background:#e9f2ff;
    text-decoration:none;
}

.pb-tree .TreeViewSelectedNode{
    background:#dce9ff;
    font-weight:600;
}

.pb-form .row{ margin-bottom:14px; }
.pb-form label{ font-weight:600; font-size:13px; }

.pb-actions{
    margin-top:10px;
    display:flex;
    gap:8px;
}

.btn-add{
    background:#1f9d55;
    color:#fff;
    border:1px solid #1f9d55;
}
.btn-add:hover{ background:#178344; }

.btn-save{
    background:#0b3f7c;
    color:#fff;
    border:1px solid #0b3f7c;
}
.btn-save:hover{ background:#09325f; }

.btn-clear{
    background:#6b7280;
    color:#fff;
    border:1px solid #6b7280;
}
.btn-clear:hover{ background:#4b5563; }
/* === BUTTON LAYOUT === */
.pb-btn-group{
    margin-top:16px;
    display:flex;
    flex-direction:column;
    align-items:center;
    gap:12px;
}

.pb-actions-center{
    display:flex;
    justify-content:center;
    gap:12px;
}

/* === BUTTON SIZE CHUNG === */
.btn-add-big,
.btn-save-big,
.btn-clear-big{
    min-width:180px;
    height:44px;
    font-size:14px;
    font-weight:600;
    border-radius:6px;
    letter-spacing:0.3px;
}

/* === THÊM PHÒNG BAN – KHÁC HẲN === */
.btn-add-big{
    background:#16a34a;
    color:#fff;
    border:1px solid #16a34a;
    width:260px;
}

.btn-add-big:hover{
    background:#15803d;
}

/* === LƯU === */
.btn-save-big{
    background:#0b3f7c;
    color:#fff;
    border:1px solid #0b3f7c;
}

.btn-save-big:hover{
    background:#09325f;
}

/* === LÀM MỚI === */
.btn-clear-big{
    background:#dc2626;
    color:#fff;
    border:1px solid #dc2626;
}

.btn-clear-big:hover{
    background:#b91c1c;
}

</style>

<h2>QUẢN LÝ PHÒNG BAN (CÂY TỔ CHỨC)</h2>

<div class="pb-layout">

    <!-- TREE -->
    <div class="pb-card">
        <h4>Cơ cấu tổ chức</h4>
        <div class="pb-tree">
            <asp:TreeView ID="tvPhongBan"
                runat="server"
                ShowLines="true"
                NodeIndent="18"
                ExpandDepth="2"
                OnSelectedNodeChanged="TvPhongBan_SelectedNodeChanged" />
        </div>
    </div>

    <!-- FORM -->
    <div class="pb-card pb-form">
        <h4>Thông tin phòng ban</h4>

        <asp:HiddenField ID="hfPhongBanId" runat="server" />

        <div class="row">
            <label>Đơn vị</label>
            <asp:DropDownList ID="ddlDonVi" runat="server" CssClass="form-control" />
        </div>

        <div class="row">
            <label>Mã phòng ban</label>
            <asp:TextBox ID="txtMaPhongBan" runat="server" CssClass="form-control" />
        </div>

        <div class="row">
            <label>Tên phòng ban</label>
            <asp:TextBox ID="txtTenPhongBan" runat="server" CssClass="form-control" />
        </div>

        <div class="row">
            <label>Phòng ban cha</label>
            <asp:DropDownList ID="ddlPhongBanCha" runat="server" CssClass="form-control" />
        </div>

        <div class="row">
            <asp:CheckBox ID="chkTrangThai" runat="server" Text=" Đang sử dụng" Checked="true" />
        </div>

        <div class="pb-btn-group">

    <asp:Button ID="btnAddPhongBan"
        runat="server"
        Text="➕ Thêm Phòng ban"
        CssClass="btn btn-add-big"
        OnClick="BtnAddPhongBan_Click" />

    <div class="pb-actions-center">
        <asp:Button ID="btnSave" runat="server"
            Text="💾 Lưu"
            CssClass="btn btn-save-big"
            OnClick="BtnSave_Click" />

        <asp:Button ID="btnClear" runat="server"
            Text="🔄 Làm mới"
            CssClass="btn btn-clear-big"
            OnClick="BtnClear_Click" />
    </div>

</div>


        <asp:Label ID="lblMsg" runat="server" ForeColor="Red" />
    </div>

</div>

</asp:Content>
