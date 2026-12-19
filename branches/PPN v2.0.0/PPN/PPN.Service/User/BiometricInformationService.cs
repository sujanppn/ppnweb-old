using PPN.Entities.Models.User;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.User
{
    public interface IBiometricInformationService : IService<BiometricInformation>
    {
    }

    public class BiometricInformationService : Service<BiometricInformation>, IBiometricInformationService
    {
        public BiometricInformationService(IRepositoryAsync<BiometricInformation> repository)
            : base(repository)
        {
        }
    }

}
