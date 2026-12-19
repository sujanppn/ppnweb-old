using PPN.Entities.Models.User;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System.Collections.Generic;
using System.Linq;

namespace PPN.Service.User
{
  

    public interface IFamilyInfoService : IService<FamilyInfo>
    {
        IEnumerable<FamilyGuardian> GetUserGuardians(int userId);
        IEnumerable<FamilyGuardian> GetUserGuardians(List<int> userIds);
        IEnumerable<FamilyGuardian> GetNotificationReceivingUserGuardians(int userId);
        IEnumerable<FamilyGuardian> GetNotificationReceivingUserGuardians(List<int> userIds);
    }

    public class FamilyInfoService : Service<FamilyInfo>, IFamilyInfoService
    {
        public FamilyInfoService(IRepositoryAsync<FamilyInfo> repository)
            : base(repository)
        {
        }

        public IEnumerable<FamilyGuardian> GetUserGuardians(int userId)
        {
            return this.Query(x => x.UserId == userId && x.UseAsGuardian == true && x.DeletedDate == null).Select(x => new FamilyGuardian()
            {
                Email = x.Email,
                FamilyInfoId = x.FamilyInfoId,
                FirstName = x.FirstName,
                LastName = x.LastName,
                PhoneNumber = x.PhoneNumber,
                ReceiveNotification = x.ReceiveNotification,
                RelationId = x.RelationId,
                UserId = x.UserId
            });
        }

        public IEnumerable<FamilyGuardian> GetUserGuardians(List<int> userIds)
        {
            return this.Query(x => x.UseAsGuardian == true && x.DeletedDate == null && userIds.Contains(x.UserId)).Select(x => new FamilyGuardian()
            {
                Email = x.Email,
                FamilyInfoId = x.FamilyInfoId,
                FirstName = x.FirstName,
                LastName = x.LastName,
                PhoneNumber = x.PhoneNumber,
                ReceiveNotification = x.ReceiveNotification,
                RelationId = x.RelationId,
                UserId = x.UserId
            });
        }

        public IEnumerable<FamilyGuardian> GetNotificationReceivingUserGuardians(int userId)
        {
            return this.GetUserGuardians(userId).Where(x => x.ReceiveNotification == true);
        }

        public IEnumerable<FamilyGuardian> GetNotificationReceivingUserGuardians(List<int> userIds)
        {
            return this.GetUserGuardians(userIds).Where(x => x.ReceiveNotification == true);
        }
    }
}
