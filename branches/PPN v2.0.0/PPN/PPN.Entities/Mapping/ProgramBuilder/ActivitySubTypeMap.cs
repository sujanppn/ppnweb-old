using PPN.Entities.Models.ProgramBuilder;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.ProgramBuilder
{
    public class ActivitySubTypeMap : EntityTypeConfiguration<ActivitySubType>
    {
        public ActivitySubTypeMap()
        {
            // Primary Key
            this.HasKey(t => t.ActivitySubTypeId);
            // Table & Column Mappings
            this.ToTable("ActivitySubType");
        }
    }
    public class ActivityClassificationMap : EntityTypeConfiguration<ActivityClassification>
    {
        public ActivityClassificationMap()
        {
            // Primary Key
            this.HasKey(t => t.ActivityClassificationId);
            // Table & Column Mappings
            this.ToTable("ActivityClassification");
        }
    }

    public class BodyPartsMap : EntityTypeConfiguration<BodyParts>
    {
        public BodyPartsMap()
        {
            // Primary Key
            this.HasKey(t => t.BodyPartId);
            // Table & Column Mappings
            this.ToTable("BodyParts");
        }
    }

    public class IntensityMap : EntityTypeConfiguration<Intensity>
    {
        public IntensityMap()
        {
            // Primary Key
            this.HasKey(t => t.IntensityId);
            // Table & Column Mappings
            this.ToTable("Intensity");
        }
    }

    public class PBSkillLevelMap : EntityTypeConfiguration<PBSkillLevel>
    {
        public PBSkillLevelMap()
        {
            // Primary Key
            this.HasKey(t => t.PBSkillLevelId);
            // Table & Column Mappings
            this.ToTable("PBSkillLevel");
        }
    }

    public class EquipmentsMap : EntityTypeConfiguration<Equipments>
    {
        public EquipmentsMap()
        {
            // Primary Key
            this.HasKey(t => t.EquipmentId);
            // Table & Column Mappings
            this.ToTable("Equipments");
        }
    }
}
