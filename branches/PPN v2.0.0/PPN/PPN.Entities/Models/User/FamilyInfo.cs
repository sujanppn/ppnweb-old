using System;
using Repository.Pattern.Ef6;
using PPN.Entities.Models.Lookups;
using System.ComponentModel.DataAnnotations.Schema;

namespace PPN.Entities.Models.User
{
    public class FamilyInfo : Entity
    {
        public int FamilyInfoId { get; set; }
        public int UserId { get; set; }
        public int RelationId { get; set; }
        public string FirstName { get; set; }
        public string MiddleName { get; set; }
        public string LastName { get; set; }
        public string Address1 { get; set; }
        public string Address2 { get; set; }
        public string City { get; set; }
        public int? StateId { get; set; }
        public int CountryId { get; set; }
        public string ZipCode { get; set; }
        public string PhoneNumber { get; set; }
        public string CellNumber { get; set; }
        public string Email { get; set; }
        public int EmergencyPriority { get; set; }
        public bool IsActive { get; set; }
        public bool IsEmergerncyContact { get; set; }
        public bool? UseAsGuardian { get; set; }
        public bool? AllowManageProfile { get; set; }
        public bool? ReceiveNotification { get; set; }
        public int CreatedBy { get; set; }
        public DateTime CreatedDate { get; set; }
        public int? UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? DeletedBy { get; set; }
        public DateTime? DeletedDate { get; set; }
        [ForeignKey("CountryId")]
        public virtual Country Country { get; set; }
        [ForeignKey("RelationId")]
        public virtual Relation Relation { get; set; }

        [ForeignKey("StateId")]
        public virtual StateProvince StateProvince { get; set; }
    }

    public class FamilyGuardian
    {
        public int FamilyInfoId { get; set; }
        public int UserId { get; set; }
        public int RelationId { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string PhoneNumber { get; set; }
        public string Email { get; set; }
        public bool? ReceiveNotification { get; set; }
    }
}
