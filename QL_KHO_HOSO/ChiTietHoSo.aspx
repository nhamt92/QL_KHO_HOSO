<%@ Page Title="Chi tiết hồ sơ"
    Language="C#"
    MasterPageFile="~/Site.Master"
    AutoEventWireup="true"
    CodeBehind="ChiTietHoSo.aspx.cs"
    Inherits="QL_KHO_HOSO.ChiTietHoSo" %>

<asp:Content ContentPlaceHolderID="MainContent" runat="server">
<div class="header-row">
    <button type="button"
            class="btn-back-ios"
            onclick="goBack()">
        ‹ Quay lại
    </button>

    <h2 class="page-header">CHI TIẾT HỒ SƠ</h2>
</div>

<!-- ================= KHỐI 1: THÔNG TIN HỒ SƠ (HOSOKHO) ================= -->
<div class="search-box">
    <table class="table table-bordered">
        <tr>
            <td><b>Số hộp</b></td>
            <td><asp:Label ID="lblSoHop" runat="server" /></td>

            <td><b>Mã hồ sơ</b></td>
            <td><asp:Label ID="lblSoHoSo" runat="server" /></td>
        </tr>
        <tr>
    <td><b>Mã HS TTHC</b></td>
    <td>
        <asp:Label ID="lblMaHsTTHC" runat="server" />
    </td>

    <td><b>Xã / Phường</b></td>
    <td>
        <asp:Label ID="lblXaPhuong" runat="server" />
    </td>
</tr>

        <tr>
            <td><b>Tên hồ sơ</b></td>
            <td colspan="3">
                <asp:Label ID="lblTenHoSo" runat="server" />
            </td>
        </tr>

        <tr>
            <td><b>Loại hồ sơ</b></td>
            <td><asp:Label ID="lblLoaiHoSo" runat="server" /></td>

            <td><b>Nhóm hồ sơ</b></td>
            <td><asp:Label ID="lblNhomHoSo" runat="server" /></td>
        </tr>

        <tr>
            <td><b>Đơn vị</b></td>
            <td><asp:Label ID="lblDonVi" runat="server" /></td>

            <td><b>Số tờ</b></td>
            <td><asp:Label ID="lblSoTo" runat="server" /></td>
        </tr>

        <tr>
            <td><b>Năm hồ sơ</b></td>
            <td><asp:Label ID="lblNamHoSo" runat="server" /></td>

            <td><b>Thời gian</b></td>
            <td>
                <asp:Label ID="lblNgayBatDau" runat="server" /> –
                <asp:Label ID="lblNgayKetThuc" runat="server" />
            </td>
        </tr>
    </table>
</div>

<!-- ================= KHỐI 2: THÔNG TIN CHỦ ================= -->
<div class="search-box">
    <h4>Thông tin chủ</h4>
    <table class="table table-bordered">
        <tr>
            <td><b>Tên chủ</b></td>
            <td colspan="3">
                <asp:Label ID="lblTenChu" runat="server" />
            </td>
        </tr>
        <tr>
            <td><b>CMND/CCCD</b></td>
            <td><asp:Label ID="lblSoGiayTo" runat="server" /></td>

            <td><b>Năm sinh</b></td>
            <td><asp:Label ID="lblNamSinh" runat="server" /></td>
        </tr>
        <tr>
            <td><b>Địa chỉ</b></td>
            <td colspan="3">
                <asp:Label ID="lblDiaChi" runat="server" />
            </td>
        </tr>
    </table>
</div>
<!-- ================== THÔNG TIN THỬA ĐẤT ================== -->
<asp:Panel ID="pnlThuadat" runat="server" Visible="false" CssClass="search-box">
    <h4 style="margin-bottom:10px">Thông tin thửa đất</h4>

    <asp:Repeater ID="rpThuadat" runat="server">
        <HeaderTemplate>
            <table class="table table-bordered table-striped">
                <thead>
                    <tr>
                        <th style="width:120px">Số thửa</th>
                        <th style="width:120px">Tờ bản đồ</th>
                        <th style="width:150px">Diện tích (m²)</th>
                        <th>Khu vực hành chính</th>
                    </tr>
                </thead>
                <tbody>
        </HeaderTemplate>

        <ItemTemplate>
            <tr>
                <td><%# Eval("SO_THUA") %></td>
                <td><%# Eval("SO_TO_BANDO") %></td>
                <td><%# Eval("DIEN_TICH") %></td>
                <td><%# Eval("TEN_KVHC") %></td>
            </tr>
        </ItemTemplate>

        <FooterTemplate>
                </tbody>
            </table>
        </FooterTemplate>
    </asp:Repeater>
</asp:Panel>

<!-- ================= NÚT TẢI TẤT CẢ ================= -->
<div class="action-bar">
    <a href="InMucLucHoSo.aspx?HOSO_ID=<%= Request.QueryString["HOSO_ID"] %>"
       target="_blank"
       class="btn-action btn-print">
        🖨 In mục lục hồ sơ
    </a>

    <a href="DownloadAll.aspx?HOSO_ID=<%= Request.QueryString["HOSO_ID"] %>"
       target="_blank"
       class="btn-action btn-download">
        ⬇ Tải tất cả file
    </a>
</div>

<!-- ================= DANH SÁCH TÀI LIỆU (GIỮ NGUYÊN) ================= -->
<asp:GridView ID="gvTaiLieu" runat="server"
    CssClass="table table-bordered table-striped"
    AutoGenerateColumns="False">

    <Columns>
        <asp:BoundField DataField="STT" HeaderText="STT" />

        <asp:TemplateField HeaderText="Nội dung">
            <ItemTemplate>
                <div style="font-weight:600">
                    <a href='ViewFile.aspx?id=<%# Eval("FILE_ID") %>' target="_blank">
                        <%# Eval("TRICHYEUND") %>
                    </a>
                </div>
                <div style="font-size:13px;color:#666">
                    Số ký hiệu: <%# Eval("SOKYHIEUVB") %> |
                    Tác giả: <%# Eval("TACGIAVB") %>
                </div>
            </ItemTemplate>
        </asp:TemplateField>

        <asp:BoundField DataField="NGAYTHANG"
            HeaderText="Ngày tháng"
            DataFormatString="{0:dd/MM/yyyy}" />

        <asp:BoundField DataField="TOSO" HeaderText="Tờ số" />
        <asp:BoundField DataField="GHICHU" HeaderText="Ghi chú" />

        <asp:TemplateField HeaderText="File"> <ItemTemplate> <a class="btn-download" href='DownloadFile.aspx?id=<%# Eval("FILE_ID") %>' title="Tải file"> ⬇ </a> </ItemTemplate> </asp:TemplateField>
    </Columns>

</asp:GridView>
<script>
    function goBack() {
        if (document.referrer) {
            window.history.back();
        } else {
            window.location.href = 'TraCuuHoSo.aspx';
        }
    }
</script>
</asp:Content>
