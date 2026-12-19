using PPN.API.Helper;
using PPN.API.ViewModel;
using PPN.API.ViewModel.HitterHandicap;
using PPN.Entities.StoredProcedures.Models.HitterHandicap;
using PPN.Service.HitterHandicap;
using System.Threading.Tasks;
using System.Linq;
using static PPN.Entities.StoredProcedures.Models.HitterHandicap.HitterHandicapTTModel;
using System;
using Elmah;
using System.Collections.Generic;
using ClosedXML.Excel;

namespace PPN.API.ViewModelService.HitterHandicap
{
    public interface IHitterHandicapViewModelService
    {
        Task<CommonResponseModel> SingleDataSave(HHSingleDataSaveViewModel model);
        Task<CommonResponseModel> HitterHandicapGet(HitterHandicapGet model);
        Task<CommonResponseModel> HitterHandicapGetPublic(HitterHandicapGet model);
        Task<CommonResponseModel> HitterHandicapRetakeSave(HitterHandicapRetakeSave model);
        Task<CommonResponseModel> HitterHandicapRetakeGet(HitterHandicapRetakeGet model);
        Task<CommonResponseModel> HHNotCompletedUserList(long eventMetaId);
        Task<CommonResponseModel> HitterHandicapBulkUpdate(HHBulkUpdateViewModel model);
        Task<CommonResponseModel> HHEventList(HHEventListViewModel model);
        Task<CommonResponseModel> HHEventListPublic(HHEventListViewModel model);
        Task<CommonResponseModel> HitterHandicapPlayerListGet(HHPlayerListViewModel model);
        Task<XLWorkbook> DownloadExcel(HitterHandicapGet model);
        //Task<CommonResponseModel> HitterHandicapCanExecuteGet(long eventMetaId);
        //Task<XLWorkbook> DownloadExcel();

    }

    public class HitterHandicapViewModelService : IHitterHandicapViewModelService
    {
        private readonly IHitterHandicapService _hitterHandicapService;
        public HitterHandicapViewModelService(IHitterHandicapService hitterHandicapService)
        {
            _hitterHandicapService = hitterHandicapService;
        }
        public async Task<CommonResponseModel> SingleDataSave(HHSingleDataSaveViewModel model)
        {
            var reqUserId = CommonHelper.ReqUserId();
            var input = new HHSingleDataSaveModel
            {
                EventMetaId = model.EventMetaId,
                HitterRound = model.HitterRound,
                RetakeId = model.RetakeId,
                Score = model.Score,
                SerialNo = model.SerialNo,
                RequestingUserId = reqUserId,
                UserId = model.UserId ?? 0
            };
            if (model.UserId <= 0)
                input.UserId = reqUserId;
            var output = await _hitterHandicapService.SingleDataSave(input);
            var outputModel = new CommonResponseModel();
            if (output.MsgType != "OK")
            {
                outputModel.IsError = true;
                outputModel.Message = CommonHelper.GetErrorKeyVal(output.MsgText);

            }
            outputModel.Data = output;
            return outputModel;
        }

        public async Task<CommonResponseModel> HitterHandicapGet(HitterHandicapGet model)
        {
            var reqUserId = CommonHelper.ReqUserId();
            var input = new HHGetModel
            {
                EventMetaId = model.EventMetaId,
                RequestingUserId = reqUserId,
                UserId = model.UserId ?? reqUserId,
                IncludeProfile = model.IncludeProfile,
                RootUrl = CommonHelper.GetApiRootUrl()
            };
            if (model.UserId <= 0)
                input.UserId = reqUserId;
            var output = await _hitterHandicapService.HitterHandicapGet(input);
            var outputModel = new CommonResponseModel();
            outputModel.Data = output;
            return outputModel;
        }

        public async Task<CommonResponseModel> HitterHandicapGetPublic(HitterHandicapGet model)
        {
            var input = new HHGetModel
            {
                EventMetaId = model.EventMetaId,
                RequestingUserId = 0,   // This is not required
                UserId = model.UserId ?? 0,
                IncludeProfile = model.IncludeProfile,
                RootUrl = CommonHelper.GetApiRootUrl()
            };

            var output = await _hitterHandicapService.HitterHandicapGet(input);
            var outputModel = new CommonResponseModel();
            outputModel.Data = output;
            return outputModel;
        }


        public async Task<CommonResponseModel> HitterHandicapRetakeSave(HitterHandicapRetakeSave model)
        {
            var reqUserId = CommonHelper.ReqUserId();
            var input = new HHRetakeSaveModel
            {
                EventMetaId = model.EventMetaId,
                RequestingUserId = reqUserId,
                RetakeDate = model.RetakeDate.Date
            };

            var output = await _hitterHandicapService.HitterHandicapRetakeSave(input);
            var outputModel = new CommonResponseModel();
            if (output.MsgType != "OK")
            {
                outputModel.IsError = true;
                outputModel.Message = CommonHelper.GetErrorKeyVal(output.MsgText);
            }
            outputModel.Data = output;
            return outputModel;
        }

        public async Task<CommonResponseModel> HitterHandicapRetakeGet(HitterHandicapRetakeGet model)
        {
            var reqUserId = CommonHelper.ReqUserId();
            var input = new HHRetakeGetModel
            {
                EventMetaId = model.EventMetaId,
                RetakeDate = model.RetakeDate.Date,
                RequestingUserId = reqUserId,

            };

            var output = await _hitterHandicapService.HitterHandicapRetakeGet(input);
            var outputModel = new CommonResponseModel();
            outputModel.Data = output;
            return outputModel;
        }


        public async Task<CommonResponseModel> HHNotCompletedUserList(long eventMetaId)
        {
            var reqUserId = CommonHelper.ReqUserId();
            var output = await _hitterHandicapService.HitterHandicapNotCompletedUserList(eventMetaId, reqUserId);
            var outputModel = new CommonResponseModel();
            if (output != null && output.Count > 0)
            {
                outputModel.Data = output;
            }
            else
            {
                outputModel.Data = null;
            }
            return outputModel;
        }

        public async Task<CommonResponseModel> HitterHandicapBulkUpdate(HHBulkUpdateViewModel model)
        {
            var reqUserId = CommonHelper.ReqUserId();

            var list = new List<HitterHandicapTTModel>();
            foreach (var item in model.HHScoreEntryModelList)
            {
                if (item.Score > 125)
                {
                    return new CommonResponseModel { Message = new List<KeyValue>() { new KeyValue() { Key = "Score", Value = "Velocity should be less than or equal to 125" } }, IsError = true };
                }
                list.Add(new HitterHandicapTTModel
                {
                    HitterRound = item.HitterRound,
                    Score = item.Score,
                    SerialNo = item.SerialNo
                });
            }
            var input = new HHBlukUpdateModel
            {
                EventMetaId = model.EventMetaId,
                RequestingUserId = reqUserId,
                RetakeId = model.RetakeId ?? 0,
                HHScores = list
                //UserId = reqUserId,
                //HHScores = model.HHScoreEntryModelList.Select(x => new HitterHandicapTTModel { HitterRound = x.HitterRound, Score = x.Score, SerialNo = x.SerialNo })
            };
            if (model.UserId > 0)
            {
                input.UserId = model.UserId ?? 0;
            }
            var output = await _hitterHandicapService.HitterHandicapBulkUpdate(input);
            var outputModel = new CommonResponseModel();
            if (output != "Ok")
            {
                outputModel.IsError = true;
                outputModel.Message = CommonHelper.GetErrorKeyVal(output);
            }
            outputModel.Data = output;
            return new CommonResponseModel();
        }

        public async Task<CommonResponseModel> HHEventList(HHEventListViewModel model)
        {
            var reqUserId = CommonHelper.ReqUserId();
            try
            {
                var inputModel = new EventListGetInputModel()
                {
                    OrganizationId = model.OrganizationId,
                    StartDate = model.StartDate,
                    EndDate = model.EndDate,
                    PageNumber = model.PageNumber,
                    PageSize = model.PageSize,
                    RequestingUserId = reqUserId,
                    UserId = model.UserId,
                    SearchText = model.SearchText == null ? string.Empty : model.SearchText,
                    ShowAll = model.ShowAll,
                    SportsId = model.SportsId,
                    TimeZoneIdentifier = model.TimeZoneIdentifier
                };
                var output = await _hitterHandicapService.HitterHandicapEventList(inputModel);
                var outputModel = new CommonResponseModel();
                if (output != null && output.Item1.Count > 0)
                {
                    outputModel.Data = output.Item1;
                    try { outputModel.Pagination = output.Item2; }
                    catch (Exception ex) { }
                    outputModel.Pagination = output.Item2;
                }
                else
                {
                    outputModel.Data = null;
                }
                return outputModel;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                return new CommonResponseModel()
                {
                    IsError = true,
                    Message = new List<KeyValue>() { new KeyValue() { Key = "Exception", Value = ex.Message } }
                };
            }
        }

        public async Task<CommonResponseModel> HHEventListPublic(HHEventListViewModel model)
        {
            try
            {
                var inputModel = new EventListGetInputModel()
                {
                    OrganizationId = model.OrganizationId,
                    StartDate = model.StartDate,
                    EndDate = model.EndDate,
                    PageNumber = model.PageNumber,
                    PageSize = model.PageSize,
                    RequestingUserId = 0,   // This is 0 because when recruiting coach views, there will be no ReqUserId
                    UserId = model.UserId,
                    SearchText = model.SearchText == null ? string.Empty : model.SearchText,
                    ShowAll = model.ShowAll,
                    SportsId = model.SportsId,
                    TimeZoneIdentifier = model.TimeZoneIdentifier
                };
                var output = await _hitterHandicapService.HitterHandicapEventList(inputModel);
                var outputModel = new CommonResponseModel();
                if (output != null && output.Item1.Count > 0)
                {
                    outputModel.Data = output.Item1;
                    try { outputModel.Pagination = output.Item2; }
                    catch (Exception ex) { }
                    outputModel.Pagination = output.Item2;
                }
                else
                {
                    outputModel.Data = null;
                }
                return outputModel;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                return new CommonResponseModel()
                {
                    IsError = true,
                    Message = new List<KeyValue>() { new KeyValue() { Key = "Exception", Value = ex.Message } }
                };
            }
        }

        public async Task<CommonResponseModel> HitterHandicapPlayerListGet(HHPlayerListViewModel model)
        {
            var reqUserId = CommonHelper.ReqUserId();
            try
            {
                var inputModel = new PlayerListGetInputModel()
                {
                    RootURL = UtilityHelpers.GetAppSettings("ApiURL"),
                    PageNumber = model.PageNumber ?? 1,
                    PageSize = model.PageSize ?? 20,
                    EventMetaId = model.EventMetaId,
                    RequestingUserId = reqUserId,
                    ShowAll = model.ShowAll,
                    Dir = model.Dir,
                    Field = model.Field
                };
                var output = await _hitterHandicapService.HitterHandicapPlayerListGet(inputModel);
                var outputModel = new CommonResponseModel();
                outputModel.Data = output;
                return outputModel;
            }
            catch (Exception ex)
            {
                ErrorSignal.FromCurrentContext().Raise(ex);
                return new CommonResponseModel()
                {
                    IsError = true,
                    Message = new List<KeyValue>() { new KeyValue() { Key = "Exception", Value = ex.Message } }
                };
            }
        }

        //public async Task<CommonResponseModel> HitterHandicapCanExecuteGet(long eventMetaId)
        //{
        //    var reqUserId = CommonHelper.ReqUserId();
        //    try
        //    {
        //        var output = await _hitterHandicapService.HHCanExecute(eventMetaId, reqUserId);
        //        var outputModel = new CommonResponseModel();
        //        outputModel.Data = output;
        //        return outputModel;
        //    }
        //    catch (Exception ex)
        //    {
        //        ErrorSignal.FromCurrentContext().Raise(ex);
        //        return new CommonResponseModel()
        //        {
        //            IsError = true,
        //            Message = new List<KeyValue>() { new KeyValue() { Key = "Exception", Value = ex.Message } }
        //        };
        //    }
        //}

        public async Task<XLWorkbook> DownloadExcel(HitterHandicapGet model)
        {
            var reqUserId = CommonHelper.ReqUserId();
            var input = new HHGetModel
            {
                EventMetaId = model.EventMetaId,
                RequestingUserId = reqUserId,
                UserId = model.UserId ?? reqUserId,
                IncludeProfile = true,
                RootUrl = CommonHelper.GetApiRootUrl()
            };
            if (model.UserId <= 0)
                input.UserId = reqUserId;
            var output = await _hitterHandicapService.HitterHandicapGet(input);

            XLWorkbook workbook;
            if (output.ReTakeDateModel != null && output.ReTakeDateModel.LatestRetakeId > 0)
                workbook = new XLWorkbook(System.Web.Hosting.HostingEnvironment.MapPath("~/Content/HHTemplateWith_Retake.xlsx"));
            else
                workbook = new XLWorkbook(System.Web.Hosting.HostingEnvironment.MapPath("~/Content/HHTemplate.xlsx"));
            var worksheet = workbook.Worksheets.Worksheet(1);
            worksheet.Cell("C2").SetValue(output.Profile.PlayerName);
            // worksheet.Cell("A2").SetValue(output.Profile.EventTitle);
            worksheet.Cell("A2").SetValue(output.Profile.EventDate.ToShortDateString());
            foreach (var item in output.Round.ToList())
            {
                var index = 0;
                if (item.HitterRound == 1 && item.RetakeNo == 0)
                    index = 5;
                else if (item.HitterRound == 2 && item.RetakeNo == 0)
                    index = 8;
                else if (item.HitterRound == 3 && item.RetakeNo == 0)
                    index = 11;

                else if (item.HitterRound == 1 && item.RetakeNo == 1)
                    index = 19;
                else if (item.HitterRound == 2 && item.RetakeNo == 1)
                    index = 22;
                else if (item.HitterRound == 3 && item.RetakeNo == 1)
                    index = 25;
                var startFrom = CommonHelper.ExcelColumnFromNumber(item.SerialNo ?? 0) + index;
                worksheet.Cell(startFrom).SetValue(item.Score);
            }
            if (output.ReTakeDateModel != null && output.ReTakeDateModel.LatestRetakeId > 0)
                worksheet.Cell("A16").SetValue(output.ReTakeDateModel.LatestRetakeDate);
            return workbook;
        }
    }
}