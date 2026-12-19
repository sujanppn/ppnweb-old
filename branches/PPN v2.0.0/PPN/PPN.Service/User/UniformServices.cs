using PPN.Entities.Models.User;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.User
{
  
    public interface IUniformServices : IService<Uniforms>
    {
    }

    public class UniformServices : Service<Uniforms>, IUniformServices
    {
        public UniformServices(IRepositoryAsync<Uniforms> repository)
            : base(repository)
        {
        }
    }

    public interface IPlayerUniformMeasurementServices : IService<UserUniformMeasurement>
    {
    }

    public class PlayerUniformMeasurementServices : Service<UserUniformMeasurement>, IPlayerUniformMeasurementServices
    {
        public PlayerUniformMeasurementServices(IRepositoryAsync<UserUniformMeasurement> repository)
            : base(repository)
        {
        }
    }
}
