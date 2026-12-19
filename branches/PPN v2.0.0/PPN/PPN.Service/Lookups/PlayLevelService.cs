using PPN.Entities.Models.Lookups;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.Lookups
{
   

    public interface IPlayLevelService : IService<PlayLevel>
    {
    }

    public class PlayLevelService : Service<PlayLevel>, IPlayLevelService
    {
        public PlayLevelService(IRepositoryAsync<PlayLevel> repository)
            : base(repository)
        {
        }
    }


}
