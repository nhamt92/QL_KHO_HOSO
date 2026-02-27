<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="InMucLucHoSo.aspx.cs"
    Inherits="QL_KHO_HOSO.InMucLucHoSo" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>In mục lục hồ sơ</title>

    <style>
        body {
            font-family: "Times New Roman";
            font-size: 13px;
        }

        .no-print {
            margin-bottom: 10px;
        }

        @media print {
            .no-print {
                display: none !important;
            }

            thead {
                display: table-header-group;
            }
        }

        h2 {
            text-align: center;
            margin: 20px 0;
            font-weight: bold;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        th, td {
            border: 1px solid #000;
            padding: 4px;
            vertical-align: top;
        }

        th {
            background: #f0f0f0;
            text-align: center;
        }

        .center {
            text-align: center;
        }

@media print {

    @page {
        size: A4 landscape;
        margin-top: 2cm;
        margin-bottom: 2cm;
        margin-left: 3cm;
        margin-right: 2cm;
    }

    body {
        margin: 0;
    }

    table {
        width: 100%;
        border-collapse: collapse;
        font-size: 11pt;
    }

    thead {
        display: table-header-group; /* LẶP HEADER */
        background: #f2f2f2;          /* MÀU NHẸ */
    }

    tfoot {
        display: table-footer-group;
    }

    th {
        font-weight: bold;
        text-align: center;
        vertical-align: middle;
        background: #f2f2f2;
    }

    th, td {
        border: 1px solid #000;
        padding: 4px;
    }

    .no-print {
        display: none !important; /* Ẩn nút In / Xuất PDF */
    }
}

/* ====== IN ====== */
@media print {

    thead {
        display: table-header-group;
    }

    th {
        background: #eef2f6 !important;
        -webkit-print-color-adjust: exact;
        print-color-adjust: exact;
        font-weight: 600;
        text-align: center;
    }

    table {
        border-collapse: collapse;
        width: 100%;
    }

    th, td {
        border: 1px solid #000;
        padding: 4px;
        font-size: 12px;
    }
}
.print-toolbar {
    display: flex;
    gap: 8px;
    margin-bottom: 12px;
}

.btn-tool {
    padding: 6px 12px;
    font-size: 13px;
    border: 1px solid #bfc7d1;
    background: #f5f7fa;
    border-radius: 4px;
    cursor: pointer;
}

.btn-tool:hover {
    background: #e9eef6;
}

.btn-back {
    background: #eef4ff;
    border-color: #9bbcff;
}

/* Ẩn toàn bộ toolbar khi in */
@media print {
    .no-print {
        display: none !important;
    }
}

    </style>
</head>

<body>
<form id="form1" runat="server">

<div class="no-print print-toolbar">
    <asp:Button ID="btnPrint" runat="server"
        Text="🖨 In"
        CssClass="btn-tool"
        OnClientClick="window.print();return false;" />

    <asp:Button ID="btnExportPdf" runat="server"
        Text="⤓ Xuất PDF"
        CssClass="btn-tool"
        OnClick="BtnExportPdf_Click" />

    <button type="button"
        class="btn-tool btn-back"
        onclick="goBackInMucLuc()">
        ⬅ Quay lại
    </button>
</div>



<h2>MỤC LỤC VĂN BẢN, TÀI LIỆU</h2>

<asp:GridView ID="gvPrint" runat="server"
    AutoGenerateColumns="false"
    ShowHeader="true">
    <Columns>
        <asp:BoundField DataField="STT" HeaderText="STT" ItemStyle-CssClass="center" />
        <asp:BoundField DataField="HOPSO" HeaderText="Hộp số" ItemStyle-CssClass="center" />
        <asp:BoundField DataField="SOHOSO" HeaderText="Số hồ sơ" ItemStyle-CssClass="center" />
        <asp:BoundField DataField="SOKYHIEUVB" HeaderText="Số, ký hiệu văn bản" />
        <asp:BoundField DataField="NGAYTHANG" HeaderText="Ngày tháng năm văn bản" DataFormatString="{0:dd/MM/yyyy}" ItemStyle-CssClass="center" />
        <asp:BoundField DataField="TACGIAVB" HeaderText="Tác giả văn bản" />
        <asp:BoundField DataField="TRICHYEUND" HeaderText="Tên loại và Trích yếu nội dung văn bản" />
        <asp:BoundField DataField="TOSO" HeaderText="Tờ số" ItemStyle-CssClass="center" />
        <asp:BoundField DataField="GHICHU" HeaderText="Ghi chú" ItemStyle-CssClass="center" />
    </Columns>
</asp:GridView>

</form>
<script>
    function goBackInMucLuc() {
        // Có lịch sử → quay lại đúng trang trước
        if (window.history.length > 1) {
            window.history.back();
        }
        // Popup mở từ window.opener → đóng popup
        else if (window.opener && !window.opener.closed) {
            window.close();
        }
        // Fallback an toàn
        else {
            window.location.href = 'InMucLucHoSo.aspx';
        }
    }
</script>


</body>
</html>
