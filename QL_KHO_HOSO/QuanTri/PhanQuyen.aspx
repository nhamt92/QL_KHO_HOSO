<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="PhanQuyen.aspx.cs"
    Inherits="QL_KHO_HOSO.QuanTri.PhanQuyen" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Phân quyền người dùng</title>
    <style>
        body {
            font-family: Segoe UI, Arial;
            font-size: 14px;
            margin: 16px;
        }
        .role-item {
            margin-bottom: 8px;
        }
        .footer {
            margin-top: 16px;
            text-align: right;
        }
    </style>
</head>
<body>

<form id="form1" runat="server">

    <h3>PHÂN QUYỀN NGƯỜI DÙNG</h3>

    <asp:HiddenField ID="hfUserId" runat="server" />

    <asp:Repeater ID="rptRole" runat="server">
        <ItemTemplate>
            <div class="role-item">
                <asp:CheckBox
                    ID="chkRole"
                    runat="server"
                    CssClass="role-check"
                    Checked='<%# Convert.ToInt32(Eval("CHECKED")) == 1 %>'
                    />
                <asp:HiddenField
                    ID="hfRoleCode"
                    runat="server"
                    Value='<%# Eval("ROLE_CODE") %>' />
                <strong><%# Eval("ROLE_CODE") %></strong>
                – <%# Eval("ROLE_NAME") %>
            </div>
        </ItemTemplate>
    </asp:Repeater>

    <div class="footer">
        <asp:Button ID="btnSave"
            runat="server"
            Text="💾 Lưu"
            OnClick="btnSave_Click" />
        <button type="button" onclick="parent.closePermModal()">Đóng</button>
    </div>

</form>

</body>
</html>
