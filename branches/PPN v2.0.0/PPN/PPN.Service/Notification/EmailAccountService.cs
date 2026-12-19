using PPN.Entities.Models.Notification;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Service.Notification
{
    public interface IEmailAccountService : IService<EmailAccount>
    {
    }

    public class EmailAccountService : Service<EmailAccount>, IEmailAccountService
    {
        public EmailAccountService(IRepositoryAsync<EmailAccount> repository)
            : base(repository)
        {
        }
    }
}
