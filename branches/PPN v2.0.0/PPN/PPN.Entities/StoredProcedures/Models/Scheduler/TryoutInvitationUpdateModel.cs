using System;
using System.Data;
using CodeFirstStoredProcs;

namespace PPN.Entities.StoredProcedures.Models.Scheduler
{

    public class EventEmailInvitationModel
    {
        public string InviteeEmail { get; set; }
        public string InviteeStatus { get; set; }
        public Guid EventEmailInvitationGuid { get; set; }

    }
    public partial class EventEmailInvitationGetInput
    {
        [StoredProcAttributes.Name("EventEmailInvitationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int EventEmailInvitationId { get; set; }

        [StoredProcAttributes.Name("EventEmailInvitationGuid")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string EventEmailInvitationGuid { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("EventMetaId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.BigInt)]
        public Int64 EventMetaId { get; set; }

        [StoredProcAttributes.Name("InviteeEmail")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string InviteeEmail { get; set; }

        [StoredProcAttributes.Name("AcceptedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? AcceptedDate { get; set; }

        [StoredProcAttributes.Name("InviteeStatus")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string InviteeStatus { get; set; }

        [StoredProcAttributes.Name("InviteeDeletedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? InviteeDeletedDate { get; set; }

        [StoredProcAttributes.Name("CreatedBy")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? CreatedBy { get; set; }

        [StoredProcAttributes.Name("CreatedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? CreatedDate { get; set; }

        [StoredProcAttributes.Name("UpdatedBy")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? UpdatedBy { get; set; }

        [StoredProcAttributes.Name("UpdatedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? UpdatedDate { get; set; }

        [StoredProcAttributes.Name("DeletedBy")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? DeletedBy { get; set; }

        [StoredProcAttributes.Name("DeletedDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? DeletedDate { get; set; }

        [StoredProcAttributes.Name("IsSystemGenerated")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? IsSystemGenerated { get; set; }

        [StoredProcAttributes.Name("ReferralLink")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ReferralLink { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? ShowAll { get; set; }

    }


    public class TryoutInvitationUpdateModel
    {
      
        [StoredProcAttributes.Name("InvitationGuid")]
        [StoredProcAttributes.ParameterType(SqlDbType.UniqueIdentifier)]
        public Guid? InvitationGuid { get; set; }

        ////InviteeEmail
        //[StoredProcAttributes.Name("InviteeEmail")]
        //[StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        //[StoredProcAttributes.Direction(ParameterDirection.Output)]
        //[StoredProcAttributes.Size(300)]
        //public string InviteeEmail { get; set; }

        //[StoredProcAttributes.Name("MsgStatus")]
        //[StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        //[StoredProcAttributes.Direction(ParameterDirection.Output)]
        //[StoredProcAttributes.Size(25)]
        //public string MsgStatus { get; set; }

        //[StoredProcAttributes.Name("MsgType")]
        //[StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        //[StoredProcAttributes.Direction(ParameterDirection.Output)]
        //[StoredProcAttributes.Size(20)]
        //public string MsgType { get; set; }

        //[StoredProcAttributes.Name("MsgText")]
        //[StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        //[StoredProcAttributes.Direction(ParameterDirection.Output)]
        //[StoredProcAttributes.Size(100)]
        //public string MsgText { get; set; }

        //[StoredProcAttributes.Name("InviteeStatus")]
        //[StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        //[StoredProcAttributes.Direction(ParameterDirection.Output)]
        //[StoredProcAttributes.Size(20)]
        //public string InviteeStatus { get; set; }
    }
}
