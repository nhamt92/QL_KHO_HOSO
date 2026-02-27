<%@ WebHandler Language="C#" Class="NguoiDungTree" %>

using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Web;
using System.Web.Script.Serialization;

public class NguoiDungTree : IHttpHandler
{
    public void ProcessRequest(HttpContext context)
    {
        context.Response.ContentType = "application/json";
        var list = new List<object>();

        string cnn = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        using (SqlConnection cn = new SqlConnection(cnn))
        {
            cn.Open();

            // ĐƠN VỊ GỐC
            using (SqlCommand cmd = new SqlCommand(@"
                SELECT DONVI_ID, TEN_DONVI
                FROM DONVI
                WHERE DONVI_CHA_ID IS NULL AND TRANGTHAI=1", cn))
            using (SqlDataReader dr = cmd.ExecuteReader())
            {
                while (dr.Read())
                {
                    list.Add(new
                    {
                        id = "DV_" + dr["DONVI_ID"],
                        parent = "#",
                        text = "🏢 " + dr["TEN_DONVI"]
                    });
                }
            }

            // ĐƠN VỊ CON + PHÒNG BAN
            using (SqlCommand cmd = new SqlCommand(@"
                SELECT DONVI_ID, TEN_DONVI, DONVI_CHA_ID
                FROM DONVI WHERE TRANGTHAI=1", cn))
            using (SqlDataReader dr = cmd.ExecuteReader())
            {
                while (dr.Read())
                {
                    if (dr["DONVI_CHA_ID"] != DBNull.Value)
                    {
                        list.Add(new
                        {
                            id = "DV_" + dr["DONVI_ID"],
                            parent = "DV_" + dr["DONVI_CHA_ID"],
                            text = "🏢 " + dr["TEN_DONVI"]
                        });
                    }
                }
            }

            using (SqlCommand cmd = new SqlCommand(@"
                SELECT PHONGBAN_ID, TEN_PHONGBAN, DONVI_ID
                FROM PHONGBAN WHERE TRANG_THAI=1", cn))
            using (SqlDataReader dr = cmd.ExecuteReader())
            {
                while (dr.Read())
                {
                    list.Add(new
                    {
                        id = "PB_" + dr["PHONGBAN_ID"],
                        parent = "DV_" + dr["DONVI_ID"],
                        text = "👥 " + dr["TEN_PHONGBAN"]
                    });
                }
            }
        }

        var json = new JavaScriptSerializer().Serialize(list);
        context.Response.Write(json);
    }

    public bool IsReusable => false;
}
