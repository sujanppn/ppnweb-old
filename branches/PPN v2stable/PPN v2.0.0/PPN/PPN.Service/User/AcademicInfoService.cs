using PPN.Entities.Models.User;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.User
{
    public interface IAcademicInfoService : IService<AcademicInfo>
    {
    }
    public class AcademicInfoService : Service<AcademicInfo>, IAcademicInfoService
    {
        public AcademicInfoService(IRepositoryAsync<AcademicInfo> repository)
            : base(repository)
        {
        }
    }
}