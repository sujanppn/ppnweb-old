using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.User;

namespace PPN.Entities.Mapping.User
{


    public class UserQuestionAnsMap : EntityTypeConfiguration<UserQuestionAns>
    {


        public UserQuestionAnsMap()
        {
            // Primary Key
            this.HasKey(t => t.SerialNumber);
            this.Property(t => t.UserId).IsRequired().HasColumnOrder(0);
            this.Property(t => t.SerialNumber).IsRequired().HasColumnOrder(1);

            // Table & Column Mappings
            this.ToTable("UserQuestionAns");


        }
    }
}
