using PPN.Entities.Models.Notification;
using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.Organization
{
    public class OrgEmailAccount : Entity
    {
        public int OrgEmailAccountId { get; set; }
        public int? OrganizationId { get; set; }

        [DisplayName("Email Account")]
        public int EmailAccountId { get; set; }

        [ForeignKey("EmailAccountId")]
        public virtual EmailAccount EmailAccount { get; set; }
    }
}
