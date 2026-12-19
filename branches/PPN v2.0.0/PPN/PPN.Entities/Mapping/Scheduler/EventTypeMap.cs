using PPN.Entities.Models.Scheduler;
using System.Data.Entity.ModelConfiguration;

namespace PPN.Entities.Mapping.Scheduler
{
    public class EventTypeMap : EntityTypeConfiguration<EventType>
    {
        public EventTypeMap()
        {

            this.HasKey(t => t.EventTypeId);

            this.ToTable("EventType");
        }
    }

    public class ProgramTypeMap : EntityTypeConfiguration<ProgramType>
    {
        public ProgramTypeMap()
        {

            this.HasKey(t => t.ProgramTypeId);

            this.ToTable("ProgramType");
        }
    }
}
