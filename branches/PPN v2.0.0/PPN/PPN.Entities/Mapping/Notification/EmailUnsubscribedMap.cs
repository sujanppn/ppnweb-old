using PPN.Entities.Models.Notification;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.Notification
{
    public class EmailUnsubscribedMap : EntityTypeConfiguration<EmailUnsubscribed>
    {
        public EmailUnsubscribedMap()
        {
            this.HasKey(t => new { t.EmailUnsubscribedId });

            // Table & Column Mappings
            this.ToTable("EmailUnsubscribed");
        }
    }
}
