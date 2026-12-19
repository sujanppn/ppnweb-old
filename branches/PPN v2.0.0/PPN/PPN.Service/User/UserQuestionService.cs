using PPN.Entities.Models.User;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.User
{

    public interface IUserQuestionService : IService<UserQuestion>
    {
    }

    public class UserQuestionService : Service<UserQuestion>, IUserQuestionService
    {
        public UserQuestionService(IRepositoryAsync<UserQuestion> repository)
            : base(repository)
        {
        }
    }

    public interface IUserQuestionAnsService : IService<UserQuestionAns>
    {
    }

    public class UserQuestionAnsService : Service<UserQuestionAns>, IUserQuestionAnsService
    {
        public UserQuestionAnsService(IRepositoryAsync<UserQuestionAns> repository)
            : base(repository)
        {
        }
    }


}
