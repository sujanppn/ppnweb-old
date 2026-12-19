using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.Notification
{
    public interface INotificationService : IService<Entities.Models.Notification.Notification>
    {
    }

    public class NotificationService : Service<Entities.Models.Notification.Notification>, INotificationService
    {
        public NotificationService(IRepositoryAsync<Entities.Models.Notification.Notification> repository)
            : base(repository)
        {
        }
    }
}
