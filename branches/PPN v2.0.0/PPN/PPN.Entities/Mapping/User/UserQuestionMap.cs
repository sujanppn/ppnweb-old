using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.User;

namespace PPN.Entities.Mapping.User
{
   public class UserQuestionMap : EntityTypeConfiguration<UserQuestion>
   {
       public UserQuestionMap()
       {
           // Primary Key
           this.HasKey(t => t.QuestionId);
           this.Property(t => t.QuestionText).IsRequired().HasMaxLength(150);
           // Table & Column Mappings
           this.ToTable("UserQuestion");
         

       }
   }

}
