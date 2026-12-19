using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.User;

namespace PPN.Entities.Mapping.User
{
    public class ExternalLoginMap : EntityTypeConfiguration<ExternalLogin>
    {
        public ExternalLoginMap()
        {
            // Primary Key
            this.HasKey(t => t.ExternalLoginId);
         
            // Table & Column Mappings
            this.ToTable("ExternalLogin");

        }
    }
}
