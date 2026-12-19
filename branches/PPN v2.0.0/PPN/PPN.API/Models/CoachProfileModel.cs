using System;
using System.ComponentModel.DataAnnotations;
using PPN.API.Helper;
using PPN.API.ModelValidation;

namespace PPN.API.Models
{
    public class CoachUserAvailabilityModel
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
       // public string AvailState { get; set; }
       // public string 
    }
   






    public class CoachPersonalProfileModel
    {
        [Required]
        public string FirstName { get; set; }
        [Required]
        public string LastName { get; set; }
        //[Required]
        //public string Biography { get; set; }
        [Required]
        public DateTime? DateOfBirth { get; set; }
        [Required]
        public string Gender { get; set; }
        [Required]
        public int? Ethnicity { get; set; }
        public string Email { get; set; }
        public string SSNumber { get; set; }
        //[Required]
        //public string MaritalStatus { get; set; }
        public string UserProfileImage { get; set; }
        public Int16 Availability { get; set; }
        public string AvailableState { get; set; }
        public string UnAvailabilityNote { get; set; }
        [Required]
        public int? SportsId { get; set; }
    }

    public class CompulsoryCoachProfileModel
    {
        [Required(ErrorMessage = "First Name is Required")]
        [Display(Name = "First Name")]
        public string FirstName { get; set; }
        [Required(ErrorMessage = "Last Name is Required")]
        [Display(Name = "Last Name")]
        public string LastName { get; set; }

        [Display(Name = "Date Of Birth")]
        [Required(ErrorMessage = "Date Of Birth is Required")]
       // [MinimumAge(16, ErrorMessage = "{0} is invalid. Age should be 16 or more.")]
        [MaximumAge(100, ErrorMessage = "{0} is invalid. Maximum age should be 100.")]
        public DateTime? DateOfBirth { get; set; }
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
        [Display(Name = "Sports")]
        public int? SportsId { get; set; }
        public int? HeightFeet { get; set; }
        public int? HeightInch { get; set; }
        public decimal? Weight { get; set; }
        public int? WeightUnit { get; set; }
        public string WeightUnitShortName { get; set; }
        public string WeightUnitName { get; set; }
        public int? DailyCalorieTarget { get; set; }

        [Display(Name = "Phone Number")]
        [Required(ErrorMessage = "Phone Number is Required")]
        public string PhoneNumber { get; set; }

        public string CellNumber { get; set; }
        public bool? IsPaidMember { get; set; }

        public CoachUserAvailabilityModel UserAbsence { get; set; }
    }

    public class CoachUserAddressModel
    {
        public int AddressId { get; set; }

        public string PhoneNumber { get; set; }
        public string Email { get; set; }

         [Required]
        public string FirstName { get; set; }
         [Required]
        public string LastName { get; set; }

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

        public string AddressType { get { return Enum.GetName(typeof(CommonEnums.AddressType), AddressTypeId); } }

        public string CountryName { get; set; }

        public string StateName { get; set; }
        public int? OrganizationId { get; set; }
    }

    public class CoachFamilyInfoModel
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

        [Required]
        [Display(Name = "Address line")]
        public string Address1 { get; set; }

        public string Address2 { get; set; }

        [Required]
        public string City { get; set; }

        [Required]
        [Display(Name = "Country")]
        public int CountryId { get; set; }

        public string CountryName { get; set; }
        [Display(Name = "State/Region")]
        public int? StateId { get; set; }

        public string StateName { get; set; }

        [Required]
        //[RegularExpression("^[0-9]{5}$", ErrorMessage = "Invalid format. Zip should be a 5 digit number.")]
        [Display(Name = "Zip")]
        public string ZipCode { get; set; }
    }

    public class CoachAcademicInfoModel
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
        [RegularExpression(@"[\d]{1,4}([.,][\d]{1,2})?", ErrorMessage = "SAT Score should be at most 4 digit integer with optional 2 digit after decimal.")]
        [Display(Name = "SAT Score")]
        public decimal? SATScore { get; set; }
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
        public decimal? ClassRank { get; set; }
        public string Acheivement { get; set; }
        [Display(Name = "Extra Activity")]
        public string ExtraActivity { get; set; }
        public string Volunteer { get; set; }
        [Required]
        [Display(Name = "Visibility")]
        public int? VisibilityMode { get; set; }
        public string VisibilityName
        {
            get
            {
                if (VisibilityMode != null)
                {
                    return UtilityHelpers.GetEnumDescription((CommonEnums.VisibilityMode)VisibilityMode);
                }
                return string.Empty;
            }
        }
        public string PhoneNumber { get; set; }
        //[Required]
        [Display(Name = "Address line")]
        public string Address1 { get; set; }
        public string Address2 { get; set; }
        //[Required]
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
    }

    public class CoachPreviousTeamModel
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
        [Display(Name = "Visibility")]
        public int? VisibilityMode { get; set; }
        public string VisibilityName
        {
            get
            {
                if (VisibilityMode != null)
                {
                    return UtilityHelpers.GetEnumDescription((CommonEnums.VisibilityMode)VisibilityMode);
                }
                return string.Empty;
            }
        }
        [Display(Name = "Age Level")]
        public int? AgeLevelId { get; set; }
        public string AgeLevelName { get; set; }
        [Display(Name = "Team Skill Level")]
        public int? TeamSkillLevelId { get; set; }
        public string TeamSkillLevelName { get; set; }
    }

    public class CoachUploadDocumentModel
    {
        public int UserDocId { get; set; }
        [Required]
        public int DocTypeId { get; set; }
        [Required]
        public string DocName { get; set; }
        public int[] DocSharedOrgs { get; set; }
    }
    public class CoachUserDocumentModel
    {
        public int UserDocId { get; set; }
        public int DocTypeId { get; set; }
        public string DocumentTypeName { get; set; }
        public string DocName { get; set; }
        public string DocumentPath { get; set; }
        public string FileType { get; set; }
        public string ThumbImagePath { get; set; }
        public string FileName { get; set; }
        public int[] DocSharedOrgs { get; set; }
        public string DocSharedOrgNames { get; set; }
        public bool? IsSystemDoc { get; set; }
    }

    public class CoachUserBasicBiometricsModel
    {
        public decimal Height { get; set; }
        public decimal Weight { get; set; }
        public int HeightUnit { get; set; }
        public int WeightUnit { get; set; }
        public int DailyCalorieTarget { get; set; }
    }

    public class CoachSportsInfoModel
    {
        [Required]
        [MaxLength(25000, ErrorMessage = "The field Biography must be of maximum length '25000'.")]
        public string Biography { get; set; }
        [Required]
        public int SportId { get; set; }
        public string SportName { get; set; }
    }

    public class MyTeamUpdateModel
    {
        public int SeasonTeamId { get; set; }
        public string MemberType { get; set; }
        public int? JerseyNumber { get; set; }
    }

    public class SeasonTeamJerseyUpdateModel
    {
        [Required]
        public int PlayerId { get; set; }
        [Required]
        public int SeasonTeamId { get; set; }
        [Required]
        public int JerseyNumber { get; set; }
        [Required]
        public int OrganizationId { get; set; }
       
    }

}