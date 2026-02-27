<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="DonVi.aspx.cs"
    Inherits="QL_KHO_HOSO.QuanTri.DonVi"
    MasterPageFile="~/Site.Master" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

<style>
.dv-layout{
    display:grid;
    grid-template-columns:420px 1fr;
    gap:20px;
}
.dv-card{
    background:#fff;
    border-radius:8px;
    border:1px solid #d6e0eb;
    padding:16px;
}
.dv-card h4{
    margin:0 0 12px 0;
    font-size:15px;
    font-weight:700;
    color:#0b3f7c;
}
.dv-tree{
    height:calc(100vh - 200px);
    min-height:520px;
    overflow:auto;
    border:1px solid #d6e0eb;
    padding:10px;
    border-radius:6px;
    background:#fafcff;
}
.dv-tree a,
.dv-tree span{
    white-space:normal;
    word-break:break-word;
    display:inline-block;
    padding:3px 6px;
    border-radius:4px;
}
.dv-tree a:hover{
    background:#e9f2ff;
    text-decoration:none;
}
.dv-tree .TreeViewSelectedNode{
    background:#dce9ff;
    font-weight:600;
}
.dv-form .row{ margin-bottom:14px; }
.dv-form label{ font-weight:600; font-size:13px; }

.dv-btn-group{
    margin-top:16px;
    display:flex;
    flex-direction:column;
    align-items:center;
    gap:12px;
}
.dv-actions{
    display:flex;
    gap:12px;
    justify-content:center;
}

.btn-add{
    background:#16a34a;
    color:#fff;
    border:1px solid #16a34a;
    min-width:260px;
    height:44px;
    font-weight:600;
}
.btn-add:hover{ background:#15803d; }

.btn-save{
    background:#0b3f7c;
    color:#fff;
    border:1px solid #0b3f7c;
    min-width:180px;
    height:44px;
    font-weight:600;
}
.btn-save:hover{ background:#09325f; }

.btn-clear{
    background:#dc2626;
    color:#fff;
    border:1px solid #dc2626;
    min-width:180px;
    height:44px;
    font-weight:600;
}
.btn-clear:hover{ background:#b91c1c; }
</style>

<h2>QUẢN LÝ ĐƠN VỊ</h2>

<div class="dv-layout">

    <!-- TREE -->
    <div class="dv-card">
        <h4>Cơ cấu đơn vị</h4>
        <div class="dv-tree">
            <asp:TreeView ID="tvDonVi"
                runat="server"
                ShowLines="true"
                NodeIndent="18"
                ExpandDepth="2"
                OnSelectedNodeChanged="TvDonVi_SelectedNodeChanged" />
        </div>
    </div>

    <!-- FORM -->
    <div class="dv-card dv-form">
        <h4>Thông tin đơn vị</h4>

        <asp:HiddenField ID="hfDonViId" runat="server" />

        <div class="row">
            <label>Mã đơn vị</label>
            <asp:TextBox ID="txtMaDonVi" runat="server" CssClass="form-control" />
        </div>

        <div class="row">
            <label>Tên đơn vị</label>
            <asp:TextBox ID="txtTenDonVi" runat="server" CssClass="form-control" />
        </div>

        <div class="row">
            <label>Đơn vị cha</label>
            <asp:TextBox ID="txtDonViCha" runat="server"
                CssClass="form-control" ReadOnly="true" />
        </div>

        <div class="row">
            <label>Cấp đơn vị</label>
            <asp:TextBox ID="txtCapDonVi" runat="server"
                CssClass="form-control" ReadOnly="true" />
        </div>

        <div class="row">
            <asp:CheckBox ID="chkTrangThai" runat="server"
                Text=" Đang sử dụng" Checked="true" />
        </div>

        <div class="dv-btn-group">
            <asp:Button ID="btnAdd"
                runat="server"
                Text="➕ Thêm đơn vị"
                CssClass="btn btn-add"
                OnClick="BtnAdd_Click" />

            <div class="dv-actions">
                <asp:Button ID="btnSave"
                    runat="server"
                    Text="💾 Lưu"
                    CssClass="btn btn-save"
                    OnClick="BtnSave_Click" />

                <asp:Button ID="btnClear"
                    runat="server"
                    Text="🔄 Làm mới"
                    CssClass="btn btn-clear"
                    OnClick="BtnClear_Click" />
            </div>
        </div>

        <asp:Label ID="lblMsg" runat="server" ForeColor="Red" />
    </div>

</div>

</asp:Content>
