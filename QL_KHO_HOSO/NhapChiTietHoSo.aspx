<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="NhapChiTietHoSo.aspx.cs"
    Inherits="QL_KHO_HOSO.NhapChiTietHoSo" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Nhập chi tiết hồ sơ</title>

    <link href="~/Content/bootstrap.min.css" rel="stylesheet" />
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet" />
    <script src="~/Scripts/bootstrap.bundle.min.js"></script>

    

    <script>
        let isDirty = false;

        function markDirty() {
            isDirty = true;
            var btn = document.getElementById('<%= btnAdd.ClientID %>');
            if (btn) btn.disabled = false;
        }

        window.onload = function () {
            document.querySelectorAll('input, textarea')
                .forEach(i => i.addEventListener('input', markDirty));

            var fu = document.getElementById('<%= fuPdf.ClientID %>');
            fu.addEventListener('change', function () {
                markDirty();
                document.getElementById('lblFileName').innerText =
                    fu.files.length > 0 ? fu.files[0].name : '';
            });

            document.getElementById('<%= btnAdd.ClientID %>').disabled = true;
        };

        function toggleAll(source) {
            document.querySelectorAll('.chkItem')
                .forEach(c => c.checked = source.checked);
        }
    </script>
</head>

<body>
<form id="form1" runat="server" class="container mt-2">
<asp:ScriptManager ID="sm" runat="server" />

<div class="card shadow-sm">
<div class="card-body">

<div class="d-flex justify-content-between align-items-center mb-2">
    <h5 class="mb-0"><i class="bi bi-folder2-open"></i> Nhập hồ sơ chi tiết</h5>
    <asp:Label ID="lblMsg" runat="server" Visible="false"
        CssClass="alert py-1 px-3" />
</div>

<div class="row g-2">

    <div class="col-md-6">
        <label class="form-label required">Số / ký hiệu văn bản</label>
        <asp:TextBox ID="txtSoKyHieuVB" runat="server" CssClass="form-control" />
    </div>

    <div class="col-md-3">
        <label class="form-label required">Tờ số</label>
        <asp:TextBox ID="txtToSo" runat="server" CssClass="form-control" />
    </div>

    <div class="col-md-3">
        <label class="form-label required">Ngày văn bản</label>
        <asp:TextBox ID="txtNgayVanBan" runat="server" TextMode="Date" CssClass="form-control" />
    </div>

    <div class="col-md-6">
        <label class="form-label required">Tác giả văn bản</label>
        <asp:TextBox ID="txtTacGiaVB" runat="server" CssClass="form-control" />
    </div>

    <div class="col-md-6">
        <label class="form-label">Ghi chú</label>
        <asp:TextBox ID="txtGhiChu" runat="server" CssClass="form-control" />
    </div>

    <div class="col-12">
        <label class="form-label required">Trích yếu nội dung</label>
        <asp:TextBox ID="txtTrichYeu" runat="server" TextMode="MultiLine" Rows="2" CssClass="form-control" />
    </div>

    <div class="col-md-7">
        <label class="form-label">File PDF</label>
        <asp:FileUpload ID="fuPdf" runat="server" CssClass="form-control" />
        <div id="lblFileName" class="file-name mt-1"></div>
    </div>
<div class="action-bar mt-3">
    <asp:LinkButton ID="btnAdd" runat="server"
        CssClass="btn btn-primary btn-action"
        OnClick="BtnAdd_Click">
        <i class="bi bi-save"></i>
        <span>Thêm / Lưu</span>
    </asp:LinkButton>

    <asp:LinkButton ID="btnClear" runat="server"
        CssClass="btn btn-danger btn-action"
        OnClick="BtnClear_Click"
        CausesValidation="false">
        <i class="bi bi-trash"></i>
        <span>Xóa mục đã chọn</span>
    </asp:LinkButton>

    <asp:LinkButton ID="btnPrintHoSoChiTiet" runat="server"
        CssClass="btn btn-outline-secondary btn-action"
        OnClick="BtnPrintHoSoChiTiet_Click"
        CausesValidation="false">
        <i class="bi bi-printer"></i>
        <span>In mục lục hồ sơ</span>
    </asp:LinkButton>
</div>


</div>

<hr class="my-2" />

<asp:GridView ID="gvFile" runat="server"
    CssClass="table table-bordered table-hover align-middle mt-2"
    AutoGenerateColumns="false"
    OnRowCommand="GvFile_RowCommand">

    <Columns>

        <asp:TemplateField ItemStyle-Width="36px" ItemStyle-HorizontalAlign="Center">
            <HeaderTemplate>
                <input type="checkbox" onclick="toggleAll(this)" />
            </HeaderTemplate>
            <ItemTemplate>
                <input type="checkbox" class="chkItem"
                    value='<%# Eval("HOSOCHITIET_ID") %>' />
            </ItemTemplate>
        </asp:TemplateField>

        <asp:TemplateField HeaderText="STT" ItemStyle-HorizontalAlign="Center">
            <ItemTemplate><%# Container.DataItemIndex + 1 %></ItemTemplate>
        </asp:TemplateField>

        <asp:TemplateField HeaderText="Nội dung">
            <ItemTemplate>
                <div class="fw-semibold text-primary"><%# Eval("TRICHYEUND") %></div>
                <div class="text-muted small">
                    Số: <%# Eval("SOKYHIEUVB") %> | Tác giả: <%# Eval("TACGIAVB") %>
                </div>
            </ItemTemplate>
        </asp:TemplateField>

        <asp:BoundField DataField="NGAYTHANG" HeaderText="Ngày"
            DataFormatString="{0:dd/MM/yyyy}" ItemStyle-HorizontalAlign="Center" />

        <asp:BoundField DataField="TOSO" HeaderText="Tờ số" ItemStyle-HorizontalAlign="Center" />

        <asp:BoundField DataField="GHICHU" HeaderText="Ghi chú" />

        <asp:TemplateField HeaderText="File" ItemStyle-HorizontalAlign="Center">
            <ItemTemplate>
                <asp:HyperLink runat="server"
                    CssClass="action-icons icon-blue"
                    NavigateUrl='<%# Eval("DUONGDANFILE") %>'
                    Target="_blank"
                    Visible='<%# Eval("DUONGDANFILE") != DBNull.Value %>'>
                    <i class="bi bi-download"></i>
                </asp:HyperLink>
            </ItemTemplate>
        </asp:TemplateField>

        <asp:TemplateField HeaderText="Thao tác" ItemStyle-HorizontalAlign="Center">
            <ItemTemplate>
                <asp:LinkButton runat="server"
                    CssClass="action-icons icon-yellow"
                    CommandName="CmdEdit"
                    CommandArgument='<%# Eval("HOSOCHITIET_ID") %>'
                    CausesValidation="false">
                    <i class="bi bi-pencil"></i>
                </asp:LinkButton>

                <asp:LinkButton runat="server"
                    CssClass="action-icons icon-red"
                    CommandName="CmdDelete"
                    CommandArgument='<%# Eval("HOSOCHITIET_ID") %>'
                    CausesValidation="false"
                    OnClientClick="return confirm('Xóa hồ sơ này?')">
                    <i class="bi bi-trash"></i>
                </asp:LinkButton>
            </ItemTemplate>
        </asp:TemplateField>

    </Columns>
</asp:GridView>

</div>
</div>
</form>
</body>
</html>
