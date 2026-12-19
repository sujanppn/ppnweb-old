using Repository.Pattern.Repositories;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using PPN.Entities.Models.Organization;
using Service.Pattern;

namespace PPN.Service.Organization
{


    public interface IOrganizationManagementService : IService<OrganizationManagement>
    {
    }

    public class OrganizationManagementService : Service<OrganizationManagement>, IOrganizationManagementService
    {
        public OrganizationManagementService(IRepositoryAsync<OrganizationManagement> repository)
            : base(repository)
        {
        }
    }

    public interface IOrganizationManagementDetailService : IService<OrganizationManagementDetail>
    {
    }

    public class OrganizationManagementDetailService : Service<OrganizationManagementDetail>, IOrganizationManagementDetailService
    {
        public OrganizationManagementDetailService(IRepositoryAsync<OrganizationManagementDetail> repository)
            : base(repository)
        {
        }
    }
}
