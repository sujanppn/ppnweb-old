using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.ProgramBuilder
{
    public class ActivitySubType: Entity
    {
        public int ActivitySubTypeId { get; set; }
        public string ActivitySubTypeName { get; set; }
        public int PBActivityTypeId { get; set; }
        public int? SportsId { get; set; }
        public int DisplayOrder { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }
    }

    public class ActivityClassification : Entity
    {
        public int ActivityClassificationId { get; set; }
        public string ActivityClassificationName { get; set; }
        public int PBActivityTypeId { get; set; }
        public int? SportsId { get; set; }
        public int DisplayOrder { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }
    }

    public class BodyParts : Entity
    {
        public int BodyPartId { get; set; }
        public string BodyPartName { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }
        public string LookupName { get; set; }
    }

    public class Intensity : Entity
    {
        public int IntensityId { get; set; }
        public string IntensityName { get; set; }
        public string DisplayName { get; set; }
        public int DisplayOrder { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }
    }

    public class PBSkillLevel : Entity
    {
        public int PBSkillLevelId { get; set; }
        public string SkillLevelName { get; set; }
        public string LookupName { get; set; }
        public int DisplayOrder { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }
    }
    public class Equipments : Entity
    {
        public int EquipmentId { get; set; }
        public string EquipmentName { get; set; }
        public int DisplayOrder { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }
    }

}
