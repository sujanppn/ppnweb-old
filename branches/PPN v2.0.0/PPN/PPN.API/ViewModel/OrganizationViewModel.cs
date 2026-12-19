using PPN.Entities.StoredProcedures.Models.Lookup;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Text;
using ExpressiveAnnotations.Attributes;

namespace PPN.API.ViewModel
{
    public class OrgSeasonTeamCopyInputViewModel
    {
        public List<int> SeasonTeamList { get; set; }
        public int SeasonId { get; set; }

        public bool? CopyTeamMembers { get; set; }
        //  public int SeasonYear { get; set; }
        [NotMapped]
        public string SeasonTeamXML
        {
            get
            {
                var sb = new StringBuilder();
                sb.Append("<SeasonTeams>");
                foreach (var item in this.SeasonTeamList)
                {
                    sb.Append("<SeasonTeam>" + item + "</SeasonTeam>");
                }
                sb.Append("</SeasonTeams>");
                return sb.ToString();
            }
        }

    }
    public class OrgLicenseUpgradePaymentInputViewModel
    {
        [Required]
        public int? OrganizationId { get; set; }
        public int? CardId { get; set; }
        [RequiredIf("TotalPrice>0 &&CardId==null||CardId<=0")]
        [Display(Name = "Billing Address")]
        public int? BillingAddressId { get; set; }
        [RequiredIf("TotalPrice>0 &&CardId==null||CardId<=0")]
        public string CreditCardNumber { get; set; }
        [RequiredIf("TotalPrice>0 &&CardId==null||CardId<=0")]
        public string CardExpirationYear { get; set; }
        [RequiredIf("TotalPrice>0 &&TotalPrice>0 &&CardId==null||CardId<=0")]
        public string CardExpirationMonth { get; set; }
        [RequiredIf("TotalPrice>0 &&CardId==null||CardId<=0")]
        public string CardCvv2 { get; set; }
        [RequiredIf("TotalPrice>0 &&CardId==null||CardId<=0")]
        public string CardName { get; set; }
        public decimal? TotalPrice { get; set; }

        public bool? SaveCreditCard { get; set; }
        [Required]
        public int? OrgLicenseId { get; set; }
        public string PPNPackageIds { get; set; }
        public int? NumberOfPlayers { get; set; }
        public int? OrgLicenseBillId { get; set; }

    }
    public class OrgLicenseBillPaymentInputViewModel
    {
        [Required]
        public int? OrganizationId { get; set; }
        public int? CardId { get; set; }
        //[Required]
        [RequiredIf("CardId==null||CardId<=0")]
        [Display(Name = "Billing Address")]
        public int? BillingAddressId { get; set; }
        // [Required]
        [RequiredIf("CardId==null||CardId<=0")]
        public string CreditCardNumber { get; set; }
        // [Required]
        [RequiredIf("CardId==null||CardId<=0")]
        public string CardExpirationYear { get; set; }
        //  [Required]
        [RequiredIf("CardId==null||CardId<=0")]
        public string CardExpirationMonth { get; set; }
        // [Required]
        [RequiredIf("CardId==null||CardId<=0")]
        public string CardCvv2 { get; set; }
        // [Required]
        [RequiredIf("CardId==null||CardId<=0")]
        public string CardName { get; set; }
        [Required]
        [Display(Name = "Bill")]
        public string OrgLicenseBillIds { get; set; }
        public bool? SaveCreditCard { get; set; }
        public bool? IsTeamLicenseBillPayment { get; set; }

    }
    public partial class OrganizationLicenseSetupWizardViewModel
    {
        public int? OrganizationId { get; set; }
        public int? OrgLicenseId { get; set; }
        public int? BillingAddressId { get; set; }
        //Parameter for Bank
        public string AccountName { get; set; }
        public string AccountNumber { get; set; }
        public string RoutingNumber { get; set; }
        public string BankName { get; set; }
        public string BillingFirstName { get; set; }
        public string BillingLastName { get; set; }
        public string BankAddress { get; set; }
        public string BillingApartmentSuite { get; set; }
        public int? BillingCountryId { get; set; }
        public int? BillingStateId { get; set; }
        public string BillingCity { get; set; }
        public string BillingZipCode { get; set; }
        public string CreditCardNumber { get; set; }
        public string CardExpirationYear { get; set; }
        public string CardExpirationMonth { get; set; }
        public string CardCvv2 { get; set; }
        public string CardName { get; set; }

        // parameter for Mailing address
        public int? MailingAddressType { get; set; }
        public string MailingAddress1 { get; set; }
        public string MailingAddress2 { get; set; }
        public string MailingCity { get; set; }
        public int? MailingCountryId { get; set; }
        public int? MailingStateId { get; set; }
        public string MailingZipCode { get; set; }
        public string MailingApartmentSuite { get; set; }
        //Parameter for License	
        public int? LicenseTypeId { get; set; }
        public int? NumberOfPlayers { get; set; }
        public int? NumberOfTeamLicense { get; set; }
        public bool? IsPaymentusingPPN { get; set; }
        public bool? IsDirectDeposit { get; set; }
        public string PaymentFrequency { get; set; }
        public string PPNPackageIds { get; set; }
        public bool? IsTrial { get; set; }
        public decimal? LicenseAmount { get; set; }
        // public int? Step { get; set; }
        public bool? SaveCreditCard { get; set; }
        public int? CardId { get; set; }

    }

    public partial class OrganizationSetupWizardOrganizationValidationModel
    {
        public int? OrganizationId { get; set; }
        [Required]
        [Display(Name = "Organization Name")]
        public string OrganizationName { get; set; }
        [Required]
        [Display(Name = "Organization Email Address")]
        [EmailAddress]
        public string OrgEmailAddress { get; set; }
        [Required]
        [Display(Name = "Organization Type")]
        public int? OrganizationTypeId { get; set; }
        [Required]
        [Display(Name = "Organization Sports Type")]
        public int? OrgSportsId { get; set; }
        public string Website { get; set; }

        [Required]
        [Display(Name = "Organization Address")]
        public string OrgAddress1 { get; set; }
        public string OrgAddress2 { get; set; }
        [Required]
        [Display(Name = "Organization City")]
        public string OrgCity { get; set; }
        [Required]
        [Display(Name = "Organization State")]
        public int? OrgStateId { get; set; }
        [Required]
        [Display(Name = "Organization Country")]
        public int? OrgCountryId { get; set; }

        [Required(ErrorMessage = "Organization Zip is required.")]
        //  [StringLength(5, ErrorMessage = "Organization Zip cannot be longer than 5 characters.")]
        //  [RegularExpression(@"^\d{5}(?:[-\s]\d{4})?$", ErrorMessage = "Invalid Organization Zip")]
        public string OrgZipCode { get; set; }
        public string GoverningOrganization { get; set; }
        public string League { get; set; }
        public string PPNDomain { get; set; }
        public int? ParentId { get; set; }
        public string TimeZone { get; set; }
    }

    public partial class OrganizationSetupWizardViewModel : OrganizationLicenseSetupWizardViewModel
    {
        public int? OrganizationId { get; set; }
        [Required]
        [Display(Name = "Organization Name")]
        public string OrganizationName { get; set; }
        [Required]
        [Display(Name = "Organization Email Address")]
        public string OrgEmailAddress { get; set; }
        [Required]
        [Display(Name = "Organization Type")]
        public int? OrganizationTypeId { get; set; }
        [Required]
        [Display(Name = "Organization Sports Type")]
        public int? OrgSportsId { get; set; }
        public string Website { get; set; }
        public string OrgAddress1 { get; set; }
        public string OrgAddress2 { get; set; }
        [Required]
        [Display(Name = "Organization City")]
        public string OrgCity { get; set; }
        [Required]
        [Display(Name = "Organization State")]
        public int? OrgStateId { get; set; }
        [Required]
        [Display(Name = "Organization Country")]
        public int? OrgCountryId { get; set; }
        [Required]
        [Display(Name = "Organization ZipCode")]
        public string OrgZipCode { get; set; }
        public string GoverningOrganization { get; set; }
        public string League { get; set; }
        public string PPNDomain { get; set; }
        public int? ParentId { get; set; }
        public string TimeZone { get; set; }

    }
    public class OrganizationViewModel
    {
        [Required]
        public int OrganizationId { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int ShowAll { get; set; }
        public string SearchText { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }
        public Guid? GroupGUID { get; set; }
    }


    public class OrganizationAppInput
    {
        public int OrganizationAppId { get; set; }
        [Required]
        public string Name { get; set; }
        public string URL { get; set; }
        public string ImageURL { get; set; }
        public int? OrganizationId { get; set; }
        public int? CreatedBy { get; set; }
        public DateTime? CreatedOnUTC { get; set; }
        public bool? DisplayInChildOrg { get; set; }
    }

    public class CoachAppInput
    {
        public int CoachAppId { get; set; }
        [Required]
        public string Name { get; set; }
        public string URL { get; set; }
        public string ImageURL { get; set; }
        public int? UserId { get; set; }
        public int? CreatedBy { get; set; }
        public DateTime? CreatedOnUTC { get; set; }
    }

    public class SearchViewModel
    {
        public string Name { get; set; }
        public int? OrganizationId { get; set; }
        public bool PlayerSearch { get; set; }
        public bool CoachSearch { get; set; }
        public bool OrganizationSearch { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int ShowAll { get; set; }
    }

    public class OrgGroupInputViewModel
    {
        public int OrgGroupId { get; set; }
        [Required]
        public int OrganizationId { get; set; }
        [Required]
        public string Name { get; set; }
        public string ShortName { get; set; }
        public int[] UserIds { get; set; }
        public DateTime? URLActiveFrom { get; set; }
        public DateTime? URLActiveTo { get; set; }
        public Guid? GroupGUID { get; set; }
    }

    public class OrgGroupGuidUpdateViewModel
    {
        [Required]
        public int? OrgGroupId { get; set; }
        public bool? RenewDate { get; set; }
        public DateTime? URLActiveTo { get; set; }
        public int? OrgId { get; set; }

    }
    public class OrgGroupMemberViewModel
    {
        [Required]
        public int? OrgGroupId { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int ShowAll { get; set; }
    }

    public class OrgGroupMember
    {
        public int OrgGroupId { get; set; }
        public int UserId { get; set; }
        public string UserImage { get; set; }
        public string UserType { get; set; }
        public string UserName { get; set; }
    }
    public class OrgGroupModel
    {
        public int OrgGroupId { get; set; }
        public int OrganizationId { get; set; }
        public string Name { get; set; }
        public string ShortName { get; set; }

        public List<OrgGroupMember> orgGroupMemberList { get; set; }
    }


    public class OrgGroupPaginationModel : PaginationModel
    {
        public List<OrgGroupModel> Groups { get; set; }
    }




    #region OrgPaymentSetting
    public class OrgPaymentSettingViewModel
    {
        public int OrgPaymentSettingId { get; set; }
        public int OrganizationId { get; set; }
        public bool CreditCardFeesByInvitee { get; set; }
        public bool TransactionFeesByInvitee { get; set; }
        public bool EnableCashNCheque { get; set; }
    }
    #endregion

    #region OrgOwner
    public class OrgOwnerModel
    {
        public int OrganizationId { get; set; }
        public int AssignedOwnerUserId { get; set; }
    }

    #endregion


    public partial class MessageSnippet_UpdateViewModel
    {
        public int? SnippetId { get; set; }
        public string Title { get; set; }
        public string Subject { get; set; }
        public string Body { get; set; }
        public int? OrganizationId { get; set; }
    }

    public class OrgAccessToken_UpdateViewModel
    {
        public int? OrgAccessTokenId { get; set; }
        public string TokenGUID { get; set; }
        public string IpAddress { get; set; }
        public string DomainName { get; set; }
        public string Remarks { get; set; }
        public int OrganizationId { get; set; }
        public bool IsActive { get; set; }
    }

    public class OrgPlayerDocsViewModel
    {
        public int? UserId { get; set; }
        public int? OrgId { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int? PlayerId { get; set; }
        public string Url { get; set; }
    }

    public class RecruitingCoachInputViewModel
    {
        public int? OrganizationId { get; set; }
        public bool? GetFromAllOrganization { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public int ShowAll { get; set; }
        public string Field { get; set; }
        public string Dir { get; set; }
        public string SearchText { get; set; }
    }

}