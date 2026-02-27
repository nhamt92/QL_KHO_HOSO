using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace QL_KHO_HOSO.QuanTri
{
    public partial class DonVi : System.Web.UI.Page
    {
        string _cnn = ConfigurationManager
            .ConnectionStrings["DefaultConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadTree();
                ClearForm();
            }
        }

        #region TREE

        void LoadTree()
        {
            tvDonVi.Nodes.Clear();

            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(@"
                SELECT DONVI_ID, TEN_DONVI
                FROM DONVI
                WHERE TRANGTHAI = 1 AND DONVI_CHA_ID IS NULL
                ORDER BY TEN_DONVI", cn))
            {
                cn.Open();
                using (SqlDataReader dr = cmd.ExecuteReader())
                {
                    while (dr.Read())
                    {
                        TreeNode root = new TreeNode
                        {
                            Text = "🏢 " + dr["TEN_DONVI"],
                            Value = dr["DONVI_ID"].ToString(),
                            SelectAction = TreeNodeSelectAction.Select
                        };

                        LoadDonViCon(root, Convert.ToInt32(dr["DONVI_ID"]));
                        tvDonVi.Nodes.Add(root);
                    }
                }
            }

            tvDonVi.ExpandAll();
        }

        void LoadDonViCon(TreeNode parent, int chaId)
        {
            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(@"
                SELECT DONVI_ID, TEN_DONVI
                FROM DONVI
                WHERE DONVI_CHA_ID=@CHA AND TRANGTHAI=1
                ORDER BY TEN_DONVI", cn))
            {
                cmd.Parameters.AddWithValue("@CHA", chaId);
                cn.Open();

                using (SqlDataReader dr = cmd.ExecuteReader())
                {
                    while (dr.Read())
                    {
                        TreeNode node = new TreeNode
                        {
                            Text = "🏢 " + dr["TEN_DONVI"],
                            Value = dr["DONVI_ID"].ToString(),
                            SelectAction = TreeNodeSelectAction.Select
                        };

                        LoadDonViCon(node, Convert.ToInt32(dr["DONVI_ID"]));
                        parent.ChildNodes.Add(node);
                    }
                }
            }
        }

        protected void TvDonVi_SelectedNodeChanged(object sender, EventArgs e)
        {
            if (tvDonVi.SelectedNode == null) return;
            LoadToForm(int.Parse(tvDonVi.SelectedValue));
        }

        #endregion

        #region FORM

        void LoadToForm(int id)
        {
            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(
                "SELECT * FROM DONVI WHERE DONVI_ID=@ID", cn))
            {
                cmd.Parameters.AddWithValue("@ID", id);
                cn.Open();

                using (SqlDataReader dr = cmd.ExecuteReader())
                {
                    if (!dr.Read()) return;

                    hfDonViId.Value = id.ToString();
                    txtMaDonVi.Text = dr["MA_DONVI"].ToString();
                    txtTenDonVi.Text = dr["TEN_DONVI"].ToString();
                    txtCapDonVi.Text = dr["CAP_DONVI"].ToString();
                    chkTrangThai.Checked = (bool)dr["TRANGTHAI"];

                    if (dr["DONVI_CHA_ID"] != DBNull.Value)
                        txtDonViCha.Text = GetTenDonVi(
                            Convert.ToInt32(dr["DONVI_CHA_ID"])
                        );
                    else
                        txtDonViCha.Text = "";
                }
            }
        }

        #endregion

        #region ACTIONS

        protected void BtnAdd_Click(object sender, EventArgs e)
        {
            if (tvDonVi.SelectedNode == null)
            {
                lblMsg.Text = "⚠️ Vui lòng chọn đơn vị cha trên cây.";
                return;
            }

            int chaId = int.Parse(tvDonVi.SelectedValue);

            int capCha = GetCapDonVi(chaId);
            if (capCha >= 3)
            {
                lblMsg.Text = "⚠️ Không cho phép tạo quá cấp 3.";
                return;
            }

            ClearForm();

            txtDonViCha.Text = GetTenDonVi(chaId);
            txtCapDonVi.Text = (capCha + 1).ToString();

            ViewState["CHA_ID"] = chaId;
            lblMsg.Text = "➕ Tạo mới đơn vị";
        }

        protected void BtnSave_Click(object sender, EventArgs e)
        {
            int? chaId = ViewState["CHA_ID"] == null
                ? (int?)null
                : (int)ViewState["CHA_ID"];

            int cap = chaId.HasValue
                ? GetCapDonVi(chaId.Value) + 1
                : 1;

            int newId;

            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand())
            {
                cmd.Connection = cn;

                if (string.IsNullOrEmpty(hfDonViId.Value))
                {
                    cmd.CommandText = @"
                        INSERT INTO DONVI
                        (MA_DONVI, TEN_DONVI, DONVI_CHA_ID, CAP_DONVI, TRANGTHAI, NGAYTAO)
                        VALUES (@MA,@TEN,@CHA,@CAP,@TT,GETDATE());
                        SELECT SCOPE_IDENTITY();";
                }
                else
                {
                    cmd.CommandText = @"
                        UPDATE DONVI SET
                            TEN_DONVI=@TEN,
                            TRANGTHAI=@TT
                        WHERE DONVI_ID=@ID;
                        SELECT @ID;";
                    cmd.Parameters.AddWithValue("@ID", hfDonViId.Value);
                }

                cmd.Parameters.AddWithValue("@MA", txtMaDonVi.Text.Trim());
                cmd.Parameters.AddWithValue("@TEN", txtTenDonVi.Text.Trim());
                cmd.Parameters.AddWithValue("@CHA", (object)chaId ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@CAP", cap);
                cmd.Parameters.AddWithValue("@TT", chkTrangThai.Checked);

                cn.Open();
                newId = Convert.ToInt32(cmd.ExecuteScalar());
            }

            LoadTree();
            FocusNode(newId.ToString());
            ClearForm();

            lblMsg.Text = "✅ Lưu đơn vị thành công";
        }

        protected void BtnClear_Click(object sender, EventArgs e)
        {
            ClearForm();
        }

        #endregion

        #region HELPER

        void ClearForm()
        {
            hfDonViId.Value = "";
            txtMaDonVi.Text = "";
            txtTenDonVi.Text = "";
            txtDonViCha.Text = "";
            txtCapDonVi.Text = "";
            chkTrangThai.Checked = true;
            ViewState["CHA_ID"] = null;
            lblMsg.Text = "";
        }

        int GetCapDonVi(int id)
        {
            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(
                "SELECT CAP_DONVI FROM DONVI WHERE DONVI_ID=@ID", cn))
            {
                cmd.Parameters.AddWithValue("@ID", id);
                cn.Open();
                return Convert.ToInt32(cmd.ExecuteScalar());
            }
        }

        string GetTenDonVi(int id)
        {
            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(
                "SELECT TEN_DONVI FROM DONVI WHERE DONVI_ID=@ID", cn))
            {
                cmd.Parameters.AddWithValue("@ID", id);
                cn.Open();
                return cmd.ExecuteScalar()?.ToString();
            }
        }

        void FocusNode(string value)
        {
            SelectNode(tvDonVi.Nodes, value);
        }

        bool SelectNode(TreeNodeCollection nodes, string value)
        {
            foreach (TreeNode n in nodes)
            {
                if (n.Value == value)
                {
                    n.Select();
                    n.Expand();
                    return true;
                }
                if (SelectNode(n.ChildNodes, value))
                {
                    n.Expand();
                    return true;
                }
            }
            return false;
        }

        #endregion
    }
}
