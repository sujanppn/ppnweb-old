using PPN.Entities.Models.User;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Service.User
{
    public interface IUserAgentService : IService<UserAgent>
    {
    }

    public class UserAgentService : Service<UserAgent>, IUserAgentService
    {
        public UserAgentService(IRepositoryAsync<UserAgent> repository)
            : base(repository)
        {
        }
    }
}
