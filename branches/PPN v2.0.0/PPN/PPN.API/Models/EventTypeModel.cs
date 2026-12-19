using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace PPN.API.Models
{
    public class EventTypeModel
    {
        public int EventTypeId { get; set; }
        public string EventTypeName { get; set; }
        public string LookUpName { get; set; }
        public string color { get; set; }
        public int? DisplayOrder { get; set; }
    }
}