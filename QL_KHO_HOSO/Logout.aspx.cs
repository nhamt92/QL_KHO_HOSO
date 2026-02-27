using System;
using System.Web;

namespace QL_KHO_HOSO
{
    public partial class Logout : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // ===== CLEAR SESSION =====
            Session.Clear();
            Session.Abandon();

            // ===== CLEAR AUTH COOKIE (nếu có FormsAuth sau này) =====
            if (Request.Cookies["ASP.NET_SessionId"] != null)
            {
                var cookie = new HttpCookie("ASP.NET_SessionId", "")
                {
                    Expires = DateTime.Now.AddDays(-1)
                };
                Response.Cookies.Add(cookie);
            }

            // ===== CHỐNG BACK =====
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetNoStore();
            Response.Cache.SetExpires(DateTime.UtcNow.AddSeconds(-1));

            // ===== VỀ LOGIN =====
            LogHelper.Write("LOGOUT", "Người dùng đăng xuất");
            Response.Redirect("~/Login.aspx", true);
        }
    }
}
