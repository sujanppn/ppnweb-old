using PPN.Entities.Models.Organization;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Service.Organization
{
    public interface IOrgEmailAccountService : IService<OrgEmailAccount>
    {
        OrgEmailAccount GetEmailAccountOfOrg(int orgId);
    }
    public class OrgEmailAccountService : Service<OrgEmailAccount>, IOrgEmailAccountService
    {
        public OrgEmailAccountService(IRepositoryAsync<OrgEmailAccount> repository)
            : base(repository)
        {

        }

        public OrgEmailAccount GetEmailAccountOfOrg(int orgId)
        {
            return this.Query(x => x.OrganizationId == orgId).Include(x => x.EmailAccount).Select().FirstOrDefault();
        }
    }
}
