using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.User;

namespace PPN.Entities.Mapping.User
{

    public class UserProfileMap : EntityTypeConfiguration<UserProfile>
    {
        public UserProfileMap()
        {

            this.HasKey(at => new { UserId = at.UserId });

            this.ToTable("UserProfile");
            
            // Primary Key
           // this.HasKey(t => t.Id);

    //        this.HasRequired(t => t.class2)
    //.WithRequiredDependent()
    //.Map(m => m.MapKey("IdClass2ColumnName "));
          //  this.HasRequired(at => at.UserInfo).WithRequiredPrincipal(t => t.UserProfile);

//            this.HasRequired(t => t.UserInfo).WithRequiredDependent().Map(x => x.MapKey("UserId"));
           // this.HasRequired(t => t.UserInfo).WithMany(t => t.UserProfile).HasForeignKey(d=>d.UserId);
        //this.HasRequired(t => t.UserInfo).WithMany(t => t.UserProfile).HasForeignKey(d => d.UserId);
           
            // this.HasRequired(t => t.Country).WithMany(t => t.Address).HasForeignKey(d => d.CountryId);
            //this.Property(t => t.MemberTypeId).HasColumnType("SMALLINT");
            //   this.Property(t => t.CountryName).IsRequired().HasMaxLength(250);
            // Table & Column Mappings
            this.ToTable("UserProfile");

        }
    }
}
