using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace PPN.API.Models
{
    
    public class LoginModel
    {
        //[Required]
        //[RegularExpression(@"^(?=.{8,20}$)(?![_.])(?!.*[_.]{2})[a-zA-Z0-9._]+(?<![_.])$", ErrorMessage = "Username must be alphanumeric text and must not contain any special characters.")]
        //public string UserName { get; set; }

        [Required]
        //[DataType(DataType.EmailAddress)]
        //[EmailAddress]
        [Display(Name = "Email/User Name")]
        public string Email { get; set; }

        [Required]
        [StringLength(100, ErrorMessage = "The {0} must be at least {2} characters long.", MinimumLength = 6)]
        [DataType(DataType.Password)]
        [Display(Name = "Password")]
        public string Password { get; set; }
    }

    public class ForgotPasswordModel
    {
        [Required]
        [DataType(DataType.EmailAddress)]
        [EmailAddress]
        public string Email { get; set; }
        public string RecaptchaResponse { get; set; }
    }
    public class ForgotPasswordAppModel
    {
        [Required]
        [DataType(DataType.EmailAddress)]
        [EmailAddress]
        public string Email { get; set; }
    }

    public class UserProfileModel 
    {
        [Required]
        public int UserId { get; set; }

        [Required]
        public Int16 MemberType { get; set; }

        public DateTime? DateOfBirth { get; set; }

        public decimal? Height { get; set; }

        public decimal? Weight { get; set; }

        public int? UnitOfHeight { get; set; }

        public int? UnitOfWeight { get; set; }

        public string PlayerAccount { get; set; }

        public string CollegeUniversityName { get; set; }

        public int SportsType { get; set; }

        public int Position { get; set; }

        public int GuestPositionId { get; set; }

        [Required]
        public string Gender { get; set; }

        public string CellNumber { get; set; }

        public int Ethnicity { get; set; }

        [Required]
        public string Address1 { get; set; }

        public string Address2 { get; set; }

        [Required]
        public string City { get; set; }

        [Required]
        public int Country { get; set; }

        public int? StateProvince { get; set; }

        [Required]
        public string ZipPostalCode { get; set; }

        [Required]
        public int SecurityQuestion1 { get; set; }

        [Required]
        public int SecurityQuestion2 { get; set; }

        [Required]
        public string SecurityAnswer1 { get; set; }

        [Required]
        public string SecurityAnswer2 { get; set; }

        public string ProfileImage { get; set; }
        
    }

    public class OrgProfileModel
    {
        [Required]
        public int UserId { get; set; }
        
        [Required]
        public string OrgName { get; set; }

        [Required]
        [DataType(DataType.EmailAddress)]
        [EmailAddress]
        public string OrgEmail { get; set; }

        [Required]
        public int[] OrgSports { get; set; }

        [Required]
        public int DefaultSportsId { get; set; }

        public string PhoneNumber { get; set; }

        [Required]
        public string Address1 { get; set; }

        public string Address2 { get; set; }

        [Required]
        public string City { get; set; }

        [Required]
        public int Country { get; set; }

        public int? StateProvince { get; set; }

        [Required]
        public string ZipPostalCode { get; set; }

    }

    public class OrganizationJoinModel
    {
        [Required]
        public int UserId { get; set; }

        [Required]
        public int OrganizationId { get; set; }

        public int? TeamCode { get; set; }

        [Required]
        public int ReasonId { get; set; }

        public int? Question1 { get; set; }

        public int? Question2 { get; set; }

        public string Answer1 { get; set; }

        public string Answer2 { get; set; }
            
    }

    //public class MembershipModel
    //{
    //    [Required]
    //    public int UserId { get; set; }

    //    [Required]
    //    public Int16 MembershipId { get; set; }

    //    public string PromoCode { get; set; }
    //}

    public class PaymentInfoModel : IValidatableObject
    {
        [Required]
        public int UserId { get; set; }

        public int? OrganizationId { get; set; }

        [Required]
        public string CardNumber { get; set; }

        [Required]
        public string ExpiryYear { get; set; }

        [Required]
        public string ExpiryMonth { get; set; }

        public string SecurityNumber { get; set; }

        public string CardHolderName { get; set; }

        public string CardType { get; set; }

        public string PhoneNumber { get; set; }

        //[Required]
        public string Address1 { get; set; }

        public string Address2 { get; set; }

        //[Required]
        public string City { get; set; }

        //[Required]
        public int Country { get; set; }

        public int? StateProvince { get; set; }

        //[Required]
        public string ZipPostalCode { get; set; }

        public string AccountBillingAddress { get; set; }
        
        public IEnumerable<ValidationResult> Validate(ValidationContext validationContext) 
        {
            List<ValidationResult> result = new List<ValidationResult>();
            if (string.IsNullOrEmpty(AccountBillingAddress))
            {
                if (string.IsNullOrEmpty(Address1))
                {
                    result.Add(new ValidationResult("Address1 is required"));
                }
                if (string.IsNullOrEmpty(City))
                {
                    result.Add(new ValidationResult("City is required"));
                }
                if (Country != 0)
                {
                    result.Add(new ValidationResult("Address1 is required"));
                }
                if (string.IsNullOrEmpty(ZipPostalCode))
                {
                    result.Add(new ValidationResult("Zip/Postal code is required"));
                }
            }

            return result;
        }
    }

    public class EditionModel
    {
        public int EditionId { get; set; }

        public string EditionName { get; set; }

        public string EditionType { get; set; }

        [JsonIgnore]
        public int EditionCatId { get; set; }

        [JsonIgnore]
        public string EditionCatName { get; set; }

        public string Cost { get; set; }

        public string Storage { get; set; }

        public string AnnualCharge { get; set; }

        public string EditionDescription { get; set; }

        public string PriceDescription { get; set; }

        public string Features { get; set; }

        public string Class { get; set; }

        public bool IsActive { get; set; }
    }

    public class MembershipModel
    {
        public int EditionCatId { get; set; }

        public string EditionCatName { get; set; }

        public List<EditionModel> Editions { get; set; }
    }

    public class LogOutModel
    {
        public string ClientId { get; set; }
       //public string RefreshToken { get; set; }
        public bool? LogOutFromAllDevices { get; set; }

    }

}