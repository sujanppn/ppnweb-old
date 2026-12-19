using PPN.Entities.Models.Scheduler;
using System.Data.Entity.ModelConfiguration;

namespace PPN.Entities.Mapping.Scheduler
{
    public class TaskMap : EntityTypeConfiguration<EventModel>
    {
        public TaskMap()
        {

            this.HasKey(t => t.EventMetaId);

            this.ToTable("EventMeta");
        }
    }
}
