using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.Payment;

namespace PPN.Service.Payment
{
    public interface IPaymentReportService
    {
        //THIS PROCEDURE IS USED TO CHECK DAILY CREDIT CARD PAYMENT DETAIL DONE BY PLAYER From PPN Admin View
        DailyEventPaymentCollectedDetailPagination GetDailyEventPaymentCollectedDetail(PaymentReportCommonInput input);
        DailyEventPaymentCashCheckDetailPagination GetDailyEventPaymentCashChequeDetail(PaymentReportCommonInput input);
        PendingEventPaymentDetailPagination GetPendingEventPaymentDetail(PaymentReportCommonInput input);

        DailyEventPaymentDetailPagination GetDailyEventPaymentDetail(PaymentReportCommonInput input);
        DailyMembershipPaymentDetailPagination GetDailyMembershipPaymentDetail(OrgMembershipPaymentReportCommonInput input);

        DailyEventPaymentDetailPagination GetEventPaymentReportByUser(EventPaymentReportOfUser_SpInput input);
    }

    public class PaymentReportService : IPaymentReportService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public PaymentReportService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public DailyEventPaymentCollectedDetailPagination GetDailyEventPaymentCollectedDetail(PaymentReportCommonInput input)
        {
            var sp = new StoredProc<PaymentReportCommonInput>(typeof(DailyEventPaymentCollectedDetailModel), typeof(Pagination)).HasName("[Rep.ByOrg.DailyEventPaymentCollectedDetail.PPN]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var result = new DailyEventPaymentCollectedDetailPagination
            {
                EventPayment = rl.ToList<DailyEventPaymentCollectedDetailModel>(),
                Pagination = paginationItm
            };
            return result;
        }

        public DailyEventPaymentCashCheckDetailPagination GetDailyEventPaymentCashChequeDetail(PaymentReportCommonInput input)
        {
            var sp = new StoredProc<PaymentReportCommonInput>(typeof(DailyEventPaymentCashCheckDetailModel), typeof(Pagination)).HasName("[Rep.ByOrg.DailyEventPaymentReceivableDetail.PPN]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var result = new DailyEventPaymentCashCheckDetailPagination
            {
                EventPaymentCashCheck = rl.ToList<DailyEventPaymentCashCheckDetailModel>(),
                Pagination = paginationItm
            };
            return result;
        }


        public PendingEventPaymentDetailPagination GetPendingEventPaymentDetail(PaymentReportCommonInput input)
        {
            var sp = new StoredProc<PaymentReportCommonInput>(typeof(PendingEventPaymentDetailModel), typeof(Pagination)).HasName("[Rep.ByOrg.PendingEventPayment]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var result = new PendingEventPaymentDetailPagination
            {
                PendingEventPayment = rl.ToList<PendingEventPaymentDetailModel>(),
                Pagination = paginationItm
            };
            return result;
        }

        public DailyEventPaymentDetailPagination GetDailyEventPaymentDetail(PaymentReportCommonInput input)
        {
            var sp = new StoredProc<PaymentReportCommonInput>(typeof(DailyEventPaymentDetailModel), typeof(Pagination)).HasName("[Rep.ByOrg.DailyEventPaymentDetail.PPN]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var result = new DailyEventPaymentDetailPagination
            {
                DailyEventPayment = rl.ToList<DailyEventPaymentDetailModel>(),
                Pagination = paginationItm
            };
            return result;
        }

        public DailyEventPaymentDetailPagination GetEventPaymentReportByUser(EventPaymentReportOfUser_SpInput input)
        {
            var sp = new StoredProc<EventPaymentReportOfUser_SpInput>(typeof(DailyEventPaymentDetailModel), typeof(Pagination)).HasName("[sp.Rep.EventMeta.GetPlayerReport]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var result = new DailyEventPaymentDetailPagination
            {
                DailyEventPayment = rl.ToList<DailyEventPaymentDetailModel>(),
                Pagination = paginationItm
            };
            return result;
        }

        public DailyMembershipPaymentDetailPagination GetDailyMembershipPaymentDetail(OrgMembershipPaymentReportCommonInput input)
        {
            var sp = new StoredProc<OrgMembershipPaymentReportCommonInput>(typeof(DailyMembershipPaymentDetailModel), typeof(Pagination)).HasName("[Rep.ByOrg.DailyMembershipPaymentDetail.PPN]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var result = new DailyMembershipPaymentDetailPagination
            {
                DailyMembershipPayment = rl.ToList<DailyMembershipPaymentDetailModel>(),
                Pagination = paginationItm
            };
            return result;
        }
    }
}
