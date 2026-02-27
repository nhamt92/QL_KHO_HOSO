using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace QL_KHO_HOSO.QuanTri
{
    public partial class GroupQuyen : System.Web.UI.Page
    {
        private readonly string _cnn =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadGroup();
                LoadRoles(0);
            }
        }

        private void LoadGroup()
        {
            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(
                "SELECT GROUP_ID, GROUP_NAME FROM ROLE_GROUP ORDER BY GROUP_NAME", cn))
            {
                cn.Open();
                gvGroup.DataSource = cmd.ExecuteReader();
                gvGroup.DataBind();
            }
        }

        private void LoadRoles(int groupId)
        {
            DataTable dt = new DataTable();

            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(@"
SELECT r.ROLE_CODE, r.ROLE_NAME,
       CASE WHEN gr.GROUP_ID IS NULL THEN 0 ELSE 1 END AS CHECKED
FROM ROLE r
LEFT JOIN ROLE_GROUP_ROLE gr
    ON r.ROLE_CODE = gr.ROLE_CODE
   AND gr.GROUP_ID = @G
ORDER BY r.ROLE_CODE", cn))
            {
                cmd.Parameters.AddWithValue("@G", groupId);
                cn.Open();
                new SqlDataAdapter(cmd).Fill(dt);
            }

            rptRole.DataSource = dt;
            rptRole.DataBind();
        }

        protected void gvGroup_SelectedIndexChanged(object sender, EventArgs e)
        {
            int id = Convert.ToInt32(gvGroup.SelectedDataKey.Value);
            hfGroupId.Value = id.ToString();

            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(
                "SELECT * FROM ROLE_GROUP WHERE GROUP_ID=@G", cn))
            {
                cmd.Parameters.AddWithValue("@G", id);
                cn.Open();
                using (var r = cmd.ExecuteReader())
                {
                    if (r.Read())
                    {
                        txtGroupName.Text = r["GROUP_NAME"].ToString();
                        txtDesc.Text = r["DESCRIPTION"].ToString();
                    }
                }
            }

            LoadRoles(id);
        }

        protected void btnNew_Click(object sender, EventArgs e)
        {
            hfGroupId.Value = "";
            txtGroupName.Text = "";
            txtDesc.Text = "";
            LoadRoles(0);
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            using (SqlConnection cn = new SqlConnection(_cnn))
            {
                cn.Open();
                using (SqlTransaction tran = cn.BeginTransaction())
                {
                    int groupId;

                    if (string.IsNullOrEmpty(hfGroupId.Value))
                    {
                        // INSERT
                        SqlCommand ins = new SqlCommand(@"
INSERT INTO ROLE_GROUP(GROUP_NAME, DESCRIPTION)
OUTPUT INSERTED.GROUP_ID
VALUES(@N,@D)", cn, tran);

                        ins.Parameters.AddWithValue("@N", txtGroupName.Text);
                        ins.Parameters.AddWithValue("@D", txtDesc.Text);
                        groupId = (int)ins.ExecuteScalar();
                    }
                    else
                    {
                        // UPDATE
                        groupId = Convert.ToInt32(hfGroupId.Value);
                        new SqlCommand(@"
UPDATE ROLE_GROUP
SET GROUP_NAME=@N, DESCRIPTION=@D
WHERE GROUP_ID=@G", cn, tran)
                        {
                            Parameters =
                            {
                                new SqlParameter("@N", txtGroupName.Text),
                                new SqlParameter("@D", txtDesc.Text),
                                new SqlParameter("@G", groupId)
                            }
                        }.ExecuteNonQuery();

                        new SqlCommand(
                            "DELETE FROM ROLE_GROUP_ROLE WHERE GROUP_ID=@G",
                            cn, tran)
                        {
                            Parameters = { new SqlParameter("@G", groupId) }
                        }.ExecuteNonQuery();
                    }

                    // INSERT ROLE
                    foreach (string role in Request.Form.GetValues("role") ?? Array.Empty<string>())
                    {
                        new SqlCommand(@"
INSERT INTO ROLE_GROUP_ROLE(GROUP_ID, ROLE_CODE)
VALUES(@G,@R)", cn, tran)
                        {
                            Parameters =
                            {
                                new SqlParameter("@G", groupId),
                                new SqlParameter("@R", role)
                            }
                        }.ExecuteNonQuery();
                    }

                    tran.Commit();
                }
            }

            LoadGroup();
        }

        protected void btnDelete_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrEmpty(hfGroupId.Value)) return;

            using (SqlConnection cn = new SqlConnection(_cnn))
            {
                cn.Open();
                using (SqlTransaction tran = cn.BeginTransaction())
                {
                    new SqlCommand(
                        "DELETE FROM ROLE_GROUP_ROLE WHERE GROUP_ID=@G",
                        cn, tran)
                    {
                        Parameters = { new SqlParameter("@G", hfGroupId.Value) }
                    }.ExecuteNonQuery();

                    new SqlCommand(
                        "DELETE FROM ROLE_GROUP WHERE GROUP_ID=@G",
                        cn, tran)
                    {
                        Parameters = { new SqlParameter("@G", hfGroupId.Value) }
                    }.ExecuteNonQuery();

                    tran.Commit();
                }
            }

            btnNew_Click(null, null);
            LoadGroup();
        }
    }
}
