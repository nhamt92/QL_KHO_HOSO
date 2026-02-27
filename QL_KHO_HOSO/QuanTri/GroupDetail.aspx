<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="GroupDetail.aspx.cs"
    Inherits="QL_KHO_HOSO.QuanTri.GroupDetail" %>

<!DOCTYPE html>
<html lang="vi">
<head runat="server">
<meta charset="utf-8" />
<title>Chi tiết Group</title>

<style>
body{
    font-family:"Segoe UI",Arial;
    font-size:14px;
    margin:0;
    padding:20px;
    background:#f4f7fb;
}
h3{margin:0 0 15px 0;color:#0b3f7c;}
.tabs{display:flex;border-bottom:2px solid #dbe4f1;margin-bottom:15px;}
.tab{padding:10px 18px;cursor:pointer;background:#e9f2ff;margin-right:5px;border-radius:6px 6px 0 0;font-weight:600;}
.tab.active{background:#0b3f7c;color:#fff;}
.tab-content{display:none;}
.tab-content.active{display:block;}
table{width:100%;border-collapse:collapse;background:#fff;}
th{background:#0b3f7c;color:#fff;padding:8px;text-align:left;}
td{border:1px solid #e1e6ef;padding:8px;}
.btn{padding:8px 14px;border-radius:4px;border:1px solid #cfd9e6;background:#e9f2ff;color:#0b3f7c;cursor:pointer;font-weight:600;}
.btn-primary{background:#0b3f7c;color:#fff;border:none;}
.actions{margin-top:15px;text-align:right;}
</style>
</head>

<body>
<form id="form1" runat="server">

<h3>CHI TIẾT GROUP</h3>
<b>Group ID:</b> <asp:Literal ID="litGroupId" runat="server" />

<div class="tabs">
    <div class="tab active" onclick="showTab('tabFunc',this)">Phân quyền chức năng</div>
    <div class="tab" onclick="showTab('tabDonVi',this)">Phân quyền đơn vị</div>
    <div class="tab" onclick="showTab('tabUser',this)">User trong group</div>
</div>

<!-- TAB CHỨC NĂNG -->
<div id="tabFunc" class="tab-content active">
    <asp:Repeater ID="rptPermission" runat="server">
        <HeaderTemplate>
            <table>
                <tr>
                    <th style="width:60px">Chọn</th>
                    <th>Tên quyền</th>
                </tr>
        </HeaderTemplate>
        <ItemTemplate>
            <tr>
                <td>
                    <input type="checkbox"
                        class="chkFunc"
                        value='<%# Eval("PERMISSION_ID") %>'
                        <%# Convert.ToInt32(Eval("IS_CHECKED"))==1 ? "checked" : "" %> />
                </td>
                <td><%# Eval("PERMISSION_NAME") %></td>
            </tr>
        </ItemTemplate>
        <FooterTemplate></table></FooterTemplate>
    </asp:Repeater>
</div>

<!-- TAB ĐƠN VỊ -->
<div id="tabDonVi" class="tab-content">
    <asp:Repeater ID="rptDonVi" runat="server">
        <HeaderTemplate>
            <table>
                <tr>
                    <th style="width:60px">Chọn</th>
                    <th>Tên đơn vị</th>
                </tr>
        </HeaderTemplate>
        <ItemTemplate>
            <tr>
                <td>
                    <input type="checkbox"
                        class="chkDonVi"
                        value='<%# Eval("DONVI_ID") %>'
                        <%# Convert.ToInt32(Eval("IS_CHECKED"))==1 ? "checked" : "" %> />
                </td>
                <td><%# Eval("TEN_DONVI") %></td>
            </tr>
        </ItemTemplate>
        <FooterTemplate></table></FooterTemplate>
    </asp:Repeater>
</div>

<!-- TAB USER -->
<div id="tabUser" class="tab-content">
    <asp:Repeater ID="rptUser" runat="server">
        <HeaderTemplate>
            <table>
                <tr>
                    <th style="width:60px">Chọn</th>
                    <th>User</th>
                    <th>Họ tên</th>
                </tr>
        </HeaderTemplate>
        <ItemTemplate>
            <tr>
                <td>
                    <input type="checkbox"
                        class="chkUser"
                        value='<%# Eval("USER_ID") %>'
                        <%# Convert.ToInt32(Eval("IS_CHECKED"))==1 ? "checked" : "" %> />
                </td>
                <td><%# Eval("USERNAME") %></td>
                <td><%# Eval("FULLNAME") %></td>
            </tr>
        </ItemTemplate>
        <FooterTemplate></table></FooterTemplate>
    </asp:Repeater>
</div>

<div class="actions">
    <button type="button" class="btn btn-primary" onclick="saveAll()">Lưu</button>
    <button type="button" class="btn" onclick="closeSelf();">Đóng</button>
</div>

</form>

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
function showTab(id, el){
    $('.tab').removeClass('active');
    $('.tab-content').removeClass('active');
    $(el).addClass('active');
    $('#'+id).addClass('active');
}

function saveAll(){

    let funcs=[],donvis=[],users=[];

    $('.chkFunc:checked').each(function(){funcs.push($(this).val());});
    $('.chkDonVi:checked').each(function(){donvis.push($(this).val());});
    $('.chkUser:checked').each(function(){users.push($(this).val());});

    $.post('/QuanTri/GroupDetailSave.ashx',{
        groupId:'<%= Request["gid"] %>',
        permissions: funcs.join(','),
        donvis: donvis.join(','),
        users: users.join(',')
    }, function () {
        if (parent?.showToast) parent.showToast("Đã lưu thành công");
        if (parent?.closeModal) parent.closeModal();
    }).fail(function () {
        alert("Lỗi khi lưu dữ liệu");
    });
    }

    function closeSelf() {
        if (window.parent && window.parent.$) {
            window.parent.$('.modal-overlay').remove();
        }
    }
</script>

</body>
</html>