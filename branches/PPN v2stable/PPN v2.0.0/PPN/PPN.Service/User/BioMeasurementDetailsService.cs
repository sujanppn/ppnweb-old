using PPN.Entities.Models.User;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.User
{
   public interface IBioMeasurementDetailsService : IService<BioMeasurementDetails>
    {
    }

    public class BioMeasurementDetailsService : Service<BioMeasurementDetails>, IBioMeasurementDetailsService
    {
        public BioMeasurementDetailsService(IRepositoryAsync<BioMeasurementDetails> repository)
            : base(repository)
        {
        }
    }
}
