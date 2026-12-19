using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.Discount;
using PPN.Entities.StoredProcedures.Models.Lookup;

namespace PPN.Service.Discount
{
    public interface IDiscountService
    {
        void DiscountUpdate(ref DiscountUpdateInput model);

        DiscountModelPagination DiscountGet(DiscountGetInputModel model);
        DiscountAppliedToEventsPagination DiscountAppliedToEventsGet(DiscountAppliedToEventsGet model); 

        void DiscountAppliedToEvent(ref DiscountAppliedToEventsInput model);
        DiscountUsageHistoryPagination DiscountUsageHistoryGet(DiscountUsageHistoryGetInput model);

    }

    public class DiscountService : IDiscountService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public DiscountService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public void DiscountUpdate(ref DiscountUpdateInput model)
        {
            var sp = new StoredProc<DiscountUpdateInput>().HasName("[sp.Discount.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public DiscountModelPagination DiscountGet(DiscountGetInputModel model)
        {
            var sp = new StoredProc<DiscountGetInputModel>(typeof(DiscountModel), typeof(Pagination)).HasName("[sp.Discount.Get]");
           
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new DiscountModelPagination
            {
                DiscountsList = rl.ToList<DiscountModel>(),
                Pagination = paginationItm
            };
            return orgP;
        }

        public DiscountAppliedToEventsPagination DiscountAppliedToEventsGet(DiscountAppliedToEventsGet model)
        {
            var sp = new StoredProc<DiscountAppliedToEventsGet>(typeof(DiscountAppliedToEventsModel), typeof(Pagination)).HasName("[sp.DiscountAppliedToEvents.Get]");

            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new DiscountAppliedToEventsPagination
            {
                DiscountEventsList = rl.ToList<DiscountAppliedToEventsModel>(),
                Pagination = paginationItm
            };
            return orgP;
        }

        public void DiscountAppliedToEvent(ref DiscountAppliedToEventsInput model)
        {
            var sp = new StoredProc<DiscountAppliedToEventsInput>().HasName("[sp.DiscountAppliedToEvents.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public DiscountUsageHistoryPagination DiscountUsageHistoryGet(DiscountUsageHistoryGetInput model)
        {
            var sp = new StoredProc<DiscountUsageHistoryGetInput>(typeof(DiscountUsageHistory), typeof(Pagination)).HasName("[Sp.DiscountHistory.GetList]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new DiscountUsageHistoryPagination
            {
                DiscountUsageHistory = rl.ToList<DiscountUsageHistory>(),
                Pagination = paginationItm
            };
            return orgP;
        }
    }

}
