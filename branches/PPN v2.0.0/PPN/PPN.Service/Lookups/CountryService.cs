using PPN.Entities.Models.Lookups;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.Lookups
{
    public interface ICountryService : IService<Country>
    {
    }

    public class CountryService : Service<Country>, ICountryService
    {
        public CountryService(IRepositoryAsync<Country> repository)
            : base(repository)
        {
        }
    }
}
