<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="AccessDenied.aspx.cs"
    Inherits="QL_KHO_HOSO.AccessDenied"
    MasterPageFile="~/Site.Master" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div style="text-align:center; padding:60px 20px;">

        <i class="fa-solid fa-shield-halved"
           style="font-size:60px;color:#c0392b;"></i>

        <h2 style="margin-top:20px;color:#c0392b;">
            Bạn không có quyền truy cập chức năng này
        </h2>

        <p style="margin-top:10px;color:#555;">
            Vui lòng liên hệ quản trị hệ thống nếu cần được cấp quyền.
        </p>

        <div style="margin-top:25px;">
            <a href="javascript:history.back();"
               class="btn btn-secondary">
               Quay lại
            </a>
        </div>

    </div>

</asp:Content>
