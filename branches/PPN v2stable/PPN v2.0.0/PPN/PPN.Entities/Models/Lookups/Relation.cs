using System;
using Repository.Pattern.Ef6;

namespace PPN.Entities.Models.Lookups
{
    public class Relation : Entity
    {
        public int RelationId { get; set; }
        public string RelationShip { get; set; }
        public string ShortName { get; set; }
        public bool? CanReceiveNotification { get; set; }
        public int DisplayOrder { get; set; }
        public bool IsActive { get; set; }
        public int? CreatedBy { get; set; }
        public DateTime? CreatedDate { get; set; }
        public int? UpdatedBy { get; set; }
        public DateTime? UpdatedDate { get; set; }
        public int? DeletedBy { get; set; }
        public DateTime? DeletedDate { get; set; }
    }
}
