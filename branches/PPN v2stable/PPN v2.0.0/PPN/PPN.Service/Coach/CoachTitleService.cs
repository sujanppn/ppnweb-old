using PPN.Entities.Models.Coach;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Service.Coach
{
    public interface ICoachTitleService : IService<CoachTitleModel>
    {
    }
    public class CoachTitleService : Service<CoachTitleModel>, ICoachTitleService
    {
        public CoachTitleService(IRepositoryAsync<CoachTitleModel> repository)
            : base(repository)
        {
        }
    }
}
