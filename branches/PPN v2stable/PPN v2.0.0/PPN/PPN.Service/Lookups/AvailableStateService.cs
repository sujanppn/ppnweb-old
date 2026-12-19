using PPN.Entities.Models.Lookups;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.Lookups
{
    public interface IAvailableStateService : IService<AvailableState>
    {
    }

    public class AvailableStateService : Service<AvailableState>, IAvailableStateService
    {
        public AvailableStateService(IRepositoryAsync<AvailableState> repository)
            : base(repository)
        {
        }
    }
}
