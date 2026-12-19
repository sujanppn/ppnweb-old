using PPN.Entities.Models.Lookups;
using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.User
{
    public class AcademicInfo: Entity
    {
        public int AcademicInfoId { get; set; }
        public Nullable<int> UserId { get; set; }
        public Int16? GraduationYear { get; set; }
        public string SchoolType { get; set; }
        public string SchoolName { get; set; }
        public string Address1 { get; set; }
        public string Address2 { get; set; }
        public string City { get; set; }
        public Nullable<int> StateId { get; set; }
        public Nullable<int> CountryId { get; set; }
        public string ZipCode { get; set; }
        public string PhoneNumber { get; set; }
        public string Counselor { get; set; }
        public string CounselorPhoneNumber { get; set; }
        public string CounselorEmail { get; set; }
        public Nullable<decimal> GPA { get; set; }
        public Nullable<decimal> SATScore { get; set; }
        public Nullable<decimal> ACTScore { get; set; }
        public Nullable<decimal> Starr { get; set; }
        public Nullable<decimal> ClassRank { get; set; }
        public string Acheivement { get; set; }
        public string ExtraActivity { get; set; }
        public string Volunteer { get; set; }
        public Nullable<int> VisibilityMode { get; set; }
        public bool IsActive { get; set; }
        public Nullable<int> CreatedBy { get; set; }
        public Nullable<DateTime> CreatedDate { get; set; }
        public Nullable<int> UpdatedBy { get; set; }
        public Nullable<DateTime> UpdatedDate { get; set; }
        public Nullable<int> DeletedBy { get; set; }
        public Nullable<DateTime> DeletedDate { get; set; }
        [ForeignKey("UserId")]
        public virtual UserInfo UserInfo { get; set; }
        [ForeignKey("StateId")]
        public virtual StateProvince StateProvince { get; set; }
        [ForeignKey("CountryId")]
        public virtual Country Country { get; set; }
        [ForeignKey("CreatedBy")]
        public virtual UserInfo CreatedByUserInfo { get; set; }
        [ForeignKey("UpdatedBy")]
        public virtual UserInfo UpdatedByUserInfo { get; set; }
        [ForeignKey("DeletedBy")]
        public virtual UserInfo DeletedByUserInfo { get; set; }
    }
}
