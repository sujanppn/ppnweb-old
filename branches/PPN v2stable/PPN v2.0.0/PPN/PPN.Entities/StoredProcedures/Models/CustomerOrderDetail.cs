
using System;

namespace PPN.Entities.StoredProcedures.Models
{
    public partial class CustomerOrderDetail
    {
        public int OrderId { get; set; }
        public DateTime? OrderDate { get; set; }
        public DateTime? RequiredDate { get; set; }
        public DateTime? ShippedDate { get; set; }
    }
}
