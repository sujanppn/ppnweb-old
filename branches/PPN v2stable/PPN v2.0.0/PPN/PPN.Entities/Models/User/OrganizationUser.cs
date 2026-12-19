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
        //public virtual string Id
        //{
        //    get { return UserId.ToString(); }
        //    set { Id = UserId.ToString(); }
        //}
    }
}
