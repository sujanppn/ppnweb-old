using System.Collections.Generic;
using System.Threading;
using Microsoft.AspNet.Identity;
using PPN.API.ViewModel;
using PPN.Entities.StoredProcedures.Models.Reports;
using PPN.Service.Reports;
using System.Linq;
using System;
using System.Web.Configuration;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Entities.StoredProcedures.Models.Sports;
using PPN.Service.Organization;
using System.Net.Http;
using PPN.API.Helper;
using System.IO;
using Elmah;
using System.Net;
using System.Net.Http.Headers;
using NReco.PdfGenerator;
using Newtonsoft.Json;
using System.Threading.Tasks;
using ClosedXML.Excel;
using Microsoft.Office.Interop.Excel;
using System.Drawing;
using PPN.Service.User;

namespace PPN.API.ViewModelService
{
    public interface IReportViewModelService
    {
        CommonResponseModel TryoutReportGet(TryoutReportInputViewModel model);
        CommonResponseModel TryoutReportPlayerGet(TryoutReportPlayerInputViewModel model);

        CommonResponseModel PlayerRankingReportHeightAndWeightGet(PlayerRankingInputViewModel model);
        CommonResponseModel PlayerRankingReportBiometricsGet(PlayerRankingInputViewModel model);

        CommonResponseModel PlayerRankingReportActivityGet(ActivityReportInputViewModel model);

        CommonResponseModel EventListByFilterGet(EventListByFilterViewModel model);
        CommonResponseModel PlayerEventList(PlayerEventListViewModel model);
        CommonResponseModel PlayerEventListForComparisonReport(PlayerEventListViewModel model);

        CommonResponseModel SurveyEventListByFilterGet(SurveyEventListByFilterViewModel model);
        CommonResponseModel SurveyEventListByFilterGetV2(SurveyEventListByFilterViewModel model);

        CommonResponseModel PlayerRankingReportActivityMeasurementGet(ActivityReportMeasurementInputViewModel model);
        Task<CommonResponseModel> ActivityReportComparison(ActivityReportComparisonInputViewModel model);
        Task<XLWorkbook> DownloadExcel(ActivityReportComparisonInputViewModel model);

        CommonResponseModel SurveyReportGet(SurveyReportInputViewModel model);
        CommonResponseModel PlayerActivityHistoryReportGet(PlayerActivityHistoryReportInputViewModel model);
        CommonResponseModel PlayerProgressReportGet(PlayerProgressReportInputViewModel model);
        CommonResponseModel PlayerRankingctivityMeasurementReportGetForTryout(ActivityReportMeasurementInputViewModel model);
        CommonResponseModel PaymentEventGet(PaymentEventViewModel model);
        CommonResponseModel PaymentEventPlayerListGet(PaymentEventPlayerViewModel model);

        CommonResponseModel OrgPaymentReportGet(OrgPaymentReportInputModel model);
        CommonResponseModel OrgPaymentDetailReportGet(OrgPaymentReportInputModel model);
        OrgPaymentFromPPNModel OrgPaymentByIdGet(int orgPaymentId);

        CommonResponseModel AvailabilityReportGet(AvailabilityReportGetInputViewModel model);
        CommonResponseModel UserInjuredHistoryGet(AvailabilityReportGetInputViewModel model);
        CommonResponseModel SeasonTeamGameAvailableReportGet(SeasonTeamGameYearlyAvailableReportInputViewModel model);
        CommonResponseModel SeasonTeamGameYearlyAvailableReportGet(SeasonTeamGameYearlyAvailableReportInputViewModel model);
        CommonResponseModel PlayerActivityLogReport(PlayerActivityLogReportInputViewModel model);
        CommonResponseModel PlayerActivityLogReportByGuid(PlayerActivityLogReportByGuid model);
        CommonResponseModel ActivityPerformanceReportGet(EventMetaIdUserIdInputViewModel model);
        HttpResponseMessage ActivityPerformanceReportDownload(ActivityPerformanceReportDownloadModel model);
        CommonResponseModel IndividualSurveyReportPublicGet(SurveyReportIndividualInputViewModel model);


    }
    public class ReportViewModelService : IReportViewModelService
    {
        private readonly CustomUserManager _userManager;
        private readonly IReportService _reportService;
        private readonly IPlayerRankingReportService _playerRankingReportService;
        private readonly IOrganizationService _organizationService;
        private readonly IUserInfoService _userInfoService;
        public ReportViewModelService(IReportService reportService, IPlayerRankingReportService playerRankingReportService, IOrganizationService organizationService, IUserInfoService userInfoService)
        {
            _userManager = Startup.UserManagerFactory();
            _reportService = reportService;
            _playerRankingReportService = playerRankingReportService;
            _organizationService = organizationService;
            _userInfoService = userInfoService;

        }

        public CommonResponseModel TryoutReportGet(TryoutReportInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            if (model.Field == null)
                model.Field = "";
            if (model.Dir == null)
                model.Dir = "";
            if (model.SearchText == null)

                model.SearchText = "";
            var input = new TryoutReportInputModel
            {
                RequestingUserId = user.UserId,
                Dir = model.Dir,
                PageSize = model.PageSize,
                PageNumber = model.PageNumber,
                EndDate = model.EndDate != null ? model.EndDate.Value.AddDays(1).AddMinutes(-1) : model.EndDate,
                Field = model.Field,
                OrganizationId = model.OrganizationId,
                SearchText = model.SearchText,
                StartDate = model.StartDate,
                TimeZoneIdentifier = model.TimeZoneIdentifier
            };
            var returnmodel = new CommonResponseModel();
            try
            {
                var data = _reportService.TryoutReportGet(input);
                returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
                returnmodel.Data = data;
                return returnmodel;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(new Exception(JsonConvert.SerializeObject(input)));
                returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = ex.Message.ToString() } };
                returnmodel.Data = null;
                return returnmodel;
            }

        }




        public CommonResponseModel TryoutReportPlayerGet(TryoutReportPlayerInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new TryoutReportPlayerInputModel
            {
                RequestingUserId = user.UserId,
                Dir = model.Dir,
                PageSize = model.PageSize,
                PageNumber = model.PageNumber,
                Field = model.Field,
                EventMetaId = model.EventMetaId,
                ActivityIds = model.ActivityIds,
                ShowAll = model.ShowAll,
                ShowAllPlayer = model.ShowAllPlayer
            };
            var data = _reportService.TryoutReportPlayerGet(input);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel PlayerRankingReportHeightAndWeightGet(PlayerRankingInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var inputModel = new PlayerRankingInputModel
            {

                OrganizationId = model.OrganizationId,
                SeasonId = model.SeasonId,
                SeasonTeamId = model.SeasonTeamId,
                UserIds = model.UserIds,
                RequestingUserId = user.UserId,
                Field = model.Field,

                Dir = model.Dir,
                PageNumber = model.PageNumber,
                PageSize = model.PageSize,
                ShowAll = model.ShowAll


            };
            var data = _playerRankingReportService.PlayerRankingHeightAndWeightReportGet(inputModel);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel PlayerRankingReportBiometricsGet(PlayerRankingInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var inputModel = new PlayerRankingInputModel
            {
                OrganizationId = model.OrganizationId,
                SeasonId = model.SeasonId,
                SeasonTeamId = model.SeasonTeamId,
                UserIds = model.UserIds,
                RequestingUserId = user.UserId,
                Field = model.Field,

                Dir = model.Dir,
                PageNumber = model.PageNumber,
                PageSize = model.PageSize,
                ShowAll = model.ShowAll
            };
            var data = _playerRankingReportService.PlayerRankingBiometricsGet(inputModel);
            var returnModel = new CommonResponseModel();
            returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnModel.Data = data;
            return returnModel;
        }
        public CommonResponseModel PlayerRankingReportActivityGet(ActivityReportInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var inputModel = new ActivityReportInputModel
            {
                OrganizationId = model.OrganizationId,
                ActivityId = model.ActivityId,
                SeasonId = model.SeasonId,
                SeasonTeamId = model.SeasonTeamId,
                UserId = model.UserId,
                RequestingUserId = user.UserId,
                Field = model.Field,
                LowestValueAtTop = model.LowestValueAtTop,
                Dir = model.Dir,
                PageNumber = model.PageNumber,
                PageSize = model.PageSize,
                ShowAll = model.ShowAll,
                MeasurementTypeId = model.MeasurementTypeId,


            };
            var data = _playerRankingReportService.PlayerRankingActivityReportGet(inputModel);
            var returnModel = new CommonResponseModel();
            returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnModel.Data = data;
            return returnModel;
        }


        public CommonResponseModel SurveyEventListByFilterGetV2(SurveyEventListByFilterViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            TimeSpan time = new TimeSpan(23, 59, 59);
            var inputModel = new SurveyEventListByFilterInputModelV2
            {
                OrganizationId = model.OrganizationId,
                RequestingUserId = user.UserId,
                FromDate = model.FromDate,
                ToDate = model.ToDate + time,
                TimeZoneIdentifier = model.TimeZoneIdentifier,
                SeasonId = model.SeasonId,
                SearchText = model.SearchText,
                Dir = model.Dir,
                Field = model.Field,
                PageNumber = model.PageNumber,
                PageSize = model.PageSize,
                ShowAll = model.ShowAll ?? 1,
                ParentEventId = model.ParentEventId

            };

            var data = _reportService.SurveyOverallReportByEventDateV2(inputModel);
            var returnModel = new CommonResponseModel();
            returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnModel.Data = data;
            return returnModel;
        }

        public CommonResponseModel PlayerRankingReportActivityMeasurementGet(ActivityReportMeasurementInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var inputModel = new ActivityMeasurementReportInputModel
            {
                OrganizationId = model.OrganizationId,
                ActivityId = model.ActivityId,

                UserId = model.UserId,
                RequestingUserId = user.UserId,

                NumOfRow = model.NumOfRow,
                EventMetaId = model.EventMetaId,



            };
            var data = _playerRankingReportService.PlayerRankingActivityMeasurementReportGet(inputModel);
            var returnModel = new CommonResponseModel();
            returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnModel.Data = data;
            return returnModel;
        }

        public async Task<CommonResponseModel> ActivityReportComparison(ActivityReportComparisonInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var inputModel = new ActivityMeasurementComparisonReportInputModel
            {
                OrganizationId = model.OrganizationId,
                ActivityId = model.ActivityId,

                UserId = model.UserId,
                RequestingUserId = user.UserId,

                NumOfRow = model.NumOfRow,
                EventMetaId = model.EventMetaId,
                EventMetaId2 = model.EventMetaId2
            };
            var data = await _playerRankingReportService.PlayerActivityMeasurementReportGet(inputModel);
            var returnModel = new CommonResponseModel();
            returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnModel.Data = data;
            return returnModel;
        }

        public async Task<XLWorkbook> DownloadExcel(ActivityReportComparisonInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var inputModel = new ActivityMeasurementComparisonReportInputModel
            {
                OrganizationId = model.OrganizationId,
                ActivityId = model.ActivityId,

                UserId = model.UserId,
                RequestingUserId = user.UserId,

                NumOfRow = model.NumOfRow,
                EventMetaId = model.EventMetaId,
                EventMetaId2 = model.EventMetaId2
            };
            var output = await _playerRankingReportService.PlayerActivityMeasurementReportGet(inputModel);

            XLWorkbook workbook;
            workbook = new XLWorkbook(System.Web.Hosting.HostingEnvironment.MapPath("~/Content/ActivityDataCompareTemplate.xlsx"));

            var worksheet = workbook.Worksheets.Worksheet(1);
            worksheet.Cell("B2").SetValue(output.activityComparisonBasicInfoForDisplay.PlayerName);
            worksheet.Cell("D3").SetValue(output.activityComparisonBasicInfoForDisplay.Age);
            worksheet.Cell("B3").SetValue(output.activityComparisonBasicInfoForDisplay.DOB);
            worksheet.Cell("B5").SetValue(output.activityComparisonBasicInfoForDisplay.EventStartDateofBenchmarkEvent);
            worksheet.Cell("B6").SetValue(output.activityComparisonBasicInfoForDisplay.EventStartDateofRetestEvent);
            worksheet.Cell("B7").SetValue(output.activityComparisonBasicInfoForDisplay.DaysBetweenEvents);
            worksheet.Cell("D5").Style.Fill.BackgroundColor = XLColor.FromHtml("#95d195");
            worksheet.Cell("D6").Style.Fill.BackgroundColor = XLColor.FromHtml("#fbfb57");
            worksheet.Cell("D7").Style.Fill.BackgroundColor = XLColor.FromHtml("#fb5e5e");

            var index = 10; var counter = 1;
            foreach (var item in output.activityComparisonFinalOutputForDisplay)
            {
                if(item.ActivityId > 0)
                {
                    var getCell = CommonHelper.ExcelColumnFromNumber(counter);
                    var getCelFulllName = getCell + index;

                    worksheet.Cell(getCelFulllName).SetValue(item.ActivityName)
                        .CellRight().SetValue(item.BenchMarkScore)
                        .CellRight().SetValue(item.Rescore)
                        .CellRight().SetValue(item.Improvement);

                    var insertColor = "D" + index;

                    if (item.Color == "Red")
                        worksheet.Cell(insertColor).Style.Fill.BackgroundColor = XLColor.FromHtml("#fb5e5e");
                    else if (item.Color == "Green")
                        worksheet.Cell(insertColor).Style.Fill.BackgroundColor = XLColor.FromHtml("#95d195");
                    else if (item.Color == "Yellow")
                        worksheet.Cell(insertColor).Style.Fill.BackgroundColor = XLColor.FromHtml("#fbfb57"); ;

                    index++;
                }
            }

            return workbook;
        }


        public CommonResponseModel EventListByFilterGet(EventListByFilterViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            TimeSpan time = new TimeSpan(23, 59, 59);
            var inputModel = new EventListByFilterInputModel
            {
                OrganizationId = model.OrganizationId,
                RequestingUserId = user.UserId,
                FromDate = model.FromDate,
                ToDate = model.ToDate + time,
                TimeZoneIdentifier = model.TimeZoneIdentifier,
                SeasonId = model.SeasonId,
                EventTypeLookUpName = model.EventTypeLookUpName,
                IsSurvey = model.IsSurvey,
                ProgramType = model.ProgramType,
                SearchText = model.SearchText,
                Dir = model.Dir,
                Field = model.Field,
                PageNumber = model.PageNumber,
                PageSize = model.PageSize,
                ShowAll = model.ShowAll ?? 1
            };

            var returnModel = new CommonResponseModel();
            if (model.IsRecruting)
            {
                inputModel.ShowAll = 0;
                inputModel.PageNumber = model.PageNumber ?? 1;

                var returnData = _reportService.EventListByFilterGetWithPagination(inputModel);
                returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
                returnModel.Data = returnData;
                return returnModel;
            }
            var data = _reportService.EventListByFilterGet(inputModel);
            returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnModel.Data = data;
            return returnModel;
        }
        public CommonResponseModel PlayerEventList(PlayerEventListViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            TimeSpan time = new TimeSpan(23, 59, 59);
            var inputModel = new PlayerEventListInputModel
            {
                UserId = model.UserId,
                OrganizationId = model.OrganizationId,
                RequestingUserId = user.UserId,
                FromDate = model.FromDate,
                ToDate = model.ToDate + time,
                TimeZoneIdentifier = model.TimeZoneIdentifier,
                SeasonId = model.SeasonId,
                EventTypeLookUpName = model.EventTypeLookUpName,
                IsSurvey = model.IsSurvey,
                ProgramType = model.ProgramType,
                SearchText = model.SearchText,
                Dir = model.Dir,
                Field = model.Field,
                PageNumber = model.PageNumber,
                PageSize = model.PageSize,
                ShowAll = model.ShowAll ?? 1
            };

            var returnModel = new CommonResponseModel();
           
            var data = _reportService.PlayerEventListGet(inputModel);
            returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnModel.Data = data;
            return returnModel;
        }

        public CommonResponseModel PlayerEventListForComparisonReport(PlayerEventListViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            TimeSpan time = new TimeSpan(23, 59, 59);
            var inputModel = new PlayerEventListInputModel
            {
                UserId = model.UserId,
                OrganizationId = model.OrganizationId,
                RequestingUserId = user.UserId,
                FromDate = model.FromDate,
                ToDate = model.ToDate + time,
                TimeZoneIdentifier = model.TimeZoneIdentifier,
                SeasonId = model.SeasonId,
                EventTypeLookUpName = model.EventTypeLookUpName,
                IsSurvey = model.IsSurvey,
                ProgramType = model.ProgramType,
                SearchText = model.SearchText,
                Dir = model.Dir,
                Field = model.Field,
                PageNumber = model.PageNumber,
                PageSize = model.PageSize,
                ShowAll = model.ShowAll ?? 1
            };

            var returnModel = new CommonResponseModel();
           
            var data = _reportService.PlayerEventListGetForComparisonReport(inputModel);
            returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnModel.Data = data;
            return returnModel;
        }

        
        public CommonResponseModel SurveyEventListByFilterGet(SurveyEventListByFilterViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            TimeSpan time = new TimeSpan(23, 59, 59);
            var inputModel = new SurveyEventListByFilterInputModel
            {
                OrganizationId = model.OrganizationId,
                RequestingUserId = user.UserId,
                FromDate = model.FromDate,
                ToDate = model.ToDate + time,
                TimeZoneIdentifier = model.TimeZoneIdentifier,
                SeasonId = model.SeasonId,
                SearchText = model.SearchText,
                Dir = model.Dir,
                Field = model.Field,
                PageNumber = model.PageNumber,
                PageSize = model.PageSize,
                ShowAll = model.ShowAll ?? 1,
                SurveyId = model.SurveyId
            };

            var data = _reportService.SurveyOverallReportByEventDate(inputModel);
            var returnModel = new CommonResponseModel();
            returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnModel.Data = data;
            return returnModel;
        }

        public CommonResponseModel SurveyReportGet(SurveyReportInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var inputModel = new SurveyReportInputModel
            {
                EventMetaId = model.EventMetaId,
                RequestingUserId = user.UserId,
                PlayerUserIds = model.PlayerUserIds
            };
            var data = _reportService.SurveyReportGet(inputModel);
            var returnModel = new CommonResponseModel();
            returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnModel.Data = data;
            return returnModel;
        }

        public CommonResponseModel IndividualSurveyReportPublicGet(SurveyReportIndividualInputViewModel model)
        {
            var inputModel = new SurveyReportInputModel
            {
                EventMetaId = model.EventMetaId,
                PlayerUserIds = model.PlayerUserIds
            };
            var data = _reportService.SurveyReportPublicGet(inputModel);
            var returnModel = new CommonResponseModel();
            returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnModel.Data = data;
            return returnModel;
        }
        public CommonResponseModel PlayerActivityHistoryReportGet(PlayerActivityHistoryReportInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var inputModel = new ActivityHistoryInputModel
            {
                OrganizationId = model.OrganizationId,
                ActivityId = model.ActivityId,
                UserId = model.UserId,
                RequestingUserId = user.UserId,
                SeasonTeamId = model.SeasonTeamId,
                StartDate = model.StartDate,
                EndDate = model.EndDate,

            };
            var playerActivityHistoryFinal = _playerRankingReportService.PlayerActivityHistoryReportGet(inputModel);
            PlayerActivityHistoryFinalOutPut playerActivityHistoryFinalOutPut = new PlayerActivityHistoryFinalOutPut();
            var playerActivityMeasurementList = new List<PlayerActivityMeasurement>();

            foreach (var item in playerActivityHistoryFinal.activityReportMeasurementUnits)
            {
                var tempActivityReportMeasurementUnits = new ActivityDetail();
                var tempMeasurementList = new List<Measurement>();

                tempActivityReportMeasurementUnits.ActivityName = item.ActivityName;
                tempActivityReportMeasurementUnits.PBActivityId = item.PBActivityId;
                tempActivityReportMeasurementUnits.MeasuredValue = item.MeasuredValue;
                tempActivityReportMeasurementUnits.MeasuredValue2 = item.MeasuredValue2;
                tempActivityReportMeasurementUnits.MeasuredValue3 = item.MeasuredValue3;
                tempActivityReportMeasurementUnits.MeasuredValueUnit = item.MeasuredValueUnit;
                tempActivityReportMeasurementUnits.MeasuredValueUnit2 = item.MeasuredValueUnit2;
                tempActivityReportMeasurementUnits.MeasuredValueUnit3 = item.MeasuredValueUnit3;
                for (int i = 0; i < 3; i++)
                {
                    var tempMeasurement = new Measurement();
                    switch (i)
                    {
                        case 0:
                            tempMeasurement.MeasurementValue = item.MeasuredValue;
                            tempMeasurement.MeasurementUnit = item.MeasuredValueUnit;
                            break;
                        case 1:
                            tempMeasurement.MeasurementValue = item.MeasuredValue2;
                            tempMeasurement.MeasurementUnit = item.MeasuredValueUnit2;
                            break;
                        case 2:
                            tempMeasurement.MeasurementValue = item.MeasuredValue3;
                            tempMeasurement.MeasurementUnit = item.MeasuredValueUnit3;
                            break;
                        default:
                            break;
                    }
                    tempMeasurementList.Add(tempMeasurement);
                }
                tempActivityReportMeasurementUnits.measurementDetail = tempMeasurementList;

                playerActivityHistoryFinalOutPut.activityReportMeasurementUnits = tempActivityReportMeasurementUnits;
            }

            foreach (var item in playerActivityHistoryFinal.playerList)
            {
                var playersMeasurementHistoryList = from cust in playerActivityHistoryFinal.playerActivityHistoryMeasurement
                                                    where cust.UserId == item.UserId
                                                    select new PlayerActivityHistoryMeasurement()
                                                    {
                                                        UserId = cust.UserId,
                                                        MeasuredValue = cust.MeasuredValue,
                                                        MeasuredValue2 = cust.MeasuredValue2,
                                                        MeasuredValue3 = cust.MeasuredValue3,
                                                        EvaluationPoint = cust.EvaluationPoint,
                                                        CreatedDate = cust.CreatedDate
                                                    };
                var playerActivityMeasurement = new PlayerActivityMeasurement
                {
                    PlayerName = item.PlayerName,
                    UserId = item.UserId,
                    playerActivityHistoryMeasurement = playersMeasurementHistoryList.ToList()
                };
                playerActivityMeasurementList.Add(playerActivityMeasurement);
            }
            playerActivityHistoryFinalOutPut.PlayerActivityMeasurementList = playerActivityMeasurementList;
            var returnModel = new CommonResponseModel
            {
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } },
                Data = playerActivityHistoryFinalOutPut
            };
            return returnModel;
        }

        public CommonResponseModel PlayerProgressReportGet(PlayerProgressReportInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var inputModel = new PlayerProgressReportInputModel
            {
                OrganizationId = model.OrganizationId,
                CompareToOrganizationId = model.ComparedToOrganizationId,
                ActivityId = model.ActivityId,
                UserId = model.UserId,
                CompareToUserId = model.ComparedToUserId,
                SeasonTeamId = model.SeasonTeamId,
                CompareToSeasonTeamId = model.ComparedToSeasonTeamId,
                RequestingUserId = user.UserId,
            };

            var progressReportMeasurementFinal = _playerRankingReportService.PlayerProgressReportGet(inputModel);
            var returnModel = new CommonResponseModel
            {
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } },
                Data = progressReportMeasurementFinal
            };
            return returnModel;
        }

        public CommonResponseModel PlayerRankingctivityMeasurementReportGetForTryout(ActivityReportMeasurementInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var inputModel = new ActivityMeasurementReportInputModel
            {
                OrganizationId = model.OrganizationId,
                ActivityId = model.ActivityId,
                UserId = model.UserId,
                RequestingUserId = user.UserId,
                NumOfRow = model.NumOfRow,
                EventMetaId = model.EventMetaId

            };
            var playerActivityMeasurementTryouts = new List<PlayerActivityMeasurementTryout>();
            var activityReportMeasurementOutputForTryout = _playerRankingReportService.PlayerRankingActivityMeasurementReportGetForTryout(inputModel);
            var tempPLayerlist = activityReportMeasurementOutputForTryout.ActivityReportMeasurements.Select(x => x.UserId).Distinct();
            foreach (var obj in tempPLayerlist)
            {
                var playerActivityMeasurementTryout = new PlayerActivityMeasurementTryout();
                var activityDetailForTryouts = new List<ActivityDetailForTryout>();
                foreach (var item in activityReportMeasurementOutputForTryout.ActivityReportMeasurements)
                {

                    if (obj == item.UserId)
                    {
                        playerActivityMeasurementTryout.UserId = item.UserId;
                        playerActivityMeasurementTryout.PlayerName = item.PlayerName;

                        foreach (var activity in activityReportMeasurementOutputForTryout.activityReportMeasurementUnits)
                        {
                            if (activity.PBActivityId == item.PBActivityId)
                            {
                                var activityDetailForTryout = new ActivityDetailForTryout
                                {
                                    PBActivityId = activity.PBActivityId,
                                    ActivityName = activity.ActivityName,
                                    MeasuredValue = activity.MeasuredValue,
                                    MeasuredValue2 = activity.MeasuredValue2,
                                    MeasuredValue3 = activity.MeasuredValue3,
                                    MeasuredValueUnit = activity.MeasuredValueUnit,
                                    MeasuredValueUnit2 = activity.MeasuredValueUnit2,
                                    MeasuredValueUnit3 = activity.MeasuredValueUnit3
                                };
                                var playerActivityHistoryMeasurement = new PlayerActivityHistoryMeasurement
                                {
                                    UserId = item.UserId,
                                    MeasuredValue = item.MeasuredValue,
                                    MeasuredValue2 = item.MeasuredValue2,
                                    MeasuredValue3 = item.MeasuredValue3,
                                    EvaluationPoint = item.EvaluationPoint
                                };
                                activityDetailForTryout.PlayerMeasurementList = playerActivityHistoryMeasurement;
                                activityDetailForTryouts.Add(activityDetailForTryout);
                            }
                        }
                        playerActivityMeasurementTryout.ActivityDetail = activityDetailForTryouts;
                    }
                }
                playerActivityMeasurementTryouts.Add(playerActivityMeasurementTryout);
            }
            var returnModel = new CommonResponseModel();
            returnModel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnModel.Data = playerActivityMeasurementTryouts;
            return returnModel;
        }


        public CommonResponseModel PaymentEventGet(PaymentEventViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            if (model.Field == null)
                model.Field = "";
            if (model.Dir == null)
                model.Dir = "";
            if (model.SearchText == null)
                model.SearchText = "";

            var input = new TryoutReportInputModel
            {
                RequestingUserId = user.UserId,
                Dir = model.Dir,
                PageSize = model.PageSize,
                PageNumber = model.PageNumber,
                EndDate = model.EndDate != null ? model.EndDate.Value.AddDays(1).AddMinutes(-1) : model.EndDate,
                Field = model.Field,
                OrganizationId = model.OrganizationId,
                SearchText = model.SearchText,
                StartDate = model.StartDate,
                TimeZoneIdentifier = model.TimeZoneIdentifier,
                ShowAll = model.ShowAll

            };
            var data = _reportService.PaymentEventGet(input);
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }


        public CommonResponseModel PaymentEventPlayerListGet(PaymentEventPlayerViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            if (model.Field == null)
                model.Field = "";
            if (model.Dir == null)
                model.Dir = "";
            if (model.SearchText == null)
                model.SearchText = "";

            var input = new PaymentEventInputModel
            {
                EventMetaId = model.EventMetaId,
                IsInterested = model.IsInterested,
                IsSignedUp = model.IsSignedUp,
                IsWaitingList = model.IsWaitingList,
                PageSize = model.PageSize,
                PageNumber = model.PageNumber,
                Field = model.Field,
                Dir = model.Dir,
                SearchText = model.SearchText,
                RequestingUserId = user.UserId
            };
            var data = _reportService.PaymentEventPlayerListGet(input);
            foreach (var item in data.PaymentEventPlayerList)
            {
                item.Profileimage = !string.IsNullOrEmpty(item.Profileimage) ? WebConfigurationManager.AppSettings["ApiURL"] + item.Profileimage : null;
            }
            var returnmodel = new CommonResponseModel();
            returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } };
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel OrgPaymentReportGet(OrgPaymentReportInputModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _reportService.OrgPaymentReportV2(user.UserId, Convert.ToInt32(model.organizationId), Convert.ToDateTime(model.StartDate), Convert.ToDateTime(model.EndDate));
            var returnmodel = new CommonResponseModel
            {
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } },
                Data = data
            };
            return returnmodel;
        }



        public CommonResponseModel OrgPaymentDetailReportGet(OrgPaymentReportInputModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new OrgPaymentAmount_GetInput
            {
                OrganizationId = model.organizationId,
                StartDate = model.StartDate,
                EndDate = model.EndDate,
                RequestingUserId = user.UserId,
                ShowAll = true
            };
            var data = _organizationService.GetPPNtoOrgPaymentList(input);
            foreach (var t in data)
            {
                if (!string.IsNullOrEmpty(t.ReferenceFile))
                    t.ReferenceFile = t.ReferenceFile.Split('/').LastOrDefault();
            }

            var returnmodel = new CommonResponseModel
            {
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } },
                Data = data
            };
            return returnmodel;

        }

        public OrgPaymentFromPPNModel OrgPaymentByIdGet(int orgPaymentId)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var data = _organizationService.GetOrgPaymentById(orgPaymentId, user.UserId);
            return data;
        }

        public CommonResponseModel AvailabilityReportGet(AvailabilityReportGetInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new AvailabilityReportGetInputModel
            {
                OrganizationId = model.OrganizationId,
                FromDate = model.FromDate,
                ToDate = model.ToDate,
                IsInjuredOnly = model.IsInjuredOnly,
                TimeZoneIdentifier = model.UserTimezone,
                OrgSeasonTeamId = model.OrgSeasonTeamId,
                PageSize = model.PageSize,
                PageNumber = model.PageNumber,
                ShowAll = model.ShowAll,
                RootUrl = WebConfigurationManager.AppSettings["ApiURL"],
                RequestingUserId = user.UserId,
                OrgGroupId = model.OrgGroupId,
                SortBy = model.SortBy,
                SortOrder = model.SortOrder,
                UserId = model.UserId
            };
            var data = _reportService.AvailabilityReportGet(input);
            var returnmodel = new CommonResponseModel
            {
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } },
                Data = data
            };
            return returnmodel;
        }

        public CommonResponseModel UserInjuredHistoryGet(AvailabilityReportGetInputViewModel model)
        {

            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var input = new UserInjuredHistoryInputGetModel
            {
                OrganizationId = model.OrganizationId,
                FromDate = model.FromDate,
                ToDate = model.ToDate,
                UserId = model.UserId ?? user.UserId,
                TimeZoneIdentifier = model.UserTimezone,
                PageSize = model.PageSize,
                PageNumber = model.PageNumber,
                ShowAll = model.ShowAll,
                SportsId = model.SportsId,
                RequestingUserId = user.UserId
            };
            var data = _reportService.UserInjuredHistoryGet(input);
            var returnmodel = new CommonResponseModel
            {
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } },
                Data = data
            };
            return returnmodel;

        }

        public CommonResponseModel SeasonTeamGameAvailableReportGet(SeasonTeamGameYearlyAvailableReportInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);

            var inputmodel = new SeasonTeamGameYearlyAvailableReportGetInput
            {
                SeasonTeamId = model.SeasonTeamId,
                FromYear = model.FromYear,
                ToYear = model.ToYear,
                RequestingUserId = user.UserId

            };

            var data = _reportService.SeasonTeamGameAvailableReportGet(inputmodel);
            var returnmodel = new CommonResponseModel
            {
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } },
                Data = data
            };
            return returnmodel;
        }

        public CommonResponseModel SeasonTeamGameYearlyAvailableReportGet(SeasonTeamGameYearlyAvailableReportInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var inputmodel = new SeasonTeamGameYearlyAvailableReportGetInput
            {
                SeasonTeamId = model.SeasonTeamId,
                FromYear = model.FromYear,
                ToYear = model.ToYear,
                RequestingUserId = user.UserId

            };
            var data = _reportService.SeasonTeamGameYearlyAvailableReportGet(inputmodel);

            var returnmodel = new CommonResponseModel
            {
                Message = new List<KeyValue> { new KeyValue { Key = "", Value = "Success" } },
                Data = data
            };
            return returnmodel;

        }

        public CommonResponseModel PlayerActivityLogReport(PlayerActivityLogReportInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var inputmodel = new PlayerActivityLogReportInputModel
            {
                PlayerId = model.PlayerId,
                OrganizationId = model.OrganizationId,
                UserId = model.UserId,
                FromDate = model.FromDate,
                ToDate = model.ToDate,
                RequestingUserId = user.UserId,
                SportsId = model.SportsId,
                PBActivityIds = model.PBActivityIds,
                MsgText = string.Empty,
                MsgType = string.Empty
            };
            var data = _playerRankingReportService.PlayerActivityLogReport(ref inputmodel);
            int total = data.Count;


            // KellyCase start section
            //dev eventmetaid = 817487            kelly live eventmetaid = 87148             hamro eventmetaid = 90054
            // Remove eventmetaid if event is not paid -- kelly special case

            var checkplayerorcoach = _userInfoService.GetUserById(CommonHelper.ReqUserId());
            if(checkplayerorcoach.EditionCategoryId == 1)
            {
                var counter = 0;
                for (int i = 0; i < total; i++)
                {
                    if (data[counter] != null && (data[counter].EventMetaId == 87148) && data[counter].PaymentStatusName !="Paid")
                    {
                        data.RemoveAt(counter);
                        counter--;
                    }
                    counter++;
                }
            }
            // KellyCase End section
           

            var returnmodel = new CommonResponseModel();
            if (inputmodel.MsgType != "OK")
            {
                returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = inputmodel.MsgText } };
            }
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel PlayerActivityLogReportByGuid(PlayerActivityLogReportByGuid model)
        {
            var inputmodel = new PlayerActivityLogReportByGuidInputModel
            {
                PlayerId = model.PlayerId,
                OrganizationId = model.OrganizationId,
                UserId = model.UserId,
                FromDate = Convert.ToDateTime("2010-01-01"),
                ToDate = DateTime.UtcNow,
                RequestingUserId = 0,
                SportsId = model.SportsId,
                PBActivityIds = model.PBActivityIds,
                PageNumber = model.PageNumber ?? 1,
                PageSize = model.PageSize ?? 5,
                ShowAll = model.ShowAll ?? 0,
                MsgText = string.Empty,
                MsgType = string.Empty
            };
            var data = _playerRankingReportService.PlayerActivityLogReportByGuid(ref inputmodel);
            
            var returnmodel = new CommonResponseModel();
            if (inputmodel.MsgType != "OK")
            {
                returnmodel.IsError = true;
                returnmodel.Message = new List<KeyValue> { new KeyValue { Key = "", Value = inputmodel.MsgText } };
            }
            returnmodel.Data = data;
            return returnmodel;
        }

        public CommonResponseModel ActivityPerformanceReportGet(EventMetaIdUserIdInputViewModel model)
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var userid = model.UserId;
            if (userid == null || userid <= 0)
                userid = user.UserId;
            var data = _reportService.ActivityPerformanceReportGet(model.EventMetaId ?? 0, userid ?? 0, user.UserId);
            var returnmodel = new CommonResponseModel();
            returnmodel.Data = data;
            return returnmodel;
        }
        public HttpResponseMessage ActivityPerformanceReportDownload(ActivityPerformanceReportDownloadModel model)
        {
            var pdfHtml = CommonHelper.RenderPartial("~/Views/PdfTemplates/ActivityPerformanceReport.cshtml", model.Html);
            var guid = Guid.NewGuid();
            var fileName = string.Format("{0}_Activity_Report_{1}.pdf", model.Name, guid);
            var filePath = "~/Content/files/ExportFiles/" + fileName;
            var filePathServer = CommonHelper.MapPath(filePath);
            try
            {
                var htmlToPdf = new HtmlToPdfConverter();
                htmlToPdf.Size = PageSize.A4;
                //htmlToPdf.Margins.Top = 2;
                // htmlToPdf.Margins.Bottom = 5;
                htmlToPdf.PageFooterHtml = CommonHelper.RenderPartial("~/Views/PdfTemplates/PPNPoweredByFooter.cshtml", "");
                //  htmlToPdf.CustomWkHtmlArgs = " --window-status READY ";
                var file = htmlToPdf.GeneratePdf(pdfHtml, null);
                using (var fileStream = new FileStream(filePathServer, FileMode.Create, FileAccess.Write))
                {
                    fileStream.Write(file, 0, file.Length);
                }
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
            }


            var path = System.Web.HttpContext.Current.Server.MapPath(filePath);
            HttpResponseMessage result = new HttpResponseMessage(HttpStatusCode.OK);
            var stream = new FileStream(path, FileMode.Open);
            result.Content = new StreamContent(stream);
            result.Content.Headers.ContentDisposition = new ContentDispositionHeaderValue("attachment");
            result.Content.Headers.ContentDisposition.FileName = Path.GetFileName(path);
            result.Content.Headers.ContentType = new MediaTypeHeaderValue("application/octet-stream");
            result.Content.Headers.ContentLength = stream.Length;
            return result;
        }
    }
}