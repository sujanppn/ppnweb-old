using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Entities.Models.User
{
    public class OrganizationUser
    {
        public int UserId { get; set; }
        public string UserName { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string UserEmail { get; set; }
        public bool EmailVerified { get; set; }
        public bool PreventLogin { get; set; }
        public string PreventLoginNote { get; set; }
        public string OrganizationName { get; set; }
        public string EditionCategoryName { get; set; }
        public string UserRoles { get; set; }
        public DateTime? LastLogin { get; set; }
        //public virtual string Id
        //{
        //    get { return UserId.ToString(); }
        //    set { Id = UserId.ToString(); }
        //}
    }

    public class OrganizationActiveUsersDetails
    {
        public int TotalActiveUsers { get; set; }
        public int TotalActivePlayers { get; set; }
        public int TotalPlayersInDB { get; set; }
        public int TotalActiveCoaches { get; set; }
        public int TotalCoachesInDB { get; set; }
        public int TotalParentsInDB { get; set; }
        public int GrandTotalOfAllUsers { get; set; }

        public int TotalActiveParents { get; set; }
        public int TotalActiveUsersInLastSixMonths { get; set; }
        public int TotalActivePlayersInLastSixMonths { get; set; }
        public int TotalActiveCoachesInLastSixMonths { get; set; }
        public int TotalActiveParentsInLastSixMonths { get; set; }
    }

    public class DailyActiveUsers
    {
        public int ActivePlayers { get; set; }
        public int ActiveCoaches { get; set; }
        public int ActiveParents { get; set; }
        public int ActiveUsersInDay { get; set; }
        public DateTime LogDate { get; set; }

    }
}
