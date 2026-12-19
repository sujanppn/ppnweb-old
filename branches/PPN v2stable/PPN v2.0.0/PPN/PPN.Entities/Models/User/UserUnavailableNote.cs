using PPN.Entities.Models.Lookups;
using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.User
{
    public class UserUnavailableNote: Entity
    {
        public int UserUnavailableId { get; set; }
        public int UserId { get; set; }
        public Int16? AvailableId { get; set; }
        public DateTime? FromDate { get; set; }
        public DateTime? ToDate { get; set; }
        public string Remarks { get; set; }
        public int? CreatedBy { get; set; }
        public DateTime? CreatedDate { get; set; }

        [ForeignKey("UserId")]
        public virtual UserInfo UserInfo { get; set; }
        [ForeignKey("AvailableId")]
        public virtual AvailableState AvailableState { get; set; }

    }
}
