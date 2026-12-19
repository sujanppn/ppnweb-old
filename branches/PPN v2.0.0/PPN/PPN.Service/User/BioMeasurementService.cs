using PPN.Entities;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.User
{
    public interface IBioMeasurementService : IService<BioMeasurement>
    {
    }

    public class BioMeasurementService : Service<BioMeasurement>, IBioMeasurementService
    {
        public BioMeasurementService(IRepositoryAsync<BioMeasurement> repository)
            : base(repository)
        {
        }
    }
}
