using PPN.Entities.Models.Lookups;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.Lookups
{

    public interface IGoverningBodyService : IService<GoverningBody>
    {
    }

    public class GoverningBodyService : Service<GoverningBody>, IGoverningBodyService
    {
        public GoverningBodyService(IRepositoryAsync<GoverningBody> repository)
            : base(repository)
        {
        }
    }
}
