using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.StoredProcedures.Notification
{
    public class OrgInvitationEntModel
    {
        public Guid InvitationGuid { get; set; }
        public DateTime? InviteDate { get; set; }
        public string JoinType { get; set; }
        public string OrganizationName { get; set; }
        public string ProfilePhoto { get; set; }
    }

    public class InvitationCount
    {
        public string UserName { get; set; }
        public int CountValue { get; set; }
    }
}
