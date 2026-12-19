using System.Data.Entity.ModelConfiguration;
using PPN.Entities.Models.User;

namespace PPN.Entities.Mapping.User
{
    public class UserUniformMeasurementMap : EntityTypeConfiguration<UserUniformMeasurement>
    {
        public UserUniformMeasurementMap()
        {
            // Primary Key
            HasKey(t => t.UserUniformId);
            ToTable("UserUniformMeasurement");
        }
    }
}
