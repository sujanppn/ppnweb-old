using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using PPN.Entities.Models.Organization;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.Organization
{
    public interface IOrgDesignationService : IService<OrgDesignation>
    {
    }

    public class OrgDesignationService : Service<OrgDesignation>, IOrgDesignationService
    {
        public OrgDesignationService(IRepositoryAsync<OrgDesignation> repository)
            : base(repository)
        {
        }
    }
}
