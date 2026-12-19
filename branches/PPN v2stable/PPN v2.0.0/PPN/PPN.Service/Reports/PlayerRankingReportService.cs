using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.Reports;
using System.Collections.Generic;
using System.Linq;

namespace PPN.Service.Reports
{
    public interface IPlayerRankingReportService
    {
        PlayerRankingHeightAndWeightPagination PlayerRankingHeightAndWeightReportGet(PlayerRankingInputModel model);
        PlayerRankingBiometricsPagination PlayerRankingBiometricsGet(PlayerRankingInputModel model);
        ActivityReportPagination PlayerRankingActivityReportGet(ActivityReportInputModel model);
        List<ActivityReportMeasurementOutputDerived> PlayerRankingActivityMeasurementReportGet(ActivityMeasurementReportInputModel model);
        PlayerActivityHistoryFinal PlayerActivityHistoryReportGet(ActivityHistoryInputModel model);
        ProgressReportMeasurementFinal PlayerProgressReportGet(PlayerProgressReportInputModel model);
        ActivityReportMeasurementOutputForTryout PlayerRankingActivityMeasurementReportGetForTryout(ActivityMeasurementReportInputModel model);

        List<PlayerActivityLogReportModel> PlayerActivityLogReport(ref PlayerActivityLogReportInputModel model);

    }
    public class PlayerRankingReportService : IPlayerRankingReportService
    {
        private readonly PPNContextSp _ppnStoredProcs;

        public PlayerRankingReportService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public PlayerRankingHeightAndWeightPagination PlayerRankingHeightAndWeightReportGet(PlayerRankingInputModel model)
        {
            var sp = new StoredProc<PlayerRankingInputModel>(typeof(PlayerRankingHeightAndWeightModel), typeof(Pagination)).HasName("[rep.Report.HeightWeight]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var orgP = new PlayerRankingHeightAndWeightPagination
            {
                PlayerRankingHeightAndWeightModel = rl.ToList<PlayerRankingHeightAndWeightModel>(),
                Pagination = paginationItm
            };
            return orgP;
        }

        public PlayerRankingBiometricsPagination PlayerRankingBiometricsGet(PlayerRankingInputModel model)
        {
            var sp = new StoredProc<PlayerRankingInputModel>(typeof(PlayerRankingBiometrics), typeof(Pagination)).HasName("[rep.Report.Biometrics]");
            var r1 = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = r1.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }

            var rep = new PlayerRankingBiometricsPagination
            {
                PlayerRankingBiometrics = r1.ToList<PlayerRankingBiometrics>(),
                Pagination = paginationItm
            };

            return rep;
        }

        public ActivityReportPagination PlayerRankingActivityReportGet(ActivityReportInputModel model)
        {
            var sp = new StoredProc<ActivityReportInputModel>(typeof(ActivityReport), typeof(Pagination)).HasName("[rep.Report.Activity_Measurement]");
            var r1 = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = r1.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }

            var rep = new ActivityReportPagination
            {
                ActivityReports = r1.ToList<ActivityReport>(),
                Pagination = paginationItm
            };

            return rep;
        }

        public List<ActivityReportMeasurementOutputDerived> PlayerRankingActivityMeasurementReportGet(ActivityMeasurementReportInputModel model)
        {
            var sp = new StoredProc<ActivityMeasurementReportInputModel>(typeof(ActivityReportMeasurementUnits), typeof(ActivityReportMeasurement)).HasName("[rep.Report.Activity_Measurement]");
            var r1 = _ppnStoredProcs.ExecSp(sp, model);

            var activityReportMeasurementList = r1.ToList<ActivityReportMeasurement>();
            var activityReportMeasurementUnitsList = r1.ToList<ActivityReportMeasurementUnits>();
            var activityReportMeasurementOutputs = new List<ActivityReportMeasurementOutputDerived>();
            foreach (var item in activityReportMeasurementUnitsList)
            {

                var playersList = from cust in activityReportMeasurementList
                                  where cust.PBActivityId == item.PBActivityId
                                  select new ActivityReportMeasurementFinal()
                                  {
                                      ActivityName = cust.ActivityName,
                                      PBActivityId = cust.PBActivityId,
                                      MeasuredValue = cust.MeasuredValue,
                                      MeasuredValue2 = cust.MeasuredValue2,
                                      MeasuredValue3 = cust.MeasuredValue3,
                                      EvaluationPoint = cust.EvaluationPoint.ToString(),
                                      PlayerName = cust.PlayerName,
                                      UserId = cust.UserId
                                  };

                var data = new ActivityReportMeasurementOutputDerived
                {
                    ActivityName = item.ActivityName,
                    PBActivityId = item.PBActivityId,
                    MeasuredValue = item.MeasuredValue,
                    MeasuredValue2 = item.MeasuredValue2,
                    MeasuredValue3 = item.MeasuredValue3,
                    MeasuredValueUnit = item.MeasuredValueUnit,
                    MeasuredValueUnit2 = item.MeasuredValueUnit2,
                    MeasuredValueUnit3 = item.MeasuredValueUnit3
                };
                if (playersList != null && playersList.Any())
                    data.ActivityReportMeasurements = playersList.ToList();
          
                activityReportMeasurementOutputs.Add(data);
            }
            return activityReportMeasurementOutputs;
        }
        public PlayerActivityHistoryFinal PlayerActivityHistoryReportGet(ActivityHistoryInputModel model)
        {
            var sp = new StoredProc<ActivityHistoryInputModel>(typeof(ActivityReportMeasurementUnits), typeof(PlayerActivityHistory),
                     typeof(PlayerActivityHistoryMeasurement)).HasName("[rep.Activity_History]");
            var r1 = _ppnStoredProcs.ExecSp(sp, model);


            var activityReportMeasurementUnits = r1.ToList<ActivityReportMeasurementUnits>();
            var playerList = r1.ToList<PlayerActivityHistory>();
            var playerActivityHistoryMeasurementList = r1.ToList<PlayerActivityHistoryMeasurement>();

            var playerActivityHistoryFinal = new PlayerActivityHistoryFinal
            {
                activityReportMeasurementUnits = activityReportMeasurementUnits,
                playerList = playerList,
                playerActivityHistoryMeasurement = playerActivityHistoryMeasurementList
            };
            return playerActivityHistoryFinal;
        }

        public ProgressReportMeasurementFinal PlayerProgressReportGet(PlayerProgressReportInputModel model)
        {
            var sp = new StoredProc<PlayerProgressReportInputModel>(typeof(ActivityReportMeasurementUnits), typeof(ProgressReportMeasurement)).HasName("[rep.Player_Progress]");
            var r1 = _ppnStoredProcs.ExecSp(sp, model);
            var activityReportMeasurementUnits = r1.ToList<ActivityReportMeasurementUnits>();
            var tempProgressReportMeasurementModel = r1.ToList<ProgressReportMeasurement>();
            var progressReportMeasurementFinal = new ProgressReportMeasurementFinal
            {
                activityReportMeasurementUnits = activityReportMeasurementUnits,
                progressReportMeasurementModel = tempProgressReportMeasurementModel
            };
            return progressReportMeasurementFinal;
        }

        public ActivityReportMeasurementOutputForTryout PlayerRankingActivityMeasurementReportGetForTryout(ActivityMeasurementReportInputModel model)
        {
            var sp = new StoredProc<ActivityMeasurementReportInputModel>(typeof(ActivityReportMeasurementUnits), typeof(ActivityReportMeasurement)).HasName("[rep.Report.Activity_Measurement]");
            var r1 = _ppnStoredProcs.ExecSp(sp, model);
            var activityReportMeasurementOutputForTryout = new ActivityReportMeasurementOutputForTryout
            {
                ActivityReportMeasurements = r1.ToList<ActivityReportMeasurement>(),
                activityReportMeasurementUnits = r1.ToList<ActivityReportMeasurementUnits>()
            };
            return activityReportMeasurementOutputForTryout;
        }

        public List<PlayerActivityLogReportModel> PlayerActivityLogReport(ref PlayerActivityLogReportInputModel model)
        {

            var sp = new StoredProc<PlayerActivityLogReportInputModel>(typeof(PlayerActivityLogReportModel)).HasName("[Rep.PlayerActivityLog.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            return rl.ToList<PlayerActivityLogReportModel>();
        }
    }
}
