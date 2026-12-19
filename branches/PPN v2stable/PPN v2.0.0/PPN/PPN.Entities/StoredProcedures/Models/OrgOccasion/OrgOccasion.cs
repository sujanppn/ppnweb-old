
using CodeFirstStoredProcs;
using System;

namespace PPN.Entities.StoredProcedures.Models.OrgOccasion
{
    public class OrgOccasion_SpInputUpdateModel
    {
        [StoredProcAttributes.Name("OrgOccasionId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrgOccasionId { get; set; }

        [StoredProcAttributes.Name("OccasionName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string OccasionName { get; set; }

        [StoredProcAttributes.Name("StartDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Date)]
        public DateTime StartDate { get; set; }

        [StoredProcAttributes.Name("EndDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Date)]
        public DateTime? EndDate { get; set; }

        [StoredProcAttributes.Name("IsHoliday")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? IsHoliday { get; set; }

        [StoredProcAttributes.Name("Description")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Description { get; set; }

        [StoredProcAttributes.Name("ColorCode")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ColorCode { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }

    public class OrgOccasion_SpCopyInputModel
    {
        [StoredProcAttributes.Name("FromYear")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int FromYear { get; set; }

        [StoredProcAttributes.Name("ToYear")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int ToYear { get; set; }
        
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }
        
        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }

    public class OrgOccasion_SpGetModel
    {
        public int? OrgOccasionId { get; set; }
        public string OccasionName { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public bool? IsHoliday { get; set; }
        public string Description { get; set; }
        public string ColorCode { get; set; }
        public DateTime OccasionDate { get; set; }
    }

    public class OrgOccasion_SpInputGetModel
    {
        public string OccasionName { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public int OrganizationId { get; set; }
        public int RequestingUserId { get; set; }
    }
}
