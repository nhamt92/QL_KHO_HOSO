<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="PopupRoleGroup.aspx.cs"
    Inherits="QL_KHO_HOSO.QuanTri.PopupRoleGroup" %>

<!DOCTYPE html>
<html lang="vi">
<head runat="server">
<meta charset="utf-8" />
<title>Group</title>

<style>
body{
    font-family:"Segoe UI",Arial;
    font-size:14px;
    margin:0;
    background:#f9fbff;
    padding:20px;
}

.form-box{ max-width:450px; }
.form-group{ margin-bottom:15px; }

label{
    display:block;
    margin-bottom:5px;
    font-weight:600;
}

input{
    width:100%;
    padding:8px 10px;
    border:1px solid #cfd9e6;
    border-radius:4px;
    box-sizing:border-box;
}

.btn-save{
    width:100%;
    padding:10px;
    border-radius:4px;
    border:1px solid #cfd9e6;
    background:#e9f2ff;
    color:#0b3f7c;
    cursor:pointer;
    font-weight:600;
}
</style>
</head>

<body>

<form id="form1" runat="server">

<div class="form-box">

<h3>
<asp:Literal ID="litTitle" runat="server"></asp:Literal>
</h3>

<div class="form-group">
<label>Mã group</label>
<asp:TextBox ID="txtCode" runat="server" />
</div>

<div class="form-group">
<label>Tên group</label>
<asp:TextBox ID="txtName" runat="server" />
</div>

<asp:HiddenField ID="hfId" runat="server" />

<button type="button" class="btn-save" onclick="saveGroup()">Lưu</button>

</div>

</form>

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>

<script>

    function saveGroup() {

        let id = $("#<%= hfId.ClientID %>").val();
    let code = $("#<%= txtCode.ClientID %>").val().trim();
    let name = $("#<%= txtName.ClientID %>").val().trim();

        if (!code || !name) {
            alert("Nhập đầy đủ thông tin");
            return;
        }

        $.ajax({
            url: '/QuanTri/RoleGroupSave.ashx',
            type: 'POST',
            data: { id: id, code: code, name: name },

            success: function () {

                // Toast ở modal cha
                if (window.parent.showToast)
                    window.parent.showToast("Lưu group thành công");

                if (window.parent.closeModal)
                    window.parent.closeModal(true);
                }

                // Đóng modal trên cùng
                if (window.parent) {

                    const modals = window.parent.document.querySelectorAll('.modal-overlay');

                    if (modals.length > 0) {
                        modals[modals.length - 1].remove();
                    }

                    // reload danh sách group
                    window.parent.location.reload();
                }
            },

            error: function (xhr) {
                alert("Server lỗi: " + xhr.status);
            }
        });
    }

</script>

</body>
</html>
