using System;
using System.Data;
using CodeFirstStoredProcs;
using Newtonsoft.Json;

namespace PPN.Entities.StoredProcedures.Models.License
{

    public class PPNPackageUpdateInputModel
    {

        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("PPNPackageId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PPNPackageId { get; set; }

        [StoredProcAttributes.Name("PackageName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PackageName { get; set; }

        [StoredProcAttributes.Name("MonthlyFee")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? MonthlyFee { get; set; }

        [StoredProcAttributes.Name("YearlyFee")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal? YearlyFee { get; set; }

        [StoredProcAttributes.Name("LookUpName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string LookUpName { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsActive { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(50)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(500)]
        public string MsgText { get; set; }

    }

    public class PPNPackageGetInputModel
    {
        [StoredProcAttributes.Name("PPNPackageId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? PPNPackageId { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsActive { get; set; }

    }

    public class PPNPackageModel
    {
        public int? PPNPackageId { get; set; }
        public string PackageName { get; set; }
        public decimal? MonthlyFee { get; set; }
        public decimal? YearlyFee { get; set; }
        public bool? IsActive { get; set; }
        public string LookUpName { get; set; }

    }

    public class AdvancePPNPackageModel
    {
        public int? PPNPackageId { get; set; }
        public string PackageName { get; set; }
        public decimal? MonthlyFee { get; set; }
        public decimal? YearlyFee { get; set; }
        public string LookUpName { get; set; }

    }

    public class OrgLicenseTobeRenewedModel
    {
        public int OrgLicenseId { get; set; }
        public string ForPurpose { get; set; }
    }

    public class OrgLicenseRenewBillSaveOutputModel
    {
        public int? InvoiceId { get; set; }
        public string OrganizationEmail { get; set; }
        public string OrganizationName { get; set; }
        public string BillPurpose { get; set; }
        public decimal? TotalAmount { get; set; }
        public DateTime? BillFrom { get; set; }
        public DateTime? BillTo { get; set; }
        public int? OrganizationId { get; set; }
    }
    public class OrganizationActiveLicensePlan
    {
        public string LicenseTypeName { get; set; }
        public string LicenseTypeLookUpName { get; set; }
        public bool? IsTrial { get; set; }
        public int? TrialRemainingDays { get; set; }
        public bool? IsCurrentBillPaid { get; set; }
        private object _iicensePackage;
        public object LicensePackage
        {
            get { return _iicensePackage == null ? null : JsonConvert.DeserializeObject(_iicensePackage.ToString()); }
            set { _iicensePackage = value; }
        }

        //public string LicensePackage { get; set; }
        public decimal? DueAmount { get; set; }
        public DateTime? DueDate { get; set; }
        public int? LicenseTypeId { get; set; }
        public int? OrgLicenseId { get; set; }
        public string LicenseDescription { get; set; }
        public bool? IsEnterPrise { get; set; }
        public int? NumberOfPlayers { get; set; }
        public int? NumberOfTeamLicense { get; set; }
        public int? OrgTotalTeamLicenseNumber { get; set; }
        public bool? IsPaymentUsingPPN { get; set; }
        public bool? IsDirectDeposit { get; set; }
        public string PaymentFrequency { get; set; }
        public bool? HasIntroductoryPlan { get; set; }
        public bool? HasLifeTimeIntroductoryPlan { get; set; }
        public DateTime? IntroductoryPlanCancelDate { get; set; }
        public int? NumberOfPlayerLicense { get; set; }
        public decimal? EnterpriseLicensePrice { get; set; }
        public DateTime? InactivatedDate { get; set; }
        public DateTime? TrialEndDate { get; set; }
        public DateTime? LicenseDate { get; set; }
        public decimal? LicenseFee { get; set; }
        public DateTime? CancelledDate { get; set; }
        public bool? ChargePerPlayer { get; set; }
        public bool? WithUnlimitedStorage { get; set; }
        public bool ShouldBeSuspended { get; set; }
    }

}
