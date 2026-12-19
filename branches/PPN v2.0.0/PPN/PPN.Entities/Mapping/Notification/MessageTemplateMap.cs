using PPN.Entities.Models.Notification;
using System;
using System.Collections.Generic;
using System.Data.Entity.ModelConfiguration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Mapping.Notification
{
    public class MessageTemplateMap : EntityTypeConfiguration<MessageTemplate>
    {
        public MessageTemplateMap()
        {
            this.HasKey(t => new { t.Id });

            // Table & Column Mappings
            this.ToTable("MessageTemplate");
        }
    }
}
