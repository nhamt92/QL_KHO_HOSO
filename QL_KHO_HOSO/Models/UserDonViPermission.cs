namespace QL_KHO_HOSO.Models
{
    public class UserDonViPermission
    {
        public int DonViId { get; set; }
        public int? DonViChaId { get; set; }
        public string TenDonVi { get; set; }

        public int Level { get; set; }          // cấp cây
        public int IndentPx { get; set; }       // <-- THÊM DÒNG NÀY

        public bool CanView { get; set; }
        public bool CanExport { get; set; }
        public bool CanStatistic { get; set; }
        public bool IsDefault { get; set; }
    }

}
