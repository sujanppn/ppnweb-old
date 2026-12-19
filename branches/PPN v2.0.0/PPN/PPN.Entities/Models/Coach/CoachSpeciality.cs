using System;
using PPN.Entities.Models.Sports;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.Coach
{
    public class CoachSpeciality: Entity
    {
        public int SpecialityId { get; set; }
        public string Speciality { get; set; }
        public bool IsActive { get; set; }
        public int? CreatedBy { get; set; }
        public DateTime? CreatedDate { get; set; }
        public int? UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? DeletedBy { get; set; }
        public DateTime? DeletedDate { get; set; }
        public int? SportsId { get; set; }

        public SportsType SportsType { get; set; }
    }
}
