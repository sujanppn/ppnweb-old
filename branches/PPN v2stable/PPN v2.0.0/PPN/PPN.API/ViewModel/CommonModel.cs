using System;
using System.Collections.Generic;

namespace PPN.API.ViewModel
{
  
    public class OrgSetupWizardSuccessModel
    {
        public bool? OrganizationLicenseSuccess { get; set; }
        public bool? AddressSuccess { get; set; }
        public bool? PaymentSuccess { get; set; }
        public bool? OrgSetupSuccess { get; set; }
        public int? OrgId { get; set; }
        public int? BillingAddressId { get; set; }
        public string PaidAmount { get; set; }
        public string MaskedCreditCardNumber { get; set; }
        public string ConfirmationNumber { get; set; }
        public string PaymentStatus { get; set; }
        public DateTime? PaidDate { get; set; }
        public string PaidDateString { get; set; }
        public int? OrgLicenseId { get; set; }
        public bool? AlreadyHaveOrgLicense { get; set; }
        public string CardType { get; set; }
    }
    public class CommonResponseModel
    {
        public CommonResponseModel()
        {
            Message = new List<KeyValue>();
        }
        public string MsgCode { get; set; }
        public bool IsError { get; set; }
        public bool IsPartialError { get; set; }
        public List<KeyValue> Message { get; set; }
        public object Data { get; set; }
        public object Pagination { get; set; }
    }
   
    public class KeyValue
    {
        public string Key { get; set; }
        public string Value { get; set; }
    }

    public class UserIdEmail
    {
        public int UserId { get; set; }
        public string UserEmail { get; set; }
    }

    public class OrganizationsLookupViewModel
    {

    }
}