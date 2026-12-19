using System;
using System.ComponentModel.DataAnnotations.Schema;
using Repository.Pattern.Ef6;
using PPN.Entities.Models.Lookups;
using PPN.Entities.Models.Measurement;

namespace PPN.Entities.Models.User
{
    public class UserProfile : Entity
    {
        //NotMapped]
        //  public int Id { get; set; }
        public int UserId { get; set; }
        public DateTime? BirthDate { get; set; }
        public int? EthnicityId { get; set; }
        public string Gender { get; set; }
        public string SocialSecurityNumber { get; set; }
        public int? MaritalStatusId { get; set; }
        public string Biography { get; set; }
        public string UserProfileImage { get; set; }
        public int? SportsId { get; set; }
     //   public int? GuestPositionId { get; set; }
        public string CollegeUniversity { get; set; }
       // public short? UserRoleId { get; set; }
        public int? OrganizationId { get; set; }
        public short? AvailableId { get; set; }
       // public string UnAvailableNote { get; set; }
        //public int? TeamId { get; set; }
        public int? Height { get; set; }
        public decimal? Weight { get; set; }
        public int? WeightUnitId { get; set; }
        public int? DailyCalorie { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }
        public string PhoneNumber { get; set; }
        public string CellNumber { get; set; }
        public string ParentEmail1 { get; set; }
        public string ParentEmail2 { get; set; }
        public string ProfileVideoPath { get; set; }
        public string ProfileVideoURL { get; set; }

        public Int16? HighSchoolGraduation { get; set; }

        [ForeignKey("UserId")]
        public virtual UserInfo UserInfo { get; set; }
        [ForeignKey("AvailableId")]
        public virtual AvailableState AvailableState { get; set; }


        [ForeignKey("WeightUnitId")]
        public virtual MeasurementUnit WeightUnit { get; set; }
        public string NCAANumber { get; set; }
        public string FacebookURL { get; set; }
        public string InstagramURL { get; set; }
        public string TwitterURL { get; set; }
        public string LacrosseNumber { get; set; }
        public bool? ShowEvaluation { get; set; }
    }
}
