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
    public interface IBioCategoryService : IService<BioCategory>
    {
    }

    public class BioCategoryService : Service<BioCategory>, IBioCategoryService
    {
        public BioCategoryService(IRepositoryAsync<BioCategory> repository)
            : base(repository)
        {
        }
    }


}
