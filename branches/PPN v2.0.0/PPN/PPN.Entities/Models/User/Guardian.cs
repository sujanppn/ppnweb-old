using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using Repository.Pattern.Ef6;
using System.ComponentModel.DataAnnotations.Schema;
using System.ComponentModel.DataAnnotations;

namespace PPN.Entities.Models.User
{
    public class Guardian : Entity
    {
        public int GuardianId { get; set; }
        public string GuardianName { get; set; }
        public string GuardianEmail { get; set; }
        public int UserId { get; set; }
        public int? RelationId { get; set; }
        public bool? ReceiveNotification { get; set; }

        [ForeignKey("UserId")]
        public virtual UserInfo UserInfo { get; set; }
    }
}
