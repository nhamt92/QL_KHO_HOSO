<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="NguoiDung.aspx.cs"
    Inherits="QL_KHO_HOSO.QuanTri.NguoiDung"
    MasterPageFile="~/Site.Master" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>

<link href="https://cdnjs.cloudflare.com/ajax/libs/jstree/3.3.12/themes/default/style.min.css" rel="stylesheet" />
<script src="https://cdnjs.cloudflare.com/ajax/libs/jstree/3.3.12/jstree.min.js"></script>

<link href="https://cdnjs.cloudflare.com/ajax/libs/jquery-contextmenu/2.9.2/jquery.contextMenu.min.css" rel="stylesheet" />
<script src="https://cdnjs.cloudflare.com/ajax/libs/jquery-contextmenu/2.9.2/jquery.contextMenu.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/jquery-contextmenu/2.9.2/jquery.ui.position.min.js"></script>

<style>

.user-layout{
    display:flex;
    height:calc(100vh - 140px);   /* trừ header + footer */
    gap:16px;
}

.user-left{
    flex:0 0 34%;   /* 34% cố định */
    min-width:320px;
    max-width:420px;
}

.user-right{
    flex:1;         /* phần còn lại */
}

.box{
    border:1px solid #d6e2f3;
    background:#ffffff;
    height:100%;
    display:flex;
    flex-direction:column;
    border-radius:6px;
    overflow:hidden;
}
.box-header { padding:10px; background:#f3f6fb; font-weight:600; }
.tree-box { flex:1; overflow:auto; }

.app-modal {
    position: fixed;
    top:0; left:0;
    width:100vw; height:100vh;
    background:rgba(0,0,0,.45);
    display:none;
    justify-content:center;
    align-items:center;
    z-index:999999;
}

.app-modal-box {
    width:1200px;
    max-height:92vh;
    background:#fff;
    border-radius:10px;
    overflow:hidden;
    display:flex;
    flex-direction:column;
    box-shadow:0 15px 40px rgba(0,0,0,.25);
}

.app-modal-header {
    padding:12px 16px;
    background:#f3f6fb;
    font-weight:600;
    display:flex;
    justify-content:space-between;
    align-items:center;
}

.app-modal-body {
    padding:16px;
    overflow:auto;
}

body.modal-open { overflow:hidden; }
/* ===== GOV BLUE THEME 2026 ===== */

.app-modal-box{
    border-radius:6px;
    border:1px solid #cfdcf0;
    box-shadow:0 8px 25px rgba(31,102,193,.12);
}

/* Header xanh giống ảnh */
.app-modal-header{
    background:linear-gradient(90deg,#2f7dd3,#1f66c1);
    color:#fff;
    font-size:15px;
    font-weight:600;
    border-bottom:1px solid #1a57a8;
}

/* Body nền sáng */
.app-modal-body{
    background:#f2f6fb;
}

/* Label */
.form-group label{
    color:#1f66c1;
    font-weight:600;
    font-size:13px;
}

/* Input */
.form-group input{
    border:1px solid #cfdcf0;
    border-radius:4px;
    padding:8px 10px;
    font-size:13px;
    background:#fff;
    transition:border .15s;
}

.form-group input:focus{
    outline:none;
    border-color:#2f7dd3;
}

/* Button chính */
.btn-save{
    background:linear-gradient(90deg,#2f7dd3,#1f66c1);
    color:#fff;
    border:none;
    padding:8px 18px;
    border-radius:6px;
    font-weight:600;
    font-size:13px;
}

.btn-save:hover{
    background:linear-gradient(90deg,#1f66c1,#1a57a8);
}

/* Button phụ */
.btn-cancel{
    background:#e9f1fb;
    border:1px solid #cfdcf0;
    color:#1f66c1;
    padding:8px 18px;
    border-radius:6px;
    font-size:13px;
}
.box-header{
    background:linear-gradient(90deg,#2f7dd3,#1f66c1);
    color:#fff;
    font-weight:600;
}
.badge-active{
    background:#e6f2ff;
    color:#1f66c1;
}
.btn-accent-group {
    background: #5a67d8;    /* indigo gov */
    color: #fff;
    border: 1px solid #4c51bf;
    padding: 6px 14px;
    font-size: 13px;
    font-weight: 600;
    border-radius: 4px;
    transition: all 0.15s ease;
}

.btn-accent-group:hover {
    background: #4c51bf;
}
/* ===== FIX TREE FULL TEXT ===== */

.tree-box {
    overflow:auto;
    padding:6px 8px;
}

/* bỏ ellipsis */
#donviTree .jstree-anchor {
    white-space: normal !important;   /* cho xuống dòng */
    height: auto !important;
    line-height: 18px;
    padding: 3px 4px;
}

/* node spacing */
#donviTree .jstree-node {
    margin-bottom: 2px;
}

/* hover nhẹ gov */
#donviTree .jstree-anchor:hover {
    background: #eaf2fb;
    border-radius: 4px;
}
#donviTree .jstree-wholerow-clicked {
    background: #dce9f9 !important;
}

#donviTree .jstree-clicked {
    color: #1f66c1 !important;
    font-weight: 600;
}
.tree-box{
    flex:1;
    overflow:auto;
    padding:10px 8px;
}
.user-layout{
    display:flex;
    gap:16px;
}

/* Cột trái */
.user-left{
    flex:0 0 360px;
}

/* Cột phải */
.user-right{
    flex:1;
}

/* Box */
.box{
    border:1px solid #d6e2f3;
    background:#fff;
    border-radius:6px;
    display:flex;
    flex-direction:column;
    height:auto;           /* QUAN TRỌNG */
}

/* Tree */
.tree-box{
    max-height:calc(100vh - 220px);  /* chỉ giới hạn tối đa */
    overflow:auto;
    padding:10px 8px;
}
</style>

<div class="user-layout">

    <div class="user-left">
        <div class="box">
            <div class="box-header">Cây đơn vị / phòng ban</div>
            <div class="tree-box">
                <div id="donviTree"></div>
            </div>
        </div>
    </div>

    <div class="user-right">
        <div class="box">
            <div class="box-header">Danh sách tài khoản</div>

            <div style="padding:8px;display:flex;gap:6px;align-items:center;">

                <input type="text" id="txtSearch" placeholder="Nhập tên tài khoản..." />

                <button type="button" onclick="loadGridBySearch()">🔍</button>

                <button type="button"
                        class="btn-primary-gov"
                        onclick="createUser()">
                    + Thêm user
                </button>

                <button type="button"
                        class="btn-accent-group"
                        onclick="openGroupManager()">
                    👥 Quản lý group
                 </button>

            </div>

            <div id="gridContainer" style="flex:1;overflow:auto;"></div>
        </div>
    </div>

</div>

<div id="appModal" class="app-modal">
    <div class="app-modal-box">
        <div class="app-modal-header">
            <span id="modalTitle"></span>
            <span onclick="closeAppModal()">✖</span>
        </div>
        <div class="app-modal-body" id="modalBody"></div>
    </div>
</div>

<script>

    var currentTreeType = null;
    var currentTreeId = null;
    var USER_ID = '<%= Session["USER_ID"] != null ? Session["USER_ID"].ToString() : "" %>';

    $(document).ready(function () {

        $('#donviTree').jstree({
            core: {
                data: { url: '/NguoiDungTree.ashx', dataType: 'json' },
                multiple: false
            },
            plugins: ['wholerow']
        });

        /* ===== RESTORE NODE SAU F5 ===== */
        $('#donviTree').on('ready.jstree', function () {

            let savedNode = localStorage.getItem("CURRENT_DONVI_NODE");

            if (savedNode) {
                $('#donviTree').jstree(true).select_node(savedNode);
            }
        });

        $('#donviTree').on('select_node.jstree', function (e, data) {

            let id = data.node.id;
            localStorage.setItem("CURRENT_DONVI_NODE", id);

            if (id.startsWith('DV_')) {
                currentTreeType = 'donvi';
                currentTreeId = id.replace('DV_', '');
            }
            else if (id.startsWith('PB_')) {
                currentTreeType = 'phongban';
                currentTreeId = id.replace('PB_', '');
            }

            loadGrid(currentTreeType, currentTreeId);
        });

    });

    function loadGrid(type, id) {

        if (!type || !id) return;

        $('#gridContainer').html("Đang tải...");

        $.get('/NguoiDungGrid.ashx', { type: type, id: id }, function (html) {
            $('#gridContainer').html(html);
            bindUserContextMenu();
        });
    }

    function loadGridBySearch() {
        let kw = $('#txtSearch').val();
        $('#gridContainer').load('/NguoiDungGrid.ashx?search=' + encodeURIComponent(kw), function () {
            bindUserContextMenu();
        });
    }

    /* ===== MODAL ===== */

    function openAppModal(url, title) {

        $("#modalTitle").text(title);
        $("#modalBody").html("Đang tải...");
        $("#appModal").css("display", "flex");
        $("body").addClass("modal-open");

        $.get(url, function (html) {
            $("#modalBody").html(html);
        });
    }

    function closeAppModal() {
        $("#appModal").hide();
        $("#modalBody").html("");
        $("body").removeClass("modal-open");
    }

    /* ===== GROUP MANAGER ===== */

    function openGroupManager() {

        if (!currentTreeId) {
            alert("Chưa chọn đơn vị");
            return;
        }

        openAppModal(
            '/QuanTri/GroupManager.aspx?donviId=' + currentTreeId,
            'Quản lý nhóm quyền'
        );
    }

    /* ===== USER ===== */

    function createUser() {

        if (!currentTreeId) {
            alert("Chưa chọn đơn vị");
            return;
        }

        openAppModal(
            '/QuanTri/UserForm.ashx?mode=create&donviId=' + currentTreeId,
            'Thêm người dùng'
        );
    }

    function openEditUser(id) {

        openAppModal(
            '/QuanTri/UserForm.ashx?mode=edit&id=' + id,
            'Chỉnh sửa người dùng'
        );
    }

    /* ===== CONTEXT MENU ===== */

    function bindUserContextMenu() {

        // 🔥 tránh bind trùng khi reload grid
        $.contextMenu('destroy');

        $.contextMenu({
            selector: '.user-row',

            build: function ($trigger) {

                // ✅ LẤY ĐÚNG DATA ATTRIBUTE
                let userId = $trigger.data('userid');
                let isActive = parseInt($trigger.data('active')) || 0;
                let isLocked = parseInt($trigger.data('locked')) || 0;

                let items = {
                    edit: { name: "✏️ Sửa user" },
                    reset: { name: "🔑 Reset mật khẩu" },
                    sep1: "---------"
                };

                // ===== LOCK / UNLOCK =====
                if (isLocked === 1)
                    items.unlock = { name: "🔓 Mở khóa" };
                else
                    items.lock = { name: "🔒 Khóa tài khoản" };

                items.sep2 = "---------";

                // ===== ACTIVE / DEACTIVATE =====
                if (isActive === 1)
                    items.deactivate = { name: "⛔ Ngưng hoạt động" };
                else
                    items.activate = { name: "🟢 Kích hoạt lại" };

                items.sep3 = "---------";

                items.delete = { name: "🗑 Xóa user" };

                return {

                    callback: function (key) {

                        // ===== EDIT =====
                        if (key === "edit") {
                            openEditUser(userId);
                            return;
                        }

                        // ===== RESET PASSWORD (MỞ MODAL) =====
                        if (key === "reset") {
                            openResetPassword(userId);
                            return;
                        }

                        // ===== CÁC ACTION KHÁC =====
                        if (!confirm("Xác nhận thao tác?")) return;

                        $.post('/QuanTri/UserAction.ashx', {
                            action: key,
                            id: userId
                        }, function (res) {

                            if (res.success) {
                                loadGrid(currentTreeType, currentTreeId);
                            } else {
                                alert(res.message);
                            }

                        }, 'json');
                    },

                    items: items
                };
            }
        });
    }

    function userAction(action, id) {

        if (!confirm("Xác nhận thao tác?")) return;

        $.post('/QuanTri/UserAction.ashx',
            { action: action, id: id },
            function () {
                loadGrid(currentTreeType, currentTreeId);
            });
    }

    function resetPassword(id) {

        let html = `
        <div style="max-width:400px">

            <div style="margin-bottom:12px">
                <label>Mật khẩu mới</label>
                <input type="password" id="newPass"
                       style="width:100%;padding:6px;border:1px solid #ccc;border-radius:4px"/>
            </div>

            <div style="margin-bottom:12px">
                <label>Xác nhận mật khẩu</label>
                <input type="password" id="confirmPass"
                       style="width:100%;padding:6px;border:1px solid #ccc;border-radius:4px"/>
            </div>

            <div style="text-align:right">
                <button onclick="closeAppModal()">Hủy</button>
                <button id="btnSubmitReset"
                        style="background:#0b3f7c;color:#fff;border:none;padding:6px 12px;border-radius:4px">
                    Xác nhận
                </button>
            </div>

        </div>
    `;

        $("#modalTitle").text("Reset mật khẩu");
        $("#modalBody").html(html);
        $("#appModal").css("display", "flex");
        $("body").addClass("modal-open");

        // Click
        $("#btnSubmitReset").click(function () {
            submitReset(id);
        });

        // Enter = submit
        $("#newPass,#confirmPass").keydown(function (e) {
            if (e.key === "Enter") {
                e.preventDefault();
                submitReset(id);
            }
        });
    }
    function submitReset(userId) {

        let p1 = $("#newPass").val();
        let p2 = $("#confirmPass").val();

        if (!p1 || !p2) {
            alert("Chưa nhập mật khẩu mới");
            return;
        }

        if (p1 !== p2) {
            alert("Mật khẩu xác nhận không khớp");
            return;
        }

        $.post('/QuanTri/UserAction.ashx', {
            action: 'reset',
            id: userId,
            password: p1
        }, function (res) {

            if (res.success) {
                closeAppModal();
                alert("Reset mật khẩu thành công");
                loadGrid(currentTreeType, currentTreeId);
            } else {
                alert(res.message);
            }

        }, 'json');
    }
    function openResetPassword(userId) {

        let html = `
        <div style="max-width:400px">
            <div style="margin-bottom:10px">
                <label>Mật khẩu mới</label>
                <input type="password" id="newPass"
                       style="width:100%;padding:6px;border:1px solid #ccc;border-radius:4px"
                       autocomplete="new-password"/>
            </div>

            <div style="margin-bottom:10px">
                <label>Xác nhận mật khẩu</label>
                <input type="password" id="confirmPass"
                       style="width:100%;padding:6px;border:1px solid #ccc;border-radius:4px"
                       autocomplete="new-password"/>
            </div>

            <div style="text-align:right">
                <button onclick="closeAppModal()">Hủy</button>
                <button onclick="submitReset(${userId})"
                        style="background:#2168c3;color:#fff;border:none;padding:6px 12px;border-radius:4px">
                    Xác nhận
                </button>
            </div>
        </div>
    `;

        $("#modalTitle").text("Reset mật khẩu");
        $("#modalBody").html(html);
        $("#appModal").css("display", "flex");
        $("body").addClass("modal-open");
    }
</script>

</asp:Content>