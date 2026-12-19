using System;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.Scheduler
{
    public class EventType : Entity
    {
        public int EventTypeId { get; set; }
        public string EventTypeName { get; set; }
        public string ShortName { get; set; }
        public string Color { get; set; }
        public int DisplayOrder { get; set; }
        public bool IsActive { get; set; }
        public string LookUpName { get; set; }
        public bool? IsForPlayer { get; set; }
        public bool? IsForCoach { get; set; }
        public DateTime? DeletedDate { get; set; }
        public int? DeletedBy { get; set; }
    }
    

    public class ProgramType : Entity
    {
        public int ProgramTypeId { get; set; }
        public string ProgramTypeName { get; set; }
        public int EventTypeId { get; set; }
        public string ProgramTypeCode { get; set; }
        public bool IsEvaluationRequired { get; set; }
        public bool? IsForPlayer { get; set; }
        public bool? IsForCoach { get; set; }
        public DateTime? CreatedDate { get; set; }
        public DateTime? DeletedDate { get; set; }
    }
}
