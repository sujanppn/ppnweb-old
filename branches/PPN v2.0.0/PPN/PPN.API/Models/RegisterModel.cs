using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;
using PPN.API.Helper;

namespace PPN.API.Models
{
    public class ConfirmChangePasswordModel
    {
        [Required]
        //[StringLength(100, ErrorMessage = "The {0} must be at least {2} characters long.", MinimumLength = 6)]
        [DataType(DataType.Password)]
        public string OldPassword { get; set; }

        [Required]
        [StringLength(100, ErrorMessage = "The {0} must be at least {2} characters long.", MinimumLength = 6)]
        [DataType(DataType.Password)]
        public string NewPassword { get; set; }

        [Required]
        [DataType(DataType.Password)]
        [Display(Name = "Confirm password")]
        [Compare("NewPassword", ErrorMessage = "The new password and confirm password do not match.")]
        public string ConfirmPassword { get; set; }
    }

    public class ResendEmailVerificationModel
    {
        public string UserName { get; set; }
    }


    public class RegistrationUserAvailableModel
    {
        [Required]
        [StringLength(30, ErrorMessage = "The {0} must be {2} to {1} characters long.", MinimumLength = 3)]
        [RegularExpression("[A-Za-z0-9]*", ErrorMessage = "Username must be alphanumeric text and must not contain any space or special characters")]
        public string UserName { get; set; }

        [Required]
        [DataType(DataType.EmailAddress)]
        [EmailAddress]
        [Display(Name = "Email")]
        public string Email { get; set; }

        [Required]
        [StringLength(100, ErrorMessage = "The {0} must be at least {2} characters long.", MinimumLength = 6)]
        [DataType(DataType.Password)]
        [Display(Name = "Password")]
        public string Password { get; set; }

        [DataType(DataType.Password)]
        [Display(Name = "Confirm password")]
        [Compare("Password", ErrorMessage = "The password and confirmation password do not match.")]
        public string ConfirmPassword { get; set; }

    }

    public class RegistrationModel 
    {
        [Required]
        [StringLength(30, ErrorMessage = "The {0} must be {2} to {1} characters long.", MinimumLength = 3)]
        [RegularExpression("[A-Za-z0-9]*", ErrorMessage = "Username must be alphanumeric text and must not contain any space or special characters")]
        public string UserName { get; set; }

        //[Required]
        [Display(Name = "First Name")]
        public string FirstName { get; set; }

         [Display(Name = "Middle Name")]
        public string MiddleName { get; set; }

        [Display(Name = "Last Name")]
        public string LastName { get; set; }

        [Required]
        [DataType(DataType.EmailAddress)]
        [EmailAddress]
        [Display(Name = "Email")]
        public string Email { get; set; }

        [Required]
        [StringLength(100, ErrorMessage = "The {0} must be at least {2} characters long.", MinimumLength = 6)]
        [DataType(DataType.Password)]
        [Display(Name = "Password")]
        public string Password { get; set; }

        [DataType(DataType.Password)]
        [Display(Name = "Confirm password")]
        [Compare("Password", ErrorMessage = "The password and confirmation password do not match.")]
        public string ConfirmPassword { get; set; }

        [Required]
        [Display(Name = "Edition Type")]
        public int? EditionId { get; set; }

        [Required]
        [Display(Name = "Member Type")]
        public Int16? MemberType { get; set; }

        public string ReferenceFrom { get; set; }

        public bool ReceiveInfo { get; set; }

        public string RecaptchaResponse { get; set; }

        public Guid? JoinEventGuid { get; set; }
    }

    public class DuplicateUserModel
    {

        private string _email;

        public string Email
        {
            get { return CommonHelper.ObfuscateEmail(_email); }
            set { _email = value; }
        }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string ProfileImage { get; set; }
    }

    public class SavePlayerInfoModel
    {
        
        //public string UserName { get; set; }
        //public string FirstName { get; set; }
        //public string LastName { get; set; }
        //public DateTime? DateOfBirth { get; set; }
        //public string Gender { get; set; }
        //public int? SportsId { get; set; }
        //public int? HeightFeet { get; set; }
        //public int? HeightInch { get; set; }
        //public decimal? Weight { get; set; }
        //public Int16? HighSchoolGraduation { get; set; }
        //public string Email { get; set; }
        //public string Password { get; set; }
        //public string ConfirmPassword { get; set; }
        //public int? JoinOrgId { get; set; }

        [Required]
        [StringLength(30, ErrorMessage = "The {0} must be {2} to {1} characters long.", MinimumLength = 3)]
        [RegularExpression("[A-Za-z0-9]*", ErrorMessage = "Username must be alphanumeric text and must not contain any space or special characters")]
        public string UserName { get; set; }

        [Required(ErrorMessage = "First Name is Required")]
        public string FirstName { get; set; }

        [Required(ErrorMessage = "Last Name is Required")]
        public string LastName { get; set; }
        public string MiddleName { get; set; }

        [Required]
        [Display(Name = "Date Of Birth")]
        public DateTime? DateOfBirth { get; set; }
        [Required]
        public string Gender { get; set; }
       
        public int? Ethnicity { get; set; }
        public string SSNumber { get; set; }

        [Required]
        public int? SportsId { get; set; }

        [Required]
        [Display(Name = "Height Feet")]
        public int? HeightFeet { get; set; }

        [Display(Name = "Height Inch")]
        public int? HeightInch { get; set; }

        [Required]
        public decimal? Weight { get; set; }
        [Required]
        public int? WeightUnit { get; set; }
        //[Required]
        public int? DailyCalorieTarget { get; set; }
        [Display(Name = "High School Graduation")]
       
        public Int16? HighSchoolGraduation { get; set; }
        public string PhoneNumber { get; set; }
        public string CellNumber { get; set; }
        [Required]
        [DataType(DataType.EmailAddress)]
        [EmailAddress]
        [Display(Name = "Email")]
        public string Email { get; set; }

        [Required]
        [StringLength(16, MinimumLength = 6, ErrorMessage = "The password  must be between 6-12 characters long")]
        //[StringLength(16, ErrorMessage = "The {0} must be at least {2} characters long.")]
        [DataType(DataType.Password)]
        [Display(Name = "Password")]
        public string Password { get; set; }

        [DataType(DataType.Password)]
        [Display(Name = "Confirm password")]
        [Compare("Password", ErrorMessage = "The password and confirmation password do not match.")]
        public string ConfirmPassword { get; set; }

        [Required]
        [Display(Name = "Edition Type")]
        public int? EditionId { get; set; }

        [Required]
        [Display(Name = "Member Type")]
        public Int16? MemberType { get; set; }
        public string ReferenceFrom { get; set; }
        public string RecaptchaResponse { get; set; }
        public Guid? JoinEventGuid { get; set; }
        public int? JoinOrgId{ get; set; }
        public bool? ForceRegister { get; set; }
        public string TeamCode { get; set; }
        public int? JoinGroupId { get;set; }

        public string ExternalIdentifier { get; set; }
        public string ExternalAccessToken { get; set; }
        public string ProviderName { get; set; }
        public string ExternalEmail { get; set; }

        public int? SeasonId { get; set; }
    }


    public class RegistrationModelV2
    {
        [Required]
        [StringLength(30, ErrorMessage = "The {0} must be {2} to {1} characters long.", MinimumLength = 3)]
        [RegularExpression("[A-Za-z0-9]*", ErrorMessage = "Username must be alphanumeric text and must not contain any space or special characters")]
        public string UserName { get; set; }

        [Required(ErrorMessage = "First Name is Required")]
        public string FirstName { get; set; }

        [Required(ErrorMessage = "Last Name is Required")]
        public string LastName { get; set; }
        public string MiddleName { get; set; }

        [Required]
        [Display(Name = "Date Of Birth")]
        public DateTime? DateOfBirth { get; set; }
        [Required]
        public string Gender { get; set; }
       
        public int? Ethnicity { get; set; }
        public string SSNumber { get; set; }

        [Required]
        public int? SportsId { get; set; }
        //[Required]
        public int? HeightFeet { get; set; }
        public int? HeightInch { get; set; }
        //[Required]
        public decimal? Weight { get; set; }
        [Required]
        public int? WeightUnit { get; set; }
        //[Required]
        public int? DailyCalorieTarget { get; set; }
        [Display(Name = "High School Graduation")]
       
        public Int16? HighSchoolGraduation { get; set; }

        [Display(Name = "Phone Number")]
        [Required(ErrorMessage = "Phone Number is Required")]
        public string PhoneNumber { get; set; }
        public string CellNumber { get; set; }
        [Required]
        [DataType(DataType.EmailAddress)]
        [EmailAddress]
        [Display(Name = "Email")]
        public string Email { get; set; }

        [Required]
        [StringLength(16, MinimumLength = 6, ErrorMessage = "The password  must be between 6-12 characters long")]
        //[StringLength(16, ErrorMessage = "The {0} must be at least {2} characters long.")]
        [DataType(DataType.Password)]
        [Display(Name = "Password")]
        public string Password { get; set; }

        [DataType(DataType.Password)]
        [Display(Name = "Confirm password")]
        [Compare("Password", ErrorMessage = "The password and confirmation password do not match.")]
        public string ConfirmPassword { get; set; }

        [Required]
        [Display(Name = "Edition Type")]
        public int? EditionId { get; set; }

        [Required]
        [Display(Name = "Member Type")]
        public Int16? MemberType { get; set; }
        public string ReferenceFrom { get; set; }
        public string RecaptchaResponse { get; set; }
        public Guid? JoinEventGuid { get; set; }
        public int? JoinOrgId{ get; set; }
        public bool? ForceRegister { get; set; }
        public string TeamCode { get; set; }
        public int? JoinGroupId { get;set; }

        public string ExternalIdentifier { get; set; }
        public string ExternalAccessToken { get; set; }
        public string ProviderName { get; set; }
        public string ExternalEmail { get; set; }

        public int? SeasonId { get; set; }
    }

    public class ChangeEmailModel
    {
        [Required]
        [DataType(DataType.Password)]
        public string Password { get; set; }

        [Required]
        [DataType(DataType.EmailAddress)]
        [EmailAddress]
        [Display(Name = "New Email")]
        public string Email { get; set; }
    }

    public class ChangePlayerEmailByOrgAdminModel
    {
        [Required]
        public int PlayerUserId { get; set; }

        [Required]
        [DataType(DataType.EmailAddress)]
        [EmailAddress]
        [Display(Name = "New Email")]
        public string Email { get; set; }
    }

    public class ChangeUserNameModel
    {
        [Required(ErrorMessage ="Password is required")]
        
       // [StringLength(16, MinimumLength = 6, ErrorMessage = "The password  must be between 6-12 characters long")]
        [DataType(DataType.Password)]
        public string Password { get; set; }

        [Required]
        [Display(Name = "New Username")]
        [StringLength(30, ErrorMessage = "The {0} must be {2} to {1} characters long.", MinimumLength = 3)]
        [RegularExpression("[A-Za-z0-9]*", ErrorMessage = "Username must be alphanumeric text and must not contain any space or special characters")]
        public string NewUserName { get; set; }

    }

}