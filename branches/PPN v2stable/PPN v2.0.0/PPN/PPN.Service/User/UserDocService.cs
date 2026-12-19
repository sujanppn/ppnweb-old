using PPN.Entities.Models.User;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.User
{
    
    public interface IUserDocService : IService<UserDoc>
    {
    }

    public class UserDocService : Service<UserDoc>, IUserDocService
    {
        public UserDocService(IRepositoryAsync<UserDoc> repository)
            : base(repository)
        {
        }
    }
}
