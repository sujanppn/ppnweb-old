using PPN.Entities.Models.User;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.User
{
    public interface IPlayerPositionService : IService<PlayerPosition>
    {
    }

    public class PlayerPositionService : Service<PlayerPosition>, IPlayerPositionService
    {
        public PlayerPositionService(IRepositoryAsync<PlayerPosition> repository)
            : base(repository)
        {
        }
    }
}
