using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.StoredProcedures.Models.Library
{
    public class ProfileImageVideo_SpInputModel
    {
        public int? SportsId { get; set; }
        public int UserId { get; set; }
        public string RootUrl { get; set; }
        public int PageNumber { get; set; }
        public int PageSize { get; set; }
    }
}
