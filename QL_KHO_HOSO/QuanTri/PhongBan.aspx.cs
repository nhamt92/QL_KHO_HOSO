using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace QL_KHO_HOSO.QuanTri
{
    public partial class PhongBan : System.Web.UI.Page
    {
        string _cnn = ConfigurationManager
            .ConnectionStrings["DefaultConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadDonVi();
                LoadTree();
                ResetPhongBanCha();
            }
        }

        #region TREE

        void LoadTree()
        {
            tvPhongBan.Nodes.Clear();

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
                        TreeNode dvNode = new TreeNode
                        {
                            Text = "🏢 " + dr["TEN_DONVI"],
                            Value = "DV_" + dr["DONVI_ID"],
                            SelectAction = TreeNodeSelectAction.Select
                        };

                        LoadDonViCon(dvNode, Convert.ToInt32(dr["DONVI_ID"]));
                        LoadPhongBanCap1(dvNode, Convert.ToInt32(dr["DONVI_ID"]));
                        tvPhongBan.Nodes.Add(dvNode);
                    }
                }
            }

            tvPhongBan.ExpandAll();
        }

        void LoadDonViCon(TreeNode parent, int donViChaId)
        {
            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(@"
                SELECT DONVI_ID, TEN_DONVI
                FROM DONVI
                WHERE DONVI_CHA_ID = @CHA AND TRANGTHAI = 1
                ORDER BY 
                    TRY_CAST(
                        RIGHT(TEN_DONVI, LEN(TEN_DONVI) - CHARINDEX(N'số', TEN_DONVI) - 2)
                        AS INT
                    )", cn))
            {
                cmd.Parameters.AddWithValue("@CHA", donViChaId);
                cn.Open();

                using (SqlDataReader dr = cmd.ExecuteReader())
                {
                    while (dr.Read())
                    {
                        TreeNode dvNode = new TreeNode
                        {
                            Text = "🏢 " + dr["TEN_DONVI"],
                            Value = "DV_" + dr["DONVI_ID"],
                            SelectAction = TreeNodeSelectAction.Select
                        };

                        LoadDonViCon(dvNode, Convert.ToInt32(dr["DONVI_ID"]));
                        LoadPhongBanCap1(dvNode, Convert.ToInt32(dr["DONVI_ID"]));
                        parent.ChildNodes.Add(dvNode);
                    }
                }
            }
        }

        void LoadPhongBanCap1(TreeNode parent, int donViId)
        {
            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(@"
                SELECT PHONGBAN_ID, TEN_PHONGBAN
                FROM PHONGBAN
                WHERE DONVI_ID = @DV
                  AND CAP_PHONGBAN = 1
                  AND TRANG_THAI = 1
                ORDER BY TEN_PHONGBAN", cn))
            {
                cmd.Parameters.AddWithValue("@DV", donViId);
                cn.Open();

                using (SqlDataReader dr = cmd.ExecuteReader())
                {
                    while (dr.Read())
                    {
                        TreeNode pbNode = new TreeNode
                        {
                            Text = "📁 " + dr["TEN_PHONGBAN"],
                            Value = dr["PHONGBAN_ID"].ToString(),
                            SelectAction = TreeNodeSelectAction.Select
                        };

                        LoadPhongBanCap2(pbNode);
                        parent.ChildNodes.Add(pbNode);
                    }
                }
            }
        }

        void LoadPhongBanCap2(TreeNode parent)
        {
            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(@"
                SELECT PHONGBAN_ID, TEN_PHONGBAN
                FROM PHONGBAN
                WHERE PHONGBAN_CHA_ID = @CHA
                  AND CAP_PHONGBAN = 2
                  AND TRANG_THAI = 1
                ORDER BY TEN_PHONGBAN", cn))
            {
                cmd.Parameters.AddWithValue("@CHA", parent.Value);
                cn.Open();

                using (SqlDataReader dr = cmd.ExecuteReader())
                {
                    while (dr.Read())
                    {
                        parent.ChildNodes.Add(new TreeNode
                        {
                            Text = "📂 " + dr["TEN_PHONGBAN"],
                            Value = dr["PHONGBAN_ID"].ToString(),
                            SelectAction = TreeNodeSelectAction.Select
                        });
                    }
                }
            }
        }

        protected void TvPhongBan_SelectedNodeChanged(object sender, EventArgs e)
        {
            if (tvPhongBan.SelectedNode == null) return;

            if (tvPhongBan.SelectedValue.StartsWith("DV_"))
            {
                ddlDonVi.SelectedValue = tvPhongBan.SelectedValue.Replace("DV_", "");
                ResetPhongBanCha();
                ClearFormOnly();
                return;
            }

            if (int.TryParse(tvPhongBan.SelectedValue, out int pbId))
                LoadToForm(pbId);
        }

        #endregion

        #region FORM

        void LoadDonVi()
        {
            ddlDonVi.Items.Clear();

            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(
                "SELECT DONVI_ID, TEN_DONVI FROM DONVI WHERE TRANGTHAI=1 ORDER BY TEN_DONVI", cn))
            {
                cn.Open();
                ddlDonVi.DataSource = cmd.ExecuteReader();
                ddlDonVi.DataTextField = "TEN_DONVI";
                ddlDonVi.DataValueField = "DONVI_ID";
                ddlDonVi.DataBind();
            }
        }

        void ResetPhongBanCha()
        {
            ddlPhongBanCha.Items.Clear();
            ddlPhongBanCha.Items.Add(new ListItem("-- Không có --", ""));
            ddlPhongBanCha.Enabled = true;
        }

        void LoadToForm(int id)
        {
            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(
                "SELECT * FROM PHONGBAN WHERE PHONGBAN_ID=@ID", cn))
            {
                cmd.Parameters.AddWithValue("@ID", id);
                cn.Open();

                using (SqlDataReader dr = cmd.ExecuteReader())
                {
                    if (!dr.Read()) return;

                    hfPhongBanId.Value = id.ToString();
                    ddlDonVi.SelectedValue = dr["DONVI_ID"].ToString();
                    ddlDonVi.Enabled = false;

                    txtMaPhongBan.Text = dr["MA_PHONGBAN"].ToString();
                    txtTenPhongBan.Text = dr["TEN_PHONGBAN"].ToString();
                    chkTrangThai.Checked = (bool)dr["TRANG_THAI"];

                    LoadPhongBanChaForEdit(
                        Convert.ToInt32(dr["DONVI_ID"]),
                        dr["PHONGBAN_CHA_ID"] == DBNull.Value ? null : (int?)Convert.ToInt32(dr["PHONGBAN_CHA_ID"])
                    );
                }
            }
        }

        #endregion

        #region ADD

        protected void BtnAddPhongBan_Click(object sender, EventArgs e)
        {
            ClearForm();

            if (tvPhongBan.SelectedNode == null)
            {
                lblMsg.Text = "⚠️ Vui lòng chọn đơn vị hoặc phòng ban trên cây.";
                return;
            }

            if (tvPhongBan.SelectedValue.StartsWith("DV_"))
            {
                ddlDonVi.SelectedValue = tvPhongBan.SelectedValue.Replace("DV_", "");
                ddlDonVi.Enabled = false;
                ResetPhongBanCha();

                txtMaPhongBan.Text =
                    GenerateMaPhongBan(int.Parse(ddlDonVi.SelectedValue), null);
            }
            else
            {
                int chaId = int.Parse(tvPhongBan.SelectedValue);

                using (SqlConnection cn = new SqlConnection(_cnn))
                using (SqlCommand cmd = new SqlCommand(@"
                    SELECT DONVI_ID, CAP_PHONGBAN
                    FROM PHONGBAN WHERE PHONGBAN_ID=@ID", cn))
                {
                    cmd.Parameters.AddWithValue("@ID", chaId);
                    cn.Open();

                    using (SqlDataReader dr = cmd.ExecuteReader())
                    {
                        if (!dr.Read()) return;

                        if (Convert.ToInt32(dr["CAP_PHONGBAN"]) != 1)
                        {
                            lblMsg.Text = "⚠️ Không cho phép tạo cấp con dưới cấp này.";
                            return;
                        }

                        ddlDonVi.SelectedValue = dr["DONVI_ID"].ToString();
                        ddlDonVi.Enabled = false;

                        LoadPhongBanChaForCreate(
                            int.Parse(ddlDonVi.SelectedValue),
                            chaId
                        );

                        txtMaPhongBan.Text =
                            GenerateMaPhongBan(
                                int.Parse(ddlDonVi.SelectedValue),
                                chaId
                            );
                    }
                }
            }

            lblMsg.Text = "➕ Tạo mới phòng ban";
        }

        #endregion

        #region SAVE

        protected void BtnSave_Click(object sender, EventArgs e)
        {
            int donViId = int.Parse(ddlDonVi.SelectedValue);
            int? chaId = string.IsNullOrEmpty(ddlPhongBanCha.SelectedValue)
                ? (int?)null
                : int.Parse(ddlPhongBanCha.SelectedValue);

            int cap = chaId.HasValue ? 2 : 1;
            int newId;

            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand())
            {
                cmd.Connection = cn;

                if (string.IsNullOrEmpty(hfPhongBanId.Value))
                {
                    cmd.CommandText = @"
                INSERT INTO PHONGBAN
                (DONVI_ID, MA_PHONGBAN, TEN_PHONGBAN, PHONGBAN_CHA_ID, CAP_PHONGBAN, TRANG_THAI)
                VALUES (@DV,@MA,@TEN,@CHA,@CAP,@TT);
                SELECT SCOPE_IDENTITY();";
                }
                else
                {
                    cmd.CommandText = @"
                UPDATE PHONGBAN SET
                    TEN_PHONGBAN=@TEN,
                    TRANG_THAI=@TT
                WHERE PHONGBAN_ID=@ID;
                SELECT @ID;";
                    cmd.Parameters.AddWithValue("@ID", hfPhongBanId.Value);
                }

                cmd.Parameters.AddWithValue("@DV", donViId);
                cmd.Parameters.AddWithValue("@MA", txtMaPhongBan.Text.Trim());
                cmd.Parameters.AddWithValue("@TEN", txtTenPhongBan.Text.Trim());
                cmd.Parameters.AddWithValue("@CHA", (object)chaId ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@CAP", cap);
                cmd.Parameters.AddWithValue("@TT", chkTrangThai.Checked);

                cn.Open();
                newId = Convert.ToInt32(cmd.ExecuteScalar());
            }

            // ⚠️ THỨ TỰ PHẢI ĐÚNG
            LoadTree();                     // 1️⃣ bind lại tree
            FocusTreeNode(newId.ToString()); // 2️⃣ focus node mới
            LoadToForm(newId);              // 3️⃣ load lại form đúng node

            lblMsg.Text = "✅ Lưu phòng ban thành công";
        }


        #endregion

        #region PHONGBAN CHA

        void LoadPhongBanChaForCreate(int donViId, int? chaId)
        {
            ResetPhongBanCha();

            if (!chaId.HasValue) return;

            ddlPhongBanCha.Items.Add(
                new ListItem(GetTenPhongBan(chaId.Value), chaId.Value.ToString())
            );

            ddlPhongBanCha.SelectedValue = chaId.Value.ToString();
            ddlPhongBanCha.Enabled = false;
        }

        void LoadPhongBanChaForEdit(int donViId, int? chaId)
        {
            ResetPhongBanCha();

            if (!chaId.HasValue) return;

            ddlPhongBanCha.Items.Add(
                new ListItem(GetTenPhongBan(chaId.Value), chaId.Value.ToString())
            );

            ddlPhongBanCha.SelectedValue = chaId.Value.ToString();
            ddlPhongBanCha.Enabled = false;
        }

        string GetTenPhongBan(int id)
        {
            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand(
                "SELECT TEN_PHONGBAN FROM PHONGBAN WHERE PHONGBAN_ID=@ID", cn))
            {
                cmd.Parameters.AddWithValue("@ID", id);
                cn.Open();
                return cmd.ExecuteScalar()?.ToString();
            }
        }

        #endregion

        #region HELPER

        void FocusTreeNode(string value)
        {
            SelectNode(tvPhongBan.Nodes, value);
        }

        bool SelectNode(TreeNodeCollection nodes, string value)
        {
            foreach (TreeNode n in nodes)
            {
                if (n.Value == value)
                {
                    n.Expand();
                    n.Select();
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

        void ClearFormOnly()
        {
            hfPhongBanId.Value = "";
            txtMaPhongBan.Text = "";
            txtTenPhongBan.Text = "";
            chkTrangThai.Checked = true;
        }

        void ClearForm()
        {
            ClearFormOnly();
            ddlDonVi.Enabled = true;
            ResetPhongBanCha();
            lblMsg.Text = "";
        }

        string GenerateMaPhongBan(int donViId, int? chaId)
        {
            using (SqlConnection cn = new SqlConnection(_cnn))
            using (SqlCommand cmd = new SqlCommand())
            {
                cmd.Connection = cn;

                if (chaId.HasValue)
                {
                    cmd.CommandText = "SELECT MA_PHONGBAN FROM PHONGBAN WHERE PHONGBAN_ID=@ID";
                    cmd.Parameters.AddWithValue("@ID", chaId.Value);
                    cn.Open();
                    string maCha = cmd.ExecuteScalar().ToString();
                    cn.Close();

                    return maCha + "." + DateTime.Now.Ticks.ToString().Substring(14);
                }
                else
                {
                    return "DV" + donViId + "." + DateTime.Now.Ticks.ToString().Substring(14);
                }
            }
        }
        protected void BtnClear_Click(object sender, EventArgs e)
        {
            ClearForm();
        }

        #endregion
    }
}
