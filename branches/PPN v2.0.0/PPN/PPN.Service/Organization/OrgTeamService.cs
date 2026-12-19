using PPN.Entities.Models.Organization;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.Organization
{
    public interface IOrgTeamService : IService<OrgTeam>
    {
    }

    public class OrgTeamService : Service<OrgTeam>, IOrgTeamService
    {
        public OrgTeamService(IRepositoryAsync<OrgTeam> repository)
            : base(repository)
        {
        }
    }
}
