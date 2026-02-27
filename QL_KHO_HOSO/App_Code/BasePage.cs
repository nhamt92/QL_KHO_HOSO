using System;
using System.Web.UI;

namespace QL_KHO_HOSO
{
    public class BasePage : Page
    {
        protected virtual string RequiredPermission
        {
            get { return null; }
        }

        protected override void OnLoad(EventArgs e)
        {
            base.OnLoad(e);

            // ===== CHECK LOGIN =====
            if (Session["USER_ID"] == null)
            {
                Response.Redirect("~/Login.aspx", true);
                return;
            }

            // ===== KHÔNG YÊU CẦU QUYỀN =====
            if (string.IsNullOrEmpty(RequiredPermission))
                return;

            // ===== CHECK PERMISSION =====
            if (!PermissionService.Has(RequiredPermission))
            {
                Response.Redirect("~/AccessDenied.aspx", true);
            }
        }
    }
}