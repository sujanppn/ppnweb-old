using PPN.Entities.Models.Coach;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.Coach
{
    public interface ICoachRoleService : IService<CoachRole>
    {
    }
    public class CoachRoleService : Service<CoachRole>, ICoachRoleService
    {
        public CoachRoleService(IRepositoryAsync<CoachRole> repository): base(repository)
        {
        }
    }
}
