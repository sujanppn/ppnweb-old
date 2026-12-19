using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace PPN.API.Models
{
    public class PaginationModel
    {
        public int Page { get; set; }
        public int PageSize { get; set; }
        public string FilterType { get; set; }
        public int Id { get; set; }
    }
}