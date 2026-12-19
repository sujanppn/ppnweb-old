using PPN.Entities.Models.Sports;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Service.Sports
{
    public interface ISportsDominantPlaceService : IService<SportsDominantPlace>
    {
    }

    public class SportsDominantPlaceService : Service<SportsDominantPlace>, ISportsDominantPlaceService
    {
        public SportsDominantPlaceService(IRepositoryAsync<SportsDominantPlace> repository)
            : base(repository)
        {
        }
    }
}
