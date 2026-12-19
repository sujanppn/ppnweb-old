using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using PPN.API.Helper;
using PPN.Entities.StoredProcedures.Models.User;

namespace PPN.API.Models
{
    public class UserAvailabilityAvailableModel
    {
        [Required]
        [Display(Name = "Available Date")]
        public DateTime? AvailableDate { get; set; }
        public int? SportsId { get; set; }
        public int? UserUnavailableId { get; set; }
        public int? OrganizationId { get; set; }
        public string UserTimezone { get; set; }
        public int? UserId { get; set; }
    }
    public class PlayerOrganizationAndTeamGetInputViewModel
    {
        public int? UserId { get; set; }
        public int? SportsId { get; set; }
        public int? OrganizationId { get; set; }
    }
    public class UserAvailabilityModel
    {
        [Required(ErrorMessage = "Available state is required.")]
        public Int16? AvailabilityId { get; set; }
        public string Note { get; set; }
        [Required]
        [Display(Name = "Start Date")]
        public DateTime? StartDate { get; set; }
        [Required]
        [Display(Name = "End Date")]
        public DateTime? EndDate { get; set; }
        public int? OrgId { get; set; }
        public int? SportsId { get; set; }
        public int? InjuryStatusId { get; set; }
        public int? InjuryTypeId { get; set; }
        public string UserTimezone { get; set; }
        public int? UserId { get; set; }
    }

    public class PublicProfileSaveModel
    {
        [Required]
        public int? OrgId { get; set; }

        [Required]
        public int? UserId { get; set; }

        [Required(ErrorMessage = "First Name is Required")]
        public string FirstName { get; set; }

        [Required(ErrorMessage = "Last Name is Required")]
        public string LastName { get; set; }
        //[Required]
        //public string Biography { get; set; }

        [Display(Name = "Date Of Birth")]
        [Required(ErrorMessage = "{0} is Required")]
        public DateTime? DateOfBirth { get; set; }

       // [Required]
        public int? HeightFeet { get; set; }
        public int? HeightInch { get; set; }
        //[Required]
        public decimal? Weight { get; set; }

        [Display(Name = "Phone Number")]
        [Required(ErrorMessage = "Phone Number is Required")]
        public string PhoneNumber { get; set; }
        public Int16? HighSchoolGraduation { get; set; }
        public string UserProfileImage { get; set; }
        public string NCAANumber { get; set; }
        public string FacebookURL { get; set; }
        public string InstagramURL { get; set; }
        public string TwitterURL { get; set; }
        public bool? DontSendEmail { get; set; }

    }
    public class CompulsoryProfileModel
    {
        [Required(ErrorMessage = "First Name is Required")]
        public string FirstName { get; set; }

        [Required(ErrorMessage = "Last Name is Required")]
        public string LastName { get; set; }
        //[Required]
        //public string Biography { get; set; }

        [Display(Name = "Date Of Birth")]
        [Required(ErrorMessage = "{0} is Required")]
        //   [MinimumAge(4, ErrorMessage = "{0} is invalid. Age should be 4 or more.")]
        //  [MaximumAge(100, ErrorMessage = "{0} is invalid. Maximum age should be 100.")]

        //[DisplayName("Date Of Birth")]
        //[Required]
        //[AgeRange(4, 100, ErrorMessage = "Your age must be between {1}-{2} in {0}")]
        public DateTime? DateOfBirth { get; set; }

        //[DisplayName("Date Of Birth 2")]
        //[Required]
        //[AgeRange(4, 100, ErrorMessage = "Your age must be between {1}-{2} in {0}")]
        //public DateTime DateOfBirth2 { get; set; }

        [Required]
        public string Gender { get; set; }

        public int? Ethnicity { get; set; }
        [DataType(DataType.EmailAddress)]
        [EmailAddress]
        public string Email { get; set; }
        public string SSNumber { get; set; }
        //[Required]
        //public string MaritalStatus { get; set; }
        public bool? RemoveProfileImage { get; set; }
        public string UserProfileImage { get; set; }
        // [Required]
        //public Int16? Availability { get; set; }
        public string AvailableState { get; set; }
        public string UnAvailabilityNote { get; set; }
        [Required]
        public int? SportsId { get; set; }
        [Required]
        public int? HeightFeet { get; set; }
        public int? HeightInch { get; set; }
        [Required]
        public decimal? Weight { get; set; }
        [Required]
        public int? WeightUnit { get; set; }
        public string WeightUnitShortName { get; set; }
        public string WeightUnitName { get; set; }

        //  [Required]
        public int? DailyCalorieTarget { get; set; }

        [Display(Name = "Phone Number")]
        [Required(ErrorMessage = "Phone Number is Required")]
        public string PhoneNumber { get; set; }
        public string CellNumber { get; set; }
        //public string ParentEmail1 { get; set; }
        //public string ParentEmail2 { get; set; }

        public Int16? HighSchoolGraduation { get; set; }
        public UserAvailabilityModel UserAbsence { get; set; }
        public bool? HasProfileVideoPath { get; set; }
        public string ProfileVideoURL { get; set; }
        public int? CountryId { get; set; }
        public int? StateId { get; set; }
        public string StateName { get; set; }
        public string City { get; set; }
        public bool? IsPaidMember { get; set; }
        public List<GuardianModel> Guardians { get; set; }

        public int? UserId { get; set; }
        public string NCAANumber { get; set; }
        public string FacebookURL { get; set; }
        public string InstagramURL { get; set; }
        public string TwitterURL { get; set; }
        public string LacrosseNumber { get; set; }
        public bool? ShowEvaluation { get; set; }
    }

    public class UserAddressSelectGetInputModel
    {
        public int? OrgId { get; set; }
        public int? UserId { get; set; }
        public Guid? UserGuid { get; set; }
        public int? AddressType { get; set; }
        public bool? BillingOnly { get; set; }
    }

    public class OrgIdUserIdModel
    {
        public int? OrgId { get; set; }
        public int? UserId { get; set; }
        public Guid? UserGuid { get; set; }
    }

    public class UserAddressModel
    {

        [Required]
        [Display(Name = "First Name")]
        public string FirstName { get; set; }
        [Required]
        [Display(Name = "Last Name")]
        public string LastName { get; set; }

        // [RegularExpression(@"^([\w\.\-]+)@([\w\-]+)((\.(\w){2,3})+)$")]
        [Required]
        [Display(Name = "Email address")]
        public string Email { get; set; }
        public int AddressId { get; set; }
        public string PhoneNumber { get; set; }
        [Required]
        [Display(Name = "Address line")]
        public string StreetAddress { get; set; }
        public string StreetNumber { get; set; }
        public string ApartmentSuite { get; set; }
        [Required]
        public string City { get; set; }
        [Required]
        public int Country { get; set; }
        public int? StateProvince { get; set; }
        [Required]
       // [RegularExpression("^[0-9]{5}$", ErrorMessage = "Invalid format. Zip should be a 5 digit number.")]
        [Display(Name = "Zip")]
        public string ZipPostalCode { get; set; }
        public int? AddressTypeId { get; set; }
        public string AddressType
        {
            get
            {
                var addressTypeId = AddressTypeId;
                return addressTypeId != null ? Enum.GetName(typeof(CommonEnums.AddressType), addressTypeId) : "";
            }
        }
        public string CountryName { get; set; }
        public string StateName { get; set; }
        public int? UserId { get; set; }
        public int? OrgId { get; set; }
    }

    public class FamilyInfoModel
    {
        public int FamilyInfoId { get; set; }

        [Required]
        [Display(Name = "First Name")]
        public string FirstName { get; set; }

        [Required]
        [Display(Name = "Last Name")]
        public string LastName { get; set; }

        [Required]
        [DataType(DataType.EmailAddress)]
        [EmailAddress]
        public string Email { get; set; }
        public string CellNumber { get; set; }
        [Required]
        [Display(Name = "Relationship")]
        public int RelationId { get; set; }

        public string Relation { get; set; }

        public int EmergencyPriority { get; set; }
        [Display(Name = "Emergency Contact")]
        public bool? IsEmergencyContact { get; set; }

        public string PhoneNumber { get; set; }


        [Display(Name = "Address line")]
        public string Address1 { get; set; }

        public string Address2 { get; set; }


        public string City { get; set; }


        [Display(Name = "Country")]
        public int CountryId { get; set; }

        public string CountryName { get; set; }
        [Display(Name = "State/Region")]
        public int? StateId { get; set; }
        public string StateName { get; set; }

        [Display(Name = "Zip")]
        public string ZipCode { get; set; }

        public bool? UseAsGuardian { get; set; }
        public bool? AllowManageProfile { get; set; }
        public bool? ReceiveNotification { get; set; }
        public int? UserId { get; set; }
        public int? OrgId { get; set; }
    }

    public class AcademicInfoModel
    {
        public int AcademicInfoId { get; set; }
        [Required]
        [Display(Name = "School Name")]
        public string InstitutionName { get; set; }
        [Required]
        [Display(Name = "School Type")]
        public string InstitutionType { get; set; }
        public string Major { get; set; }
        [Required]
        [Display(Name = "Graduation Year")]
        public Int16? CompletedYear { get; set; }
        public string Counselor { get; set; }
        [Display(Name = "Counselor Phone Number")]
        public string CounselorPhoneNumber { get; set; }
        [DataType(DataType.EmailAddress)]
        [EmailAddress]
        [Display(Name = "Counselor Email")]
        public string CounselorEmail { get; set; }
        [RegularExpression(@"[\d]{1,2}([.,][\d]{1,2})?", ErrorMessage = "GPA should be at most 2 digit integer with optional 2 digit after decimal.")]
        public decimal? GPA { get; set; }
        [Range(0, 2400, ErrorMessage = "{0} must be between {1} and {2}.")]
        [RegularExpression(@"[\d]{1,4}([.,][\d]{1,2})?", ErrorMessage = "SAT Score should be at most 4 digit integer with optional 2 digit after decimal.")]
        [Display(Name = "SAT Score")]
        public decimal? SATScore { get; set; }
        [Range(0, 36, ErrorMessage = "{0} must be between {1} and {2}.")]
        [RegularExpression(@"[\d]{1,2}([.,][\d]{1,2})?", ErrorMessage = "ACT Score should be at most 2 digit integer with optional 2 digit after decimal.")]
        [Display(Name = "ACT Score")]
        public decimal? ACTScore { get; set; }
        [RegularExpression(@"[\d]{1,3}([.,][\d]{1,2})?", ErrorMessage = "Starr should be at most 3 digit integer with optional 2 digit after decimal.")]
        [Display(Name = "School Starr Type")]
        public decimal? Starr { get; set; }
        [Display(Name = "Class Rank")]
        [DataType(DataType.Text)]
        [RegularExpression(@"\d{0,2}", ErrorMessage = "Class Rank should be at most 2 digit integer value.")]
        //[Range(typeof(decimal), "1", "99",ErrorMessage="Class rank should be between 1 and 99")]
        public string ClassRank { get; set; }
        public string Acheivement { get; set; }
        [Display(Name = "Extra Activity")]
        public string ExtraActivity { get; set; }
        public string Volunteer { get; set; }
        //[Required]
        [Display(Name = "Visibility")]
        public int? VisibilityMode { get; set; }
        public string VisibilityName
        {
            get
            {
                return VisibilityMode != null ? UtilityHelpers.GetEnumDescription((CommonEnums.VisibilityMode)VisibilityMode) : string.Empty;
            }
        }
        public string PhoneNumber { get; set; }
        //[Required]
        [Display(Name = "Address line")]
        public string Address1 { get; set; }
        public string Address2 { get; set; }
        [Required]
        public string City { get; set; }
        //[Required]
        [Display(Name = "Country")]
        public int? CountryId { get; set; }
        public string CountryName { get; set; }
        public int? StateId { get; set; }
        public string StateName { get; set; }
        //[Required]
      //  [RegularExpression("^[0-9]{5}$", ErrorMessage = "Invalid format. Zip should be a 5 digit number.")]
        [Display(Name = "Zip")]
        public string ZipCode { get; set; }

        public int? OrgId { get; set; }
        public int? UserId { get; set; }
    }

    public class UserDocParmsModel
    {
        public int? UserId { get; set; }
        public int? PageNumber { get; set; }
        public int? PageSize { get; set; }
        public bool ShowAll { get; set; }
    }

    public class PreviousTeamModel
    {
        public int PreviousTeamId { get; set; }
        [Required]
        [Display(Name = "Organization Name")]
        public string OrganizationName { get; set; }
        [Required]
        public int PrevSportsId { get; set; }
        public string PrevSportsName { get; set; }
        [Required]
        [Display(Name = "Previous Team Name")]
        public string PrevTeamName { get; set; }
        [Required]
        [Display(Name = "Coach's Name")]
        public string PrevCoachName { get; set; }
        [Display(Name = "Cell Number")]
        public string CoachPhoneNumber { get; set; }
        [Display(Name = "Previous Position")]
        public string PrevPositionName { get; set; }
        public int[] PrevPositionIds { get; set; }
        [Display(Name = "Age Level")]
        public int? AgeLevelId { get; set; }
        public string AgeLevelName { get; set; }
        [Display(Name = "Team Skill Level")]
        public int? TeamSkillLevelId { get; set; }
        public string TeamSkillLevelName { get; set; }
        [Display(Name = "Visibility")]
        public int? VisibilityMode { get; set; }
        public string VisibilityName
        {
            get
            {
                return VisibilityMode != null ? UtilityHelpers.GetEnumDescription((CommonEnums.VisibilityMode)VisibilityMode) : "";
            }
        }

        public int? UserId { get; set; }
    }

    public class CollegeChoiceModel
    {
        public int CollegeChoiceId { get; set; }
        [Required]
        public string CollegeName { get; set; }
        [Required]
        public string MajorSubject { get; set; }
        public decimal? FinancialAid { get; set; }
        public int CollegePriority { get; set; }
        public int? VisibilityMode { get; set; }
        public string VisibilityName
        {
            get
            {
                return VisibilityMode != null ? UtilityHelpers.GetEnumDescription((CommonEnums.VisibilityMode)VisibilityMode) : string.Empty;
            }
        }
        public int? UserId { get; set; }
    }

    public class UserAgentModel
    {
        public int AgentId { get; set; }
        [Required]
        public string AgentCompany { get; set; }
        [Required]
        [Display(Name = "First Name")]
        public string AgentFirstName { get; set; }
        [Required]
        [Display(Name = "Last Name")]
        public string AgentLastName { get; set; }
        //[RegularExpression(@"[\w-]+@([\w-]+\.)+[\w-]+", ErrorMessage = "Invalid email format")]
        [DataType(DataType.EmailAddress)]
        [EmailAddress]
        public string Email { get; set; }
        public string CellNumber { get; set; }
        public string PhoneNumber { get; set; }
        public bool IsCurrentAgent { get; set; }
        public int? VisibilityMode { get; set; }
        public string VisibilityName
        {
            get
            {
                return VisibilityMode != null ? UtilityHelpers.GetEnumDescription((CommonEnums.VisibilityMode)VisibilityMode) : string.Empty;
            }
        }

        //VisibilityName = UtilityHelpers.GetEnumDescription((CommonEnums.VisibilityMode)x.VisibilityMode),
        //public DateTime ContractDate { get; set; }
        //public DateTime ExpirationDate { get; set; }
        //public decimal Years { get; set; }
        //public string Value { get; set; }
        [Required]
        [Display(Name = "Address line")]
        public string Address1 { get; set; }
        public string Address2 { get; set; }
        [Required]
        public string City { get; set; }
        [Required]
        public int CountryId { get; set; }
        public string CountryName { get; set; }
        public int? StateId { get; set; }
        public string StateName { get; set; }
        [Required]
        [Display(Name = "Zip")]
     //   [RegularExpression("^[0-9]{5}$", ErrorMessage = "Invalid format. Zip should be a 5 digit number.")]
        public string ZipCode { get; set; }
        public int? UserId { get; set; }
    }

    public class UploadDocumentModel
    {
        public int UserDocId { get; set; }
        [Required]
        public int? DocTypeId { get; set; }
        [Required]
        public string DocName { get; set; }
        public int[] DocSharedOrgs { get; set; }
        //public int VisibilityMode { get; set; }

        public int? UserId { get; set; }

        public string DocTypeName { get; set; }

        public int PreviousDocTypeId { get; set; }
        public bool? ShareWithRecCoach { get; set; }
    }
    public class UserDocumentModel
    {
        public int UserDocId { get; set; }
        public int DocTypeId { get; set; }
        public string DocumentTypeName { get; set; }
        public string DocName { get; set; }
        public string DocumentPath { get; set; }
        public string FileType { get; set; }
        public string ThumbImagePath { get; set; }
        public Guid? DocumentGUID { get; set; }
        //public Nullable<int> VisibilityMode { get; set; }
        //public string VisibilityName
        //{
        //    get { return UtilityHelpers.GetEnumDescription((CommonEnums.VisibilityMode)this.VisibilityMode); }
        //}

        public string FileName { get; set; }
        public int[] DocSharedOrgs { get; set; }
        public string DocSharedOrgNames { get; set; }
        public bool? IsSystemDoc { get; set; }
        public bool? ShareWithRecCoach { get; set; }
    }

    public class UserBasicBiometricsModel
    {
        public decimal Height { get; set; }
        public decimal Weight { get; set; }
        public int HeightUnit { get; set; }
        public int WeightUnit { get; set; }
        public int DailyCalorieTarget { get; set; }
    }

    public class PlayerPositionModel
    {
        [Required]
        [Display(Name = "Player position")]
        public List<int> PlayerPositionIds { get; set; }            // This is for primary position
        public List<int> PlayerPositionIdsSecondary { get; set; }   // This is for secondary position
        public List<int> HitterTypeIds { get; set; }
        [MaxLength(25000, ErrorMessage = "The field Biography must be of maximum length '25000'.")]
        public string Biography { get; set; }
        [Required]
        [Display(Name = "Sports")]
        public int? SportId { get; set; }
        [Range(1950, 2099)]
        [Display(Name = "Draft Year")]
        public Int16? DraftYear { get; set; }
        public string DraftLeague { get; set; }
        public int? DraftPosition { get; set; }
        public string DraftTeam { get; set; }
        public int? UserId { get; set; }
        public string PreferredJerseyNumber { get; set; }
        [NotMapped]
        public List<DominantSideModel> PlayerDominantSides { get; set; }

        public int? OrgId { get; set; }
    }

    public class DominantSideModel
    {
        public int DominantPlaceId { get; set; }
        public string DominantPlaceName { get; set; }
        public string DominantType { get; set; }
    }


    public class SportsInfoModel
    {
        public List<int> PlayerPositionIds { get; set; }            // This will behave as Primary Position Id
        public List<string> PlayerPositionNames { get; set; }       // This will behave as Primary Position Names

        public List<int> PlayerPositionIdsSecondary{ get; set; }
        public List<string> PlayerPositionNamesSecondary { get; set; }
        
        public List<int> HitterTypeIds { get; set; }
        public List<string> HitterTypeNames { get; set; }
        public List<DominantSideModel> PlayerDominantSides { get; set; }
        public string Biography { get; set; }
        public int SportId { get; set; }
        public string SportName { get; set; }
        public Int16 DraftYear { get; set; }
        public string DraftLeague { get; set; }
        public int DraftPosition { get; set; }
        public string DraftPositionName { get; set; }
        public string DraftTeam { get; set; }
        public string PreferredJerseyNumber { get; set; }
        public string CommittedCollegeUniversity { get; set; }
        public string CommittedCollegeUniversityStatus { get; set; }
    }

    public class KeyPairs
    {
        public int Key1 { get; set; }
        public int Key2 { get; set; }
        public int DisplayOrder { get; set; }
    }




}