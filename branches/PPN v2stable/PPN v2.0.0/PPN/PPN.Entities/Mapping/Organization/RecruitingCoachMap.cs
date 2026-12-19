using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System;
using System.Collections.Generic;
using System.Text;
using System.Threading.Tasks;
using PPN.Entities.Models.Organization;

namespace PPN.Entities.Mapping.Organization
{
    public class RecruitingCoachMap : EntityTypeConfiguration<RecruitingCoach>
    {
        public RecruitingCoachMap()
        {
            this.HasKey(t => t.RecruitingCoachId);
            // Table & Column Mappings
            this.ToTable("RecruitingCoach");
        }
    }
}
