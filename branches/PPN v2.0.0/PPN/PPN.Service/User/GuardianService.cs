using System.Collections.Generic;
using System.Linq;
using PPN.Entities.Models.User;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.User
{
    public interface IGuardianService : IService<Guardian>
    {
        List<Guardian> GetUserGuardians(int userId);

        List<Guardian> GetUserGuardians(List<int> userIds);
        void AddGuardian(Guardian guardian);
        void UpdateGuardian(Guardian guardian);
    }

    public class GuardianService : Service<Guardian>, IGuardianService
    {
        public GuardianService(IRepositoryAsync<Guardian> repository)
            : base(repository)
        {
        }

        public List<Guardian> GetUserGuardians(int userId)
        {
            return Query(x => x.UserId == userId).Select().ToList();
        }

        public List<Guardian> GetUserGuardians(List<int> userIds)
        {
            return Query(x => userIds.Contains(x.UserId)).Select().ToList();
        }

        public void AddGuardian(Guardian guardian)
        {
            Insert(guardian);
        }

        public void UpdateGuardian(Guardian guardian)
        {
            Update(guardian);
        }
    }
}
