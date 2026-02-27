using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;

public static class KhoHelper
{
    static string cnn =
        ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

    // lấy tất cả kho con (recursive)
    public static List<int> GetAllChildKho(int khoId)
    {
        var list = new List<int>();
        GetChild(khoId, list);
        return list;
    }

    private static void GetChild(int parentId, List<int> list)
    {
        using (SqlConnection cn = new SqlConnection(cnn))
        using (SqlCommand cmd = new SqlCommand(
            "SELECT KHO_ID FROM DM_KHO WHERE PARENT_KHO_ID=@p", cn))
        {
            cmd.Parameters.AddWithValue("@p", parentId);
            cn.Open();

            using (var rd = cmd.ExecuteReader())
            {
                while (rd.Read())
                {
                    int id = (int)rd["KHO_ID"];
                    list.Add(id);

                    // recursive
                    GetChild(id, list);
                }
            }
        }
    }
}
