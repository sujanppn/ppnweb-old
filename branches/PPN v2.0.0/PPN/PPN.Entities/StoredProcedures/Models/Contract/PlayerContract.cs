using System;
using System.Collections.Generic;
using System.Data;
using CodeFirstStoredProcs;

namespace PPN.Entities.StoredProcedures.Models.Contract
{
    public class OrgPlayerContractStatus_UpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("OrgPlayerContractStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgPlayerContractStatusId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UserId { get; set; }

        [StoredProcAttributes.Name("ContractStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? ContractStatusId { get; set; }

        [StoredProcAttributes.Name("EffectiveDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EffectiveDate { get; set; }

        [StoredProcAttributes.Name("EffectiveToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? EffectiveToDate { get; set; }

        [StoredProcAttributes.Name("ContractSignedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? ContractSignedDate { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("Note")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Note { get; set; }

        [StoredProcAttributes.Name("OrgContractTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrgContractTypeId { get; set; }

        [StoredProcAttributes.Name("ContractPrice")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? ContractPrice { get; set; }

        [StoredProcAttributes.Name("PaidAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? PaidAmount { get; set; }

        [StoredProcAttributes.Name("RenewalDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? RenewalDate { get; set; }

        [StoredProcAttributes.Name("IsMonthlyPayment")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsMonthlyPayment { get; set; }

        [StoredProcAttributes.Name("IsMembershipContract")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsMembershipContract { get; set; }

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
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }

    }

    public class PlayerContractList_Get
    {
        public int OrgPlayerContractStatusId { get; set; }
        public int? OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public int? UserId { get; set; }
        public int? ContractStatusId { get; set; }
        public string ContractStatusName { get; set; }
        public DateTime? EffectiveDate { get; set; }
        public DateTime? EffectiveToDate { get; set; }
        public DateTime? RenewalDate { get; set; }
        public DateTime? ContractSignedDate { get; set; }
        public bool? IsMonthlyPayment { get; set; }
        public bool IsMembershipContract { get; set; }
        public int? OrgContractTypeId { get; set; }
        public string OrgContractTypeName { get; set; }
        public decimal? ContractPrice { get; set; }
        public string Note { get; set; }
        public decimal? PaidAmount { get; set; }
        public Guid? ContractDocCode { get; set; }
        public Guid? SignedContractDocCode { get; set; }
        public DateTime RequestedOn { get; set; }
        public DateTime? RespondedOn { get; set; }
        public bool CanUpload { get; set; }
    }

    public class MyContractList_Get
    {
        public int OrgPlayerContractStatusId { get; set; }
        public int? OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public int? ContractStatusId { get; set; }
        public string ContractStatusName { get; set; }
        public DateTime? EffectiveDate { get; set; }
        public DateTime? EffectiveToDate { get; set; }
        public DateTime? RenewalDate { get; set; }
        public DateTime? ContractSignedDate { get; set; }
        public int? OrgContractTypeId { get; set; }
        public string OrgContractTypeName { get; set; }
        public decimal? ContractPrice { get; set; }
        public string Note { get; set; }
        public string SignedNotes { get; set; }
        public decimal? PaidAmount { get; set; }
        public Guid? ContractDocCode { get; set; }
        public Guid? SignedContractDocCode { get; set; }
        public DateTime RequestedOn { get; set; }
        public DateTime? RespondedOn { get; set; }
        public bool CanUpload { get; set; }
    }

    public class ContractDoc
    {
        public int OrgPlayerContractDocId { get; set; }
        public int OrgPlayerContractStatusId { get; set; }
        public Guid ContractDocCode { get; set; }
        public string SentBy { get; set; }
        public bool IsSigned { get; set; }
        public DateTime? SentOn { get; set; }
        public string Notes { get; set; }
        public Guid? SignedContractDocCode { get; set; }
        public string SignedNotes { get; set; }
        public DateTime? SignedOn { get; set; }
    }

    public class OrgPlayerContractDoc_UpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("OrgPlayerContractDocId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrgPlayerContractDocId { get; set; }

        [StoredProcAttributes.Name("OrgPlayerContractStatusId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrgPlayerContractStatusId { get; set; }

        [StoredProcAttributes.Name("ContractFile")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ContractFile { get; set; }

        [StoredProcAttributes.Name("Notes")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Notes { get; set; }

        [StoredProcAttributes.Name("SignedNotes")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string SignedNotes { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ContractDocCode")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ContractDocCode { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(100)]
        public string MsgText { get; set; }

    }

    public class ContractUpdatedNotificationModel
    {
        public string OrgName { get; set; }
        public int UserId { get; set; }
        public List<int> Receivers { get; set; }
        public int OrgId { get; set; }
        public string PlayerEmail { get; set; }
        public string PlayerName { get; set; }
    }


    public class ContractAcknowledgedNotificationModel
    {
        public string OrgName { get; set; }
        public int UserId { get; set; }
        public List<int> Receivers { get; set; }
        public int OrganizationId { get; set; }
        public string PlayerEmail { get; set; }
        public string PlayerName { get; set; }
        public string OrganizationName { get; set; }
        public string UserFullName { get; set; }
    }

}
