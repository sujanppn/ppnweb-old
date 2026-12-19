using PPN.Entities.Models.User;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.User
{
    public interface IPreviousPositionService : IService<PreviousPosition>
    {
    }

    public class PreviousPositionService : Service<PreviousPosition>, IPreviousPositionService
    {
        public PreviousPositionService(IRepositoryAsync<PreviousPosition> repository)
            : base(repository)
        {
        }
    }
}
