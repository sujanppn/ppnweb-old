using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Data;
using CodeFirstStoredProcs;
using Newtonsoft.Json;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Entities.StoredProcedures.Models.License
{

    public class OrgLicensePaymentModel
    {

        //public int OrgLicenseId { get; set; }
        public int? LicenseTypeId { get; set; }
        public string LicenseTypeName { get; set; }
        public bool? IsIntroductory { get; set; }
        public int? OrgLicensePaymentId { get; set; }
        public string PaymentMethodSystemName { get; set; }
        public string MaskedCreditCardNumber { get; set; }
        public string LiceseDescription { get; set; }
        public DateTime? PaidDate { get; set; }
        public int? PaidBy { get; set; }
        public decimal? PaidAmount { get; set; }
        public string PaidByName { get; set; }
        public int? PaymentStatusId { get; set; }
        public string PaymentStatusName { get; set; }
      

        private object _billDetail;
        public object BillDetail
        {
            get
            {
                if (_billDetail == null) return null;
                try
                {
                    return JsonConvert.DeserializeObject(_billDetail.ToString());
                }
                catch (Exception)
                {
                    return null;
                }
            }
            set
            {
                _billDetail = value;
            }
        }

        public decimal RefundedAmount { get; set; }
        public DateTime RefundedDate { get; set; }
        public string RefundRemarks { get; set; }

    }

    public class OrgLicensePaymentPaginationModel : PaginationModel
    {
        public List<OrgLicensePaymentModel> OrgLicensePaymentModel { get; set; }
    }

    public class OrgLicenseBillModel
    {

        public int BillId { get; set; }
        public int OrgLicenseId { get; set; }
        public DateTime? BillFromDate { get; set; }
        public DateTime? BillToDate { get; set; }
        public decimal TotalAmount { get; set; }
        public DateTime? BillCreatedDate { get; set; }
        public bool? IsTrial { get; set; }
        public string BillState { get; set; }
        private object _billDetail;
        public object BillDetail
        {
            get
            {
                if (_billDetail == null) return null;
                try
                {
                    return JsonConvert.DeserializeObject(_billDetail.ToString());
                }
                catch (Exception)
                {
                    return null;
                }
            }
            set
            {
                _billDetail = value;
            }
        }
        public int? OrganizationId { get; set; }
        public int? LicenseTypeId { get; set; }
        public string OrganizationName { get; set; }
        public string LicenseTypeName { get; set; }
        public bool? IsIntroductory { get; set; }
        public string Remarks { get; set; }
        public int? OrgLicensePaymentId { get; set; }
        public string PaymentMethodSystemName { get; set; }
        public string MaskedCreditCardNumber { get; set; }
        public string LicenseDescription { get; set; }
        public DateTime? PaidDate { get; set; }
        public int? PaidBy { get; set; }
        public string PaidByName { get; set; }

        public bool? ChargePerPlayer { get; set; }
        public bool? WithUnlimitedStorage { get; set; }


    }

    public class OrgLicenseBillTotalGetInputModel
    {
        [StoredProcAttributes.Name("OrgLicenseBillIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string OrgLicenseBillIds { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("PaymentMethodSystemName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentMethodSystemName { get; set; }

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

    public class OrgLicenseBillTotalGetModel
    {
        public decimal? TransactionFee { get; set; }
        public decimal? CreditCardFee { get; set; }
        public decimal? CheckOutPrice { get; set; }
        public decimal? BillTotal { get; set; }
        public int? BillingAddressId { get; set; }
        public int? OrgLicensePaymentId { get; set; }

    }
    public class OrgLicenseBillPaginationModel : PaginationModel
    {
        public List<OrgLicenseBillModel> OrgLicenseBillModel { get; set; }
    }

    public class OrgActivePlayerGetModel
    {
        public string PlayerName { get; set; }
        public DateTime? ActivatedDate { get; set; }
        public string ActivatedBy { get; set; }
        public string ActiveTag { get; set; }
    }

    public class OrgActivePlayerCountModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }
        
        [StoredProcAttributes.Name("PlayerCheckDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        [Display(Name = "Effective From Date (MM/DD/YYYY)")]
        public DateTime? PlayerCheckDate { get; set; }
                
        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }
        
        [StoredProcAttributes.Name("ActivePlayer")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public int ActivePlayer { get; set; }

        [StoredProcAttributes.Name("NewActivePlayer")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        public int NewActivePlayer { get; set; }

    }

    

    #region License
    public class PlayerLicenseAddInputModel
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("PlayerLicenseId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public int PlayerLicenseId { get; set; }

        [StoredProcAttributes.Name("LicenseTypeId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int LicenseTypeId { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("PaymentFrequency")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentFrequency { get; set; }

        [StoredProcAttributes.Name("UseForOrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? ForOrganizationId { get; set; }

        [StoredProcAttributes.Name("IsTrial")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsTrial { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        //for PlayerLicenseId
        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryID { get; set; }

        //for playerLicenseBillId
        [StoredProcAttributes.Name("ReturnPrimaryID2")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryID2 { get; set; }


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
    public class AssignLicenseToPlayerModel {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("PlayerLicenseId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public int PlayerLicenseId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public int OrganizationId { get; set; }

        //[StoredProcAttributes.Name("OrgLicenseId")]
        //[StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        //public int OrgLicenseId { get; set; }

        [StoredProcAttributes.Name("UserIdCsv")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Size(1000)]
        public string UserIdCsv { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryId { get; set; }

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
    public class PlayerLicenseGetModel {
        public string OrganizationName { get; set; }
        public int LicenseId { get; set; }
        public string LicenseTypeName { get; set; }
        public DateTime IssueDate { get; set; }
        public DateTime ExpiryDate { get; set; }
        public string PaymentFrequency { get; set; }
        public decimal LicenseFee { get; set; }
        public int UserId { get; set; }
        public bool IsCancelled { get; set; }
    }

    public class PlayerLicensePaymentModel {
        [StoredProcAttributes.Name("PlayerLicenseBillIds")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PlayerLicenseBillIds { get; set; }

        [StoredProcAttributes.Name("LicensePaymentId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int LicensePaymentId { get; set; }

        [StoredProcAttributes.Name("LicenseAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal LicenseAmount { get; set; }
        [StoredProcAttributes.Name("CreditCardFee")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal CreditCardFee { get; set; }
        [StoredProcAttributes.Name("TotalAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal TotalAmount { get; set; }
        [StoredProcAttributes.Name("DiscountAmount")]
        [StoredProcAttributes.ParameterType(SqlDbType.Decimal)]
        public decimal DiscountAmount { get; set; }

        [StoredProcAttributes.Name("BillingAddressId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? BillingAddressId { get; set; }

        [StoredProcAttributes.Name("CardId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? CardId { get; set; }

        [StoredProcAttributes.Name("CardType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardType { get; set; }

        [StoredProcAttributes.Name("CardHolderName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardHolderName { get; set; }

        [StoredProcAttributes.Name("CardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardNumber { get; set; }

        [StoredProcAttributes.Name("MaskedCreditCardNumber")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string MaskedCreditCardNumber { get; set; }

        [StoredProcAttributes.Name("CardCvv2")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardCvv2 { get; set; }

        [StoredProcAttributes.Name("CardExpirationMonth")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardExpirationMonth { get; set; }

        [StoredProcAttributes.Name("CardExpirationYear")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardExpirationYear { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionId { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionCode")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionCode { get; set; }

        [StoredProcAttributes.Name("AuthorizationTransactionResult")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string AuthorizationTransactionResult { get; set; }

        [StoredProcAttributes.Name("CaptureTransactionId")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CaptureTransactionId { get; set; }

        [StoredProcAttributes.Name("CaptureTransactionResult")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CaptureTransactionResult { get; set; }

        [StoredProcAttributes.Name("PaymentGuid")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentGuid { get; set; }

        [StoredProcAttributes.Name("PaymentStatusId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PaymentStatusId { get; set; }

        [StoredProcAttributes.Name("PaymentMethodSystemName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string PaymentMethodSystemName { get; set; }

        [StoredProcAttributes.Name("PaidBy")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public int PaidBy { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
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
    public class LicensePayableAmountGetModel {
        public int PlayerLicenseId { get; set; }
        public decimal LicenseAmount { get; set; }
        public decimal CreditCardFee { get; set; }
        //public decimal DiscountAmount { get; set; }
        public decimal TotalAmount { get; set; }
    }
    public class LinkLicenseToOrganizationModel {
        [StoredProcAttributes.Name("PlayerLicenseId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PlayerLicenseId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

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

    public class PlayerLicenseEmailResponse {
        //User Details
        public int UserId { get; set; }
        public string Username { get; set; }
        public string UserEmail { get; set; }

        //Email Details
        public string Subject { get; set; }

        //License Details
        public int LicenseId { get; set; }
        public string LicenseType { get; set; }
        public string PaymentFrequency { get; set; }

        //Payment Details
        public decimal? CreditCardFee { get; set; }
        public decimal? TotalAmount { get; set; }
        public decimal? Discount { get; set; }
        public string ConfirmationCode { get; set; }
        public string MaskedCreditCardNumber { get; set; }
        public string CardType { get; set; }
        public bool IsPaid { get; set; }
        public DateTime? PaymentDate { get; set; }
    }
    public class PlayerLicenseCancelModel {
        [StoredProcAttributes.Name("PlayerLicenseId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int PlayerLicenseId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int RequestingUserId { get; set; }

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

    public class PlayerWithLicenseModel
    {
        public int UserId { get; set; }
        public string PlayerName { get; set; }
        public DateTime DOB { get; set; }
        public int GraduationYear { get; set; }
        public string LicenseType { get; set; }
    }

    public class PlayerWithLicensePaginationModel : PaginationModel
    {
        public List<PlayerWithLicenseModel> PlayerWithLicenseListModel { get; set; }

    }



    #endregion
}
