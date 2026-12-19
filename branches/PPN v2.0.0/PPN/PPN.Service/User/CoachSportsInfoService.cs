using PPN.Entities.Models.User;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.User
{
    public interface ICoachSportsInfoService : IService<CoachSportsInfo>
    {
    }

    public class CoachSportsInfoService : Service<CoachSportsInfo>, ICoachSportsInfoService
    {
        public CoachSportsInfoService(IRepositoryAsync<CoachSportsInfo> repository)
            : base(repository)
        {
        }
    }
}
