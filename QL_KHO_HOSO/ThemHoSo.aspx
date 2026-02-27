<%@ Page
    Title="Thêm hồ sơ"
    Language="C#"
    MasterPageFile="~/Site.Master"
    AutoEventWireup="true"
    CodeBehind="ThemHoSo.aspx.cs"
    Inherits="QL_KHO_HOSO.ThemHoSo"
    MaintainScrollPositionOnPostBack="true" %>

<asp:Content ContentPlaceHolderID="MainContent" runat="server">

<h2 class="page-header">THÊM HỒ SƠ</h2>

<asp:HiddenField ID="hfShowThuadat" runat="server" Value="0" />
<asp:Label ID="lblMessage" runat="server" CssClass="alert-success" Visible="false" />

<div class="hoso-layout">

<!-- ================= LEFT ================= -->
<div class="hoso-left">

<div class="hoso-block">

<!-- I -->
<div class="search-box">
<h4>I. Thông tin hồ sơ</h4>

<!-- HÀNG 1 -->
<div class="row">
    <div class="col-3">
        <label>Loại hồ sơ</label>
        <asp:DropDownList
            ID="ddlLoaiHoSo"
            runat="server"
            CssClass="form-control select2"
            data-placeholder="Chọn loại hồ sơ" />
    </div>

    <div class="col-3">
        <label>Nhóm hồ sơ</label>
        <asp:DropDownList
            ID="ddlNhomHoSo"
            runat="server"
            CssClass="form-control select2"
            data-placeholder="Chọn nhóm hồ sơ" />
    </div>

    <div class="col-3">
        <label>Đơn vị</label>
        <asp:DropDownList
            ID="ddlDonVi"
            runat="server"
            CssClass="form-control select2"
            data-placeholder="Chọn đơn vị" />
    </div>

    <div class="col-3">
    <label>Xã / Phường</label>
    <asp:DropDownList
        ID="ddlKVHC"
        runat="server"
        CssClass="form-control select2"
        data-placeholder="Chọn xã" />
</div>

<div class="col-3 d-flex align-items-end">
    <asp:CheckBox
        ID="chkXaSapNhap"
        runat="server"
        Text="Xã, phường 03 cấp"
        AutoPostBack="true"
        OnCheckedChanged="chkXaSapNhap_CheckedChanged" />
</div>

</div>

<!-- HÀNG 2 -->
<div class="row">
    <div class="col-3">
        <label>Số hộp</label>
        <asp:DropDownList
            ID="ddlHop"
            runat="server"
            CssClass="form-control select2"
            data-placeholder="-- Chọn hộp --" />
    </div>

    <div class="col-3">
        <label>Số hồ sơ</label>
        <asp:TextBox ID="txtMaHoSo" runat="server" CssClass="form-control" />
    </div>

    <div class="col-2">
        <label>Năm</label>
        <asp:DropDownList ID="ddlNamHoSo" runat="server" CssClass="form-control" />
    </div>

    
</div>

<!-- HÀNG 3 -->
<div class="row">
    <div class="col-4">
    <label>Mã HS TTHC</label>
    <asp:TextBox ID="txtMaHsTTHC" runat="server" CssClass="form-control" />
</div>
    <div class="col-3">
        <label>Số tờ</label>
        <asp:TextBox ID="txtSoToHoSo" runat="server" CssClass="form-control" />
    </div>
</div>

<!-- HÀNG 4 -->
<div class="row">
    <div class="col-12">
        <label>Nội dung hồ sơ</label>
        <asp:TextBox
            ID="txtTenHoSo"
            runat="server"
            CssClass="form-control"
            TextMode="MultiLine" />
    </div>
     <div class="col-6">
     <label>Ghi chú</label>
     <asp:TextBox ID="txtGhiChu" runat="server" CssClass="form-control" />
 </div>
</div>

<!-- HÀNG 5 -->
<div class="row">
    <div class="col-3">
        <label>Ngày bắt đầu</label>
        <asp:TextBox
            ID="txtNgayBatDau"
            runat="server"
            CssClass="form-control"
            TextMode="Date" />
    </div>

    <div class="col-3">
        <label>Ngày kết thúc</label>
        <asp:TextBox
            ID="txtNgayKetThuc"
            runat="server"
            CssClass="form-control"
            TextMode="Date" />
    </div>

   
</div>
</div>

<!-- II -->
<div class="search-box">
<h4>II. Thông tin chủ</h4>

<div class="row">
    <div class="col-6">
        <label>Tên chủ</label>
        <asp:TextBox ID="txtTenChu" runat="server" CssClass="form-control" />
    </div>

    <div class="col-6">
        <label>Số giấy tờ</label>
        <asp:TextBox ID="txtSoGiayTo" runat="server" CssClass="form-control" />
    </div>
</div>

<div class="row">
    <div class="col-4">
        <label>Năm sinh</label>
        <asp:TextBox ID="txtNamSinh" runat="server" CssClass="form-control" />
    </div>

    <div class="col-8">
        <label>Địa chỉ</label>
        <asp:TextBox ID="txtDiaChi" runat="server" CssClass="form-control" />
    </div>
</div>
</div>

<!-- III -->
<div class="search-box">
<a href="javascript:void(0)" onclick="toggleThuadat()" class="section-toggle">
    III. Thông tin thửa đất (nếu có)
</a>

<asp:Panel ID="panelThuadat" runat="server" Style="display:none;margin-top:8px">

<div class="row">
    <div class="col-4">
        <label>Xã / Phường</label>
        <asp:DropDownList
            ID="ddlXa"
            runat="server"
            CssClass="form-control select2"
            data-placeholder="-- Chọn Xã --" />
    </div>

    <div class="col-4" style="padding-top:28px">
        <asp:CheckBox
            ID="chkXaCu"
            runat="server"
            AutoPostBack="true"
            OnCheckedChanged="ChkXaCu_CheckedChanged" />
        Hiển thị xã cũ
    </div>
</div>

<div class="row">
    <div class="col-2">
        <asp:TextBox ID="txtSoTo" runat="server" CssClass="form-control" placeholder="Số tờ" />
    </div>
    <div class="col-2">
        <asp:TextBox ID="txtSoThua" runat="server" CssClass="form-control" placeholder="Số thửa" />
    </div>
    <div class="col-2">
        <asp:TextBox ID="txtDienTich" runat="server" CssClass="form-control" placeholder="Diện tích" />
    </div>
    <div class="col-4">
        <asp:TextBox ID="txtGhiChuTD" runat="server" CssClass="form-control" placeholder="Ghi chú" />
    </div>
    <div class="col-2">
        <asp:Button
            ID="btnAddThuadat"
            runat="server"
            Text="+"
            CssClass="btn btn-success btn-sm"
            OnClick="BtnAddThuadat_Click" />
    </div>
</div>

<asp:GridView
    ID="gvThuadat"
    runat="server"
    AutoGenerateColumns="False"
    CssClass="table table-bordered mt-2"
    OnRowCommand="GvThuadat_RowCommand">
<Columns>
    <asp:BoundField DataField="TEN_KVHC" HeaderText="Xã" />
    <asp:BoundField DataField="SO_TO" HeaderText="Số tờ" />
    <asp:BoundField DataField="SO_THUA" HeaderText="Số thửa" />
    <asp:BoundField DataField="DIEN_TICH" HeaderText="Diện tích" />
    <asp:BoundField DataField="GHI_CHU" HeaderText="Ghi chú" />
    <asp:TemplateField HeaderText="Xóa">
        <ItemStyle HorizontalAlign="Center" Width="60px" />
        <ItemTemplate>
            <asp:LinkButton
                runat="server"
                CommandName="DeleteTd"
                CommandArgument="<%# Container.DataItemIndex %>"
                CssClass="btn btn-danger btn-sm"
                OnClientClick="return confirm('Xóa thửa đất này?');">❌</asp:LinkButton>
        </ItemTemplate>
    </asp:TemplateField>
</Columns>
</asp:GridView>

</asp:Panel>
</div>

</div>

<div class="search-box action-center">
    <asp:Button
        ID="btnSave"
        runat="server"
        Text="Lưu hồ sơ"
        CssClass="btn-main btn-save btn-sm btn-fixed"
        OnClick="BtnSave_Click" />

    <asp:Button
        ID="btnClear"
        runat="server"
        Text="Bỏ chọn"
        CssClass="btn-main btn-clear btn-sm btn-fixed"
        OnClick="BtnClear_Click" />
</div>

</div>


<!-- ================= RIGHT ================= -->
<div class="hoso-right">
<div class="search-box">
<h4>Danh sách hồ sơ của đơn vị</h4>
<asp:Label ID="lblRange" runat="server" CssClass="grid-range" />

<asp:GridView ID="gvHoSo" runat="server"
    AllowPaging="true"
    PageSize="10"
    AutoGenerateColumns="false"
    CssClass="table table-bordered"
    OnPageIndexChanging="GvHoSo_PageIndexChanging">
   <Columns>
<asp:TemplateField HeaderText="STT">
    <ItemStyle HorizontalAlign="Center" Width="50px" />
    <ItemTemplate>
        <%# Container.DataItemIndex + 1 + (gvHoSo.PageIndex * gvHoSo.PageSize) %>
    </ItemTemplate>
</asp:TemplateField>
<asp:TemplateField HeaderText="Hộp">
    <HeaderTemplate>
        Hộp<br />
        <asp:TextBox ID="txtF_Hop" runat="server" CssClass="grid-filter-input" AutoPostBack="true" OnTextChanged="Filter_Changed" />
    </HeaderTemplate>
    <ItemTemplate><%# Eval("SO_HOP") %></ItemTemplate>
</asp:TemplateField>

<asp:TemplateField HeaderText="Mã hồ sơ">
    <HeaderTemplate>
        Mã hồ sơ<br />
        <asp:TextBox ID="txtF_MaHoSo" runat="server" CssClass="grid-filter-input" AutoPostBack="true" OnTextChanged="Filter_Changed" />
    </HeaderTemplate>
    <ItemTemplate><%# Eval("MA_HOSO") %></ItemTemplate>
</asp:TemplateField>

<asp:TemplateField HeaderText="Nội dung">
    <HeaderTemplate>
        Nội dung<br />
        <asp:TextBox ID="txtF_NoiDung" runat="server" CssClass="grid-filter-input" AutoPostBack="true" OnTextChanged="Filter_Changed" />
    </HeaderTemplate>
    <ItemTemplate><%# Eval("TEN_HOSO") %></ItemTemplate>
</asp:TemplateField>

<asp:TemplateField HeaderText="Năm">
    <HeaderTemplate>
        Năm<br />
        <asp:TextBox ID="txtF_Nam" runat="server" CssClass="grid-filter-input" AutoPostBack="true" OnTextChanged="Filter_Changed" />
    </HeaderTemplate>
    <ItemTemplate><%# Eval("NAM_HOSO") %></ItemTemplate>
</asp:TemplateField>

<asp:TemplateField HeaderText="Thao tác">
<ItemStyle HorizontalAlign="Center" Width="90px" />
<ItemTemplate>
    <div class="grid-action compact">

        <!-- SỬA -->
        <a class="act-edit"
           href='ThemHoSo.aspx?edit=<%# Eval("HOSO_ID") %>'
           title="Sửa hồ sơ">✎</a>

        <!-- NHẬP CHI TIẾT -->
        <a class="act-detail"
           href="javascript:void(0)"
           onclick="openCenteredPopup(
           'NhapChiTietHoSo.aspx?HOSO_ID=<%# Eval("HOSO_ID") %>',
           1100,700)"
           title="Nhập chi tiết">☰</a>

        <!-- XÓA -->
        <asp:LinkButton runat="server"
            CssClass="act-delete"
            CommandArgument='<%# Eval("HOSO_ID") %>'
            OnCommand="BtnDelete_Command"
            OnClientClick="return confirm('Xóa hồ sơ?')">✖</asp:LinkButton>

    </div>
</ItemTemplate>
</asp:TemplateField>

</Columns>
</asp:GridView>

</div>
</div>

</div>

<script>
    function toggleThuadat() {
        var p = document.getElementById('<%= panelThuadat.ClientID %>');
    var hf = document.getElementById('<%= hfShowThuadat.ClientID %>');
        if (!p) return;
        p.style.display = p.style.display === 'none' ? 'block' : 'none';
        hf.value = p.style.display === 'block' ? '1' : '0';
    }
</script>
<script type="text/javascript">
    function openCenteredPopup(url, w, h) {
        if (!url) return;

        var left = (screen.width / 2) - (w / 2);
        var top = (screen.height / 2) - (h / 2);

        window.open(
            url,
            '_blank',
            'toolbar=no,location=no,status=no,menubar=no,scrollbars=yes,resizable=yes,' +
            'width=' + w + ',height=' + h + ',top=' + top + ',left=' + left
        );
    }
</script>

</asp:Content>
