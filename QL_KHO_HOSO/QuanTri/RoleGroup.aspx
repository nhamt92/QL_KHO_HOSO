<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="RoleGroup.aspx.cs"
    Inherits="QL_KHO_HOSO.QuanTri.RoleGroup" %>

<!DOCTYPE html>
<html lang="vi">
<head runat="server">
<meta charset="utf-8" />
<title>Quản lý nhóm quyền</title>

<style>
body{
    font-family:"Segoe UI",Arial;
    font-size:14px;
    background:#f3f6fa;
    margin:0;
    padding:20px;
}

h3{
    color:#0b3f7c;
    margin:0 0 16px 0;
    font-weight:700;
}

.btn{
    padding:6px 12px;
    border-radius:4px;
    border:1px solid #cfd9e6;
    background:#e9f2ff;
    color:#0b3f7c;
    cursor:pointer;
    font-size:13px;
}
.btn:hover{
    background:#dbe9ff;
}

table{
    width:100%;
    border-collapse:collapse;
    margin-top:10px;
    background:#fff;
}

table th{
    background:#0b3f7c;
    color:#fff;
    padding:8px;
    font-size:13px;
    text-align:left;
}

table td{
    border:1px solid #e1e6ef;
    padding:8px;
    font-size:13px;
}

table tr:nth-child(even){
    background:#f7f9fc;
}

.badge-admin{
    background:#c62828;
    color:#fff;
    padding:3px 8px;
    border-radius:12px;
    font-size:11px;
    font-weight:600;
}

.badge-normal{
    background:#e9f2ff;
    color:#0b3f7c;
    padding:3px 8px;
    border-radius:12px;
    font-size:11px;
    font-weight:600;
}

a{
    color:#0b3f7c;
    text-decoration:none;
    font-weight:500;
    cursor:pointer;
}

a:hover{
    text-decoration:underline;
}

.box{
    background:#fff;
    padding:18px;
    border-radius:6px;
    box-shadow:0 2px 10px rgba(0,0,0,.08);
}

/* ===== MODAL CHA ===== */

.modal-overlay{
    position:fixed;
    inset:0;
    background:rgba(0,0,0,.35);
    display:none;
    align-items:center;
    justify-content:center;
    z-index:9999;
}

.modal-box{
    background:#fff;
    width:1100px;
    max-height:85vh;
    overflow:auto;
    border-radius:6px;
    box-shadow:0 4px 20px rgba(0,0,0,.2);
}

.modal-header{
    padding:12px 16px;
    font-weight:600;
    border-bottom:1px solid #eee;
    display:flex;
    justify-content:space-between;
    align-items:center;
}

.modal-header span{
    cursor:pointer;
    font-size:18px;
}

.modal-body{
    padding:16px;
}
.btn-add-group{
    padding:6px 14px;
    background:#2f80ed;
    color:#fff;
    border:none;
    border-radius:4px;
    cursor:pointer;
    font-weight:600;
}
</style>
</head>

<body>
<form id="form1" runat="server">

<div class="box">

<h3>QUẢN LÝ NHÓM QUYỀN</h3>

<button class="btn-add-group" onclick="createGroup()">+ Thêm</button>

<asp:Repeater ID="rptGroup" runat="server">
    <HeaderTemplate>
        <table>
            <tr>
                <th style="width:15%">Mã Group</th>
                <th style="width:30%">Tên Group</th>
                <th style="width:20%">Loại</th>
                <th style="width:35%">Thao tác</th>
            </tr>
    </HeaderTemplate>

    <ItemTemplate>
        <tr>
            <td><%# Eval("GROUP_CODE") %></td>
            <td><%# Eval("GROUP_NAME") %></td>

            <td>
                <%# Convert.ToBoolean(Eval("IS_ADMIN")) 
                    ? "<span class='badge-admin'>Quản trị toàn hệ thống</span>"
                    : "<span class='badge-normal'>Phân quyền theo kho</span>" %>
            </td>

            <td>
                <a onclick="openGroupDetail(<%# Eval("GROUP_ID") %>)">
                    Quản lý
                </a>

                <%# !Convert.ToBoolean(Eval("IS_ADMIN")) 
                    ? " | <a onclick=\"deleteGroup(" + Eval("GROUP_ID") + ")\">Xóa</a>"
                    : "" %>
            </td>
        </tr>
    </ItemTemplate>

    <FooterTemplate>
        </table>
    </FooterTemplate>
</asp:Repeater>

</div>

<!-- ===== MODAL CHA DUY NHẤT ===== -->

<div id="groupModal" class="modal-overlay">
    <div class="modal-box">
        <div class="modal-header">
            <div id="modalTitle">Chi tiết Group</div>
            <span onclick="closeModal()">✖</span>
        </div>
        <div class="modal-body" id="modalContent">
        </div>
    </div>
</div>

</form>

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>

<script>

    function openGroupDetail(id) {

        $("#modalTitle").text("Chi tiết Group");

        $("#modalContent").html("Đang tải...");

        $("#groupModal").css("display", "flex");

        $("#modalContent").load("/QuanTri/GroupDetail.aspx?gid=" + id);
    }

    function closeModal() {
        $("#groupModal").hide();
        $("#modalContent").html("");
    }
    function createGroup() {
        APP_MODE = "EDIT";
        CURRENT_GROUP_ID = 0;

        renderGroupForm();   // form nhập mã + tên
    }
    function deleteGroup(id) {
        if (!confirm("Xóa group này?")) return;

        $.post('/QuanTri/RoleGroupAction.ashx',
            { action: 'delete', id: id },
            function () {
                location.reload();
            });
    }

</script>

</body>
</html>