using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.User;

namespace PPN.Entities.Mapping.User
{
    
    public class BhagMilestoneMap : EntityTypeConfiguration<BhagMilestone>
    {
        public BhagMilestoneMap()
        {
            // Primary Key
            HasKey(t => t.BhagMilestoneId);
            ToTable("BhagMilestone");

        }
    }
}
