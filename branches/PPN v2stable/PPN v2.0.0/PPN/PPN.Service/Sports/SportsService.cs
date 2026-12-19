using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Models.Sports;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.Sports;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.Sports
{
    public interface ISportsTypeService : IService<SportsType>
    {
        List<MySelectModelWithLookup> GetSportsDdl();
    }

    public class SportsTypeService : Service<SportsType>, ISportsTypeService
    {
        public SportsTypeService(IRepositoryAsync<SportsType> repository)
            : base(repository)
        {
        }

        public List<MySelectModelWithLookup> GetSportsDdl()
        {
            return Query(x => x.DeletedDate == null && x.IsActive).Select(x => new MySelectModelWithLookup { Id = x.SportsId, Value = x.SportsName,LookupName = x.DefSportsId}).OrderBy(x => x.Value).ToList();
        }
    }

    public interface ISportsService
    {
        List<InjuryStatusModel> InjuryStatusLookupGet(int? sportsId);
        List<InjuryTypeModel> InjuryTypeLookupGet(int? sportsId);

      
    }
    public class SportsService : ISportsService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public SportsService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public List<InjuryStatusModel> InjuryStatusLookupGet(int? sportsId)
        {
            var sp = new StoredProc("[sp.InjuryStatus.Get]", typeof(InjuryStatusModel));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@SportsId", sportsId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<InjuryStatusModel>().ToList();
            return data;
        }

        public List<InjuryTypeModel> InjuryTypeLookupGet(int? sportsId)
        {
            var sp = new StoredProc("[sp.InjuryType.Get]", typeof(InjuryTypeModel));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@SportsId", sportsId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<InjuryTypeModel>().ToList();
            return data;
        }
    }


}
