<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="GroupQuyen.aspx.cs"
    Inherits="QL_KHO_HOSO.QuanTri.GroupQuyen"
    MasterPageFile="~/Site.Master" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

<h2 class="page-header">QUẢN LÝ NHÓM QUYỀN</h2>

<div style="display:flex; gap:16px">

    <!-- LEFT: DANH SÁCH GROUP -->
    <div class="box" style="width:300px">
        <div class="box-header">
            Nhóm quyền
            <asp:Button ID="btnNew" runat="server"
                Text="➕"
                CssClass="btn btn-sm"
                Style="float:right"
                OnClick="btnNew_Click" />
        </div>
        <div class="box-body" style="max-height:420px;overflow:auto">
            <asp:GridView ID="gvGroup" runat="server"
                AutoGenerateColumns="false"
                CssClass="grid"
                DataKeyNames="GROUP_ID"
                OnSelectedIndexChanged="gvGroup_SelectedIndexChanged">
                <Columns>
                    <asp:BoundField DataField="GROUP_NAME" HeaderText="Tên nhóm" />
                    <asp:CommandField ShowSelectButton="true" SelectText="▶" />
                </Columns>
            </asp:GridView>
        </div>
    </div>

    <!-- RIGHT: CHI TIẾT GROUP -->
    <div class="box" style="flex:1">
        <div class="box-header">Chi tiết nhóm</div>
        <div class="box-body">

            <asp:HiddenField ID="hfGroupId" runat="server" />

            <div class="form-group">
                <label>Tên nhóm</label>
                <asp:TextBox ID="txtGroupName" runat="server" CssClass="form-control" />
            </div>

            <div class="form-group">
                <label>Mô tả</label>
                <asp:TextBox ID="txtDesc" runat="server" CssClass="form-control" />
            </div>

            <hr />

            <label><strong>Danh sách quyền</strong></label>

            <asp:Repeater ID="rptRole" runat="server">
                <ItemTemplate>
                    <div style="margin-bottom:6px">
                        <label>
                            <input type="checkbox"
                                   name="role"
                                   value="<%# Eval("ROLE_CODE") %>"
                                   <%# Convert.ToInt32(Eval("CHECKED")) == 1 ? "checked" : "" %>
                                   class="chkRole" />
                            <strong><%# Eval("ROLE_CODE") %></strong>
                            – <%# Eval("ROLE_NAME") %>
                        </label>
                    </div>
                </ItemTemplate>
            </asp:Repeater>

            <hr />

            <div style="text-align:right">
                <asp:Button ID="btnSave" runat="server"
                    CssClass="btn btn-primary"
                    Text="💾 Lưu"
                    OnClick="btnSave_Click" />

                <asp:Button ID="btnDelete" runat="server"
                    CssClass="btn btn-danger"
                    Text="🗑 Xóa"
                    OnClick="btnDelete_Click"
                    OnClientClick="return confirm('Xóa nhóm quyền này?');" />
            </div>

        </div>
    </div>

</div>

<script>
    // ===== RULE UI =====
    document.addEventListener('change', function (e) {
        if (!e.target.classList.contains('chkRole')) return;

        const roles = document.querySelectorAll('.chkRole');
        const admin = [...roles].find(r => r.value === 'ADMIN');

        // ADMIN → khóa các quyền khác
        if (admin && admin.checked) {
            roles.forEach(r => {
                if (r !== admin) {
                    r.checked = true;
                    r.disabled = true;
                }
            });
        } else {
            roles.forEach(r => r.disabled = false);
        }

        // Không cho bỏ hết quyền
        const anyChecked = [...roles].some(r => r.checked);
        if (!anyChecked) {
            e.target.checked = true;
            alert('Phải có ít nhất 1 quyền');
        }
    });
</script>

</asp:Content>
