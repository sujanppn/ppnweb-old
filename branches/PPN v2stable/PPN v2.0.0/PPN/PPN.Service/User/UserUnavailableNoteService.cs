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
    public interface IUserUnavailableNoteService : IService<UserUnavailableNote>
    {
    }

    public class UserUnavailableNoteService : Service<UserUnavailableNote>, IUserUnavailableNoteService
    {
        public UserUnavailableNoteService(IRepositoryAsync<UserUnavailableNote> repository)
            : base(repository)
        {
        }
    }
}
