using PPN.Entities.Models.Organization;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.Organization
{
   
    public interface IOrgSeasonService : IService<OrgSeason>
    {
    }

    public class OrgSeasonService : Service<OrgSeason>, IOrgSeasonService
    {
        public OrgSeasonService(IRepositoryAsync<OrgSeason> repository)
            : base(repository)
        {
        }
    }
}
