using PPN.Entities.Models.User;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.User
{
    public interface IPlayerCollegeChoiceService : IService<PlayerCollegeChoice>
    {
    }

    public class PlayerCollegeChoiceService : Service<PlayerCollegeChoice>, IPlayerCollegeChoiceService
    {
        public PlayerCollegeChoiceService(IRepositoryAsync<PlayerCollegeChoice> repository)
            : base(repository)
        {
        }
    }
}
