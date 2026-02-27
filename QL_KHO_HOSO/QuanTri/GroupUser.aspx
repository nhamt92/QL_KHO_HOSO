<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="GroupUser.aspx.cs"
    Inherits="QL_KHO_HOSO.QuanTri.GroupUser" %>

<!DOCTYPE html>
<html lang="vi">
<head runat="server">
<meta charset="utf-8" />
<title>User trong Group</title>

<style>
body{
    font-family:"Segoe UI",Arial;
    font-size:14px;
    margin:0;
    background:#f5f7fb;
    padding:20px;
}

h3{
    margin:0 0 12px 0;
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
}

tr:hover{
    background:#f3f6fa;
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

<h3>USER TRONG GROUP</h3>

<div class="group-info">
Group ID: <asp:Literal ID="litGroupId" runat="server" />
</div>

<asp:Repeater ID="rptUser" runat="server">
<HeaderTemplate>
<table>
<tr>
<th style="width:80px">Chọn</th>
<th style="width:200px">User</th>
<th>Họ tên</th>
</tr>
</HeaderTemplate>

<ItemTemplate>
<tr>
<td>
<input type="checkbox"
       class="chkUser"
       value='<%# Eval("USER_ID") %>'
       <%# Convert.ToInt32(Eval("IS_CHECKED")) == 1 ? "checked" : "" %> />
</td>
<td><%# Eval("USERNAME") %></td>
<td><%# Eval("FULLNAME") %></td>
</tr>
</ItemTemplate>

<FooterTemplate>
</table>
</FooterTemplate>
</asp:Repeater>

<button type="button"
        id="btnSaveUser"
        class="btn"
        onclick="saveGroupUser()">
    Lưu
</button>

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>

<script>
    function saveGroupUser() {

        let btn = document.getElementById("btnSaveUser");

        if (!btn) return;

        btn.disabled = true;
        btn.innerText = "Đang lưu...";

        let users = [];

        $('.chkUser:checked').each(function () {
            users.push($(this).val());
        });

        $.post('/QuanTri/GroupUserAction.ashx', {
            groupId: '<%= Request["gid"] %>',
        users: users.join(',')
    })
            .done(function () {

                if (window.parent && typeof window.parent.showToast === "function") {
                    window.parent.showToast('Đã lưu user trong group');
                }

                if (window.parent && typeof window.parent.closeModal === "function") {
                    window.parent.closeModal(true); // ⭐ reload list
                }

            })
            .fail(function () {

                alert("Lỗi khi lưu dữ liệu");
                btn.disabled = false;
                btn.innerText = "Lưu";

            });
    }
</script>

</body>
</html>