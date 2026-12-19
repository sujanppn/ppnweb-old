using PPN.Entities.Models.ProgramBuilder;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.ProgramBuilder
{
    public class PBActivityTypeMap : EntityTypeConfiguration<PBActivityType>
    {
        public PBActivityTypeMap()
        {
            // Primary Key
            this.HasKey(t => t.PBActivityTypeId);
            // Table & Column Mappings
            this.ToTable("PBActivityType");
        }
    }

    public class PBActivityCategoryMap : EntityTypeConfiguration<PBActivityCategory>
    {
        public PBActivityCategoryMap()
        {
            // Primary Key
            this.HasKey(t => t.PBActivityCategoryId);
            // Table & Column Mappings
            this.ToTable("PBActivityCategory");
        }
    }
    public class ActivityGroupMap : EntityTypeConfiguration<ActivityGroup>
    {
        public ActivityGroupMap()
        {
            // Primary Key
            this.HasKey(t => t.ActivityGroupId);
            // Table & Column Mappings
            this.ToTable("ActivityGroup");
        }
    }

    public class PBTemplateCategoryMap : EntityTypeConfiguration<PBTemplateCategory>
    {
        public PBTemplateCategoryMap()
        {
            // Primary Key
            this.HasKey(t => t.PBTemplateCategoryId);
            // Table & Column Mappings
            this.ToTable("PBTemplateCategory");
        }
    }

    public class PBTemplateCategoryActivityTypeMap : EntityTypeConfiguration<PBTemplateCategoryActivityType>
    {
        public PBTemplateCategoryActivityTypeMap()
        {
            // Primary Key
            this.HasKey(t => new { t.PBTemplateCategoryId, t.PBActivityTypeId});
            // Table & Column Mappings
            this.ToTable("PBTemplateCategoryActivityType");
        }
    }

    public class PBActivityTypeCategoryMap : EntityTypeConfiguration<PBActivityTypeCategory>
    {
        public PBActivityTypeCategoryMap()
        {
            // Primary Key
            this.HasKey(t => t.PBActivityTypeCategoryId);
            // Table & Column Mappings
            this.ToTable("PBActivityTypeCategory");
        }
    }

    //raj
    public class PBActivityMap : EntityTypeConfiguration<PBActivity>
    {
        public PBActivityMap()
        {
            // Primary Key
            this.HasKey(t => t.PBActivityId);
            // Table & Column Mappings
            this.ToTable("PBActivity");
        }
    }
}
