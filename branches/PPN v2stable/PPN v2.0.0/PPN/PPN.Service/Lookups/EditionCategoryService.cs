using PPN.Entities.Models.Lookups;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.Lookups
{

    public interface IEditionCategoryService : IService<EditionCategory>
    {
    }
    public class EditionCategoryService : Service<EditionCategory>, IEditionCategoryService
    {
        public EditionCategoryService(IRepositoryAsync<EditionCategory> repository)
            : base(repository)
        {
        }
    }
}
