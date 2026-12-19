using PPN.Entities.Models.Notification;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.Notification
{
    public class NoticeReceiverMap : EntityTypeConfiguration<NoticeReceiver>
    {
        public NoticeReceiverMap()
        {
            this.HasKey(t => new { t.NoticeReceiverId });

            // Table & Column Mappings
            this.ToTable("NoticeReceiver");
        }
    }
}
