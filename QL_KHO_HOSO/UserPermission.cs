using System;

namespace QL_KHO_HOSO
{
    public class UserPermission
    {
        // NULL = full hệ thống
        public int? KhoId { get; set; }

        public string PermissionCode { get; set; }
    }
}