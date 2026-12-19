using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using PPN.Entities.StoredProcedures.Models.Scheduler;
using CodeFirstStoredProcs;
using PPN.Entities;
using System.Data.SqlClient;
using System.Data;

namespace PPN.Service.Coach
{
    public interface ICoachCalendarService
    {
        List<EventCoachCalendar> GetEventCoachCalendar(EventCoachCalendarParamModel paramModel);
        int GetEventSignedUpCount(Int64 eventMetaId);
    }
    public class CoachCalendarService : ICoachCalendarService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public CoachCalendarService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public List<EventCoachCalendar> GetEventCoachCalendar(EventCoachCalendarParamModel paramModel)
        {
            var sp = new StoredProc<EventCoachCalendarParamModel>(typeof(EventCoachCalendar)).HasName("[sp.EventMeta.CoachCalendar]");
            var rl = _ppnStoredProcs.ExecSp(sp, paramModel);
            var data = rl.ToList<EventCoachCalendar>().ToList();
            return data;
        }

        public int GetEventSignedUpCount(Int64 eventMetaId)
        {
            var sp = new StoredProc("[EM.SignUpCount.Get]");
            //var sp = new StoredProc<OrgSharedFileGetModel>().HasName("[SF.OrgSharedFile.GetDetail]");
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            p[1] = new SqlParameter("@EventSignUpCount", SqlDbType.Int) {
                Direction = ParameterDirection.Output
            };

            _ppnStoredProcs.ExecSp(sp, p);
            return int.Parse(p[1].Value.ToString());
        }
    }
}
