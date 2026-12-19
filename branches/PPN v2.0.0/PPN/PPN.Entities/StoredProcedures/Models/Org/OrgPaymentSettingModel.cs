using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using CodeFirstStoredProcs;

namespace PPN.Entities.StoredProcedures.Models.Org
{
    public class OrgPaymentSettingModel
    {
        public int OrgPaymentSettingId { get; set; }
        public int OrganizationId { get; set; }
        public bool CreditCardFeesByInvitee { get; set; }
        public bool TransactionFeesByInvitee { get; set; }
        public bool EnableCashNCheque { get; set; }
        public bool EnablePaymentSystem { get; set; }
    }

    public partial class OrgPaymentSetting_UpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("OrgPaymentSettingId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrgPaymentSettingId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("CreditCardFeesByInvitee")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool CreditCardFeesByInvitee { get; set; }

        [StoredProcAttributes.Name("TransactionFeesByInvitee")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool TransactionFeesByInvitee { get; set; }

        [StoredProcAttributes.Name("EnableCashNCheque")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool EnableCashNCheque { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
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

    public class OrgPaymentEnableModel
    {
        [Display(Name = "Id")]
        public int OrganizationId { get; set; }
        [Display(Name = "Name")]
        public string OrgName { get; set; }

        [Display(Name = "Domain")]
        public string OrgDomain { get; set; }
        // public bool? EnablePaymentSystem { get; set; }
        [Display(Name = "PPN License")]
        public bool EnableLicenseFee { get; set; }

        [Display(Name = "Org Membership (Reoccuring)")]
        public bool EnableOrgMembershipFee { get; set; }

        [Display(Name = "Payment Processing")]
        public bool EnableEventFee { get; set; }

        [Display(Name = "Reservation")]
        public bool EnableStationReservation { get; set; }

        [Display(Name = "Cash Check Payment")]
        public bool EnableCashNCheque { get; set; }

        [Display(Name = "Enable Org Access Token")]
        public bool EnableOrgAccessToken { get; set; }
    }

    public class OrgPaymentEnable_UpdateModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("OrganizationName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string OrganizationName { get; set; }

        [StoredProcAttributes.Name("OrgDomain")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string OrgDomain { get; set; }

        [StoredProcAttributes.Name("EnableLicenseFee")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? EnableLicenseFee { get; set; }

        [StoredProcAttributes.Name("EnableOrgMembershipFee")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? EnableOrgMembershipFee { get; set; }

        [StoredProcAttributes.Name("EnableEventFee")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? EnableEventFee { get; set; }

        [StoredProcAttributes.Name("EnableStationReservation")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? EnableStationReservation { get; set; }

        [StoredProcAttributes.Name("EnableCashNCheque")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? EnableCashNCheque { get; set; }

        [StoredProcAttributes.Name("EnableOrgAccessToken")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? EnableOrgAccessToken { get; set; }
        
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

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }

    }

}
