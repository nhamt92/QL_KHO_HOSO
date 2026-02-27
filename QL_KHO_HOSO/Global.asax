<%@ Application Language="C#" %>

<script runat="server">
    void Application_AcquireRequestState(object sender, EventArgs e)
    {
        string path = HttpContext.Current.Request.AppRelativeCurrentExecutionFilePath;

        if (!path.Contains("Login.aspx") &&
            HttpContext.Current.Session != null &&
            HttpContext.Current.Session["USER_ID"] == null)
        {
            HttpContext.Current.Response.Redirect("~/Login.aspx");
        }
    }
</script>
