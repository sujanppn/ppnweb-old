using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.Reports;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace PPN.Service.Reports
{
    public interface IPlayerRankingReportService
    {
        PlayerRankingHeightAndWeightPagination PlayerRankingHeightAndWeightReportGet(PlayerRankingInputModel model);
        PlayerRankingBiometricsPagination PlayerRankingBiometricsGet(PlayerRankingInputModel model);
        ActivityReportPagination PlayerRankingActivityReportGet(ActivityReportInputModel model);
        List<ActivityReportMeasurementOutputDerived> PlayerRankingActivityMeasurementReportGet(ActivityMeasurementReportInputModel model);
        Task<ActivityReportMeasurementComparisonOutputDerived> PlayerActivityMeasurementReportGet(ActivityMeasurementComparisonReportInputModel model);
        PlayerActivityHistoryFinal PlayerActivityHistoryReportGet(ActivityHistoryInputModel model);
        ProgressReportMeasurementFinal PlayerProgressReportGet(PlayerProgressReportInputModel model);
        ActivityReportMeasurementOutputForTryout PlayerRankingActivityMeasurementReportGetForTryout(ActivityMeasurementReportInputModel model);

        List<PlayerActivityLogReportModel> PlayerActivityLogReport(ref PlayerActivityLogReportInputModel model);
        PlayerActivityLogReportModel_Pagination PlayerActivityLogReportByGuid(ref PlayerActivityLogReportByGuidInputModel model);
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

        public async Task<ActivityReportMeasurementComparisonOutputDerived> PlayerActivityMeasurementReportGet(ActivityMeasurementComparisonReportInputModel model)
        {
            var sp = new StoredProc<ActivityMeasurementComparisonReportInputModel>(typeof(ActivityReportMeasurementUnits), typeof(ActivityReportMeasurementComparison), typeof(ActivityComparisonBasicInfoForDisplay)).HasName("[Report.EventProgramActivityComparison]");
            var r1 = _ppnStoredProcs.ExecSp(sp, model);

            var activityReportMeasurementList = r1.ToList<ActivityReportMeasurementComparison>();
            var basicinfo = r1.ToList<ActivityComparisonBasicInfoForDisplay>().FirstOrDefault();

            /* Value of ActivityReportMeasurementUnits model is received from SP but we don't need it for processing so this part is commented out
                var activityReportMeasurementUnitsList = r1.ToList<ActivityReportMeasurementUnits>();
            */
            var activityReportMeasurementOutputs = new ActivityReportMeasurementComparisonOutputDerived();
            activityReportMeasurementOutputs.activityComparisonBasicInfoForDisplay = basicinfo;

            /* -- These two models are received from SP but they are not send to Front End because they are not useful at present scenario
                activityReportMeasurementOutputs.activityReportMeasurementComparisons = activityReportMeasurementList;
                activityReportMeasurementOutputs.activityReportMeasurementUnits = activityReportMeasurementUnitsList;
            */
            List<ActivityComparisonFinalOutputForDisplay> finalOutput = new List<ActivityComparisonFinalOutputForDisplay>();

            int index = 0; int counter = 0; decimal tempRescore = 0; decimal tempBenchmarkscore = 0;
            var activityoffirstevent = 0; var firstdata = 0;
            var activityofsecondevent = 0; var indexchecker = 0;
            ActivityComparisonFinalOutputForDisplay result = new ActivityComparisonFinalOutputForDisplay();

            foreach (var item in activityReportMeasurementList)
            {
                if(firstdata == 0)
                    indexchecker = item.PBActivityId;
                firstdata++;

                if(indexchecker != item.PBActivityId)
                {
                    index++;
                    indexchecker = item.PBActivityId;
                }

                if (activityoffirstevent > 0 && activityoffirstevent != item.PBActivityId)
                {
                    counter = 0;
                    result = new ActivityComparisonFinalOutputForDisplay();
                    tempBenchmarkscore = 0;
                    tempRescore = 0;
                }

                if (counter == 0)
                {
                    activityoffirstevent = item.PBActivityId;
                    result.ActivityId = item.PBActivityId;
                    result.ActivityName = item.ActivityName;
                }
                if (counter == 1)
                {
                    activityofsecondevent = item.PBActivityId;
                }

                if (counter == 1 && activityoffirstevent == activityofsecondevent)
                {
                    finalOutput.RemoveAt(index);
                }

                if (item.EventMetaId == model.EventMetaId)
                {
                    if (item.DefaultRankingMeasurement == 1)
                        tempBenchmarkscore = Convert.ToDecimal(item.MeasuredValue);
                    else if (item.DefaultRankingMeasurement == 2)
                        tempBenchmarkscore = Convert.ToDecimal(item.MeasuredValue2);
                    else if (item.DefaultRankingMeasurement == 3)
                        tempBenchmarkscore = Convert.ToDecimal(item.MeasuredValue3);
                }
                else if (item.EventMetaId == model.EventMetaId2)
                {
                    if (item.DefaultRankingMeasurement == 1)
                        tempRescore = Convert.ToDecimal(item.MeasuredValue);
                    else if (item.DefaultRankingMeasurement == 2)
                        tempRescore = Convert.ToDecimal(item.MeasuredValue2);
                    else if (item.DefaultRankingMeasurement == 3)
                        tempRescore = Convert.ToDecimal(item.MeasuredValue3);
                }

                if (tempBenchmarkscore != 0)
                    result.BenchMarkScore = tempBenchmarkscore;
                if (tempRescore != 0)
                    result.Rescore = tempRescore;

                result.Improvement = tempRescore - tempBenchmarkscore;
             
                if(item.DefaultRankingMeasurement == 1)
                {
                    if(item.IsLowestBest1 == false)
                    {
                        if (tempRescore > tempBenchmarkscore)
                        {
                            result.Color = "Green";
                            result.ColorCode = "#95d195";
                        }
                        else if (tempRescore == tempBenchmarkscore)
                        {
                            result.Color = "Yellow";
                            result.ColorCode = "#fbfb57";
                        }
                        else if (tempRescore < tempBenchmarkscore)
                        {
                            result.Color = "Red";
                            result.ColorCode = "#fb5e5e";
                        }
                    }

                    else if (item.IsLowestBest1 == true)
                    {
                        if (tempRescore > tempBenchmarkscore)
                        {
                            result.Color = "Red";
                            result.ColorCode = "#fb5e5e";
                        }
                        else if (tempRescore == tempBenchmarkscore)
                        {
                            result.Color = "Yellow";
                            result.ColorCode = "#fbfb57";
                        }
                        else if (tempRescore < tempBenchmarkscore)
                        {
                            result.Color = "Green";
                            result.ColorCode = "#95d195";
                        }
                    }
                }

                if (item.DefaultRankingMeasurement == 2)
                {
                    if (item.IsLowestBest2 == false)
                    {
                        if (tempRescore > tempBenchmarkscore)
                        {
                            result.Color = "Green";
                            result.ColorCode = "#95d195";
                        }
                        else if (tempRescore == tempBenchmarkscore)
                        {
                            result.Color = "Yellow";
                            result.ColorCode = "#fbfb57";
                        }
                        else if (tempRescore < tempBenchmarkscore)
                        {
                            result.Color = "Red";
                            result.ColorCode = "#fb5e5e";
                        }
                    }

                    else if (item.IsLowestBest2 == true)
                    {
                        if (tempRescore > tempBenchmarkscore)
                        {
                            result.Color = "Red";
                            result.ColorCode = "#fb5e5e";
                        }
                        else if (tempRescore == tempBenchmarkscore)
                        {
                            result.Color = "Yellow";
                            result.ColorCode = "#fbfb57";
                        }
                        else if (tempRescore < tempBenchmarkscore)
                        {
                            result.Color = "Green";
                            result.ColorCode = "#95d195";
                        }
                    }
                }

                if (item.DefaultRankingMeasurement == 3)
                {
                    if (item.IsLowestBest3 == false)
                    {
                        if (tempRescore > tempBenchmarkscore)
                        {
                            result.Color = "Green";
                            result.ColorCode = "#95d195";
                        }
                        else if (tempRescore == tempBenchmarkscore)
                        {
                            result.Color = "Yellow";
                            result.ColorCode = "#fbfb57";
                        }
                        else if (tempRescore < tempBenchmarkscore)
                        {
                            result.Color = "Red";
                            result.ColorCode = "#fb5e5e";
                        }
                    }

                    else if (item.IsLowestBest3 == true)
                    {
                        if (tempRescore > tempBenchmarkscore)
                        {
                            result.Color = "Red";
                            result.ColorCode = "#fb5e5e";
                        }
                        else if (tempRescore == tempBenchmarkscore)
                        {
                            result.Color = "Yellow";
                            result.ColorCode = "#fbfb57";
                        }
                        else if (tempRescore < tempBenchmarkscore)
                        {
                            result.Color = "Green";
                            result.ColorCode = "#95d195";
                        }
                    }
                }

                finalOutput.Add(result);

               
                counter++;

            }
            activityReportMeasurementOutputs.activityComparisonFinalOutputForDisplay = finalOutput.OrderBy(x=>x.ActivityName).ToList();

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

        public PlayerActivityLogReportModel_Pagination PlayerActivityLogReportByGuid(ref PlayerActivityLogReportByGuidInputModel model)
        {

            var sp = new StoredProc<PlayerActivityLogReportByGuidInputModel>(typeof(PlayerActivityLogReportModel), typeof(Pagination)).HasName("[Rep.PlayerActivityLog.GetByGuid]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var result = new PlayerActivityLogReportModel_Pagination
            {
                PlayerActivityLogReportModelByGuid = rl.ToList<PlayerActivityLogReportModel>(),
                pagination = rl.ToList<Pagination>().FirstOrDefault()
            };


            return result;
        }
    }
}
