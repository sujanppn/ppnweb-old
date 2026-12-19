using PPN.Entities.Models.Lookups;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System.Collections.Generic;

namespace PPN.Service.Lookups
{
  
    public interface ILicenseTypeService : IService<LicenseType>
    {
    }

    public class LicenseTypeService : Service<LicenseType>, ILicenseTypeService
    {
        public LicenseTypeService(IRepositoryAsync<LicenseType> repository)
            : base(repository)
        {
        }

    }
}
