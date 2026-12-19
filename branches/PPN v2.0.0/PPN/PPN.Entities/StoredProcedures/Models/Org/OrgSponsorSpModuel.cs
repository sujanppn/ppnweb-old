using System;
using System.Data;
using CodeFirstStoredProcs;

namespace PPN.Entities.StoredProcedures.Models.Org
{
    public class OrgSponsorUpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("OrgSponsorId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrgSponsorId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("SeasonTeamId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int SeasonTeamId { get; set; }

        [StoredProcAttributes.Name("SponsorName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string SponsorName { get; set; }

        [StoredProcAttributes.Name("Address")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Address { get; set; }

        [StoredProcAttributes.Name("Email")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string Email { get; set; }

        [StoredProcAttributes.Name("PhoneNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PhoneNumber { get; set; }

        [StoredProcAttributes.Name("ContactPerson")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ContactPerson { get; set; }

        [StoredProcAttributes.Name("FundAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal FundAmount { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool IsActive { get; set; }

        [StoredProcAttributes.Name("CreatedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? CreatedBy { get; set; }

        [StoredProcAttributes.Name("CreatedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? CreatedDate { get; set; }

        [StoredProcAttributes.Name("UpdatedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? UpdatedBy { get; set; }

        [StoredProcAttributes.Name("UpdatedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? UpdatedDate { get; set; }

        [StoredProcAttributes.Name("DeletedBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? DeletedBy { get; set; }

        [StoredProcAttributes.Name("DeletedDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? DeletedDate { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }

    }
}
