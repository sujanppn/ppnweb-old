using PPN.Entities.Models.Measurement;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Service.Measurement
{
    public interface IUserBioMeasurementService : IService<UserBioMeasurement>
    {
    }

    public class UserBioMeasurementService : Service<UserBioMeasurement>, IUserBioMeasurementService
    {
        public UserBioMeasurementService(IRepositoryAsync<UserBioMeasurement> repository)
            : base(repository)
        {
        }
    }
}
