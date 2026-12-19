using PPN.Entities.Models.Lookups;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.Lookups
{
  
    public interface ITeamTypeService : IService<TeamType>
    {
    }

    public class TeamTypeService : Service<TeamType>, ITeamTypeService
    {
        public TeamTypeService(IRepositoryAsync<TeamType> repository)
            : base(repository)
        {
        }
    }
}
