<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="PopupPhanQuyenGroup.aspx.cs"
    Inherits="QL_KHO_HOSO.PopupPhanQuyenGroup" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Phân quyền Group</title>
    <link href="~/Content/Site.css" rel="stylesheet" runat="server" />
    <style>
        .permission-box {
            padding: 20px;
        }

        .permission-table {
            width: 100%;
            border-collapse: collapse;
        }

        .permission-table th {
            background: #1f4e8c;
            color: white;
            padding: 8px;
            text-align: left;
        }

        .permission-table td {
            border: 1px solid #ddd;
            padding: 6px;
        }

        .permission-row {
            background: #f9f9f9;
        }

        .btn-save {
            margin-top: 15px;
            padding: 8px 20px;
            background: #1f4e8c;
            color: white;
            border: none;
            cursor: pointer;
        }

        .btn-save:hover {
            background: #163b6a;
        }

        .checkbox-group label {
            margin-right: 15px;
            font-weight: normal;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="permission-box">

            <h2 style="color:#1f4e8c;">PHÂN QUYỀN GROUP</h2>

            <asp:Repeater ID="rptKho" runat="server"
                OnItemDataBound="rptKho_ItemDataBound">

                <HeaderTemplate>
                    <table class="permission-table">
                        <tr>
                            <th style="width:80px">Kho ID</th>
                            <th style="width:200px">Tên kho</th>
                            <th>Quyền</th>
                        </tr>
                </HeaderTemplate>

                <ItemTemplate>
                    <tr class="permission-row">
                        <td>
                            <%# Eval("KHO_ID") %>
                            <asp:HiddenField ID="hfKhoId" runat="server"
                                Value='<%# Eval("KHO_ID") %>' />
                        </td>

                        <td>
                            <%# Eval("TEN_KHO") %>
                        </td>

                        <td class="checkbox-group">

                            <asp:CheckBox ID="chkTRACUU" runat="server" Text="Tra cứu" />
                            <asp:CheckBox ID="chkTHEMHOSO" runat="server" Text="Nhập hồ sơ" />
                            <asp:CheckBox ID="chkQUANLY" runat="server" Text="Quản lý kho" />
                            <asp:CheckBox ID="chkBAOCAO" runat="server" Text="Báo cáo" />
                            <asp:CheckBox ID="chkQUANTRI" runat="server" Text="Toàn quyền hệ thống" />

                        </td>
                    </tr>
                </ItemTemplate>

                <FooterTemplate>
                    </table>
                </FooterTemplate>

            </asp:Repeater>

            <asp:Button ID="BtnSave"
                runat="server"
                CssClass="btn-save"
                Text="Lưu phân quyền"
                OnClick="BtnSave_Click" />

        </div>
    </form>
</body>
</html>
