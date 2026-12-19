using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.StoredProcedures.Models.GameManagement
{
    public class GameRosterPlayerUserId
    {
        public int UserId { get; set; }
        public string Email { get; set; }
        public string FullName { get; set; }
    }

    public class GameRosterGeneralInfo
    {
        public Int64 GameRosterId { get; set; }
        public int OrganizationId { get; set; }
        public string OrganizationName { get; set; }
        public string SeasonTeamName { get; set; }
    }


}
