<%@ Page Language="C#" AutoEventWireup="true"
CodeBehind="RoleGroupPermission.aspx.cs"
Inherits="QL_KHO_HOSO.QuanTri.RoleGroupPermission" %>

<!DOCTYPE html>
<html>
<head runat="server">
<title>Phân quyền Group</title>

<style>
body{
    font-family:Segoe UI;
    font-size:14px;
    margin:0;
    padding:20px;
    background:#f5f7fb;
}

h3{
    margin:0 0 15px 0;
    color:#0b3f7c;
    font-weight:600;
}

.group-info{
    margin-bottom:15px;
    font-weight:500;
}

table{
    width:100%;
    border-collapse:collapse;
    background:#fff;
    box-shadow:0 4px 15px rgba(0,0,0,.08);
}

th{
    background:#0b3f7c;
    color:#fff;
    padding:10px;
    text-align:left;
    font-size:13px;
}

td{
    padding:10px;
    border-bottom:1px solid #eee;
    vertical-align:top;
}

tr:hover{
    background:#f3f6fa;
}

.chk-permission label{
    margin-right:12px;
    font-size:13px;
}

.btn-save{
    margin-top:15px;
    padding:8px 18px;
    background:#0b3f7c;
    color:#fff;
    border:none;
    border-radius:4px;
    cursor:pointer;
}

.btn-save:hover{
    background:#082f5c;
}
</style>
</head>

<body>
<form id="form1" runat="server">

<h3>PHÂN QUYỀN GROUP</h3>

<div class="group-info">
Group ID: <asp:Label ID="lblGroupId" runat="server" />
</div>

<asp:GridView
    ID="gvKho"
    runat="server"
    AutoGenerateColumns="false"
    DataKeyNames="KHO_ID"
    OnRowDataBound="gvKho_RowDataBound">

<Columns>

<asp:BoundField DataField="KHO_ID" HeaderText="Kho ID" />

<asp:BoundField DataField="TEN_KHO" HeaderText="Tên kho" />

<asp:TemplateField HeaderText="Quyền">
<ItemTemplate>
<div class="chk-permission">
<asp:CheckBoxList
ID="chkPermission"
runat="server"
RepeatDirection="Horizontal" />
</div>
</ItemTemplate>
</asp:TemplateField>

</Columns>
</asp:GridView>

<asp:Button ID="btnSave"
runat="server"
CssClass="btn-save"
Text="Lưu phân quyền"
OnClick="btnSave_Click" />

</form>

<script>
    document.addEventListener("change", function (e) {

        if (!e.target.matches("input[type=checkbox]")) return;

        if (e.target.dataset.admin === "1") {

            let container = e.target.closest("td");
            let checkboxes = container.querySelectorAll("input[type=checkbox]");

            checkboxes.forEach(cb => {
                cb.checked = e.target.checked;
            });
        }
    });
</script>

</body>
</html>