using PPN.Entities.Models.User;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.User
{
    public interface IPlayerDraftService : IService<PlayerDraft>
    {
    }

    public class PlayerDraftService : Service<PlayerDraft>, IPlayerDraftService
    {
        public PlayerDraftService(IRepositoryAsync<PlayerDraft> repository)
            : base(repository)
        {
        }
    }
}
