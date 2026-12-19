using PPN.Entities.Models.Lookups;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.Lookups
{

    public interface IEthnicityService : IService<Ethnicity>
    {
    }

    public class EthnicityService : Service<Ethnicity>, IEthnicityService
    {
        public EthnicityService(IRepositoryAsync<Ethnicity> repository)
            : base(repository)
        {
        }
    }
}
