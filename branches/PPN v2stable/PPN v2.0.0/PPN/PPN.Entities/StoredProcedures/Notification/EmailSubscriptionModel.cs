using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.StoredProcedures.Notification
{
    public class OrgEmailSubscription
    {
        public int? OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public bool IsUnsubscribed { get; set; }
        public string OrgProfilePhoto { get; set; }
    }
}
