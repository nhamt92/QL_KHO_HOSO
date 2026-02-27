<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="GroupManager.aspx.cs"
    Inherits="QL_KHO_HOSO.QuanTri.GroupManager" %>

<!DOCTYPE html>
<html lang="vi">
<head runat="server">
<meta charset="utf-8" />
<title>Quản lý nhóm quyền</title>

<style>
body{
    margin:0;
    font-family:"Segoe UI",Arial;
    background:#f4f7fb;
}

.modal-wrapper{
    width:100%;
    margin:0;
    background:#fff;
    border-radius:8px;
    box-shadow:0 5px 20px rgba(0,0,0,0.15);
    overflow:hidden;
}

.modal-header{
    padding:15px 20px;
    background:#0b3f7c;
    color:#fff;
    font-weight:600;
    font-size:16px;
}

.modal-body{
    display:flex;
    height:75vh;
}

/* LEFT PANEL */
.group-left{
    width:320px;
    border-right:1px solid #e6ecf5;
    display:flex;
    flex-direction:column;
}

.group-left-header{
    padding:12px;
    border-bottom:1px solid #e6ecf5;
    background:#f7faff;
}

.group-left-body{
    flex:1;
    overflow:auto;
}

.group-item{
    padding:10px 15px;
    border-bottom:1px solid #f0f2f7;
    cursor:pointer;
}

.group-item:hover{
    background:#eef5ff;
}

.group-item.active{
    background:#0b3f7c;
    color:#fff;
}

/* RIGHT PANEL */
.group-right{
    flex:1;
    display:flex;
    flex-direction:column;
}

.group-detail-header{
    padding:12px 20px;
    border-bottom:1px solid #e6ecf5;
    font-weight:600;
}

.tabs{
    display:flex;
    border-bottom:2px solid #e6ecf5;
}

.tab{
    padding:10px 18px;
    cursor:pointer;
    font-weight:600;
}

.tab.active{
    border-bottom:3px solid #0b3f7c;
    color:#0b3f7c;
}

.tab-content{
    flex:1;
    overflow:auto;
    padding:15px 20px;
    display:none;
}

.tab-content.active{
    display:block;
}

table{
    width:100%;
    border-collapse:collapse;
}

th{
    background:#0b3f7c;
    color:#fff;
    padding:8px;
    text-align:left;
}

td{
    border:1px solid #e6ecf5;
    padding:8px;
}

.actions{
    padding:15px 20px;
    border-top:1px solid #e6ecf5;
    text-align:right;
}

.btn{
    padding:8px 14px;
    border-radius:4px;
    border:1px solid #cfd9e6;
    background:#e9f2ff;
    color:#0b3f7c;
    cursor:pointer;
    font-weight:600;
}

.btn-primary{
    background:#0b3f7c;
    color:#fff;
    border:none;
}

/* MOBILE 9:16 */
@media (max-width:900px){
    .modal-body{
        flex-direction:column;
        height:auto;
    }
    .group-left{
        width:100%;
        height:200px;
    }
}
</style>
</head>

<body>

<form runat="server">

<div class="modal-wrapper">

    <div class="modal-body">

        <!-- LEFT -->
        <div class="group-left">
            <div class="group-left-header">
    <button type="button" class="btn" onclick="addGroup()">+ Thêm nhóm</button>
    <button type="button" class="btn" style="margin-left:8px"
            onclick="deleteGroup()">Xóa nhóm</button>
</div>

            <div class="group-left-body" id="groupList">
                <!-- AJAX load group list -->
            </div>
        </div>

        <!-- RIGHT -->
        <div class="group-right">

            <div class="group-detail-header">
                Thông tin nhóm
            </div>

            <div class="tabs">
                <div class="tab active" onclick="showTab('tabFunc',this)">Chức năng</div>
                <div class="tab" onclick="showTab('tabDonvi',this)">Đơn vị</div>
                <div class="tab" onclick="showTab('tabUser',this)">User</div>
            </div>

            <div id="tabFunc" class="tab-content active"></div>
            <div id="tabDonvi" class="tab-content"></div>
            <div id="tabUser" class="tab-content"></div>

            <div class="actions">
                            <button type="button" 
                    class="btn btn-primary"
                    onclick="saveAll()">Lưu thay đổi</button>
            </div>

        </div>

    </div>

</div>

</form>

<script>

        if (typeof window.currentGroupId === "undefined") {
            window.currentGroupId = 0;
}

        /* =======================================================
           LẤY DONVI TỪ CÂY CHA
        ======================================================= */
        $(function () {

    // currentTreeId phải được set từ trang cha (NguoiDung.aspx)
    if (!window.currentTreeId) {
            alert("Thiếu đơn vị");
        return;
    }

        loadGroups();
});


        function showTab(id, el) {
            $('.tab').removeClass('active');
        $('.tab-content').removeClass('active');
        $(el).addClass('active');
        $('#' + id).addClass('active');
}


        /* =======================================================
           LOAD GROUP THEO DONVI
        ======================================================= */
        function loadGroups() {

            $.get('/QuanTri/GroupManager.ashx', {
                action: 'list',
                donviId: window.currentTreeId
            }, function (data) {

                let html = '';

                data.forEach(g => {
                    html += `
            <div class="group-item"
                 data-id="${g.id}"
                 onclick="selectGroup(${g.id}, this)">
                <b>${g.code}</b><br/>
                <small>${g.name}</small>
            </div>`;
                });

                $('#groupList').html(html);
            });
}


        /* =======================================================
           SELECT GROUP
        ======================================================= */
        function selectGroup(id, el) {

            window.currentGroupId = id;

        $('.group-item').removeClass('active');
        $(el).addClass('active');

        loadPermission(id);
        loadDonVi(id);
        loadUser(id);
}

    function loadPermission(gid) {
        $.get('/QuanTri/GroupManager.ashx',
            { action: 'loadPermission', gid: gid },
            function (data) {

                let html = '';

                data.forEach(p => {
                    html += `
                <label style="display:block;margin-bottom:6px">
                    <input type="checkbox" class="chkPermission"
                        value="${p.id}"
                        ${p.check == 1 ? 'checked' : ''}>
                    ${p.name}
                </label>`;
                });

                $('#tabFunc').html(html);
            });
    }

    function loadDonVi(gid) {

        $.get('/QuanTri/GroupManager.ashx',
            { action: 'loadDonVi', gid: gid },
            function (data) {

                $('#tabDonvi').html('<div id="donviTreeGroup"></div>');

                $('#donviTreeGroup').jstree({
                    core: {
                        data: data
                    },
                    plugins: ["checkbox"],
                    checkbox: {
                        three_state: true,
                        cascade: "up+down"
                    }
                });
            });
    }

    function loadUser(gid) {

        $.get('/QuanTri/GroupManager.ashx', {
            action: 'loadUser',
            gid: gid,
            donviId: currentTreeId
        }, function (data) {

            let html = '';

            data.forEach(u => {
                html += `
            <label style="display:block;margin-bottom:6px">
                <input type="checkbox" class="chkUser"
                    value="${u.id}"
                    ${u.check == 1 ? 'checked' : ''}>
                ${u.user} - ${u.name}
            </label>`;
            });

            $('#tabUser').html(html);
        });
    }

    function saveAll() {

        if (!currentGroupId || currentGroupId === 0) {
            alert("Chưa chọn nhóm");
            return;
        }

        /* ===== PERMISSION ===== */
        let permissions = [];
        $('.chkPermission:checked').each(function () {
            permissions.push($(this).val());
        });

        /* ===== DONVI (TREE) ===== */
        let donvis = [];
        if ($('#donviTreeGroup').length) {
            donvis = $('#donviTreeGroup')
                .jstree(true)
                .get_checked();
        }

        /* ===== USER ===== */
        let users = [];
        $('.chkUser:checked').each(function () {
            users.push($(this).val());
        });

        $.post('/QuanTri/GroupManager.ashx', {
            action: 'save',
            gid: currentGroupId,
            permissions: permissions.join(','),
            donvis: donvis.join(','),
            users: users.join(',')
        }, function (res) {

            if (res === "OK" || (res.success !== undefined && res.success)) {
                alert("Lưu thành công");
            } else {
                alert("Lỗi khi lưu");
            }

        }).fail(function () {
            alert("Lỗi server");
        });
    }
    function addGroup() {

        if (!window.currentTreeId) {
            alert("Chưa chọn đơn vị");
            return;
        }

        let code = prompt("Nhập mã nhóm (GROUP_CODE):");
        if (!code) return;

        let name = prompt("Nhập tên nhóm (GROUP_NAME):");
        if (!name) return;

        $.post('/QuanTri/GroupManager.ashx', {
            action: 'create',
            code: code,
            name: name,
            donviId: window.currentTreeId
        }, function (res) {

            if (res.success) {
                alert("Tạo nhóm thành công");
                loadGroups();
            } else {
                alert("Lỗi khi tạo nhóm");
            }

        }, 'json');
    }
    function deleteGroup() {

        if (!currentGroupId || currentGroupId === 0) {
            alert("Chưa chọn nhóm");
            return;
        }

        if (!confirm("Xác nhận xóa nhóm này?")) return;

        $.post('/QuanTri/GroupManager.ashx', {
            action: 'delete',
            gid: currentGroupId
        }, function (res) {

            if (res.success) {
                alert("Đã xóa nhóm");

                currentGroupId = 0;
                $('#groupList').html('');
                loadGroups();

                $('#tabFunc').html('');
                $('#tabDonvi').html('');
                $('#tabUser').html('');
            } else {
                alert("Không thể xóa nhóm");
            }

        }, 'json');
    }
</script>
</body>
</html>