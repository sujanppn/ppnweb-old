using PPN.Entities.Models.Lookups;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.Lookups
{

    public interface IPositionService : IService<Position>
    {
    }

    public class PositionService : Service<Position>, IPositionService
    {
        public PositionService(IRepositoryAsync<Position> repository)
            : base(repository)
        {
        }
    }
}
