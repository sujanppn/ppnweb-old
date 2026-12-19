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
    public interface ICoachWiseSpecialityService : IService<CoachWiseSpeciality>
    {
    }
    public class CoachWiseSpecialityService : Service<CoachWiseSpeciality>, ICoachWiseSpecialityService
    {
        public CoachWiseSpecialityService(IRepositoryAsync<CoachWiseSpeciality> repository)
            : base(repository)
        {
        }
    }
}
