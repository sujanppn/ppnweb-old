using System;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.Organization
{
    public class OrganizationInfo : Entity
    {
        public int OrganizationId { get; set; }
        public string OrganizationCode { get; set; }
        public int UserId { get; set; }
        public string OrganizationName { get; set; }
        public string EmailAddress { get; set; }
        public int? GoverningId { get; set; }
        public int DefaultSportsId { get; set; }
        public bool IsActive { get; set; }
        public string ProfilePhoto { get; set; }
        public string TaxID { get; set; }
        public int? ParentId { get; set; }
        public int? CreatedBy { get; set; }
        public DateTime? CreatedDate { get; set; }
        public int? UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? DeletedBy { get; set; }
        public DateTime? DeletedDate { get; set; }
        public string PrimaryColor { get; set; }
        public string SecondaryColor { get; set; }
        public string BrandImage { get; set; }
        public string OrgIntroduction { get; set; }
        public string OrgFooter { get; set; }
    }
}
