<%@ WebHandler Language="C#" Class="GroupDonViPermissionSave" %>

using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web;
using System.Collections.Generic;

public class GroupDonViPermissionSave : IHttpHandler
{
    public void ProcessRequest(HttpContext context)
    {
        context.Response.ContentType = "application/json";

        string cnnStr = ConfigurationManager
            .ConnectionStrings["DefaultConnection"]
            .ConnectionString;

        if (!int.TryParse(context.Request["groupId"], out int groupId))
        {
            context.Response.Write("{\"success\":false}");
            return;
        }

        string[] donviIds = context.Request["donviIds"]?
            .Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries);

        using (SqlConnection cnn = new SqlConnection(cnnStr))
        {
            cnn.Open();
            SqlTransaction tran = cnn.BeginTransaction();

            try
            {
                // 1. XÓA TOÀN BỘ QUYỀN CŨ
                using (SqlCommand cmdDel = new SqlCommand(
                    "DELETE FROM GROUP_DONVI_PERMISSION WHERE GROUP_ID = @GID",
                    cnn, tran))
                {
                    cmdDel.Parameters.AddWithValue("@GID", groupId);
                    cmdDel.ExecuteNonQuery();
                }

                // 2. INSERT QUYỀN MỚI
                if (donviIds != null)
                {
                    foreach (string id in donviIds)
                    {
                        using (SqlCommand cmdIns = new SqlCommand(
                            @"INSERT INTO GROUP_DONVI_PERMISSION
                              (GROUP_ID, DONVI_ID)
                              VALUES (@GID, @DID)",
                            cnn, tran))
                        {
                            cmdIns.Parameters.AddWithValue("@GID", groupId);
                            cmdIns.Parameters.AddWithValue("@DID", id);
                            cmdIns.ExecuteNonQuery();
                        }
                    }
                }

                tran.Commit();
                context.Response.Write("{\"success\":true}");
            }
            catch
            {
                tran.Rollback();
                context.Response.Write("{\"success\":false}");
            }
        }
    }

    public bool IsReusable => false;
}