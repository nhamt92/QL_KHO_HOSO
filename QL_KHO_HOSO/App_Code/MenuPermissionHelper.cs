using System.Collections.Generic;
using System.Web;

namespace QL_KHO_HOSO
{
    public static class MenuPermissionHelper
    {
        public static bool HasPermission(string permissionCode)
        {
            if (HttpContext.Current.Session["USER_ID"] == null)
                return false;

            // ADMIN FULL
            if (HttpContext.Current.Session["USERNAME"]?.ToString().ToLower() == "admin")
                return true;

            var permissions =
                HttpContext.Current.Session["USER_PERMISSION"] as List<UserPermission>;

            if (permissions == null) return false;

            int currentKhoId = 0;
            if (HttpContext.Current.Session["CURRENT_KHO_ID"] != null)
                currentKhoId = (int)HttpContext.Current.Session["CURRENT_KHO_ID"];

            return permissions.Exists(p =>
                p.KhoId == currentKhoId &&
                p.PermissionCode == permissionCode);
        }
    }
}
