using CodeFirstStoredProcs;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.StoredProcedures.Models
{
    public class OrganizationUsesGetInputModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("OrganizationName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string OrganizationName { get; set; }

        [StoredProcAttributes.Name("FromDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? FromDate { get; set; }

        [StoredProcAttributes.Name("ToDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? ToDate { get; set; }


        [StoredProcAttributes.Name("LicenseType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string LicenseType { get; set; }

        //[StoredProcAttributes.Name("IsLicensedOrgOnly")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        //public bool IsLicensedOrgOnly { get; set; }

        //[StoredProcAttributes.Name("IsPaidLicenseOnly")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        //public bool IsPaidLicenseOnly { get; set; }

        //[StoredProcAttributes.Name("IsFreeLicenseOnly")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        //public bool IsFreeLicenseOnly { get; set; }

        //[StoredProcAttributes.Name("IsTrialLicenseOnly")]
        //[StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        //public bool IsTrialLicenseOnly { get; set; }

    }

    public class OrganizationUsesListModel
    {
        public string OrganizationName { get; set; }
        public int OrganizationId { get; set; }
        public string OrganizationEmail { get; set; }
        public string OrganizationPhoneNumber { get; set; }
        public string OwnerFullName { get; set; }
        public string OwnerEmail { get; set; }
        public string OwnerPhoneNumber { get; set; }
        public string LicenseTypeName { get; set; }
        public int InactivePlayerCnt { get; set; }
        public int ActivePlayerCnt { get; set; }
        public int Trial30daysCnt { get; set; }
        public int TerminatedPlayerCnt { get; set; }
        public int CoachCnt { get; set; }
        public int NewPlayerCnt { get; set; }
        public int NewCoachCnt { get; set; }
        public int PlayerLoginCnt { get; set; }
        public int CoachLogInCnt { get; set; }
        public int EventScheduledCnt { get; set; }
        public int EventCancelledCnt { get; set; }
        public int EmailSentCnt { get; set; }
        public int NotificationCnt { get; set; }
        public int TransactionProcessCnt { get; set; }
        public DateTime? LastpaidDate { get; set; }
        public decimal LastpaidAmount { get; set; }
        public DateTime? NextDueDate { get; set; }
        public decimal NextDueAmount { get; set; }

    }
}
