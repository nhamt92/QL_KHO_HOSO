<%@ Page Title="Tra cứu hồ sơ"
    Language="C#"
    MasterPageFile="~/Site.Master"
    AutoEventWireup="true"
    CodeBehind="TraCuuHoSo.aspx.cs"
    Inherits="QL_KHO_HOSO.TraCuuHoSo" %>

<asp:Content ContentPlaceHolderID="MainContent" runat="server">

    <asp:HiddenField ID="hfSearchMode" runat="server" Value="basic" />
    <asp:HiddenField ID="hfThuadatOpen" runat="server" Value="0" />

    <script>
        function switchSearchMode(mode) {
            document.getElementById('search-basic').style.display = mode === 'basic' ? 'block' : 'none';
            document.getElementById('search-advanced').style.display = mode === 'advanced' ? 'block' : 'none';
            document.getElementById('search-doc').style.display = mode === 'doc' ? 'block' : 'none';

            document.querySelectorAll('.search-tabs .tab').forEach(t => t.classList.remove('active'));
            document.querySelector('.tab-' + mode).classList.add('active');

            document.getElementById('<%= hfSearchMode.ClientID %>').value = mode;
        }

        function toggleThuadat() {
            const el = document.getElementById('search-thuadat');
            const hf = document.getElementById('<%= hfThuadatOpen.ClientID %>');

            if (el.style.display === 'none') {
                el.style.display = 'block';
                hf.value = '1';
            } else {
                el.style.display = 'none';
                hf.value = '0';
            }
        }
    </script>

    <style>
        .search-tabs { margin-bottom: 15px; }
        .search-tabs .tab {
            padding: 6px 14px;
            border: 1px solid #cfe2ff;
            background: #f8f9fa;
            cursor: pointer;
            margin-right: 4px;
            border-radius: 4px;
        }
        .search-tabs .tab.active {
            background: #0d6efd;
            color: #fff;
            font-weight: 600;
        }

        .search-box {
            border: 1px solid #e3e6f0;
            background: #f8fbff;
            padding: 15px;
            border-radius: 6px;
            margin-bottom: 15px;
        }

        .search-action-center {
            margin-top: 12px;
            text-align: center;
        }

        .btn-search {
            background: #0d6efd;
            color: #fff;
            border: none;
            padding: 6px 16px;
            border-radius: 4px;
            margin-right: 6px;
        }
        .btn-clear {
            background: #dc3545;
            color: #fff;
            border: none;
            padding: 6px 16px;
            border-radius: 4px;
        }

        .doc-title {
            color: #0d6efd;
            font-weight: 600;
        }
        .hoso-link {
            color: #0d6efd;
            text-decoration: none;
            font-weight: 500;
        }
        .hoso-link:hover {
            text-decoration: underline;
        }

        .result-info {
            font-weight: 600;
            margin-top: 10px;
            display: inline-block;
        }
        .range-info {
            margin-left: 10px;
            color: #6c757d;
        }

        .hoso-cell { white-space: normal !important; }
        table.table td { vertical-align: top; }

        .gv-hoso td .hoso-cell { padding-top: 2px; padding-bottom: 2px; }

        .xa-cu-hint {
            font-size: 12px;
            color: #6c757d;
            margin-top: 4px;
            display: block;
        }
.search-box {
    border: 1px solid #e3e6f0;
    background: #f8fbff;
    padding: 12px;
    border-radius: 6px;
    margin-bottom: 12px;
}

.search-subbox {
    border: 1px solid #dee2e6;
    padding: 10px;
    border-radius: 4px;
    margin-bottom: 10px;
}

.search-subbox h5 {
    font-size: 14px;
    font-weight: 600;
    margin-bottom: 8px;
    color: #0d6efd;
}

.row {
    margin-bottom: 6px !important;
}

.col-3,
.col-4,
.col-6 {
    padding-right: 6px;
    padding-left: 6px;
}

.search-box label {
    font-size: 12px;
    margin-bottom: 2px;
    font-weight: 500;
}

.form-control {
    height: 30px;
    padding: 3px 8px;
    font-size: 13px;
}

.search-action-center {
    margin-top: 8px;
    text-align: center;
}

.btn-search,
.btn-clear {
    padding: 5px 14px;
    font-size: 13px;
}
.compact-box {
    padding: 12px 15px;
}

.search-subbox {
    margin-bottom: 12px !important;
}

.search-subbox h5 {
    margin-bottom: 8px;
    font-size: 14px;
    font-weight: 600;
}

.search-box {
    padding: 15px 18px;
}
/* Siết khoảng cách khối */
.search-subbox {
    padding: 12px 16px;
    margin-bottom: 12px;
}

.search-box h4 {
    margin-bottom: 8px;
}

/* input nhỏ cho số */
.input-mini {
    max-width: 120px;
}

/* giảm khoảng cách giữa các section */
        .compact-box .row {
            margin-bottom: 4px;
        }
/* Giảm padding box tổng */
.search-box {
    padding: 12px 16px;
}

/* Giảm khoảng cách giữa các khối I, II, III */
.search-subbox {
    padding: 10px 14px;
    margin-bottom: 10px;
}

/* Giảm khoảng cách giữa tiêu đề và nội dung */
.search-subbox h5 {
    margin-bottom: 8px;
}

/* Siết khoảng cách giữa các row */
.search-subbox .row {
    margin-bottom: 6px !important;
}

/* Bỏ dư khoảng mt-3 cũ */
.search-subbox.mt-3 {
    margin-top: 10px !important;
}

/* Siết label */
.search-subbox label {
    margin-bottom: 3px;
    font-size: 13px;
}

/* Input nhỏ hơn chút */
.form-control-sm {
    padding: 3px 6px;
    font-size: 13px;
}

/* Giảm khoảng cách khối action */
.search-action-center {
    margin-top: 12px;
}
/* Siết khung search */
.search-box {
    padding: 10px 14px;
    margin-bottom: 10px;
}

/* Siết khoảng cách các khối */
.search-subbox {
    padding: 10px 12px;
    margin-bottom: 10px;
}

/* Giảm khoảng cách tiêu đề */
.search-subbox h5 {
    margin-bottom: 8px;
}

/* Giảm khoảng cách row */
.search-subbox .row {
    margin-bottom: 6px;
}

/* Input nhỏ gọn */
.form-control-sm {
    height: 30px;
    padding: 2px 6px;
    font-size: 13px;
}
.search-subbox {
    padding: 8px 10px;
}
/* Giảm khoảng cách giữa các block I,II,III */
.search-subbox + .search-subbox {
    margin-top: 8px;
}
/* Giảm khoảng trống toàn bộ advanced */
.search-box.container-fluid {
    padding-top: 10px !important;
    padding-bottom: 10px !important;
}

/* Giảm khoảng trống mỗi khối */
.search-subbox {
    padding: 12px 16px !important;
    margin-bottom: 12px !important;
}

/* Giảm khoảng trống phía trên tiêu đề */
.search-subbox h5 {
    margin-top: 0 !important;
    margin-bottom: 10px !important;
    font-size: 15px;
}

/* Row sát lại */
.row.g-2 {
    margin-bottom: 6px !important;
}

/* Input nhỏ lại */
.small-input {
    max-width: 110px;
}

/* Compact toàn bộ advanced */
.compact-box label {
    margin-bottom: 3px;
    font-size: 13px;
}
/* Thu nhỏ tối đa 2 ô số */
.ultra-small-input {
    max-width: 85px;
}

/* Siết khoảng cách giữa các col */
.row-advanced-1line > div {
    padding-left: 6px;
    padding-right: 6px;
}

/* Siết khoảng cách giữa label và input */
.compact-box label {
    margin-bottom: 2px;
    font-size: 12.5px;
}

/* Siết toàn bộ khối I */
.compact-box {
    padding-top: 10px !important;
    padding-bottom: 10px !important;
}
    </style>

    <h2 class="page-header">TRA CỨU HỒ SƠ ĐỊA CHÍNH</h2>

    <div class="search-tabs">
        <button type="button" class="tab tab-basic active" onclick="switchSearchMode('basic')">Tra cứu cơ bản</button>
        <button type="button" class="tab tab-advanced" onclick="switchSearchMode('advanced')">Tra cứu nâng cao</button>
        <button type="button" class="tab tab-doc" onclick="switchSearchMode('doc')">Theo tài liệu / văn bản</button>
    </div>

    <!-- BASIC -->
<asp:Panel ID="pnlBasicSearch"
           runat="server"
           DefaultButton="btnSearchBasic">

    <div id="search-basic" class="search-box">
        <label>Từ khóa (Tên hồ sơ, Số hồ sơ hoặc Số hộp)</label>
        <asp:TextBox ID="txtBasicKeyword"
                     runat="server"
                     CssClass="form-control" />

        <div class="search-action-center">
            <asp:Button ID="btnSearchBasic"
                runat="server"
                Text="🔍 Tìm kiếm"
                CssClass="btn-main btn-search"
                OnClick="BtnSearchBasic_Click" />

            <asp:Button ID="btnClearBasic"
                runat="server"
                Text="🗑 Xóa chọn"
                CssClass="btn-main btn-clear"
                CausesValidation="false"
                OnClick="BtnClearBasic_Click" />
        </div>
    </div>

</asp:Panel>

<asp:Panel ID="pnlAdvancedSearch"
           runat="server"
           DefaultButton="btnSearchAdvanced">
    <!-- ================= ADVANCED ================= -->
<div id="search-advanced" class="search-box container-fluid" style="display:none">

    <h4 class="mb-2">🔎 Tìm kiếm nâng cao</h4>

    <!-- I. THÔNG TIN HỒ SƠ -->
<!-- I. THÔNG TIN HỒ SƠ -->
<div class="search-subbox compact-box">

    <h5>I. Thông tin hồ sơ</h5>

    <div class="row g-2 align-items-end row-advanced-1line">

        <div class="col-xl col-lg-3 col-md-6">
            <label>Loại hồ sơ</label>
            <asp:DropDownList ID="ddlLoaiHoSo" runat="server"
                CssClass="form-control form-control-sm" />
        </div>

        <div class="col-xl col-lg-3 col-md-6">
            <label>Nhóm hồ sơ</label>
            <asp:DropDownList ID="ddlNhomHoSo" runat="server"
                CssClass="form-control form-control-sm" />
        </div>

        <div class="col-xl col-lg-3 col-md-6">
            <label>Xã / Phường</label>
            <asp:DropDownList ID="ddlKVHC" runat="server"
                CssClass="form-control form-control-sm" />
            <div class="form-check small mt-1">
                <asp:CheckBox ID="chkXaCu" runat="server"
                    AutoPostBack="true"
                    OnCheckedChanged="ChkXaCu_CheckedChanged"
                    Text="Xã cũ" />
            </div>
        </div>

        <div class="col-xl-1 col-lg-2 col-md-3">
            <label>Năm</label>
            <asp:DropDownList ID="ddlNamHoSo" runat="server"
                CssClass="form-control form-control-sm" />
        </div>

        <div class="col-xl-1 col-lg-2 col-md-3">
    <label>Số hộp</label>
    <asp:TextBox ID="txtSoHop"
        runat="server"
        CssClass="form-control form-control-sm ultra-small-input" />
</div>

<div class="col-xl-1 col-lg-2 col-md-3">
    <label>Số hồ sơ</label>
    <asp:TextBox ID="txtSoHoSo"
        runat="server"
        CssClass="form-control form-control-sm ultra-small-input" />
</div>

        <div class="col-xl-2 col-lg-4 col-md-6">
            <label>Mã HS TTHC</label>
            <asp:TextBox ID="txtMaHsTTHC" runat="server"
                CssClass="form-control form-control-sm small-input" />
        </div>

        <div class="col-xl col-lg-6 col-md-12">
            <label>Nội dung hồ sơ</label>
            <asp:TextBox ID="txtTenHoSo" runat="server"
                CssClass="form-control form-control-sm" />
        </div>

        <div class="col-xl-2 col-lg-4 col-md-6">
            <label>Từ ngày</label>
            <asp:TextBox ID="txtNgayBatDau" runat="server"
                TextMode="Date"
                CssClass="form-control form-control-sm" />
        </div>

        <div class="col-xl-2 col-lg-4 col-md-6">
            <label>Đến ngày</label>
            <asp:TextBox ID="txtNgayKetThuc" runat="server"
                TextMode="Date"
                CssClass="form-control form-control-sm" />
        </div>

    </div>
</div>
    <!-- II. THÔNG TIN CHỦ -->
   <div class="search-subbox compact-box mt-2">
    <h5>II. Thông tin chủ</h5>

    <div class="row g-2">
        <div class="col-lg-3 col-md-6">
            <label>Tên chủ</label>
            <asp:TextBox ID="txtTenChu" runat="server"
                CssClass="form-control form-control-sm" />
        </div>

        <div class="col-lg-3 col-md-6">
            <label>Số giấy tờ</label>
            <asp:TextBox ID="txtSoGiayTo" runat="server"
                CssClass="form-control form-control-sm" />
        </div>

        <div class="col-lg-3 col-md-6">
            <label>Năm sinh</label>
            <asp:TextBox ID="txtNamSinh" runat="server"
                CssClass="form-control form-control-sm" />
        </div>

        <div class="col-lg-3 col-md-6">
            <label>Địa chỉ</label>
            <asp:TextBox ID="txtDiaChi" runat="server"
                CssClass="form-control form-control-sm" />
        </div>
    </div>
</div>

    <!-- III. THỬA ĐẤT -->
    <div class="search-subbox mt-3">
        <h5>III. Thửa đất</h5>

        <div class="row">
            <div class="col-3">
                <label>Số thửa</label>
                <asp:TextBox ID="txtSoThua" runat="server" CssClass="form-control" />
            </div>

            <div class="col-3">
                <label>Số tờ bản đồ</label>
                <asp:TextBox ID="txtSoToBanDo" runat="server" CssClass="form-control" />
            </div>
        </div>
    </div>

    <!-- ACTION -->
    <div class="search-action-center mt-3">
        <asp:Button ID="btnSearchAdvanced" runat="server"
            Text="🔍 Tìm kiếm"
            CssClass="btn-main btn-search"
            OnClick="BtnSearchAdvanced_Click" />

        <asp:Button ID="btnClearAdvanced" runat="server"
            Text="🗑 Xóa chọn"
            CssClass="btn-main btn-clear"
            CausesValidation="false"
            OnClick="BtnClearAdvanced_Click" />
    </div>
</div>
</asp:Panel>

    <!-- DOCUMENT -->
    <asp:Panel runat="server" DefaultButton="btnSearchDoc">
    <div id="search-doc" class="search-box" style="display:none">
        <div class="row">
            <div class="col">
                <label>Số ký hiệu VB</label>
                <asp:TextBox ID="txtSoKyHieuVB" runat="server" CssClass="form-control" />
            </div>
            <div class="col">
                <label>Tác giả</label>
                <asp:TextBox ID="txtTacGia" runat="server" CssClass="form-control" />
            </div>
        </div>

        <label>Trích yếu</label>
        <asp:TextBox ID="txtTrichYeu" runat="server" CssClass="form-control" TextMode="MultiLine" />

        <div class="search-action-center">
            <asp:Button ID="btnSearchDoc" runat="server" Text="🔍 Tìm kiếm" CssClass="btn-search" OnClick="BtnSearchDoc_Click" />
            <asp:Button ID="btnClearDoc" runat="server" Text="🗑 Xóa chọn" CssClass="btn-clear" CausesValidation="false" OnClick="BtnClearDoc_Click" />
        </div>
    </div>
</asp:Panel>
    <asp:Label ID="lblFound" runat="server" CssClass="result-info" />
    <asp:Label ID="lblRange" runat="server" CssClass="range-info" />

    <asp:GridView
        ID="gvHoSo"
        runat="server"
        CssClass="table table-bordered table-striped gv-hoso"
        AutoGenerateColumns="False"
        AllowPaging="True"
        PageSize="20"
        OnPageIndexChanging="GvHoSo_PageIndexChanging">

        <Columns>
            <asp:BoundField DataField="STT" HeaderText="STT" />
            <asp:BoundField DataField="SO_HOP" HeaderText="Số hộp" />
            <asp:BoundField DataField="MA_HOSO" HeaderText="Số hồ sơ" />
            <asp:TemplateField HeaderText="Tên hồ sơ">
                <ItemTemplate>
                    <div class="hoso-cell"><%# Eval("DISPLAY_HTML") %></div>
                </ItemTemplate>
            </asp:TemplateField>
            <asp:BoundField DataField="NAM_HOSO" HeaderText="Năm hồ sơ" />
            <asp:BoundField DataField="TEN_DONVI" HeaderText="Đơn vị" />
        </Columns>
    </asp:GridView>

</asp:Content>
