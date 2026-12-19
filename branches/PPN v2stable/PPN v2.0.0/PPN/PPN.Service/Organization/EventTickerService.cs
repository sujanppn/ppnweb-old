using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.Lookup;
using Service.Pattern;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Service.Organization
{
    public interface IEventTickerService
    {
        IEnumerable<EventTicker> GetTicker(int userId, DateTime? validUpto, string userTimeZone, int organizationId=0,int pageNumber = 1, int pageSize = 20, int showAll = 0);
        IEnumerable<ShowTicker> GetValidTicker(int userId, string userTimeZone, int pageNumber, int pageSize, int showAll, int organizationId = 0);
        void SaveTicker(EventTickerUpdateModel model);
    }
    public class EventTickerService : IEventTickerService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        private StoredProc<EventTickerGetInput> userTicker = new StoredProc<EventTickerGetInput>(typeof(EventTicker), typeof(Pagination)).HasName("[sp.EventTicker.Get]");

        private StoredProc<EventTickerUpdateModel> updateTicker = new StoredProc<EventTickerUpdateModel>().HasName("[sp.EventTicker.Update]");

        public EventTickerService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }
        public IEnumerable<EventTicker> GetTicker(int userId, DateTime? validUpto, string userTimeZone, int organizationId=0, int pageNumber = 1, int pageSize = 20, int showAll = 0)
        {
            EventTickerGetInput input = new EventTickerGetInput
            {
                UserId = userId,
                ValidUpto = validUpto,
                UserTimeZone = userTimeZone,
                PageNumber = pageNumber,
                PageSize = pageSize,
                ShowAll = showAll,
                OrganizationId = organizationId

            };

            var rl = _ppnStoredProcs.ExecSp<EventTickerGetInput>(userTicker, input);
            return rl.ToList<EventTicker>();
        }

        public IEnumerable<ShowTicker> GetValidTicker(int userId, string userTimeZone, int pageNumber = 1, int pageSize = 20, int showAll = 0, int organizationId = 0)
        {
            double offset = 0;
            double.TryParse(userTimeZone, out offset);
            EventTickerGetInput input = new EventTickerGetInput
            {
                UserId = userId,
                ValidUpto = DateTime.UtcNow.AddMinutes(offset * (-1)),
                UserTimeZone = userTimeZone,
                PageNumber = pageNumber,
                PageSize = pageSize,
                ShowAll = showAll,
                OrganizationId = organizationId
            };

            var rl = _ppnStoredProcs.ExecSp<EventTickerGetInput>(userTicker, input);
            var tickerList = rl.ToList<EventTicker>();
            return tickerList.Select(x => new ShowTicker() { StartDate = x.StartDate, TickerData = x.TickerData});
        }

        public void SaveTicker(EventTickerUpdateModel model)
        {
            _ppnStoredProcs.ExecSp<EventTickerUpdateModel>(updateTicker, model);
        }
    }
}
