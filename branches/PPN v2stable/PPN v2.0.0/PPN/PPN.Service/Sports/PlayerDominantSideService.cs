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
    public interface IPlayerDominantSideService : IService<PlayerDominantSide>
    {
    }

    public class PlayerDominantSideService : Service<PlayerDominantSide>, IPlayerDominantSideService
    {
        public PlayerDominantSideService(IRepositoryAsync<PlayerDominantSide> repository)
            : base(repository)
        {
        }
    }
}
