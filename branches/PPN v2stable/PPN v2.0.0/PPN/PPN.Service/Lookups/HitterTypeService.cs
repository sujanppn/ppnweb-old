using PPN.Entities.Models.Lookups;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Service.Lookups
{
    public interface IHitterTypeService : IService<HitterType>
    {
    }

    public class HitterTypeService : Service<HitterType>, IHitterTypeService
    {
        public HitterTypeService(IRepositoryAsync<HitterType> repository)
            : base(repository)
        {
        }
    }
}
