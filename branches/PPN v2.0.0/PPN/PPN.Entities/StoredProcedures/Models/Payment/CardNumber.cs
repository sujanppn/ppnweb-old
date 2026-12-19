using System;
using System.Data;
using CodeFirstStoredProcs;

namespace PPN.Entities.StoredProcedures.Models.Payment
{
    public partial class CardNumber_GetInput
    {
        [StoredProcAttributes.Name("Id")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? Id { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("IsSystemRequest")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsSystemRequest { get; set; }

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

    public partial class OrgCardNumber_GetInput
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("CardId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? CardId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("IsSystemRequest")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsSystemRequest { get; set; }

        [StoredProcAttributes.Name("ShowPrimaryOnly")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? ShowPrimaryOnly { get; set; }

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

    public partial class CardNumberModel
    {

        public int Id { get; set; }
        public string CardType { get; set; }
        public string CardName { get; set; }
        public string CardNumber { get; set; }
        public string MaskedCreditCardNumber { get; set; }
        public string CardCvv2 { get; set; }
        public string CardExpirationMonth { get; set; }
        public string CardExpirationYear { get; set; }
        public int UserId { get; set; }
        public DateTime? CreatedOnUtc { get; set; }
        public DateTime? UpdateOnUtc { get; set; }
        public int? OrganizationId { get; set; }
        public int? BillingAddressId { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string Email { get; set; }
        public string City { get; set; }
        public string ZipPostalCode { get; set; }
        public string Company { get; set; }
        public string Country { get; set; }
        public string StateProvince { get; set; }
        public string StateProvinceAbbreviation { get; set; }
        public bool? IsPrimary { get; set; }
    }


    public partial class OrgCardNumber_UpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("Id")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int Id { get; set; }

        [StoredProcAttributes.Name("CardType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardType { get; set; }

        [StoredProcAttributes.Name("CardName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardName { get; set; }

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

        [StoredProcAttributes.Name("IsPrimary")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsPrimary { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("CreatedOnUtc")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? CreatedOnUtc { get; set; }

        [StoredProcAttributes.Name("UpdateOnUtc")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? UpdateOnUtc { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("BillingAddressId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? BillingAddressId { get; set; }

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
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }
    }
    public partial class CardNumber_UpdateInput
    {
        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("Id")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int Id { get; set; }

        [StoredProcAttributes.Name("CardType")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardType { get; set; }

        [StoredProcAttributes.Name("CardName")]
        [StoredProcAttributes.ParameterType(SqlDbType.VarChar)]
        public string CardName { get; set; }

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

        [StoredProcAttributes.Name("IsPrimary")]
        [StoredProcAttributes.ParameterType(SqlDbType.Bit)]
        public bool? IsPrimary { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("CreatedOnUtc")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? CreatedOnUtc { get; set; }

        [StoredProcAttributes.Name("CardExpireDate")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? CardExpireDate { get; set; }

        [StoredProcAttributes.Name("UpdateOnUtc")]
        [StoredProcAttributes.ParameterType(SqlDbType.DateTime)]
        public DateTime? UpdateOnUtc { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("BillingAddressId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? BillingAddressId { get; set; }


        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("RequestingUserOrganizationId")]
        [StoredProcAttributes.ParameterType(SqlDbType.Int)]
        public int? RequestingUserOrganizationId { get; set; }
        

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
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }

    }


}
