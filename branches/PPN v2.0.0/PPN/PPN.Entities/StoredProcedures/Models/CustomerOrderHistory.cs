
using System;

namespace PPN.Entities.StoredProcedures.Models
{
    public partial class CustomerOrderHistory
    {
        public string ProductName { get; set; }
        public int? Total { get; set; }
    }
}
