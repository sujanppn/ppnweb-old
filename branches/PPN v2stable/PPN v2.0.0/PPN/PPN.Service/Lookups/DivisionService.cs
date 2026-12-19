using PPN.Entities.Models.Lookups;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.Lookups
{

    public interface IDivisionService : IService<Division>
    {
    }

    public class DivisionService : Service<Division>, IDivisionService
    {
        public DivisionService(IRepositoryAsync<Division> repository)
            : base(repository)
        {
        }
    }
}
