using System;
using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.License
{
    public class PlayerLicenseTobeRenewedModel
    {
        public int PlayerLicenseId { get; set; }
        public string ForPurpose { get; set; }
    }

    public class PlayerLicenseRenewBillSaveOutputModel
    {
        public int? InvoiceId { get; set; }
        public string UserEmail { get; set; }
        public string FullName { get; set; }
        public string BillPurpose { get; set; }
        public string PlayerLicenseName { get; set; }
        public decimal? TotalAmount { get; set; }
        public DateTime? EffectiveFrom { get; set; }
        public DateTime? EffectiveTo { get; set; }
        public int? TotalMonth { get; set; }

    }
    public class PlayerLicenseForOrgInputModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("PlayerLicenseForOrgId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PlayerLicenseForOrgId { get; set; }

        [StoredProcAttributes.Name("PlayerLicenseId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PlayerLicenseId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("EffectiveFromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EffectiveFromDate { get; set; }
        
        [StoredProcAttributes.Name("EffectiveToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EffectiveToDate { get; set; }
        
        [StoredProcAttributes.Name("Remarks")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Remarks { get; set; }
        
        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(256)]
        public string MsgText { get; set; }
    }
    public class PlayerLicenseBillInputModel :RequestingUserPaginigInputModel
    {
        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("DueBillOnly")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? DueBillOnly { get; set; }
    }
    public class PlayerLicenseBillModel
    {
        public int PlayerLicenseId { get; set; }
        public int PlayerLicenseBillId { get; set; }
        public DateTime? EffectiveFromDate { get; set; }
        public DateTime? EffectiveToDate { get; set; }
        public int TotalMonths { get; set; }
        public decimal? TotalLicensePrice { get; set; }
        public string Remarks { get; set; }
        public string BillState { get; set; }

    }
    public class PlayerLicenseBillPaginationModel : PaginationModel
    {
        public List<PlayerLicenseBillModel> PlayerLicenseBill { get; set; }
    }
}
