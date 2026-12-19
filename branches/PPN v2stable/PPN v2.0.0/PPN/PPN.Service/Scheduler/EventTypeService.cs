using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Models.Scheduler;
using PPN.Service.User;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace PPN.Service.Scheduler
{
    public interface IEventTypeService : IService<EventType>
    {
        string GetEventTypeLookupNameFromEventTypeId(int? EventTypeId);
        Task<List<EventType>> GetEventTypes(int? orgId=null, int? sportsId=null);

    }

    public class EventTypeService : Service<EventType>, IEventTypeService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public EventTypeService(IRepositoryAsync<EventType> repository)
            : base(repository)
        {
            _ppnStoredProcs = new PPNContextSp();
        }
        
        public string GetEventTypeLookupNameFromEventTypeId(int? EventTypeId)
        {
            return this.Find(EventTypeId).LookUpName;
            
        }

        public async Task<List<EventType>> GetEventTypes(int? orgId = null, int? sportsId = null)
        {
            var sp = new StoredProc("[sp.EventType.Lookup.GET]", typeof(EventType));
            var p = new System.Data.SqlClient.SqlParameter[2];
            p[0] = new System.Data.SqlClient.SqlParameter("@OrganizationId", orgId);
            p[1] = new System.Data.SqlClient.SqlParameter("@SportsId", sportsId);
            var rl = await _ppnStoredProcs.ExecSpAsync(sp, p);
            return rl.ToList<EventType>();
             
        }
    }

    public interface IProgramTypeService : IService<ProgramType>
    {
        Dictionary<int, string> GetProgramTypes();
        Dictionary<int, string> GetProgramTypes(string requestingUserName);
    }

    public class ProgramTypeService : Service<ProgramType>, IProgramTypeService
    {
        private readonly IUserInfoService _userInfoService;
        public ProgramTypeService(IRepositoryAsync<ProgramType> repository, IUserInfoService userInfoService)
            : base(repository)
        {
            _userInfoService = userInfoService;
        }

        public Dictionary<int, string> GetProgramTypes()
        {
            var programTypes = this.Queryable().Where(x => x.DeletedDate == null);

            var query = from p in programTypes
                        select new
                        {
                            Id = p.ProgramTypeId,
                            Value = p.ProgramTypeName
                        };
            return query.ToDictionary(x => x.Id, y => y.Value);
        }

        public Dictionary<int, string> GetProgramTypes(string userName)
        {
            var userEditionCategory = _userInfoService.GetUserEditionCategory(userName);
            var programTypes = this.Queryable().Where(x => x.DeletedDate == null);
            if (userEditionCategory.ToLower() == "player")
            {
                programTypes = programTypes.Where(x => x.IsForPlayer == true);
            }
            else
            {
                programTypes = programTypes.Where(x => x.IsForCoach == true);
            }
            var query = from p in programTypes
                        select new
                        {
                            Id = p.ProgramTypeId,
                            Value = p.ProgramTypeName
                        };
            return query.ToDictionary(x => x.Id, y => y.Value);
        }
    }
}
