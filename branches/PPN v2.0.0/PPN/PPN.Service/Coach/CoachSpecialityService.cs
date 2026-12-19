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
    public interface ICoachSpecialityService : IService<CoachSpeciality>
    {
    }
    public class CoachSpecialityService : Service<CoachSpeciality>, ICoachSpecialityService
    {
        public CoachSpecialityService(IRepositoryAsync<CoachSpeciality> repository)
            : base(repository)
        {
        }
    }
}
