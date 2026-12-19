using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.Reports;
using System.Data;
using PPN.Entities.StoredProcedures.Models.Sports;

namespace PPN.Service.Reports
{
    public interface IReportService
    {
        TryoutReportPagination TryoutReportGet(TryoutReportInputModel model);
        TryoutReportPlayerPagination TryoutReportPlayerGet(TryoutReportPlayerInputModel model);
        List<EventListByFilterModel> EventListByFilterGet(EventListByFilterInputModel model);
        List<EventListByFilterModel> PlayerEventListGet(PlayerEventListInputModel model);
        List<EventListByFilterModel> PlayerEventListGetForComparisonReport(PlayerEventListInputModel model);

        AvailabilityReportPagination AvailabilityReportGet(AvailabilityReportGetInputModel model);
        List<UserAvailabilityReportModel> UserInjuredHistoryGet(UserInjuredHistoryInputGetModel model);
        List<SeasonTeamGameAvailableReportModel> SeasonTeamGameAvailableReportGet(SeasonTeamGameYearlyAvailableReportGetInput input);

        List<SeasonTeamGameYearlyAvailableReportModel> SeasonTeamGameYearlyAvailableReportGet(SeasonTeamGameYearlyAvailableReportGetInput input);

        //SeasonTeamGameYearlyAvailableReportGet

        SurveyReportModel SurveyReportGet(SurveyReportInputModel model);
        PaymentEventPagination PaymentEventGet(TryoutReportInputModel model);
        PaymentEventPlayerPagination PaymentEventPlayerListGet(PaymentEventInputModel model);

        List<OrgPaymentReportModel> OrgPaymentReport(int requestingUserId, int organizationId, DateTime startDate, DateTime endDate);
        List<OrgPaymentReportModel> PartnerMonthwiseReport(int requestingUserId, int partnerId, DateTime startDate, DateTime endDate);

        List<OrgMonthlyPaymentReportModel> OrgPaymentReportMonthly(int year, int month, int userId);
        List<PartnerContactedByUserReportModel> PartnerContactedReportMonthly(int year, int month, int userId);

        //Rep.PPNIncomeOrganizationwise
        List<PPNIncomeOrganizationwiseModel> PPNIncomeOrganizationwiseGet(int year, int month, int userId);

        List<PPNIncomeOrganizationwiseDetailModel> PPNIncomeOrganizationwiseGetDetail(int organizationId, int year, int month, int userId);

        OrgPaymentReportModelWithBalance OrgPaymentReportV2(int requestingUserId, int organizationId, DateTime startDate, DateTime endDate);
        SurveyEventListByFilterModelPagination SurveyOverallReportByEventDate(SurveyEventListByFilterInputModel model);
        SurveyEventListByFilterModelPagination SurveyOverallReportByEventDateV2(SurveyEventListByFilterInputModelV2 model);
        ActivityPerformanceReportList ActivityPerformanceReportGet(Int64 eventMetaId, int userId, int requestingUserId);

        EventListByFilterModelPagination EventListByFilterGetWithPagination(EventListByFilterInputModel model);
        SurveyReportModel SurveyReportPublicGet(SurveyReportInputModel model);
    }
    public class ReportService : IReportService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public ReportService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }
        public TryoutReportPagination TryoutReportGet(TryoutReportInputModel model)
        {
            var sp = new StoredProc<TryoutReportInputModel>(typeof(TryoutReportModel), typeof(Pagination)).HasName("[Rep.Tryout.Getlist]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new TryoutReportPagination
            {
                TryoutReportModel = rl.ToList<TryoutReportModel>(),
                Pagination = paginationItm
            };
            return orgP;

        }
        public TryoutReportPlayerPagination TryoutReportPlayerGet(TryoutReportPlayerInputModel model)
        {
            var sp = new StoredProc<TryoutReportPlayerInputModel>(typeof(TryoutReportPlayerModel), typeof(Pagination)).HasName("[Rep.Tryout.PlayerList_V2]");
            var rl = _ppnStoredProcs.ExecSp(sp, 360, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new TryoutReportPlayerPagination
            {
                //TryoutActivityReportDetails = rl.ToList<TryoutActivityReportDetail>(),-- only players measurement gets returned
                TryoutReportPlayers = rl.ToList<TryoutReportPlayerModel>(),
                Pagination = paginationItm
            };
            return orgP;
        }

        public List<EventListByFilterModel> EventListByFilterGet(EventListByFilterInputModel model)
        {
            var sp = new StoredProc<EventListByFilterInputModel>(typeof(EventListByFilterModel)).HasName("[rep.EventListByFilter]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            return rl.ToList<EventListByFilterModel>();
        }

        public EventListByFilterModelPagination EventListByFilterGetWithPagination(EventListByFilterInputModel model)
        {
            //var sp = new StoredProc<EventListByFilterInputModel>(typeof(EventListByFilterModel)).HasName("[rep.EventListByFilter]");
            var sp = new StoredProc<EventListByFilterInputModel>(typeof(EventListByFilterModel), typeof(Pagination)).HasName("[rep.EventListByFilter]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var data = new EventListByFilterModelPagination
            {
                EventList = rl.ToList<EventListByFilterModel>(),
                Pagination = paginationItm
            };
            return data;
        }

        public List<EventListByFilterModel> PlayerEventListGet(PlayerEventListInputModel model)
        {
            var sp = new StoredProc<PlayerEventListInputModel>(typeof(EventListByFilterModel)).HasName("[rep.PlayerEventList]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            return rl.ToList<EventListByFilterModel>();
        }

        public List<EventListByFilterModel> PlayerEventListGetForComparisonReport(PlayerEventListInputModel model)
        {
            var sp = new StoredProc<PlayerEventListInputModel>(typeof(EventListByFilterModel)).HasName("[rep.PlayerEventListForComparisonReport]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            return rl.ToList<EventListByFilterModel>();
        }

        public AvailabilityReportPagination AvailabilityReportGet(AvailabilityReportGetInputModel model)
        {
            var sp = new StoredProc<AvailabilityReportGetInputModel>(typeof(AvailabilityReportModel), typeof(Pagination)).HasName("[Rep.OrgPlayer.AvailableStatus]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var surveyRep = new AvailabilityReportPagination
            {
                AvailabilityReport = rl.ToList<AvailabilityReportModel>(),
                Pagination = paginationItm
            };
            return surveyRep;
        }

        public List<UserAvailabilityReportModel> UserInjuredHistoryGet(UserInjuredHistoryInputGetModel model)
        {
            var sp = new StoredProc<UserInjuredHistoryInputGetModel>(typeof(UserAvailabilityReportModel)).HasName("[Rep.UserInjuredHistory]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            return rl.ToList<UserAvailabilityReportModel>();

        }

        public List<SeasonTeamGameAvailableReportModel> SeasonTeamGameAvailableReportGet(SeasonTeamGameYearlyAvailableReportGetInput model)
        {

            //var p = new SqlParameter[3];
            //p[0] = new SqlParameter("@SeasonTeamId", seasonTeamId);
            //p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            //p[2] = new SqlParameter("@IsSystemRequest", isSystemRequest);
            //var sp = new StoredProc("[sp.SeasonTeamPlayerAvailable]", typeof(SeasonTeamGameAvailableReportModel));
            //var rl = _ppnStoredProcs.ExecSp(sp, p);
            //return rl.ToList<SeasonTeamGameAvailableReportModel>();
            var sp = new StoredProc<SeasonTeamGameYearlyAvailableReportGetInput>(typeof(SeasonTeamGameAvailableReportModel)).HasName("[sp.SeasonTeamPlayerAvailable]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            return rl.ToList<SeasonTeamGameAvailableReportModel>();

        }

        public List<SeasonTeamGameYearlyAvailableReportModel> SeasonTeamGameYearlyAvailableReportGet(SeasonTeamGameYearlyAvailableReportGetInput input)
        {
            var sp = new StoredProc<SeasonTeamGameYearlyAvailableReportGetInput>(typeof(SeasonTeamGameYearlyAvailableReportModel)).HasName("[sp.SeasonTeamPlayerAvailablePercentage]");
            var rl = _ppnStoredProcs.ExecSp(sp, input);
            return rl.ToList<SeasonTeamGameYearlyAvailableReportModel>();
        }

        public SurveyEventListByFilterModelPagination SurveyOverallReportByEventDate(SurveyEventListByFilterInputModel model)
        {
            var sp = new StoredProc<SurveyEventListByFilterInputModel>(typeof(SurveyEventModel), typeof(Pagination)).HasName("[rep.SurveyReport]");
            var rl = _ppnStoredProcs.ExecSp(sp, 240, model);

            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var surveyRep = new SurveyEventListByFilterModelPagination
            {
                SurveyEventList = rl.ToList<SurveyEventModel>(),
                Pagination = paginationItm
            };

            return surveyRep;
        }

        public SurveyEventListByFilterModelPagination SurveyOverallReportByEventDateV2(SurveyEventListByFilterInputModelV2 model)
        {
            var sp = new StoredProc<SurveyEventListByFilterInputModelV2>(typeof(SurveyEventModel), typeof(Pagination)).HasName("[rep.SurveyReport_v2]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var surveyRep = new SurveyEventListByFilterModelPagination
            {
                SurveyEventList = rl.ToList<SurveyEventModel>(),
                Pagination = paginationItm
            };

            return surveyRep;
        }

        public SurveyReportModel SurveyReportGet(SurveyReportInputModel model)
        {
            var sp = new StoredProc<SurveyReportInputModel>(typeof(SurveyPlayerReportModel), typeof(SurveyTotals)).HasName("[Rep.SurveyQuesAnsReport.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, 240, model);
            var result = new SurveyReportModel()
            {
                PlayerReports = rl.ToList<SurveyPlayerReportModel>(),
                Totals = rl.ToList<SurveyTotals>().FirstOrDefault()
            };

            return result;
        }

        public SurveyReportModel SurveyReportPublicGet(SurveyReportInputModel model)
        {
            var sp = new StoredProc<SurveyReportInputModel>(typeof(SurveyPlayerReportModel), typeof(SurveyTotals)).HasName("[Rep.SurveyQuesAnsReportPublic.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, 240, model);
            var result = new SurveyReportModel()
            {
                PlayerReports = rl.ToList<SurveyPlayerReportModel>(),
                Totals = rl.ToList<SurveyTotals>().FirstOrDefault()
            };

            return result;
        }


        public PaymentEventPagination PaymentEventGet(TryoutReportInputModel model)
        {
            var sp = new StoredProc<TryoutReportInputModel>(typeof(PaymentEventModel), typeof(Pagination), typeof(EventTotalAmountCollected)).HasName("[Rep.PaymentEvent.Getlist]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var result = new PaymentEventPagination
            {
                PaymentEventList = rl.ToList<PaymentEventModel>(),
                TotalAmountCollectedModel = rl.ToList<EventTotalAmountCollected>().FirstOrDefault(),
                Pagination = paginationItm
            };
            return result;
        }


        public PaymentEventPlayerPagination PaymentEventPlayerListGet(PaymentEventInputModel model)
        {
            var sp = new StoredProc<PaymentEventInputModel>(typeof(PaymentEventPlayerModel), typeof(PaymentEventFeeModel), typeof(Pagination)).HasName("[Rep.PaymentEvent_Player.Getlist]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var result = new PaymentEventPlayerPagination
            {
                PaymentEventPlayerList = rl.ToList<PaymentEventPlayerModel>(),
                PaymentEventFee = rl.ToList<PaymentEventFeeModel>().FirstOrDefault(),
                Pagination = paginationItm
            };
            return result;
        }

        public List<OrgPaymentReportModel> OrgPaymentReport(int requestingUserId, int organizationId, DateTime startDate,
            DateTime endDate)
        {

            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[1] = new SqlParameter("@OrganizationId", organizationId);
            p[2] = new SqlParameter("@StartDate", startDate);
            p[3] = new SqlParameter("@EndDate", endDate);
            var sp = new StoredProc("[Rep.OrgPayment.GetV2]", typeof(OrgPaymentReportModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrgPaymentReportModel>();
        }


        public List<OrgPaymentReportModel> PartnerMonthwiseReport(int requestingUserId, int partnerId, DateTime startDate, DateTime endDate)
        {
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[1] = new SqlParameter("@PartnerId", partnerId);
            p[2] = new SqlParameter("@StartDate", startDate);
            p[3] = new SqlParameter("@EndDate", endDate);
            var sp = new StoredProc("[Rep.OrgPayment.GetV2]", typeof(OrgPaymentReportModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrgPaymentReportModel>();
        }

        public OrgPaymentReportModelWithBalance OrgPaymentReportV2(int requestingUserId, int organizationId, DateTime startDate,
           DateTime endDate)
        {

            var p = new SqlParameter[5];
            p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[1] = new SqlParameter("@OrganizationId", organizationId);
            p[2] = new SqlParameter("@StartDate", startDate);
            p[3] = new SqlParameter("@EndDate", endDate);
            p[4] = new SqlParameter("@LastBalance", SqlDbType.Decimal)
            {
                Direction = ParameterDirection.Output,
                Precision = 12,
                Scale = 2
            };
            var sp = new StoredProc("[Rep.OrgPayment.GetV2]", typeof(OrgPaymentReportModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);

            var data = new OrgPaymentReportModelWithBalance();
            data.LastBalance = Convert.ToDecimal(p[4].Value);
            data.Reports = rl.ToList<OrgPaymentReportModel>();
            return data;
        }

        public ActivityPerformanceReportList ActivityPerformanceReportGet(Int64 eventMetaId, int userId, int requestingUserId)
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@EventMetaId", eventMetaId);
            p[1] = new SqlParameter("@UserId", userId);
            p[2] = new SqlParameter("@RequestingUserId", requestingUserId);
            var sp = new StoredProc("[rep.UserActivityPerformanceReport]", typeof(ActivityPerformanceReportModel), typeof(ActivityPerformanceReportValueModel));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var result = new ActivityPerformanceReportList
            {
                Activitys = rl.ToList<ActivityPerformanceReportModel>(),
                Values = rl.ToList<ActivityPerformanceReportValueModel>()
            };
            return result;
        }

        public List<OrgMonthlyPaymentReportModel> OrgPaymentReportMonthly(int year, int month, int userId)
        {
            var sp = new StoredProc("[Rep.PPNAccountWithOrganization]", typeof(OrgMonthlyPaymentReportModel));
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@AccountYear", year);
            p[1] = new SqlParameter("@AccountMonth", month);
            p[2] = new SqlParameter("@RequestingUserId", userId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrgMonthlyPaymentReportModel>();
        }

        public List<PartnerContactedByUserReportModel> PartnerContactedReportMonthly(int year, int month, int userId)
        {
            var sp = new StoredProc("[Rep.PPNPartnerContactedDetails]", typeof(PartnerContactedByUserReportModel));
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@AccountYear", year);
            p[1] = new SqlParameter("@AccountMonth", month);
            p[2] = new SqlParameter("@RequestingUserId", userId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<PartnerContactedByUserReportModel>();
        }


        public List<PPNIncomeOrganizationwiseModel> PPNIncomeOrganizationwiseGet(int year, int month, int userId)
        {
            var sp = new StoredProc("[Rep.PPNIncomeOrganizationwise]", typeof(PPNIncomeOrganizationwiseModel));
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@AccountYear", year);
            p[1] = new SqlParameter("@AccountMonth", month);
            p[2] = new SqlParameter("@RequestingUserId", userId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<PPNIncomeOrganizationwiseModel>();
        }

        public List<PPNIncomeOrganizationwiseDetailModel> PPNIncomeOrganizationwiseGetDetail(int organizationId, int year, int month, int userId)
        {
            var sp = new StoredProc("[Rep.PPNIncomeDetail]", typeof(PPNIncomeOrganizationwiseDetailModel));
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            p[1] = new SqlParameter("@AccountYear", year);
            p[2] = new SqlParameter("@AccountMonth", month);
            p[3] = new SqlParameter("@RequestingUserId", userId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<PPNIncomeOrganizationwiseDetailModel>();
        }
    }
}
