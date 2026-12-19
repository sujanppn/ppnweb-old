using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.Partner
{
    public class Partners : Entity
    {
        public int PartnerId { get; set; }
        [Required(ErrorMessage = "Partner Name is required")]
        public string PartnerName { get; set; }
        public string Description { get; set; }
        [Required(ErrorMessage = "Phone is required")]
        public string Phone { get; set; }
        [Required(ErrorMessage = "Email is required")]
        [EmailAddress]
        public string Email { get; set; }
        public string URL { get; set; }
        public bool IsActive { get; set; }
        public string LogoPath { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }
    }

    public class PartnersViewModel
    {
        public int PartnerId { get; set; }
        public string PartnerName { get; set; }
        public string Description { get; set; }
        public string Phone { get; set; }
        public string Email { get; set; }
        public string URL { get; set; }
    }

    public class PartnersContactedDetails : Entity
    {
        public int Id { get; set; }
        public int UserId { get; set; }
        public string FullNameContactedBy { get; set; }
        public string UserEmail { get; set; }
        public string UserPhone { get; set; }
        public int? Partnerid { get; set; }
        public string ContactedPartner { get; set; }
        public bool? ByText { get; set; }
        public bool? ByCall { get; set; }
        public bool? ByEmail { get; set; }
        public DateTime? ContactedDate { get; set; }
        public string UserType { get; set; }
    }

    public class PartnersContactedDetailsEmailViewModel
    {
        public string UserFullName { get; set; }
        public string UserEmail { get; set; }
        public string UserPhone { get; set; }
        public string UserType { get; set; }
        public string PartnerEmail { get; set; }
        public string PartnerName { get; set; }
        public string CommunicationMethod { get; set; }
    }

    public class PartnerGeneralInfo
    {
        public int? PartnerId { get; set; }
        public bool? ByCall { get; set; }
        public bool? ByText { get; set; }
        public bool? ByEmail { get; set; }
    }


    public class MobileAppUpdatesModel : Entity
    {
        public int Id { get; set; }
        [Required]
        [DisplayName("Version")]
        public string VersionNumber { get; set; }
        [Required]
        [DisplayName("Published On")]
        public DateTime PublishedDate { get; set; }
        [DataType(DataType.MultilineText)]
        [Required]
        [DisplayName("Updates")]
        public string UpdatesDetails { get; set; }
        [Required]
        [DisplayName("Status")]
        public string UpdateStatus { get; set; }
    }
}
