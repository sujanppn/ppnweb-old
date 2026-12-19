using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.Coach
{
    public class CoachWiseSpeciality: Entity
    {
        public int CoachSpecialityId { get; set; }
        public int CoachId { get; set; }
        public int SpecialityId { get; set; }
        public int SpecialityOrder { get; set; }
        [NotMapped]
        public string Speciality { get {
            if (this.CoachSpeciality != null)
                return CoachSpeciality.Speciality;
            else
                return null;
            }
        }
        public bool IsActive { get; set; }
        public int? CreatedBy { get; set; }
        public DateTime? CreatedDate { get; set; }
        public int? UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? DeletedBy { get; set; }
        public DateTime? DeletedDate { get; set; }
        [ForeignKey("SpecialityId")]
        public virtual CoachSpeciality CoachSpeciality { get; set; }
    }
}
