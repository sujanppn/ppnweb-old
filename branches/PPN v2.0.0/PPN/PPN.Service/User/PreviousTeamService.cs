using PPN.Entities.Models.User;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.User
{
    public interface IPreviousTeamService : IService<PreviousTeam>
    {
    }

    public class PreviousTeamService : Service<PreviousTeam>, IPreviousTeamService
    {
        public PreviousTeamService(IRepositoryAsync<PreviousTeam> repository)
            : base(repository)
        {
        }
    }
}
