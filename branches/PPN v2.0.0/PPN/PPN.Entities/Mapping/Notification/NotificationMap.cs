using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.Notification
{
    public class NotificationMap : EntityTypeConfiguration<PPN.Entities.Models.Notification.Notification>
    {
        public NotificationMap()
        {
            this.HasKey(t => new { t.NotificationId });

            // Table & Column Mappings
            this.ToTable("Notification");
        }
    }
}
