using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModel
{
    public class BankAccount_UpdateInputViewModel
    {
        public int? BankAccountId { get; set; }

        [Required(ErrorMessage = "Account Name is required")]
        [Display(Name="Account Name")]
        public string AccountName { get; set; }

        [Required(ErrorMessage = "Account Number is required")]
        [Display(Name = "Account Number")]
        public string AccountNumber { get; set; }

        public string RoutingNumber { get; set; }

        [Required(ErrorMessage = "Bank Name is required")]
        [Display(Name = "Bank Name")]
        public string BankName { get; set; }

        [Required(ErrorMessage = "Address is required")]
        [Display(Name = "Address")]
        public string Address { get; set; }
        public int? CountryId { get; set; }
        public int? StateId { get; set; }
        public string City { get; set; }
        public string ZipCode { get; set; }
        public string PhoneNumber { get; set; }
        public int? OrganizationId { get; set; }

        //public string CreditCardNumber { get; set; }
        //public string MaskedCreditCardNumber { get; set; }
        //public string CreditCardType { get; set; }
        //public string CardHolderName { get; set; }
        //public string ExpirationMonth { get; set; }
        //public string ExpirationYear { get; set; }
        //public string Cvc { get; set; }
        //public int? BillingAddressId { get; set; }
    }
}