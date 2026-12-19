using PPN.Entities.Models.Lookups;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.Lookups
{
  

    public interface IStateProvinceService : IService<StateProvince>
    {
    }

    public class StateProvinceService : Service<StateProvince>, IStateProvinceService
    {
        public StateProvinceService(IRepositoryAsync<StateProvince> repository)
            : base(repository)
        {
        }
    }
}
