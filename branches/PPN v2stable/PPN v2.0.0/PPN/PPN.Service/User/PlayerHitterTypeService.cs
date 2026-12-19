using PPN.Entities.Models.User;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.User
{
    public interface IPlayerHitterTypeService : IService<PlayerHitterType>
    {
    }

    public class PlayerHitterTypeService : Service<PlayerHitterType>, IPlayerHitterTypeService
    {
        public PlayerHitterTypeService(IRepositoryAsync<PlayerHitterType> repository)
            : base(repository)
        {
        }
    }
}
