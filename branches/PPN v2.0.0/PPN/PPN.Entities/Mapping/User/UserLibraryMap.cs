using PPN.Entities.Models.User;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.User
{
    public class UserLibraryMap : EntityTypeConfiguration<UserLibrary>
    {
        public UserLibraryMap()
        {
            // Primary Key
            this.HasKey(t => t.UserLibraryId);

            // Table & Column Mappings
            this.ToTable("UserLibrary");
        }
    }

    public class BracketLibraryMap : EntityTypeConfiguration<BracketLibrary>
    {
        public BracketLibraryMap()
        {
            // Primary Key
            this.HasKey(t => t.BracketLibraryId);

            // Table & Column Mappings
            this.ToTable("BracketLibrary");
        }
    }
}
