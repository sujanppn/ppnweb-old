
using System;
using CodeFirstStoredProcs;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Text;
using PPN.Entities.StoredProcedures.Models.Discount;

namespace PPN.Entities.StoredProcedures.Models
{
    public class OrganizationCoachUpdateModel
    {
        public int CoachId { get; set; }
        public int UserRoleId { get; set; }
        public int AvailableId { get; set; }
        public bool? DontSendEmail { get; set; }
        //[Required]
        //[Display(Name = "Contract Status")]
        //[Range(1, Int32.MaxValue, ErrorMessage = "Contract Status is Required")]
        public int? ContractStatusId { get; set; }
        public string Notes { get; set; }
        //     public List<int> TitleIdList { get; set; }
        public int? CoachTitleId { get; set; }

        [Required]
        [Display(Name = "User Status")]
        [Range(1, Int32.MaxValue, ErrorMessage = "User Status is Required")]
        public int? UserStatusId { get; set; }
        public List<int> PlayingCategoryIdList { get; set; }
        public List<int> SpecialtyIdList { get; set; }
        [NotMapped]
        public string OrgCoachTitleXML
        {

            get
            {
                var sb = new StringBuilder();
                sb.Append("<CoachTitles>");
                if (CoachTitleId != null)
                {
                    sb.Append("<CoachTitle>" + CoachTitleId + "</CoachTitle>");

                }
                //foreach (var item in this.TitleIdList)
                //{
                //    sb.Append("<CoachTitle>" + item + "</CoachTitle>");
                //}
                sb.Append("</CoachTitles>");
                return sb.ToString();

            }
        }
        [NotMapped]
        public string PlayingCategoryXML
        {

            get
            {
                var sb = new StringBuilder();
                sb.Append("<PlayingCategories>");
                foreach (var item in this.PlayingCategoryIdList)
                {
                    sb.Append("<PlayingCategory>" + item + "</PlayingCategory>");
                }
                sb.Append("</PlayingCategories>");
                return sb.ToString();

            }
        }
        [NotMapped]
        public string SpecialityXML
        {
            get
            {
                var sb = new StringBuilder();
                sb.Append("<Specialities>");
                foreach (var item in this.SpecialtyIdList)
                {
                    sb.Append("<Speciality>" + item + "</Speciality>");
                }
                sb.Append("</Specialities>");
                return sb.ToString();

            }
        }
    }
    public partial class OrgGetInput
    {

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("OrganizationCode")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string OrganizationCode { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int ShowAll { get; set; }

    }

    public partial class OrgInputModel
    {

        [StoredProcAttributes.Name("OrganizationName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public string OrganizationName { get; set; }

    }

    public partial class OrgInfoGetInput
    {

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("OrganizationCode")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string OrganizationCode { get; set; }

        [StoredProcAttributes.Name("PageNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageNumber { get; set; }

        [StoredProcAttributes.Name("PageSize")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int PageSize { get; set; }

        [StoredProcAttributes.Name("ShowAll")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int ShowAll { get; set; }

        [StoredProcAttributes.Name("IsSystemRequest")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? IsSystemRequest { get; set; }


    }
    public partial class OrganizationInfoModel
    {
        public string ProfilePhoto { get; set; }
        public string PPNDomain { get; set; }
        public string OrganizationName { get; set; }
        public string OrganizationCode { get; set; }
        public bool? IsLeagueEnabled { get; set; }

        public string EmailAddress { get; set; }
        public string TaxID { get; set; }
        public int SportsId { get; set; }
        public string SportsName { get; set; }
        public string StreetNumber { get; set; }
        public string StreetAdderss { get; set; }
        public string Zip { get; set; }
        public string City { get; set; }
        public int? StateId { get; set; }
        public string StateName { get; set; }
        public int CountryId { get; set; }
        public string CountryName { get; set; }
        public string PhoneNumber { get; set; }
        public int OrganizationId { get; set; }
        public string PrimaryColor { get; set; }
        public string SecondaryColor { get; set; }

        public int OrganizationTypeId { get; set; }
        public string OrganizationTypeName { get; set; }
        public string OrganizationTypeLookupName { get; set; }
        public string Website { get; set; }
        public string GoverningOrganization { get; set; }
        public string League { get; set; }
        public string TimeZone { get; set; }
        public string TimeZoneName { get; set; }
        public int ParentId { get; set; }
        public string ParentOrganizationName { get; set; }
        public string BrandImage { get; set; }
        public string OrgIntroduction { get; set; }
        public string OrgFooter { get; set; }
        public string EventTitle { get; set; }
        public string EventDescription { get; set; }
        public string EventImage { get; set; }
        public string EventDocument { get; set; }
        public string EventDocumentName { get; set; }
        public string ParentOrgHierarchy { get; set; }
        public bool? EnableOrgAccessToken { get; set; }
        public int? UserId { get; set; }

        public bool? AllDayFlag { get; set; }
        public DateTime? StartDateWithTimeZone { get; set; }
        public DateTime? EndDateWithTimeZone { get; set; }
        public string EventTimeZone { get; set; }
        public string TimeZoneDisplayName { get; set; }
        public string TimeZoneShortName { get; set; }
        public string SeasonName { get; set; }
        public string Location { get; set; }
        public string LocationForMap { get; set; }

        public bool ShowFacilityInPulbicProfile { get; set; }
    }


    public partial class OrganizationInfoUpdateModel
    {

        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("OrganizationTypeId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationTypeId { get; set; }

        [StoredProcAttributes.Name("OrganizationName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string OrganizationName { get; set; }

        [StoredProcAttributes.Name("PPNDomain")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PPNDomain { get; set; }

        [StoredProcAttributes.Name("EmailAddress")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string EmailAddress { get; set; }

        [StoredProcAttributes.Name("GoverningId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? GoverningId { get; set; }

        [StoredProcAttributes.Name("DefaultSportsId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int DefaultSportsId { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool IsActive { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ProfilePhoto")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ProfilePhoto { get; set; }

        [StoredProcAttributes.Name("BrandImage")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string BrandImage { get; set; }
        [StoredProcAttributes.Name("OrgIntroduction")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string OrgIntroduction { get; set; }

        [StoredProcAttributes.Name("OrgFooter")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string OrgFooter { get; set; }

        [StoredProcAttributes.Name("TaxID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string TaxID { get; set; }

        [StoredProcAttributes.Name("TimeZone")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string TimeZone { get; set; }

        [StoredProcAttributes.Name("UserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int UserId { get; set; }

        [StoredProcAttributes.Name("PrimaryColor")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PrimaryColor { get; set; }

        [StoredProcAttributes.Name("SecondaryColor")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string SecondaryColor { get; set; }

        [StoredProcAttributes.Name("AddressOf")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string AddressOf { get; set; }

        [StoredProcAttributes.Name("AddressType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? AddressType { get; set; }

        [StoredProcAttributes.Name("Address1")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Address1 { get; set; }

        [StoredProcAttributes.Name("Address2")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Address2 { get; set; }

        [StoredProcAttributes.Name("City")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string City { get; set; }

        [StoredProcAttributes.Name("StateId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int StateId { get; set; }

        [StoredProcAttributes.Name("CountryId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int CountryId { get; set; }

        [StoredProcAttributes.Name("ZipCode")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ZipCode { get; set; }

        [StoredProcAttributes.Name("PhoneNumber")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PhoneNumber { get; set; }

        [StoredProcAttributes.Name("Website")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Website { get; set; }
        [StoredProcAttributes.Name("GoverningOrganization")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string GoverningOrganization { get; set; }
        [StoredProcAttributes.Name("League")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string League { get; set; }

        [StoredProcAttributes.Name("ApartmentSuite")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ApartmentSuite { get; set; }

        [StoredProcAttributes.Name("ParentId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? ParentId { get; set; }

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

    //OrgInvitation --

    public partial class OrgInvitationUpdateModel
    {
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(2)]
        public string InviteStatus { get; set; }
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(2)]
        public string JoinType { get; set; }
        [StoredProcAttributes.Name("MemberTypeId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        public int? MemberTypeId { get; set; }

        [StoredProcAttributes.Name("InvitationGuid")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.UniqueIdentifier)]
        public Guid InvitationGuid { get; set; }

        //InviteeEmail
        [StoredProcAttributes.Name("InviteeEmail")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(300)]
        public string InviteeEmail { get; set; }

        [StoredProcAttributes.Name("MsgStatus")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string MsgStatus { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(20)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(100)]
        public string MsgText { get; set; }
    }


    public partial class SeasonTeamSelectModelGetInput
    {


        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }


        [StoredProcAttributes.Name("Year")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int Year { get; set; }

        [StoredProcAttributes.Name("ShowDeleted")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.SmallInt)]
        public UInt16 ShowDeleted { get; set; }

    }

    public partial class OrgLocation
    {
        public int Id { get; set; }
        public string Value { get; set; }
        public string City { get; set; }
        public string Address1 { get; set; }
    }

    public class OrgWithLeagueManagementModel
    {
        public string OrgCode { get; set; }
        public string OrgName { get; set; }
    }
    

    public class OrganizationCoachMoveModel
    {
        public int FromOrgId { get; set; }
        public int ToOrgId { get; set; }
        public int[] UserIds { get; set; }
        public int RequestingUserId { get; set; }
        public string MsgType { get; set; }
        public string MsgText { get; set; }
    }

    public class PlayerOrganizationModel
    {
        public int? OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public string ProfilePhoto { get; set; }
    }

    public class OrgLicenseDetailModel
    {
        public int? OrgLicenseId { get; set; }
        public int? OrganizationId { get; set; }

        public string OrganizationName { get; set; }
        public int? LicenseTypeId { get; set; }

        public string LicenseTypeName { get; set; }
        public bool? IsEnterPrise { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? NumberOfPlayers { get; set; }
        public bool? IsPaymentUsingPPN { get; set; }
        public bool? IsDirectDeposit { get; set; }
        public string PaymentFrequency { get; set; }
        public bool? IsActive { get; set; }
        public DateTime? InactivatedDate { get; set; }
        public bool? HasIntroductoryPlan { get; set; }
        public bool? HasLifeTimeIntroductoryPlan { get; set; }
        public DateTime? IntroductoryPlanCancelDate { get; set; }
        public bool? IsTrialUsed { get; set; }
        public string LicenseDescription { get; set; }
        public decimal? LicenseFee { get; set; }
        [NotMapped]
        public List<OrgLicensePackageModel> Packages { get; set; }


    }

    public class OrgLicensePackageModel
    {
        public int? OrgLicensePackageId { get; set; }
        public int? OrgLicenseId { get; set; }
        public int? PPNPackageId { get; set; }
        public string PackageName { get; set; }
        public string PackageLookupName { get; set; }
    }


    public partial class OrgLicenseGetInputModel
    {

        [StoredProcAttributes.Name("OrgLicenseId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrgLicenseId { get; set; }


        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }


        [StoredProcAttributes.Name("LicenseTypeId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? LicenseTypeId { get; set; }


        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

    }


    public partial class OrgLicenseUpdateInputModel
    {

        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }


        [StoredProcAttributes.Name("OrgLicenseId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrgLicenseId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("IsTrial")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public bool IsTrial { get; set; }

        //Parameter for License	
        [StoredProcAttributes.Name("LicenseTypeId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? LicenseTypeId { get; set; }

        [StoredProcAttributes.Name("NumberOfPlayers")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? NumberOfPlayers { get; set; }

        [StoredProcAttributes.Name("NumberOfPlayerLicense")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? NumberOfPlayerLicense { get; set; }

        [StoredProcAttributes.Name("IsPaymentusingPPN")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? IsPaymentusingPPN { get; set; }

        [StoredProcAttributes.Name("IsDirectDeposit")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? IsDirectDeposit { get; set; }

        [StoredProcAttributes.Name("PaymentFrequency")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PaymentFrequency { get; set; }

        [StoredProcAttributes.Name("PPNPackageIds")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PPNPackageIds { get; set; }

        [StoredProcAttributes.Name("LicenseAmount")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        public decimal? LicenseAmount { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("IsSystemUser")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool IsSystemUser { get; set; }

        //[StoredProcAttributes.Name("ChargePerPlayer")]
        //[StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        //public bool? ChargePerPlayer { get; set; }

        //[StoredProcAttributes.Name("WithUnlimitedStorage")]
        //[StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        //public bool? WithUnlimitedStorage { get; set; }


        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(8000)]
        public string MsgText { get; set; }


        [StoredProcAttributes.Name("ReturnPrimaryId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryId { get; set; }
    }



    public partial class OrganizationLicenseUpdateInputModel
    {

        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }


        [StoredProcAttributes.Name("OrgLicenseId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrgLicenseId { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }

        [StoredProcAttributes.Name("IsTrial")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public bool IsTrial { get; set; }

        //Parameter for License	
        [StoredProcAttributes.Name("LicenseTypeId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? LicenseTypeId { get; set; }

        [StoredProcAttributes.Name("NumberOfPlayers")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? NumberOfPlayers { get; set; }

        [StoredProcAttributes.Name("NumberOfPlayerLicense")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? NumberOfPlayerLicense { get; set; }

        [StoredProcAttributes.Name("IsPaymentusingPPN")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? IsPaymentusingPPN { get; set; }

        [StoredProcAttributes.Name("IsDirectDeposit")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? IsDirectDeposit { get; set; }

        [StoredProcAttributes.Name("PaymentFrequency")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PaymentFrequency { get; set; }

        [StoredProcAttributes.Name("PPNPackageIds")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PPNPackageIds { get; set; }

        [StoredProcAttributes.Name("LicenseAmount")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        public decimal? LicenseAmount { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("IsSystemUser")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool IsSystemUser { get; set; }

        [StoredProcAttributes.Name("ChargePerPlayer")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? ChargePerPlayer { get; set; }

        [StoredProcAttributes.Name("WithUnlimitedStorage")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? WithUnlimitedStorage { get; set; }


        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(8000)]
        public string MsgText { get; set; }


        [StoredProcAttributes.Name("ReturnPrimaryId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryId { get; set; }
    }




    public partial class OrganizationLicenseAdvanceUpdateInputModel
    {

        [StoredProcAttributes.Name("OrgLicenseAdvanceId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrgLicenseAdvanceId { get; set; }

        [StoredProcAttributes.Name("ActionType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string ActionType { get; set; }


        [StoredProcAttributes.Name("OrgLicenseId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrgLicenseId { get; set; }

        //Parameter for License	
        [StoredProcAttributes.Name("LicenseTypeId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? LicenseTypeId { get; set; }

        [StoredProcAttributes.Name("NumberOfPlayers")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? NumberOfPlayers { get; set; }

        [StoredProcAttributes.Name("NumberOfPlayerLicense")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? NumberOfPlayerLicense { get; set; }

        [StoredProcAttributes.Name("IsPaymentusingPPN")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? IsPaymentusingPPN { get; set; }

        [StoredProcAttributes.Name("IsDirectDeposit")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? IsDirectDeposit { get; set; }

        [StoredProcAttributes.Name("PaymentFrequency")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PaymentFrequency { get; set; }

        [StoredProcAttributes.Name("PPNPackageIds")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PPNPackageIds { get; set; }

        [StoredProcAttributes.Name("LicenseAmount")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        public decimal? LicenseAmount { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("IsSystemUser")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool IsSystemUser { get; set; }
        
        [StoredProcAttributes.Name("EffectiveDate")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.DateTime)]
        public DateTime EffectiveDate { get; set; }

        [StoredProcAttributes.Name("ChargePerPlayer")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? ChargePerPlayer { get; set; }


        [StoredProcAttributes.Name("WithUnlimitedStorage")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? WithUnlimitedStorage { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(8000)]
        public string MsgText { get; set; }
        
        [StoredProcAttributes.Name("ReturnPrimaryId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string ReturnPrimaryId { get; set; }


        [StoredProcAttributes.Name("BillId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(25)]
        public string BillId { get; set; }
        
    }


    public partial class OrganizationSetupWizard
    {
        [StoredProcAttributes.Name("OrganizationName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string OrganizationName { get; set; }

        [StoredProcAttributes.Name("OrgEmailAddress")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string OrgEmailAddress { get; set; }

        [StoredProcAttributes.Name("OrganizationTypeId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationTypeId { get; set; }

        [StoredProcAttributes.Name("OrgSportsId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrgSportsId { get; set; }

        [StoredProcAttributes.Name("Website")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Website { get; set; }


        [StoredProcAttributes.Name("OrgAddress1")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string OrgAddress1 { get; set; }

        [StoredProcAttributes.Name("OrgAddress2")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string OrgAddress2 { get; set; }

        [StoredProcAttributes.Name("OrgCity")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string OrgCity { get; set; }

        [StoredProcAttributes.Name("OrgStateId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrgStateId { get; set; }

        [StoredProcAttributes.Name("OrgCountryId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrgCountryId { get; set; }

        [StoredProcAttributes.Name("OrgZipCode")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string OrgZipCode { get; set; }

        [StoredProcAttributes.Name("GoverningOrganization")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string GoverningOrganization { get; set; }

        [StoredProcAttributes.Name("League")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string League { get; set; }

        [StoredProcAttributes.Name("PPNDomain")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PPNDomain { get; set; }

        [StoredProcAttributes.Name("ParentId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? ParentId { get; set; }

        //Parameter for Bank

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

        [StoredProcAttributes.Name("BankAddress")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string BankAddress { get; set; }


        [StoredProcAttributes.Name("BillingFirstName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string BillingFirstName { get; set; }


        [StoredProcAttributes.Name("BillingLastName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string BillingLastName { get; set; }

        [StoredProcAttributes.Name("BillingApartmentSuite")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string BillingApartmentSuite { get; set; }


        [StoredProcAttributes.Name("BillingCountryId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? BillingCountryId { get; set; }

        [StoredProcAttributes.Name("BillingStateId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? BillingStateId { get; set; }

        [StoredProcAttributes.Name("BillingCity")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string BillingCity { get; set; }

        [StoredProcAttributes.Name("BillingZipCode")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string BillingZipCode { get; set; }


        [StoredProcAttributes.Name("BillingAddressType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? BillingAddressType { get; set; }

        // parameter for Mailing address

        [StoredProcAttributes.Name("MailingAddressType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? MailingAddressType { get; set; }

        [StoredProcAttributes.Name("MailingAddress1")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string MailingAddress1 { get; set; }
        [StoredProcAttributes.Name("MailingAddress2")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string MailingAddress2 { get; set; }

        [StoredProcAttributes.Name("MailingCity")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string MailingCity { get; set; }

        [StoredProcAttributes.Name("MailingCountryId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? MailingCountryId { get; set; }

        [StoredProcAttributes.Name("MailingStateId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? MailingStateId { get; set; }

        [StoredProcAttributes.Name("MailingZipCode")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string MailingZipCode { get; set; }

        [StoredProcAttributes.Name("MailingApartmentSuite")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string MailingApartmentSuite { get; set; }

        //Parameter for License	
        [StoredProcAttributes.Name("LicenseTypeId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? LicenseTypeId { get; set; }

        [StoredProcAttributes.Name("NumberOfPlayers")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? NumberOfPlayers { get; set; }

        [StoredProcAttributes.Name("NumberOfTeamLicense")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? NumberOfTeamLicense { get; set; }

        [StoredProcAttributes.Name("IsTeamLicense")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? IsTeamLicense { get; set; }

        [StoredProcAttributes.Name("IsPaymentusingPPN")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? IsPaymentusingPPN { get; set; }

        [StoredProcAttributes.Name("IsDirectDeposit")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? IsDirectDeposit { get; set; }

        [StoredProcAttributes.Name("PaymentFrequency")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PaymentFrequency { get; set; }

        [StoredProcAttributes.Name("PPNPackageIds")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string PPNPackageIds { get; set; }

        [StoredProcAttributes.Name("IsTrial")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? IsTrial { get; set; }

        [StoredProcAttributes.Name("LicenseAmount")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Decimal)]
        public decimal? LicenseAmount { get; set; }


        [StoredProcAttributes.Name("TimeZone")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string TimeZone { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? RequestingUserId { get; set; }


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


        [StoredProcAttributes.Name("ReturnPrimaryId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        public int? ReturnPrimaryId { get; set; }

        [StoredProcAttributes.Name("ReturnBillingAddressId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        public int? ReturnBillingAddressId { get; set; }
    }


    public partial class OrgAccessToken_SpUpdateModel
    {
        [StoredProcAttributes.Name("OrgAccessTokenId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrgAccessTokenId { get; set; }

        [StoredProcAttributes.Name("TokenGUID")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string TokenGUID { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("IPAddress")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string IPAddress { get; set; }

        [StoredProcAttributes.Name("DomainName")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string DomainName { get; set; }

        [StoredProcAttributes.Name("Remarks")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        public string Remarks { get; set; }

        [StoredProcAttributes.Name("IsActive")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? IsActive { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("MsgType")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(20)]
        public string MsgType { get; set; }

        [StoredProcAttributes.Name("MsgText")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(200)]
        public string MsgText { get; set; }

        [StoredProcAttributes.Name("ReturnPrimaryId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.VarChar)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        [StoredProcAttributes.Size(10)]
        public string ReturnPrimaryID { get; set; }

    }

    public partial class OrgAccessToken_GetModel
    {
        public int? OrgAccessTokenId { get; set; }
        public string TokenGUID { get; set; }
        public string IpAddress { get; set; }
        public string DomainName { get; set; }
        public bool IsActive { get; set; }
    }

    public partial class OrgTokenValidate_GetModel
    {
        public int OrganizationId { get; set; }
        public int OwnerUserId { get; set; }
    }


    public partial class OrgGetAllWithAdminPermissionModel
    {
        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? OrganizationId { get; set; }



        [StoredProcAttributes.Name("SameSportsOnly")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Bit)]
        public bool? SameSportsOnly { get; set; }


        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? RequestingUserId { get; set; }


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


    public partial class OrgWithAdminPermissionModel
    {
        public int OrganizationId { get; set; }
        public string OrganizationName { get; set; }
    }

    public class AssignTeamLiceseToCoachViewModel
    {
        [Required]
        // This is the userid of coach that is assigned certain number of team license by the owner of the organization
        public int CoachUserId { get; set; }
        [Required]
        public int NumberOfTeamLicense { get; set; }
        [Required]
        public int OrganizationId { get; set; }

    }

    public partial class AssignTeamLiceseToCoachInputModel
    {
        [StoredProcAttributes.Name("CoachUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int CoachUserId { get; set; }
        
        [StoredProcAttributes.Name("NumberOfTeamLicense")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int NumberOfTeamLicense { get; set; }

        [StoredProcAttributes.Name("OrganizationId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int OrganizationId { get; set; }

        [StoredProcAttributes.Name("RequestingUserId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        public int? RequestingUserId { get; set; }

        [StoredProcAttributes.Name("ReturnTeamLicenseDetailId")]
        [StoredProcAttributes.ParameterType(System.Data.SqlDbType.Int)]
        [StoredProcAttributes.Direction(System.Data.ParameterDirection.Output)]
        public int ReturnTeamLicenseDetailId { get; set; }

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
