using System;

namespace QL_KHO_HOSO
{
    public partial class AccessDenied : BasePage
    {
        // Không yêu cầu quyền riêng
        protected override string RequiredPermission => null;

        protected void Page_Load(object sender, EventArgs e)
        {
        }
    }
}
