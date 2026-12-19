using PPN.Entities.Models.Lookups;
using PPN.Entities.StoredProcedures.Models;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System.Linq;
using System.Collections.Generic;

namespace PPN.Service.Lookups
{
    public interface IAgeGroupService : IService<AgeGroup>
    {
        List<MySelectModel> GetAgeGroupDdl();
        List<MySelectModel> GetAgeGroupDdlBySports(int sportsId);
    }

    public class AgeGroupService : Service<AgeGroup>, IAgeGroupService
    {
        public AgeGroupService(IRepositoryAsync<AgeGroup> repository)
            : base(repository)
        {
        }

        public List<MySelectModel> GetAgeGroupDdl()
        {
            return this.Query(x => x.IsActive && x.DeletedDate == null).Select(x => new MySelectModel() { Id = x.GroupId, Value = x.GroupName }).OrderBy(x => x.Value).ToList();
        }

        public List<MySelectModel> GetAgeGroupDdlBySports(int sportsId)
        {
            return this.Query(x => x.IsActive && x.DeletedDate == null && x.SportsId == sportsId).Select(x => new MySelectModel() { Id = x.GroupId, Value = x.GroupName }).OrderBy(x => x.Value).ToList();
        }
    }
}
