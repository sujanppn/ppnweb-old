using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using CodeFirstStoredProcs;

namespace PPN.Entities.StoredProcedures.Models.Org
{
    public class BankAccount_UpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("BankAccountId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? BankAccountId { get; set; }

        [StoredProcAttributes.Name("AccountName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string AccountName { get; set; }

        [StoredProcAttributes.Name("AccountNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string AccountNumber { get; set; }

        [StoredProcAttributes.Name("RoutingNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string RoutingNumber { get; set; }

        [StoredProcAttributes.Name("BankName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string BankName { get; set; }

        [StoredProcAttributes.Name("Address")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Address { get; set; }

        [StoredProcAttributes.Name("CountryId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? CountryId { get; set; }

        [StoredProcAttributes.Name("StateId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? StateId { get; set; }

        [StoredProcAttributes.Name("City")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string City { get; set; }

        [StoredProcAttributes.Name("ZipCode")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ZipCode { get; set; }

        [StoredProcAttributes.Name("PhoneNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PhoneNumber { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Size(20)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        public string ReturnPrimaryID { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Size(20)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Size(200)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        public string MsgText { get; set; }

        //[StoredProcAttributes.Name("CreditCardNumber")]
        //[StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        //public string CreditCardNumber { get; set; }

        //[StoredProcAttributes.Name("MaskedCreditCardNumber")]
        //[StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        //public string MaskedCreditCardNumber { get; set; }

        //[StoredProcAttributes.Name("CreditCardType")]
        //[StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        //public string CreditCardType { get; set; }

        //[StoredProcAttributes.Name("CardHolderName")]
        //[StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        //public string CardHolderName { get; set; }

        //[StoredProcAttributes.Name("ExpirationMonth")]
        //[StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        //public string ExpirationMonth { get; set; }

        //[StoredProcAttributes.Name("ExpirationYear")]
        //[StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        //public string ExpirationYear { get; set; }

        //[StoredProcAttributes.Name("Cvc")]
        //[StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        //public string Cvc { get; set; }

        //[StoredProcAttributes.Name("BillingAddressId")]
        //[StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        //public int? BillingAddressId { get; set; }

    }

    public class BankAccount_GetOutput
    {
        public int BankAccountId { get; set; }
        public string AccountNumber { get; set; }
        public string AccountName { get; set; }
        public string RoutingNumber { get; set; }
        public string BankName { get; set; }
        public string Address { get; set; }
        public int? CountryId { get; set; }
        public int? StateId { get; set; }
        public string City { get; set; }
        public string StateName { get; set; }
        public string CountryName { get; set; }
        public string ZipCode { get; set; }
        public string PhoneNumber { get; set; }
        public int? OrganizationId { get; set; }
        public string CreatedByName { get; set; }
        public string CreatedByEmail { get; set; }
        public string OwnerName { get; set; }
        public string OwnerEmail { get; set; }

        //public string CreditCardNumber { get; set; }
        //public string MaskedCreditCardNumber { get; set; }
        //public string CreditCardType { get; set; }
        //public string CardHolderName { get; set; }
        //public string ExpirationMonth { get; set; }
        //public string ExpirationYear { get; set; }
        //public string Cvc { get; set; }
        //public int? BillingAddressId { get; set; }

    }

    public class SalesAgentsModel
    {
        public int? SalesAgentId { get; set; }
        public int? UserId { get; set; }
        public string UserFullName { get; set; }
        public int? OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public decimal CommissionPercent { get; set; }
        public DateTime EffectiveDate { get; set; }
        public DateTime EffectiveToDate { get; set; }
        public string PPNPackageJson { get; set; }

    }


    public class SalesAgentsViewModel
    {
        public int? SalesAgentId { get; set; }
        [Required]
    
        public int? UserId { get; set; }
        public int? OrganizationId { get; set; }
        public decimal CommissionPercent { get; set; }
        public DateTime EffectiveDate { get; set; }
        public DateTime EffectiveToDate { get; set; }
        public string PPNPackageJson { get; set; }

    }


    public class SalesAgents_UpdateModel
    {

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("SalesAgentId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int SalesAgentId { get; set; }

        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }


        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("EffectiveDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? EffectiveDate { get; set; }


        [StoredProcAttributes.Name("EffectiveToDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime? EffectiveToDate { get; set; }


        [StoredProcAttributes.Name("CommissionPercent")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        public decimal CommissionPercent { get; set; }


        [StoredProcAttributes.Name("PPNPackageIds")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PPNPackageIds { get; set; }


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

}
